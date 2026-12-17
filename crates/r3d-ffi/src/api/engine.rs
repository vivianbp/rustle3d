//! The engine a UI window talks to: one project folder, plus the views the
//! UI displays (the 2D board and the 3D garment), rendered by Rust into
//! textures the UI composites without copying.

use std::collections::{BTreeSet, HashMap};
use std::ops::Range;
use std::path::Path;
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::{Arc, Mutex, MutexGuard, TryLockError};
use std::time::Instant;

use flutter_rust_bridge::frb;

use r3d_avatar::motion::Motion;
use r3d_commands::actions::AvatarMotion;
use r3d_commands::drape::{self, Animation, ClothAt, ClothMarks, Drape, Form};
use r3d_commands::fit::{self, FitMap, Probe};
use r3d_commands::prints::{Looks, Prints, aspect_of, piece_uvs};
use r3d_commands::production;
use r3d_commands::recording::{Take, record};
use r3d_commands::reliefs::{self, Reliefs};
use r3d_commands::{CommandError, Progress, Script, Status, Step, Workspace};
use r3d_io::scene3d::{Motion3d, Scene3d};
use r3d_sim::{CpuSolver, SimScene, Solver};
use r3d_sim_gpu::{GpuContext, GpuSolver};

use crate::agent_drape::{AgentDrape, News};
use crate::cloth::{
    Adjust, CORNER_PICK_PX, ClothHit, ClothPiece, EDGE_PICK_MM, EDGE_PICK_PX, Held, Hit, LiveBody,
    MarksFor, PICK_PX, RESYNC_EVERY, SEAM_END, SNAP_PX, STROKE_STEP_MM, Sync, Tool, ray_triangle,
};
use crate::forms::{FormKey, Forms};
use crate::frame::{FrameKey, Shown};
use crate::framing::Framing;
use crate::gizmo;
use crate::photo::{Look, OpenScene, PhotoJob, SCENE_SAMPLES, Subject};
use crate::sim::SimThread;
use r3d_core::seam::Track;
use r3d_core::{
    BodyPoint, EdgeId, Fabric, GarmentId, GuideId, InternalLineId, Localizable, Message, NotchId,
    PanelId, PointId, SeamSide,
};
use r3d_render::avatar::Appearance;
use r3d_render::board::BoardView;
use r3d_render::fitmap;
use r3d_render::photo::{Lighting, Quality, Settings};
use r3d_render::theme::PIECE_COLORS;
use r3d_render::{
    BoardRenderer, BoardScene, Draw, Gpu, ImageBlit, Material, Mesh, OrbitCamera, Printed, Target,
    Theme, ViewRenderer3d,
};

/// A hairstyle (`avatar.set_hair`'s `style`) and a PNG picture of the
/// avatar's head wearing it.
#[derive(Debug)]
pub struct HairPreview {
    pub style: String,
    pub png: Vec<u8>,
}

/// A face (`avatar.set_face`'s `face`) and a PNG picture of the avatar's
/// head with it.
#[derive(Debug)]
pub struct FacePreview {
    pub face: u32,
    pub png: Vec<u8>,
}

/// A structured, translatable error (see `docs/architecture.md` §7.7).
#[derive(Debug, Clone)]
pub struct ApiError {
    /// Stable code, the translation key.
    pub code: String,
    /// Named arguments for the translation.
    pub args: HashMap<String, String>,
    /// English fallback.
    pub text: String,
}

impl From<Message> for ApiError {
    fn from(m: Message) -> Self {
        Self {
            code: m.code.to_owned(),
            args: m.args.into_iter().map(|(k, v)| (k.to_owned(), v)).collect(),
            text: m.text,
        }
    }
}

impl ApiError {
    pub(crate) fn new(code: &str, text: impl Into<String>) -> Self {
        Self {
            code: code.to_owned(),
            args: HashMap::new(),
            text: text.into(),
        }
    }
}

/// A marker's spec, as JSON.
fn marker_spec(json: &str) -> Result<production::MarkerSpec, ApiError> {
    serde_json::from_str(json).map_err(|e| ApiError {
        code: "malformed".into(),
        args: HashMap::from([("detail".into(), e.to_string())]),
        text: format!("malformed marker: {e}"),
    })
}

pub(crate) fn err(e: impl Localizable) -> ApiError {
    e.message().into()
}

/// Largest side of a print's preview in the inspector (pixels).
const PREVIEW_SIDE: u32 = 256;

/// The corner nearest to `at` within `max_mm`: its panel, id and place.
fn corner_at(
    project: &r3d_core::Project,
    at: r3d_geom::DVec2,
    max_mm: f64,
) -> Option<(PanelId, PointId, r3d_geom::DVec2)> {
    project
        .panels()
        .iter()
        .flat_map(|(id, p)| {
            p.contour
                .iter()
                .filter_map(move |e| Some((*id, project.edge(*e)?.start)))
        })
        .filter_map(|(panel, point)| Some((panel, point, project.point(point)?.pos)))
        .filter(|(.., pos)| pos.distance(at) <= max_mm)
        .min_by(|a, b| a.2.distance(at).total_cmp(&b.2.distance(at)))
}

/// A seam track named `edge:N` or `line:N`.
fn parse_track(name: &str) -> Result<Track, ApiError> {
    name.parse::<EdgeId>()
        .map(Track::Edge)
        .or_else(|_| name.parse::<InternalLineId>().map(Track::Line))
        .map_err(|_| ApiError::new("bad_id", format!("not an edge or a line: {name}")))
}

/// How far along `polyline` (mm, from its start) the point nearest to
/// `at` is.
fn offset_along(polyline: &[r3d_geom::DVec2], at: r3d_geom::DVec2) -> f64 {
    let mut walked = 0.0;
    let mut best = (f64::MAX, 0.0);
    for w in polyline.windows(2) {
        let (a, b) = (w[0], w[1]);
        let ab = b - a;
        let len = ab.length();
        let t = if len > 0.0 {
            ((at - a).dot(ab) / (len * len)).clamp(0.0, 1.0)
        } else {
            0.0
        };
        let d = at.distance(a + ab * t);
        if d < best.0 {
            best = (d, walked + len * t);
        }
        walked += len;
    }
    best.1
}

/// `cloth` (`drape`'s at one frame): one mesh per piece, with normals;
/// painted with `paint` (one colour per particle, a fit map) if given.
/// Whether `panel`'s garment is drawn in the 3D view: not one of the
/// `hidden` ones (spec 60).
fn shown_in_3d(project: &r3d_core::Project, hidden: &BTreeSet<GarmentId>, panel: PanelId) -> bool {
    project
        .panel(panel)
        .is_none_or(|p| !hidden.contains(&p.garment))
}

fn piece_meshes(
    drape: &Drape,
    cloth: &ClothAt,
    paint: Option<&[[f32; 4]]>,
    project: &r3d_core::Project,
    looks: &Looks,
) -> Vec<ClothPiece> {
    drape
        .pieces
        .iter()
        .filter_map(|piece| {
            let garment = project.panel(piece.panel).map(|p| p.garment);
            let print = garment.and_then(|g| looks.prints.get(&g)).cloned();
            let relief = garment.and_then(|g| looks.reliefs.get(&g)).cloned();
            let mesh = Mesh {
                positions: cloth.positions.get(piece.particles.clone())?.to_vec(),
                normals: cloth.normals.get(piece.particles.clone())?.to_vec(),
                indices: piece.indices.clone(),
                colors: paint
                    .and_then(|c| c.get(piece.particles.clone()))
                    .map(<[_]>::to_vec)
                    .unwrap_or_default(),
                uvs: match print {
                    Some(_) => piece_uvs(
                        project,
                        drape,
                        piece,
                        aspect_of(project, &looks.prints, piece),
                    ),
                    None => Vec::new(),
                },
                relief_uvs: match relief {
                    Some(_) => reliefs::piece_uvs(
                        project,
                        drape,
                        piece,
                        reliefs::aspect_of(project, &looks.reliefs, piece),
                    ),
                    None => Vec::new(),
                },
            };
            Some(ClothPiece {
                panel: piece.panel,
                mesh,
                print,
                relief,
            })
        })
        .collect()
}

/// Canvas colours as `0xAARRGGBB` (Flutter's `Color.toARGB32()`).
#[derive(Debug, Clone)]
pub struct CanvasColors {
    pub board_background: u32,
    pub grid_minor: u32,
    pub grid_major: u32,
    pub panel_line: u32,
    pub selection: u32,
    pub sky_top: u32,
    pub sky_bottom: u32,
    pub ground: u32,
    pub avatar: u32,
    /// Piece fills, cycled; exactly `PIECE_COLORS` (8) entries.
    pub pieces: Vec<u32>,
}

fn rgba(argb: u32) -> [f32; 4] {
    let c = |shift: u32| ((argb >> shift) & 0xff) as f32 / 255.0;
    [c(16), c(8), c(0), c(24)]
}

impl CanvasColors {
    pub(crate) fn to_theme(&self) -> Result<Theme, ApiError> {
        let pieces: [u32; PIECE_COLORS] = self.pieces.clone().try_into().map_err(|_| {
            ApiError::new(
                "invalid.piece_colors",
                format!("expected {PIECE_COLORS} piece colours"),
            )
        })?;
        Ok(Theme {
            board_background: rgba(self.board_background),
            grid_minor: rgba(self.grid_minor),
            grid_major: rgba(self.grid_major),
            pieces: pieces.map(rgba),
            panel_line: rgba(self.panel_line),
            selection: rgba(self.selection),
            sky_top: rgba(self.sky_top),
            sky_bottom: rgba(self.sky_bottom),
            ground: rgba(self.ground),
            avatar: rgba(self.avatar),
        })
    }
}

/// What a press on the garment does when dragged.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Gesture {
    /// Pull the cloth.
    Pull,
    /// On a hem: lengthen; on a seam: take in or let out.
    Adjust,
    /// Move the piece around the body (its placement).
    Move,
}

/// Where a pointer lands on the board, and why: `kind` is `point`,
/// `midpoint`, `crossing`, `edge`, `guide`, `axis`, `horizontal`,
/// `vertical`, `perpendicular`, `parallel` or `free`; `from` the points
/// it is level or upright with (`[x0, y0, x1, y1]` mm, one or two);
/// `reference` the edge it is square or parallel to (`[x0, y0, x1, y1]`).
#[derive(Debug, Clone)]
pub struct Snap {
    pub x_mm: f64,
    pub y_mm: f64,
    pub kind: String,
    pub from: Vec<f64>,
    pub reference: Option<Vec<f64>>,
}

impl From<crate::snap::Landing> for Snap {
    fn from(l: crate::snap::Landing) -> Self {
        Snap {
            x_mm: l.at.x,
            y_mm: l.at.y,
            kind: l.kind.to_owned(),
            from: l.from.iter().flat_map(|f| [f.x, f.y]).collect(),
            reference: l.reference.map(|(a, b)| vec![a.x, a.y, b.x, b.y]),
        }
    }
}

/// What a point being drawn lines up with (mm): `points` to land on like
/// corners (the outline so far), `align` points to stay level or upright
/// with, `from` (`[x, y]`) the point the new edge leaves, and `refs` the
/// straight edges it may be square (the first) or parallel to
/// (`[x0, y0, x1, y1, …]`).
#[derive(Debug, Clone)]
pub struct SnapAim {
    pub points: Vec<f64>,
    pub align: Vec<f64>,
    pub from: Option<Vec<f64>>,
    pub refs: Vec<f64>,
}

/// A place on an edge: the edge, how far along it (mm), its length (mm).
#[derive(Debug, Clone)]
pub struct EdgeSpot {
    pub edge: String,
    pub offset_mm: f64,
    pub length_mm: f64,
}

/// A place on something a seam can run along (the Sew tool): an outline
/// edge or an internal line, how far along it (mm), its length (mm) and
/// where that is on the board (mm).
#[derive(Debug, Clone)]
pub struct SewSpot {
    /// `edge:N` or `line:N`.
    pub track: String,
    pub panel: String,
    pub offset_mm: f64,
    pub length_mm: f64,
    pub x_mm: f64,
    pub y_mm: f64,
}

/// A corner or an edge under the pointer: its id (`point:N` or `edge:N`),
/// its piece, and where it is on the board (`[x, y]` for a corner, the
/// edge's polyline from its start, in mm).
#[derive(Debug, Clone)]
pub struct BoardPick {
    pub id: String,
    pub panel: String,
    pub points: Vec<f64>,
}

/// A corner picked on the board, and where it is (mm).
#[derive(Debug, Clone)]
pub struct PickedPoint {
    pub id: String,
    pub x_mm: f64,
    pub y_mm: f64,
}

/// What to export, and how.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ExportFormat {
    /// The pattern at 1:1 scale.
    Svg,
    /// The pattern at 1:1 scale, tiled on A4 pages.
    PdfA4,
    /// The pattern at 1:1 scale, on one large page.
    PdfSingle,
    /// The garment as the 3D view shows it, glTF 2.0 binary.
    Glb,
    /// The garment as the 3D view shows it, or moving, OpenUSD: text
    /// (`.usda`) or binary (`.usdc`) with its images beside it, else one
    /// `.usdz` file.
    Usd,
    /// The garment as the 3D view shows it, Wavefront OBJ.
    Obj,
    /// The garment as the 3D view shows it, binary STL.
    Stl,
    /// The garment as the 3D view shows it, FBX, converted by the
    /// Blender installed on this computer.
    Fbx,
    /// The pattern as DXF-AAMA, for pattern and cutting software.
    Dxf,
}

/// The avatar's motion to export the garment moving.
#[derive(Debug, Clone, PartialEq)]
pub struct Movement {
    /// As for [`Engine::set_motion`].
    pub motion: String,
    /// How long it is recorded (s).
    pub seconds: f64,
    /// Pictures a second.
    pub fps: u32,
}

/// Where the 3D view looks at the body from.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum CameraSide {
    Front,
    ThreeQuarter,
    /// The body's left side.
    Left,
    Back,
    Right,
}

/// What a view shows.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ViewKind {
    /// The 2D pattern board.
    Board,
    /// The 3D garment.
    Garment,
}

struct View {
    kind: ViewKind,
    texture: wgpu::Texture,
    target: wgpu::TextureView,
    width: u32,
    height: u32,
    /// Renders into a texture the UI composites (left in the common state
    /// after each frame for the compositor's device).
    shared: bool,
    /// A board's pan and zoom.
    framing: Framing,
    /// What its last frame was drawn from (`None`: drawn every time).
    drawn: Option<FrameKey>,
}

/// GPU state, created when the first view is attached.
struct Graphics {
    gpu: Gpu,
    board: BoardRenderer,
    garment: ViewRenderer3d,
    views: HashMap<u32, View>,
    next_view: u32,
    camera: OrbitCamera,
    theme: Theme,
    /// The avatar mesh, for the form it was made from (`FormKey::id`).
    avatar: Option<(u64, Mesh)>,
    /// Draws the photo into the 3D view, made on first use.
    blit: Option<ImageBlit>,
    /// The board's pan/zoom when its view went away (resized, or hidden
    /// by the 3D view taking its space), for the next board view.
    framing: Option<Framing>,
    /// Whether the camera frames the cloth of an object project (spec
    /// 36), which has no body to frame: done once, on its first drawn
    /// cloth, and again when [`Engine::look_from`] asks.
    framed_object: bool,
}

impl Graphics {
    fn new() -> Result<Self, ApiError> {
        let gpu = crate::surface::ui_gpu().map_err(|e| ApiError::new("gpu", e.to_string()))?;
        let format = wgpu::TextureFormat::Bgra8Unorm;
        Ok(Self {
            board: BoardRenderer::new(&gpu, format),
            garment: ViewRenderer3d::new(&gpu, format),
            gpu,
            views: HashMap::new(),
            next_view: 1,
            camera: OrbitCamera::default(),
            theme: Theme::LIGHT,
            avatar: None,
            blit: None,
            framing: None,
            framed_object: false,
        })
    }
}

/// The GPU adapter the UI composites on (Windows: its LUID; Linux: the
/// device number of its DRM render node), so the views render on it and
/// share their textures without a copy. Call it before the first view; the
/// views of an engine stay on the GPU they started on.
#[frb(sync)]
pub fn set_ui_adapter(adapter: i64) {
    crate::surface::set_ui_adapter(adapter);
}

fn write_failed(path: &str, e: &std::io::Error) -> ApiError {
    Message::new("write_failed", format!("cannot write {path}: {e}"))
        .arg("path", path)
        .into()
}

/// Write `scene`, moving if there is a `motion`, as OpenUSD at `path`, its
/// images beside it if they are not inside.
fn write_usd(path: &str, scene: &Scene3d, motion: Option<&Motion3d>) -> Result<(), ApiError> {
    let target = Path::new(path);
    let file = target
        .file_name()
        .and_then(|s| s.to_str())
        .unwrap_or("garment.usdz");
    let files = r3d_io::usd::to_usd(scene, motion, file).map_err(|e| write_failed(path, &e))?;
    for (name, bytes) in files.images {
        let at = target.with_file_name(name);
        std::fs::write(&at, bytes).map_err(|e| write_failed(&at.display().to_string(), &e))?;
    }
    std::fs::write(path, files.main).map_err(|e| write_failed(path, &e))
}

/// Whether a Blender is installed here, for the FBX export.
#[frb(sync)]
pub fn has_blender() -> bool {
    r3d_commands::blender::find().is_some()
}

/// Save to `out` an MCP Bundle (`.mcpb`) that desktop assistants install
/// as an extension: its server is `r3d mcp --attach`, with `r3d` the full
/// path of the command-line tool next to the app.
#[frb(sync)]
pub fn save_agent_extension(r3d: String, out: String) -> Result<(), ApiError> {
    r3d_mcp::bundle::write(Path::new(&r3d), Path::new(&out)).map_err(err)
}

/// A fabric choice for the UI.
#[derive(Debug, Clone)]
pub struct FabricSwatch {
    /// The value `garment.set_fabric` takes (`cotton`, `denim`…).
    pub id: String,
    /// Default colour, ARGB.
    pub argb: u32,
}

/// A pattern change made by dragging in 3D, for the label by the cursor.
#[derive(Debug, Clone)]
pub struct PatternChange {
    /// `length` (hem moved; positive = longer) or `fit` (seam taken in;
    /// positive = taken in, negative = let out).
    pub kind: String,
    pub mm: f64,
}

/// State of the cloth simulation, for the UI.
#[derive(Debug, Clone)]
pub struct SimStatus {
    /// A garment is loaded (placed around the body).
    pub loaded: bool,
    pub running: bool,
    /// Simulated time (s).
    pub time_s: f64,
    /// Wall time of the last solver step (ms).
    pub step_ms: f64,
    pub particles: u32,
    /// Largest opening of a seam (mm).
    pub max_seam_gap_mm: f64,
    /// Where the solver runs: `cpu` or `gpu`.
    pub backend: String,
    /// The cloth is being untangled: after the drape starts, or
    /// [`Engine::untangle_simulation`].
    pub untangling: bool,
    /// The avatar's motion chosen last (`walk`, `turn`, `raise_arms`,
    /// `idle`), if
    /// any: playing, or next once the body is back at rest.
    pub motion: Option<String>,
}

/// A photo to render (see `Engine::start_photo`).
#[derive(Debug, Clone)]
pub struct PhotoRequest {
    /// `quick`, `good` or `best`.
    pub quality: String,
    /// `studio`, `soft` or `dramatic`.
    pub lighting: String,
    /// Image size in pixels; 0 takes the 3D view's size.
    pub width: u32,
    pub height: u32,
    /// Samples per pixel and light bounces, instead of the quality's.
    pub samples: Option<u32>,
    pub bounces: Option<u32>,
    pub denoise: bool,
    /// An environment that lights the photo instead of `lighting`: a
    /// built-in name or a `.hdr` file in the project (spec 35).
    pub environment: Option<String>,
    /// Its turn (degrees, counter-clockwise seen from above).
    pub turn_deg: f64,
    /// Factor on its exposure (0.05–20).
    pub brightness: f64,
    /// Its radius around the model (3–100 m).
    pub place_size_m: f64,
}

/// The photo scene's settings (spec 35), as its panel shows them.
#[derive(Debug, Clone, PartialEq)]
pub struct SceneSettings {
    /// `studio`, `soft`, `dramatic`, or `environment` (lit by
    /// `environment`).
    pub light: String,
    /// A built-in environment's name or a `.hdr` file in the project.
    pub environment: String,
    /// Turn of the light (degrees, counter-clockwise seen from above).
    pub turn_deg: f64,
    /// Factor on the light (0.05–20).
    pub brightness: f64,
    /// An environment's radius around the model (3–100 m).
    pub place_size_m: f64,
    /// Focal length on a 24 × 36 mm frame (10–300 mm).
    pub focal_mm: f64,
    /// Image size in pixels; 0: the 3D view's.
    pub width: u32,
    pub height: u32,
}

impl SceneSettings {
    fn check(&self) -> Result<(), ApiError> {
        let invalid = |name: &'static str, lo: f64, hi: f64| {
            let range = r3d_commands::error::Invalid::Range(lo, hi);
            ApiError::from(r3d_commands::CommandError::invalid(name, range).message())
        };
        let (b, f) = (r3d_core::photo::BRIGHTNESS, r3d_core::photo::FOCAL_MM);
        if !self.brightness.is_finite() || !b.contains(&self.brightness) {
            return Err(invalid("brightness", *b.start(), *b.end()));
        }
        let p = r3d_core::photo::PLACE_SIZE_M;
        if !self.place_size_m.is_finite() || !p.contains(&self.place_size_m) {
            return Err(invalid("place_size_m", *p.start(), *p.end()));
        }
        if !self.focal_mm.is_finite() || !f.contains(&self.focal_mm) {
            return Err(invalid("focal_mm", *f.start(), *f.end()));
        }
        if !self.turn_deg.is_finite() {
            return Err(invalid("turn_deg", -180.0, 180.0));
        }
        Ok(())
    }

    /// The field of view of [`Self::focal_mm`] along the shorter side.
    fn field_of_view(&self) -> f32 {
        r3d_core::PhotoCamera {
            target_mm: [0.0; 3],
            yaw_deg: 0.0,
            pitch_deg: 0.0,
            distance_mm: 1000.0,
            focal_mm: self.focal_mm,
        }
        .field_of_view() as f32
    }

    /// The live photo's look through `camera` in a view of `view` pixels.
    fn look(&self, camera: OrbitCamera, view: (u32, u32)) -> Look {
        let format = (self.width > 0 && self.height > 0).then_some((self.width, self.height));
        let (width, height) = crate::photo::fitted(view, format);
        Look {
            camera,
            turn_deg: self.turn_deg as f32,
            brightness: self.brightness as f32,
            place_size_m: self.place_size_m as f32,
            width,
            height,
        }
    }
}

/// How far a photo has come.
#[derive(Debug, Clone)]
pub struct PhotoStatus {
    pub samples: u32,
    pub total: u32,
    pub width: u32,
    pub height: u32,
    /// No more samples will come: done, stopped or failed.
    pub finished: bool,
    pub seconds: f64,
    /// Why it failed, if it did.
    pub error: Option<String>,
}

impl From<crate::photo::Progress> for PhotoStatus {
    fn from(p: crate::photo::Progress) -> Self {
        Self {
            samples: p.samples,
            total: p.total,
            width: p.width,
            height: p.height,
            finished: p.finished,
            seconds: p.seconds,
            error: p.error,
        }
    }
}

/// What an agent's call is doing, for the UI: the `tool` called
/// (`simulate`), and once it has said how far it is, `task` (a code as in
/// [`StepProgress`], or `simulate.frames`, `photo.samples`; empty before),
/// `done` of `total` parts and the `item` just done.
#[derive(Debug, Clone)]
pub struct AgentActivity {
    pub id: u32,
    pub tool: String,
    pub task: String,
    pub done: u32,
    pub total: u32,
    pub item: String,
    /// How long it has been running (ms).
    pub elapsed_ms: u32,
    /// [`Engine::stop_agent_activity`] can stop it.
    pub stoppable: bool,
}

/// Whether AI agents can reach the open project (`r3d mcp --attach`).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum AgentStatus {
    /// Not allowed: nothing listens.
    Off,
    /// Allowed; no agent connected.
    Waiting,
    /// An agent is connected.
    Connected,
}

/// A project opened by the UI.
#[frb(opaque)]
pub struct Engine {
    /// Shared with the agent's thread when agents are allowed.
    ws: Arc<Mutex<Workspace>>,
    graphics: Mutex<Option<Graphics>>,
    /// Selection shared by every view (not saved, not undoable).
    selection: Mutex<Vec<PanelId>>,
    /// The edges picked on the board (to constrain, alone or together).
    selected_edges: Mutex<Vec<EdgeId>>,
    /// The construction lines picked.
    selected_guides: Mutex<Vec<GuideId>>,
    /// The notches picked.
    selected_notches: Mutex<Vec<NotchId>>,
    /// Where the corner being dragged landed, and why (a snap hint).
    drag_snap: Mutex<Option<Snap>>,
    /// Corners picked on the board.
    selected_points: Mutex<Vec<PointId>>,
    /// The simulation thread, started on first use.
    sim: Mutex<Option<SimThread>>,
    /// The loaded simulation's scene (pieces, pattern positions).
    cloth: Mutex<Option<Drape>>,
    /// Where the lines, trims and stitches of the shown garments lie on
    /// `cloth`, and the document's revision and hidden garments they were
    /// found for; cleared when `cloth` is rebuilt.
    marks: Mutex<Option<MarksFor>>,
    /// The garments hidden in the 3D view (spec 60): not drawn nor
    /// picked there, still draped. For this session only.
    hidden: Mutex<BTreeSet<GarmentId>>,
    /// The body the loaded simulation drapes on.
    draped_on: Mutex<Option<FormKey>>,
    /// How the avatar moves while the garment drapes, if it does.
    animation: Mutex<Option<Animation>>,
    /// Simulate on the CPU only: asked for (`R3D_SOLVER=cpu`), or the
    /// GPU solver failed in this session.
    cpu_only: AtomicBool,
    /// The board draws the other sizes' outlines (the graded nest).
    show_sizes: AtomicBool,
    /// The GPU solver's kernels, compiled on the first drape.
    sim_gpu: Mutex<Option<GpuContext>>,
    /// The dress form for the shown body, and the body being fitted.
    form: Arc<Mutex<Forms>>,
    /// The long step running (off the UI thread), if any: where it is.
    busy: Arc<Mutex<Option<Status>>>,
    /// Set to stop the long step running.
    cancel: Arc<AtomicBool>,
    /// Edits not yet carried into the running simulation.
    sync: Arc<Mutex<Sync>>,
    /// Changes made by agents so far, for the UI to refresh on, and the
    /// count the selection was last checked at.
    agent_changes: Arc<AtomicU64>,
    agent_changes_seen: AtomicU64,
    /// The agents' drape, for the 3D view to show as it is computed.
    agent_drape: AgentDrape,
    /// Held while the 3D view takes the agents' drape up, or gives it over
    /// to the app's solver.
    following: Mutex<()>,
    /// Accepting agents, while allowed.
    agents: Mutex<Option<r3d_mcp::attach::Host>>,
    /// The cloth under the pointer since it went down, if any.
    held: Mutex<Option<Held>>,
    /// A line being drawn on the garment: its panel and pattern points (mm).
    stroke: Mutex<Option<(PanelId, Vec<r3d_geom::DVec2>)>>,
    /// The photo shown in the 3D view instead of the live garment.
    photo: Mutex<Option<PhotoJob>>,
    /// The photo scene, while open.
    scene: Mutex<Option<OpenScene>>,
    /// The fit map the 3D view colours the cloth by, if any.
    fit_map: Mutex<Option<FitMap>>,
    /// The last tape measure taken on the drape (a loop or the way
    /// between two points), as a band: each point (m) and its outward
    /// direction.
    tape: Mutex<Option<Vec<(glam::Vec3, glam::Vec3)>>>,
    /// The garments' prints, drawn or read once.
    prints: Mutex<Prints>,
    /// The garments' reliefs, drawn or read once.
    reliefs: Mutex<Reliefs>,
}

/// The move / turn gizmo of the selected piece as drawn in a 3D view
/// (spec 03). All in device pixels of the view.
#[derive(Debug, Clone)]
pub struct GizmoView {
    /// The piece's middle.
    pub centre_x: f64,
    pub centre_y: f64,
    /// The tips of the arrows along x, y, z: `[x, y]` each, flattened.
    pub tips: Vec<f64>,
    /// The rings about x, y, z: each a closed polyline, `[x, y]` points
    /// flattened.
    pub rings: Vec<Vec<f64>>,
}

/// An arrangement point of the imported body as drawn in a 3D view.
#[derive(Debug, Clone)]
pub struct BodyPointView {
    /// `chest`, `left_elbow`…
    pub name: String,
    /// Device pixels in the view.
    pub x: f64,
    pub y: f64,
    /// The check flags it (outside the body, or on the wrong side).
    pub flagged: bool,
}

/// Where a long step is, for the UI: `task` is a stable code
/// (`template.sizes`: drafting a template in every size, `item` the size
/// just drafted; `body.fit`: fitting the body to new measurements;
/// `drape.prepare`: placing the pieces around the body; `step`: anything
/// else), with `done` of `total` parts (`total` 0: unknown).
#[derive(Debug, Clone)]
pub struct StepProgress {
    pub task: String,
    pub done: u32,
    pub total: u32,
    pub item: String,
}

/// The legend of a fit map (spec 24): `colors` from loose to tight
/// (`0xAARRGGBB`, linear in between), the values at the `loose` and
/// `tight` ends in `unit`s, and the tightest value on the cloth now with
/// its piece.
#[derive(Debug, Clone)]
pub struct FitLegend {
    /// `strain` or `gap`.
    pub map: String,
    pub colors: Vec<u32>,
    pub loose: f64,
    pub tight: f64,
    /// `%` or `mm`.
    pub unit: String,
    pub tightest: Option<f64>,
    pub tightest_piece: Option<String>,
}

/// A tape measure taken on the drape (spec 24): at a point `height_cm`
/// above the floor, the garment's circumference along the cloth (level
/// round the torso, square to a slanting sleeve), the body's inside
/// it (by tape), the ease between them (garment minus body; only when
/// the cut goes all round, `closed`) and the gap from the clicked cloth
/// to the body.
#[derive(Debug, Clone)]
pub struct TapeReading {
    pub height_cm: f64,
    pub garment_cm: Option<f64>,
    pub closed: bool,
    pub body_cm: Option<f64>,
    pub ease_cm: Option<f64>,
    pub gap_mm: Option<f64>,
}

/// A length taken on the drape between two points (spec 24): straight,
/// along the cloth (folds included) and by tape (pulled taut over the
/// folds). The last two are `None` when the cloth does not join the
/// points.
#[derive(Debug, Clone)]
pub struct LengthReading {
    pub straight_cm: f64,
    pub along_cm: Option<f64>,
    pub tape_cm: Option<f64>,
}

fn poisoned() -> ApiError {
    ApiError::new("internal", "engine lock poisoned")
}

/// Width of the pattern lines drawn on the garment, and how far they sit
/// off the cloth (m).
const LINE_WIDTH_M: f32 = 0.003;
const EDGE_WIDTH_M: f32 = 0.006;
const LINE_LIFT_M: f32 = 0.0015;
/// The tape measure's band on the cloth: its height and its lift off the
/// cloth (m).
const TAPE_WIDTH_M: f32 = 0.006;
const TAPE_LIFT_M: f32 = 0.003;

impl Engine {
    /// Open the project folder at `path`, creating it if it does not exist.
    #[frb(sync)]
    pub fn open(path: String) -> Result<Engine, ApiError> {
        let dir = Path::new(&path);
        let ws = if dir.exists() {
            Workspace::open(dir).map_err(err)?
        } else {
            let name = dir
                .file_stem()
                .map(|s| s.to_string_lossy().into_owned())
                .unwrap_or_else(|| "Untitled".into());
            Workspace::create(dir, &name).map_err(err)?
        };
        Ok(Engine {
            ws: Arc::new(Mutex::new(ws)),
            graphics: Mutex::new(None),
            selection: Mutex::new(Vec::new()),
            selected_edges: Mutex::new(Vec::new()),
            selected_guides: Mutex::new(Vec::new()),
            selected_notches: Mutex::new(Vec::new()),
            drag_snap: Mutex::new(None),
            selected_points: Mutex::new(Vec::new()),
            sim: Mutex::new(None),
            cloth: Mutex::new(None),
            marks: Mutex::new(None),
            hidden: Mutex::new(BTreeSet::new()),
            draped_on: Mutex::new(None),
            animation: Mutex::new(None),
            show_sizes: AtomicBool::new(true),
            cpu_only: AtomicBool::new(
                std::env::var("R3D_SOLVER").is_ok_and(|v| v.eq_ignore_ascii_case("cpu")),
            ),
            sim_gpu: Mutex::new(None),
            form: Arc::default(),
            busy: Arc::default(),
            cancel: Arc::default(),
            sync: Arc::new(Mutex::new(Sync::default())),
            agent_changes: Arc::new(AtomicU64::new(0)),
            agent_changes_seen: AtomicU64::new(0),
            agent_drape: AgentDrape::default(),
            following: Mutex::default(),
            agents: Mutex::new(None),
            held: Mutex::new(None),
            stroke: Mutex::new(None),
            photo: Mutex::new(None),
            scene: Mutex::new(None),
            fit_map: Mutex::new(None),
            tape: Mutex::new(None),
            prints: Mutex::new(Prints::default()),
            reliefs: Mutex::new(Reliefs::default()),
        })
    }

    fn workspace(&self) -> Result<MutexGuard<'_, Workspace>, ApiError> {
        self.ws.lock().map_err(|_| poisoned())
    }

    fn graphics(&self) -> Result<MutexGuard<'_, Option<Graphics>>, ApiError> {
        self.graphics.lock().map_err(|_| poisoned())
    }

    fn selected(&self) -> Result<MutexGuard<'_, Vec<PanelId>>, ApiError> {
        self.selection.lock().map_err(|_| poisoned())
    }

    /// The simulation thread, started if needed.
    fn sim(&self) -> Result<MutexGuard<'_, Option<SimThread>>, ApiError> {
        let mut slot = self.sim.lock().map_err(|_| poisoned())?;
        if slot.is_none() {
            *slot = Some(SimThread::spawn().map_err(|e| ApiError::new("internal", e.to_string()))?);
        }
        Ok(slot)
    }

    /// The dress form for `key` (`None` without an avatar), fitted on
    /// this thread if it is not ready (seconds; a fit of the same body
    /// running elsewhere is waited for, not done twice).
    fn form_now(&self, key: Option<FormKey>) -> Result<Option<Arc<Form>>, ApiError> {
        let Some(key) = key else {
            return Ok(None);
        };
        if let Some(form) = self.form.lock().map_err(|_| poisoned())?.of(&key) {
            return Ok(Some(form));
        }
        self.report("body.fit");
        let form = key.build().map_err(err)?;
        self.form.lock().map_err(|_| poisoned())?.ready = Some((key, form.clone()));
        Ok(Some(form))
    }

    /// The dress form for `key` if it is ready; otherwise `None`, and the
    /// body is fitted on a thread of its own: never waits.
    fn form_soon(&self, key: FormKey) -> Result<Option<Arc<Form>>, ApiError> {
        let mut forms = self.form.lock().map_err(|_| poisoned())?;
        if let Some(form) = forms.of(&key) {
            return Ok(Some(form));
        }
        if forms.fitting.as_ref() != Some(&key) {
            forms.fitting = Some(key.clone());
            let slot = self.form.clone();
            std::thread::spawn(move || {
                // A body that cannot be fitted stays `fitting`: not tried
                // again on every frame.
                if let Ok(form) = key.build()
                    && let Ok(mut forms) = slot.lock()
                {
                    forms.ready = Some((key, form));
                    forms.fitting = None;
                }
            });
        }
        Ok(None)
    }

    /// Run `job`, a step that may take seconds, called off the UI thread:
    /// meanwhile the UI polls [`Engine::progress`] and may
    /// [`Engine::cancel`] it.
    fn long<T>(
        &self,
        task: &'static str,
        job: impl FnOnce(&Progress) -> Result<T, ApiError>,
    ) -> Result<T, ApiError> {
        self.cancel.store(false, Ordering::Relaxed);
        self.set_busy(Some(Status {
            task,
            ..Status::default()
        }))?;
        let busy = self.busy.clone();
        let progress = Progress::new(
            move |status| {
                if let Ok(mut b) = busy.lock() {
                    *b = Some(status.clone());
                }
            },
            self.cancel.clone(),
        );
        let out = job(&progress);
        self.set_busy(None)?;
        out
    }

    fn set_busy(&self, status: Option<Status>) -> Result<(), ApiError> {
        *self.busy.lock().map_err(|_| poisoned())? = status;
        Ok(())
    }

    /// Tell the UI what the long step running is doing now.
    fn report(&self, task: &'static str) {
        if let Ok(mut busy) = self.busy.lock()
            && busy.is_some()
        {
            *busy = Some(Status {
                task,
                ..Status::default()
            });
        }
    }

    /// Where the long step running is, or `None` when none is.
    #[frb(sync)]
    pub fn progress(&self) -> Result<Option<StepProgress>, ApiError> {
        Ok(self
            .busy
            .lock()
            .map_err(|_| poisoned())?
            .as_ref()
            .map(|s| StepProgress {
                task: s.task.to_owned(),
                done: s.done,
                total: s.total,
                item: s.item.clone(),
            }))
    }

    /// Stop the long step running, if it can stop (a template drafted in
    /// every size, a size range set): it then fails with `cancelled` and
    /// changes nothing.
    #[frb(sync)]
    pub fn cancel(&self) {
        self.cancel.store(true, Ordering::Relaxed);
    }

    /// Whether the body is being fitted to new measurements: the 3D view
    /// shows the old body until it is done.
    #[frb(sync)]
    pub fn body_fitting(&self) -> Result<bool, ApiError> {
        Ok(self.form.lock().map_err(|_| poisoned())?.fitting.is_some())
    }

    /// Rebuild the simulation from the document. With `carry`, the cloth
    /// continues from where it is (pattern edits while draping); without,
    /// it starts again around the body, paused. On another body (another
    /// size shown, new measurements, another avatar) it starts again
    /// around it even with `carry`, still running if it was: carried over
    /// onto a larger body, the cloth ended inside it deeper than the body
    /// sees (2 cm), and an arm stayed out of its sleeve for good. Works on
    /// a copy of the document: fitting a new body takes seconds, and the
    /// UI's calls must not wait for it.
    fn rebuild(&self, carry: bool) -> Result<(), ApiError> {
        self.agent_drape.leave();
        let project = self.workspace()?.session().project().clone();
        let key = FormKey::of(&project);
        let form = self.form_now(key.clone())?;
        self.report("drape.prepare");
        let mut drape = drape::prepare(&project, form.as_deref()).map_err(err)?;
        let sim = self.sim()?;
        let thread = sim.as_ref().ok_or_else(poisoned)?;
        let now = thread.latest();
        let mut cloth = self.cloth.lock().map_err(|_| poisoned())?;
        let mut draped_on = self.draped_on.lock().map_err(|_| poisoned())?;
        let new_body = *draped_on != key;
        let keep_running = carry && now.running;
        let carry = carry && now.loaded && !new_body;
        if carry && let Some(old) = cloth.as_ref() {
            drape::carry_over(old, &now.positions, &mut drape);
        }
        {
            // The avatar's motion goes on from where it is, or starts
            // again with the drape.
            let mut animation = self.animation.lock().map_err(|_| poisoned())?;
            *animation = if carry {
                animation.take().and_then(|a| a.settled(now.time))
            } else {
                animation.take().and_then(Animation::restarted)
            };
            if let (Some(f), Some(a)) = (form.as_deref(), animation.as_ref()) {
                drape.scene.motion = f.body_motion(a);
            }
        }
        if drape.pieces.is_empty() {
            thread.clear();
        } else {
            let mut solver = self.solver(drape.scene.clone());
            if carry {
                solver.continue_at(now.time);
            }
            thread.load(solver);
            if keep_running {
                thread.set_running(true);
            }
        }
        *cloth = Some(drape);
        *self.marks.lock().map_err(|_| poisoned())? = None;
        *draped_on = key;
        Ok(())
    }

    /// A solver for `scene`: on the app's GPU, or on the CPU when there is
    /// no usable GPU or it failed before.
    fn solver(&self, scene: SimScene) -> Box<dyn Solver> {
        if !self.cpu_only.load(Ordering::Relaxed) {
            match self.gpu_solver(scene.clone()) {
                Some(solver) => return Box::new(solver),
                None => self.cpu_only.store(true, Ordering::Relaxed),
            }
        }
        Box::new(CpuSolver::new(scene))
    }

    fn gpu_solver(&self, scene: SimScene) -> Option<GpuSolver> {
        let mut slot = self.sim_gpu.lock().ok()?;
        if slot.is_none() {
            let gpu = crate::surface::ui_gpu().ok()?;
            *slot = Some(GpuContext::new(&gpu.device, &gpu.queue).ok()?);
        }
        GpuSolver::new(slot.as_ref()?, scene).ok()
    }

    /// If the GPU solver failed, carry on from its last positions on the
    /// CPU, for the rest of the session.
    fn fall_back_if_failed(&self) -> Result<(), ApiError> {
        let failed = self.sim()?.as_ref().is_some_and(SimThread::failed);
        if failed && !self.cpu_only.swap(true, Ordering::Relaxed) {
            self.rebuild(true)?;
        }
        Ok(())
    }

    /// Carry pending edits into the running simulation, at most every
    /// `RESYNC_EVERY` (a drag in 2D sends edits every frame).
    fn resync_if_due(&self) -> Result<(), ApiError> {
        let due = {
            let mut sync = self.sync.lock().map_err(|_| poisoned())?;
            let due = sync.pending && sync.last.elapsed() >= RESYNC_EVERY;
            if due {
                sync.pending = false;
                sync.last = Instant::now();
            }
            due
        };
        let loaded = self.cloth.lock().map_err(|_| poisoned())?.is_some();
        if due && loaded {
            self.rebuild(true)?;
        }
        Ok(())
    }

    /// Show the agents' drape as it is computed, in place of the app's
    /// own, which is paused; once it is over, the app's solver is ready to
    /// go on from there. A drape of a project edited since is not shown,
    /// and an edit or the user running the drape ends it ([`Self::own_drape`]).
    fn follow_agent_drape(&self) -> Result<(), ApiError> {
        // Another view is at it.
        let Ok(_following) = self.following.try_lock() else {
            return Ok(());
        };
        while let Some(news) = self.agent_drape.news() {
            match news {
                News::Start {
                    drape,
                    fingerprint,
                    animation,
                } => self.show_agent_drape(drape, fingerprint, animation)?,
                News::At { positions, time } => {
                    let sim = self.sim()?;
                    // Unless a rebuild has begun meanwhile.
                    if let Some(thread) = sim.as_ref().filter(|_| self.agent_drape.shown()) {
                        thread.show_at(positions, time);
                    }
                }
                News::Over => self.rebuild(true)?,
            }
        }
        Ok(())
    }

    fn show_agent_drape(
        &self,
        drape: Box<Drape>,
        fingerprint: u64,
        animation: Option<Animation>,
    ) -> Result<(), ApiError> {
        let key = {
            let ws = self.workspace()?;
            let project = ws.session().project();
            if drape::fingerprint(project).map_err(err)? != fingerprint {
                self.agent_drape.leave();
                return Ok(());
            }
            // It is of the document with its last edits.
            self.sync.lock().map_err(|_| poisoned())?.pending = false;
            FormKey::of(project)
        };
        let sim = self.sim()?;
        let thread = sim.as_ref().ok_or_else(poisoned)?;
        if !self.agent_drape.shown() {
            return Ok(()); // A rebuild has begun meanwhile.
        }
        let mut cloth = self.cloth.lock().map_err(|_| poisoned())?;
        thread.show_other(drape.scene.particles.iter().map(|p| p.position).collect());
        *self.draped_on.lock().map_err(|_| poisoned())? = key;
        *self.animation.lock().map_err(|_| poisoned())? = animation;
        *cloth = Some(*drape);
        *self.marks.lock().map_err(|_| poisoned())? = None;
        Ok(())
    }

    /// Before the app's solver is used: while the 3D view shows an agent's
    /// drape, the app's own takes over from where it is.
    fn own_drape(&self) -> Result<(), ApiError> {
        let _following = self.following.lock().map_err(|_| poisoned())?;
        if self.agent_drape.shown() {
            self.rebuild(true)?;
        }
        Ok(())
    }

    /// Note that the document changed: the drape follows on a next frame.
    fn edited(&self) -> Result<(), ApiError> {
        self.sync.lock().map_err(|_| poisoned())?.pending = true;
        Ok(())
    }

    /// Start the simulation again from the pattern: the pieces around the
    /// body, paused. Can take seconds (a new body is fitted first): the UI
    /// thread does not wait, and [`Engine::progress`] says where it is.
    pub fn reset_simulation(&self) -> Result<SimStatus, ApiError> {
        self.long("drape.prepare", |_| self.rebuild(false))?;
        self.simulation_status()
    }

    /// Run or pause the simulation. Running with nothing loaded loads the
    /// garment first (see [`Engine::reset_simulation`]).
    pub fn run_simulation(&self, running: bool) -> Result<SimStatus, ApiError> {
        if running && !self.simulation_status()?.loaded {
            self.reset_simulation()?;
        }
        if running {
            self.own_drape()?;
        }
        if let Some(thread) = self.sim()?.as_ref() {
            thread.set_running(running);
        }
        self.simulation_status()
    }

    /// Free cloth caught through itself: untangle it again for a few
    /// seconds of drape (as when the drape starts), and run. Nothing
    /// happens while no garment is loaded.
    pub fn untangle_simulation(&self) -> Result<SimStatus, ApiError> {
        self.own_drape()?;
        if let Some(thread) = self.sim()?.as_ref() {
            thread.untangle();
        }
        self.simulation_status()
    }

    /// Make the avatar move (`walk`, `turn`, `raise_arms`, `idle`, or a
    /// captured
    /// motion: a BVH file in the project folder, see
    /// [`Engine::import_motion`]) or stand still (`None`) while the
    /// garment drapes, and run the simulation. A motion
    /// starts once the garment has closed (after 1.5 s of draping); a body
    /// in motion first comes back to rest. Can take seconds when the
    /// garment is not loaded yet (see [`Engine::reset_simulation`]).
    pub fn set_motion(&self, motion: Option<String>) -> Result<SimStatus, ApiError> {
        let to = match motion {
            Some(name) => Some(self.motion_named(name)?),
            None => None,
        };
        let now = self
            .sim()?
            .as_ref()
            .map(SimThread::latest)
            .unwrap_or_default();
        {
            let mut animation = self.animation.lock().map_err(|_| poisoned())?;
            let time = if now.loaded { now.time } else { 0.0 };
            *animation = Animation::switch(animation.take(), to, time);
        }
        self.long("drape.prepare", |_| self.rebuild(true))?;
        self.run_simulation(true)
    }

    /// A built-in motion, or a captured one by its file in the project.
    fn motion_named(&self, name: String) -> Result<Motion, ApiError> {
        if name.to_ascii_lowercase().ends_with(".bvh") {
            return self.workspace()?.captured_motion(&name).map_err(err);
        }
        let m: AvatarMotion = serde_json::from_value(serde_json::Value::String(name))
            .map_err(|e| ApiError::new("invalid_motion", e.to_string()))?;
        Ok(m.into())
    }

    /// The latest simulation state.
    #[frb(sync)]
    pub fn simulation_status(&self) -> Result<SimStatus, ApiError> {
        let p = self
            .sim()?
            .as_ref()
            .map(SimThread::latest)
            .unwrap_or_default();
        let motion = self
            .animation
            .lock()
            .map_err(|_| poisoned())?
            .clone()
            .and_then(|a| a.settled(p.time))
            .and_then(|a| a.chosen())
            .map(|m| m.name().to_owned());
        Ok(SimStatus {
            loaded: p.loaded,
            running: p.running,
            time_s: p.time.into(),
            step_ms: p.step_ms,
            particles: p.positions.len() as u32,
            max_seam_gap_mm: f64::from(p.max_seam_gap) * 1000.0,
            backend: p.backend.into(),
            untangling: p.untangling,
            motion,
        })
    }

    /// Run one step (a JSON object, as in scripts and MCP) and return its
    /// JSON result. Changes are saved immediately.
    #[frb(sync)]
    pub fn run(&self, step_json: String) -> Result<String, ApiError> {
        self.run_with(&step_json, &Progress::default(), true)
    }

    /// [`Engine::run`] for one move of a drag: saved on
    /// [`Engine::release`] rather than at every move (the whole document
    /// is written each time).
    #[frb(sync)]
    pub fn run_dragging(&self, step_json: String) -> Result<String, ApiError> {
        self.run_with(&step_json, &Progress::default(), false)
    }

    /// [`Engine::run`] for a step that may take seconds (a template, a size
    /// range, new measurements), off the UI thread: [`Engine::progress`]
    /// says where it is, [`Engine::cancel`] stops it (nothing changed).
    /// New measurements are fitted before it returns.
    pub fn run_long(&self, step_json: String) -> Result<String, ApiError> {
        self.long("step", |progress| {
            let out = self.run_with(&step_json, progress, true)?;
            let key = FormKey::of(self.workspace()?.session().project());
            self.form_now(key)?;
            Ok(out)
        })
    }

    /// Run a step; `save`: write the document now if it changed (else on
    /// release, or with the next step saved).
    fn run_with(
        &self,
        step_json: &str,
        progress: &Progress,
        save: bool,
    ) -> Result<String, ApiError> {
        let value: serde_json::Value = serde_json::from_str(step_json).map_err(|e| ApiError {
            code: "malformed".into(),
            args: HashMap::from([("detail".into(), e.to_string())]),
            text: format!("malformed step: {e}"),
        })?;
        let step = Step::from_value(value).map_err(err)?;
        let mut ws = self.workspace()?;
        let result = ws.run_step_with(&step, progress).map_err(err)?;
        if !matches!(step, Step::Query(_) | Step::List) {
            self.edited()?;
        }
        if save && ws.session().is_dirty() {
            ws.save().map_err(err)?;
        }
        // Moving through the history selects what changed, so the user
        // sees what was undone or redone.
        if matches!(step, Step::Undo | Step::Redo | Step::GoTo(_)) {
            let changed: Vec<PanelId> = result["panels"]
                .as_array()
                .into_iter()
                .flatten()
                .filter_map(|v| v.as_str()?.parse().ok())
                .collect();
            if !changed.is_empty() {
                *self.selected()? = changed;
                self.selected_edges.lock().map_err(|_| poisoned())?.clear();
                self.selected_points.lock().map_err(|_| poisoned())?.clear();
            }
        }
        self.forget_missing(ws.session().project())?;
        Ok(result.to_string())
    }

    /// Run a script (a JSON array of steps, with `"$N.path"` references to
    /// earlier results) and return the JSON array of results. Used for
    /// templates. The project is saved once at the end.
    #[frb(sync)]
    pub fn run_script(&self, script_json: String) -> Result<String, ApiError> {
        let script = Script::parse(&script_json).map_err(err)?;
        let mut ws = self.workspace()?;
        let results = script.run(|step| ws.run_step(step)).map_err(err)?;
        self.edited()?;
        if ws.session().is_dirty() {
            ws.save().map_err(err)?;
        }
        Ok(serde_json::Value::Array(results).to_string())
    }

    /// Forget selected panels and edges that no longer exist (after an
    /// undo, or an agent's change).
    fn forget_missing(&self, project: &r3d_core::Project) -> Result<(), ApiError> {
        self.selected()?.retain(|id| project.panel(*id).is_some());
        self.selected_edges
            .lock()
            .map_err(|_| poisoned())?
            .retain(|e| project.edge(*e).is_some());
        self.selected_guides
            .lock()
            .map_err(|_| poisoned())?
            .retain(|g| project.guide(*g).is_some());
        self.selected_notches
            .lock()
            .map_err(|_| poisoned())?
            .retain(|n| project.notch(*n).is_some());
        Ok(())
    }

    /// Let AI agents reach this project (`r3d mcp --attach`), writing the
    /// endpoint into `library_dir`; or stop, disconnecting any agent.
    #[frb(sync)]
    pub fn allow_agents(&self, library_dir: String, allow: bool) -> Result<(), ApiError> {
        let mut agents = self.agents.lock().map_err(|_| poisoned())?;
        if !allow {
            *agents = None;
            return Ok(());
        }
        if agents.is_some() {
            return Ok(());
        }
        let name = self.workspace()?.session().project().name().to_owned();
        let (sync, changes) = (self.sync.clone(), self.agent_changes.clone());
        // An agent's change: carry it into the drape, and tell the UI.
        // Called with the project held: only locks never held while
        // waiting for it.
        let notify: r3d_mcp::OnChange = Arc::new(move || {
            if let Ok(mut s) = sync.lock() {
                s.pending = true;
            }
            changes.fetch_add(1, Ordering::SeqCst);
        });
        let shown = self.agent_drape.clone();
        let server = r3d_mcp::Server::shared(self.ws.clone(), Some(notify))
            .watched(Arc::new(move |now| shown.draping(now)));
        let host = r3d_mcp::attach::Host::start(server, Path::new(&library_dir), &name)
            .map_err(|e| ApiError::new("agents", e.to_string()))?;
        *agents = Some(host);
        Ok(())
    }

    #[frb(sync)]
    pub fn agent_status(&self) -> Result<AgentStatus, ApiError> {
        use r3d_mcp::attach::AgentState;
        Ok(match self.agents.lock().map_err(|_| poisoned())?.as_ref() {
            None => AgentStatus::Off,
            Some(host) => match host.state() {
                AgentState::Waiting => AgentStatus::Waiting,
                AgentState::Connected => AgentStatus::Connected,
            },
        })
    }

    /// The agents' call under way, if any. Never waits for the project.
    #[frb(sync)]
    pub fn agent_activity(&self) -> Result<Option<AgentActivity>, ApiError> {
        let agents = self.agents.lock().map_err(|_| poisoned())?;
        let current = agents.as_ref().and_then(|host| host.activities().current());
        Ok(current.map(|a| {
            let stoppable = a.status.is_some();
            let status = a.status.unwrap_or_default();
            AgentActivity {
                id: a.id,
                tool: a.tool,
                task: status.task.to_owned(),
                done: status.done,
                total: status.total,
                item: status.item,
                elapsed_ms: u32::try_from(a.elapsed.as_millis()).unwrap_or(u32::MAX),
                stoppable,
            }
        }))
    }

    /// Stop an agent's call (its [`AgentActivity::id`]); the agent is told
    /// that the user did.
    #[frb(sync)]
    pub fn stop_agent_activity(&self, id: u32) -> Result<(), ApiError> {
        if let Some(host) = self.agents.lock().map_err(|_| poisoned())?.as_ref() {
            host.activities().stop(id);
        }
        Ok(())
    }

    /// Close the connected agents' sessions; agents stay allowed.
    #[frb(sync)]
    pub fn disconnect_agent(&self) -> Result<(), ApiError> {
        if let Some(host) = self.agents.lock().map_err(|_| poisoned())?.as_ref() {
            host.disconnect();
        }
        Ok(())
    }

    /// How many changes agents have made that the UI can show: it
    /// refreshes when this moves. Asked several times a second, so it never
    /// waits: while an agent holds the project (a long action such as
    /// `simulate`), its latest changes are counted once it lets go.
    #[frb(sync)]
    pub fn agent_changes(&self) -> Result<u64, ApiError> {
        let changes = self.agent_changes.load(Ordering::SeqCst);
        let seen = self.agent_changes_seen.load(Ordering::SeqCst);
        if seen == changes {
            return Ok(seen);
        }
        let ws = match self.ws.try_lock() {
            Ok(ws) => ws,
            Err(TryLockError::WouldBlock) => return Ok(seen),
            Err(TryLockError::Poisoned(_)) => return Err(poisoned()),
        };
        self.forget_missing(ws.session().project())?;
        self.agent_changes_seen.store(changes, Ordering::SeqCst);
        Ok(changes)
    }

    /// Whether the board shows the other sizes' outlines around each piece
    /// (a view setting, not saved in the project).
    #[frb(sync)]
    pub fn set_show_sizes(&self, show: bool) {
        self.show_sizes.store(show, Ordering::Relaxed);
    }

    #[frb(sync)]
    pub fn show_sizes(&self) -> bool {
        self.show_sizes.load(Ordering::Relaxed)
    }

    /// The board's scene, with the graded nest when it is shown.
    fn board_scene(
        &self,
        project: &r3d_core::Project,
        selected: &[r3d_core::PanelId],
    ) -> BoardScene {
        let scene = BoardScene::from_project(project, selected);
        if self.show_sizes.load(Ordering::Relaxed) {
            scene.with_sizes(project)
        } else {
            scene
        }
    }

    /// Write an export to `path`, a file the user chose (anywhere): the
    /// pattern (every size of a graded one, nested), or the garment as the
    /// 3D view shows it now (the running drape, or its starting positions),
    /// with the avatar if `avatar`. With a `movement` (OpenUSD only), the
    /// cloth is simulated over it and exported moving. Off the UI thread (a
    /// big nest or a garment takes a while): [`Engine::progress`] says where
    /// a movement is, [`Engine::cancel`] stops it.
    pub fn export_file(
        &self,
        format: ExportFormat,
        path: String,
        avatar: bool,
        movement: Option<Movement>,
    ) -> Result<(), ApiError> {
        self.long("export", |progress| match movement {
            Some(m) => self.export_moving(&path, avatar, m, progress),
            None => self.export_to(format, &path, avatar),
        })
    }

    /// The garment with its cloth simulated over `movement`, as OpenUSD.
    /// It goes on from the drape the 3D view shows, or from where a drape
    /// starts if the avatar is moving there; the view is left as it is.
    fn export_moving(
        &self,
        path: &str,
        avatar: bool,
        movement: Movement,
        progress: &Progress,
    ) -> Result<(), ApiError> {
        let take = Take {
            motion: self.motion_named(movement.motion)?,
            seconds: movement.seconds,
            fps: movement.fps,
        };
        // Copies: the simulation takes seconds, run without any lock.
        let (dir, project) = {
            let ws = self.workspace()?;
            (ws.dir().to_path_buf(), ws.session().project().clone())
        };
        let form = self
            .form_now(FormKey::of(&project))?
            .ok_or_else(|| err(CommandError::NoBodyToMove))?;
        let live = self.sim()?.as_ref().map(SimThread::latest);
        let time = live.as_ref().map_or(0.0, |l| l.time);
        let animation = self.animation.lock().map_err(|_| poisoned())?.clone();
        let still = animation
            .and_then(|a| a.settled(time))
            .is_none_or(|a| time <= a.start);
        let shown = self.cloth.lock().map_err(|_| poisoned())?.clone();
        let (mut drape, now) = match (shown, live) {
            (Some(mut drape), Some(live))
                if still && live.loaded && live.positions.len() == drape.scene.particles.len() =>
            {
                drape.start_at(&live.positions);
                (drape, live.time)
            }
            _ => (drape::prepare(&project, Some(&form)).map_err(err)?, 0.0),
        };
        let solver = |scene| self.solver(scene);
        let out = record(&mut drape, Some(&form), now, &take, solver, progress).map_err(err)?;
        progress.report(&Status {
            task: "export",
            ..Status::default()
        });
        let looks = self.looks_of(&project, &dir)?;
        let (scene, motion) = out.scene(&project, &drape, &form, avatar, &looks);
        write_usd(path, &scene, Some(&motion))
    }

    /// Write `garment` as the pattern file (`.r3dp`, spec 41) at `path`,
    /// named `name`, of kind `kind` (`tops`, `bottoms`,
    /// `dresses_and_skirts`, `accessories`, `children`), without the
    /// library.
    pub fn export_pattern_file(
        &self,
        garment: String,
        name: String,
        kind: String,
        path: String,
    ) -> Result<(), ApiError> {
        let id = garment
            .parse::<r3d_core::GarmentId>()
            .map_err(|_| ApiError::new("malformed", format!("not a garment: {garment}")))?;
        let kind: r3d_commands::library::PatternKind =
            serde_json::from_value(serde_json::json!(kind))
                .map_err(|_| ApiError::new("malformed", format!("not a kind: {kind}")))?;
        self.long("export", |_| {
            // A copy: the marker of every size is laid out without the lock.
            let (dir, project) = {
                let ws = self.workspace()?;
                (ws.dir().to_path_buf(), ws.session().project().clone())
            };
            r3d_commands::pattern_file::write_garment(
                &dir,
                &project,
                id,
                &name,
                kind,
                std::path::Path::new(&path),
            )
            .map_err(err)
        })
    }

    fn export_to(&self, format: ExportFormat, path: &str, avatar: bool) -> Result<(), ApiError> {
        use r3d_io::pdf::{Paper, print_drawing, to_pdf};
        let bytes = {
            let ws = self.workspace()?;
            let project = ws.session().project();
            // A graded pattern exports as its nest: every size.
            let every: Vec<usize> = project
                .grading()
                .map(|g| (0..g.sizes.len()).collect())
                .unwrap_or_default();
            // Laid out for print; the board stays as it is.
            let drawing = |paper| print_drawing(project, Some(&every), paper);
            match format {
                ExportFormat::Svg => r3d_io::svg::to_svg(&drawing(Paper::Single)).into_bytes(),
                ExportFormat::PdfA4 => to_pdf(&drawing(Paper::A4), Paper::A4),
                ExportFormat::PdfSingle => to_pdf(&drawing(Paper::Single), Paper::Single),
                ExportFormat::Dxf => r3d_io::dxf::to_dxf_sizes(project, &every).into_bytes(),
                ExportFormat::Glb
                | ExportFormat::Usd
                | ExportFormat::Obj
                | ExportFormat::Stl
                | ExportFormat::Fbx => {
                    // Locks in the engine's usual order: the simulation
                    // before the cloth.
                    let live = self.sim()?.as_ref().map(|t| t.latest());
                    let form = self.form_now(FormKey::of(project))?;
                    let fresh;
                    let cloth = self.cloth.lock().map_err(|_| poisoned())?;
                    let drape = match cloth.as_ref() {
                        Some(d) => d,
                        None => {
                            fresh = drape::prepare(project, form.as_deref()).map_err(err)?;
                            &fresh
                        }
                    };
                    let start: Vec<glam::Vec3> =
                        drape.scene.particles.iter().map(|p| p.position).collect();
                    let time = live.as_ref().map_or(0.0, |now| now.time);
                    let positions = match live {
                        Some(now) if now.loaded && now.positions.len() == start.len() => {
                            now.positions
                        }
                        _ => start,
                    };
                    let animation = self.animation.lock().map_err(|_| poisoned())?.clone();
                    let surface = form
                        .as_deref()
                        .filter(|_| avatar)
                        .map(|f| f.posed(animation.as_ref(), time));
                    let body = surface
                        .as_deref()
                        .zip(form.as_deref().map(|f| &f.triangles[..]));
                    let looks = self.looks_of(project, ws.dir())?;
                    let scene = drape::scene3d(project, drape, &positions, body, &looks);
                    // The files beside the main one: materials, images.
                    let target = Path::new(path);
                    let stem = target
                        .file_stem()
                        .and_then(|s| s.to_str())
                        .unwrap_or("garment");
                    let (bytes, beside) = match format {
                        ExportFormat::Obj => {
                            let files = r3d_io::obj::to_obj(&scene, stem);
                            let mtl = format!("{}.mtl", stem.replace(char::is_whitespace, "_"));
                            let mut beside = files.textures;
                            beside.push((mtl, files.mtl.into_bytes()));
                            (files.obj.into_bytes(), beside)
                        }
                        ExportFormat::Usd => return write_usd(path, &scene, None),
                        ExportFormat::Stl => (r3d_io::stl::to_stl(&scene), Vec::new()),
                        ExportFormat::Fbx => {
                            (r3d_io::gltf::to_glb(&scene.without_relief()), Vec::new())
                        }
                        _ => (r3d_io::gltf::to_glb(&scene), Vec::new()),
                    };
                    for (name, bytes) in beside {
                        let at = target.with_file_name(name);
                        std::fs::write(&at, bytes)
                            .map_err(|e| write_failed(&at.display().to_string(), &e))?;
                    }
                    bytes
                }
            }
        };
        // Blender takes seconds: run once every lock is released.
        let bytes = if format == ExportFormat::Fbx {
            r3d_commands::blender::to_fbx(&bytes).map_err(err)?
        } else {
            bytes
        };
        std::fs::write(path, bytes).map_err(|e| write_failed(path, &e))
    }

    /// Write the game-ready GLB (spec 15) to `path`, a file the user
    /// chose (anywhere): the garment as the 3D view shows it now (the
    /// running drape, or its starting positions). `options_json` holds
    /// `export.game`'s options (`preset`, `lods`, `normal_map`, `sides`,
    /// `thickness_mm`, `skin`, `animations`, `avatar`; no `path`).
    /// Returns its result as JSON (each LOD's triangles, the map size,
    /// whether it is skinned, the animations). Off the UI thread.
    pub fn export_game(&self, path: String, options_json: String) -> Result<String, ApiError> {
        use r3d_commands::game::{Dressed, ExportGame, captured_motions, game_scene};
        self.long("export", |_| {
            let request: ExportGame =
                serde_json::from_str(&options_json).map_err(|e| ApiError {
                    code: "malformed".into(),
                    args: HashMap::from([("detail".into(), e.to_string())]),
                    text: format!("malformed options: {e}"),
                })?;
            let (bytes, report) = {
                let ws = self.workspace()?;
                let project = ws.session().project();
                // Locks in the engine's usual order: the simulation
                // before the cloth.
                let live = self.sim()?.as_ref().map(|t| t.latest());
                let form = self.form_now(FormKey::of(project))?;
                let fresh;
                let cloth = self.cloth.lock().map_err(|_| poisoned())?;
                let drape = match cloth.as_ref() {
                    Some(d) => d,
                    None => {
                        fresh = drape::prepare(project, form.as_deref()).map_err(err)?;
                        &fresh
                    }
                };
                let start: Vec<glam::Vec3> =
                    drape.scene.particles.iter().map(|p| p.position).collect();
                let time = live.as_ref().map_or(0.0, |now| now.time);
                let positions = match live {
                    Some(now) if now.loaded && now.positions.len() == start.len() => now.positions,
                    _ => start,
                };
                let animation = self.animation.lock().map_err(|_| poisoned())?.clone();
                let prints = self.looks_of(project, ws.dir())?.prints;
                let motions = captured_motions(&ws);
                let dressed = Dressed {
                    project,
                    drape,
                    positions: &positions,
                    form: form.as_deref(),
                    animation: animation.as_ref(),
                    time,
                    prints: &prints,
                    motions: &motions,
                };
                let (scene, report) = game_scene(&dressed, &request).map_err(err)?;
                (r3d_io::game::to_glb(&scene), report)
            };
            std::fs::write(&path, bytes).map_err(|e| {
                ApiError::from(
                    Message::new("write_failed", format!("cannot write {path}: {e}"))
                        .arg("path", &path),
                )
            })?;
            Ok(report.to_json().to_string())
        })
    }

    /// Lay a marker out: `spec_json` is `marker.compute`'s `marker`
    /// (garment, sizes, width_mm…). Returns its JSON result with the
    /// pieces' outlines. Off the UI thread: many sizes take a while.
    pub fn marker(&self, spec_json: String) -> Result<String, ApiError> {
        let spec = marker_spec(&spec_json)?;
        let ws = self.workspace()?;
        let marker = production::compute(ws.session().project(), &spec).map_err(err)?;
        Ok(marker.to_json(true).to_string())
    }

    /// Write a marker (`spec_json` as in [`Engine::marker`]) to `path`, a
    /// file the user chose (anywhere): SVG, or with `pdf` a PDF on one
    /// page, at 1:1.
    pub fn export_marker(
        &self,
        spec_json: String,
        path: String,
        pdf: bool,
    ) -> Result<(), ApiError> {
        self.long("export", |_| {
            let spec = marker_spec(&spec_json)?;
            let format = if pdf {
                production::MarkerFormat::Pdf
            } else {
                production::MarkerFormat::Svg
            };
            let (bytes, _) = {
                let ws = self.workspace()?;
                production::marker_file(
                    ws.session().project(),
                    &spec,
                    format,
                    r3d_io::pdf::Paper::Single,
                )
                .map_err(err)?
            };
            std::fs::write(&path, bytes).map_err(|e| {
                ApiError::from(
                    Message::new("write_failed", format!("cannot write {path}: {e}"))
                        .arg("path", &path),
                )
            })
        })
    }

    /// Write the tech pack (PDF, spec 23) to `path`, a file the user chose
    /// (anywhere): the garment's front and back as the 3D view shows it
    /// now (the running drape, or where it starts), then colourways, bill
    /// of materials, measurements, pattern and sewing notes.
    /// `labels_json` holds its words in the user's language, by key
    /// (`r3d_commands::techpack::LABELS`); `letter`: US Letter pages, else
    /// A4. Off the UI thread.
    pub fn export_techpack(
        &self,
        path: String,
        labels_json: String,
        letter: bool,
    ) -> Result<(), ApiError> {
        use r3d_commands::techpack::{ExportTechPack, TechPackPaper, techpack};
        self.long("export", |_| {
            let labels = serde_json::from_str(&labels_json).map_err(|e| ApiError {
                code: "malformed".into(),
                args: HashMap::from([("detail".into(), e.to_string())]),
                text: format!("malformed labels: {e}"),
            })?;
            let request = ExportTechPack {
                labels,
                paper: if letter {
                    TechPackPaper::Letter
                } else {
                    TechPackPaper::A4
                },
                ..ExportTechPack::default()
            };
            let (project, dressed) = self.dressed_now()?;
            let gpu = crate::surface::ui_gpu().map_err(|e| ApiError::new("gpu", e.to_string()))?;
            let views = crate::techpack::views(&gpu, &dressed, &request)
                .map_err(|e| ApiError::new("gpu", e))?;
            let (bytes, _) =
                techpack(&project, &request.labels, request.paper, views).map_err(err)?;
            std::fs::write(&path, bytes).map_err(|e| {
                ApiError::from(
                    Message::new("write_failed", format!("cannot write {path}: {e}"))
                        .arg("path", &path),
                )
            })
        })
    }

    /// The pattern for the projector (spec 23), in the size shown in 3D:
    /// the pieces `panels` (every piece when empty) with their cutting
    /// and sewing lines, notches, internal lines and grainlines, as JSON:
    /// `lines` (`points` as x, y pairs in mm, `closed`, `kind`: cut, sew,
    /// internal, notch, grain or mark), `labels` (`x`, `y`, `text`,
    /// `size_mm`, centred) and `bounds` (min x, min y, max x, max y).
    #[frb(sync)]
    pub fn projector_drawing(&self, panels: Vec<String>) -> Result<String, ApiError> {
        use r3d_io::drawing::Stroke;
        let ws = self.workspace()?;
        let shown = ws.session().project().as_shown();
        let ids: Vec<PanelId> = panels
            .iter()
            .filter_map(|p| p.parse::<PanelId>().ok())
            .filter(|id| shown.panel(*id).is_some())
            .collect();
        let only = (!ids.is_empty()).then_some(ids.as_slice());
        let d = r3d_io::pieces_drawing(&shown, &[], only);
        let lines: Vec<serde_json::Value> = d
            .lines
            .iter()
            .map(|l| {
                let kind = match l.stroke {
                    Stroke::Cut | Stroke::Size(_) => "cut",
                    Stroke::Sew => "sew",
                    Stroke::Internal => "internal",
                    Stroke::Notch => "notch",
                    Stroke::Grain => "grain",
                    Stroke::Mark => "mark",
                };
                let points: Vec<f64> = l.points.iter().flat_map(|p| [p.x, p.y]).collect();
                serde_json::json!({ "points": points, "closed": l.closed, "kind": kind })
            })
            .collect();
        let labels: Vec<serde_json::Value> = d
            .labels
            .iter()
            .map(|l| {
                serde_json::json!({
                    "x": l.pos.x, "y": l.pos.y, "text": l.text, "size_mm": l.size_mm,
                })
            })
            .collect();
        let b = d.bounds;
        Ok(serde_json::json!({
            "lines": lines,
            "labels": labels,
            "bounds": [b.min.x, b.min.y, b.max.x, b.max.y],
        })
        .to_string())
    }

    /// The project and the garment as the 3D view shows it now: the
    /// running drape (or its starting positions) on the posed body.
    fn dressed_now(&self) -> Result<(r3d_core::Project, crate::techpack::Dressed), ApiError> {
        let ws = self.workspace()?;
        let project = ws.session().project().clone();
        let looks = self.looks_of(&project, ws.dir())?;
        drop(ws);
        // Locks in the engine's usual order: the simulation before the
        // cloth.
        let live = self.sim()?.as_ref().map(|t| t.latest());
        let form = self.form_now(FormKey::of(&project))?;
        let fresh;
        let cloth = self.cloth.lock().map_err(|_| poisoned())?;
        let drape = match cloth.as_ref() {
            Some(d) => d,
            None => {
                fresh = drape::prepare(&project, form.as_deref()).map_err(err)?;
                &fresh
            }
        };
        let start: Vec<glam::Vec3> = drape.scene.particles.iter().map(|p| p.position).collect();
        let time = live.as_ref().map_or(0.0, |now| now.time);
        let positions = match live {
            Some(now) if now.loaded && now.positions.len() == start.len() => now.positions,
            _ => start,
        };
        let at = ClothAt::new(drape, &positions);
        let cloth_meshes = piece_meshes(drape, &at, None, &project, &looks)
            .into_iter()
            .map(|piece| {
                let material = piece.material(&project);
                (piece, material)
            })
            .collect();
        let marks = ClothMarks::new(drape, &project);
        let lines = marks
            .internal_lines(&at)
            .iter()
            .map(|l| Mesh::ribbon(l, LINE_WIDTH_M, LINE_LIFT_M))
            .collect();
        let trims = r3d_render::trims::meshes(
            &marks.buttons(&at),
            &marks.zippers(&at),
            &marks.stitches(&at),
        );
        drop(cloth);
        let animation = self.animation.lock().map_err(|_| poisoned())?.clone();
        let body = form.as_deref().map(|f| {
            let mut mesh = Mesh {
                positions: f.posed(animation.as_ref(), time),
                indices: f.triangles.iter().flatten().copied().collect(),
                ..Default::default()
            };
            mesh.recompute_normals();
            mesh
        });
        let appearance = Appearance::of(&project);
        Ok((
            project,
            crate::techpack::Dressed {
                cloth: cloth_meshes,
                lines,
                trims,
                body,
                appearance,
            },
        ))
    }

    /// Import the pieces of a pattern from a file the user chose
    /// (anywhere; DXF, SVG, PDF, or a Seamly2D/Valentina pattern with the
    /// measurement file it names): the file is copied into the project's
    /// `imports/` folder, then read, as one undo step. `units` (`mm`, `cm`,
    /// `in`, `px`…) overrides what the file says. Returns the JSON result
    /// of `import.pattern`: `panels`, `ignored`, and `scale` (`assumed`
    /// when the file did not say how big a unit is), or for a parametric
    /// pattern `unsupported` (drafting steps left out). A Seamly2D or
    /// Valentina measurement file (.vit, .vst, .smis, .smms) gives the
    /// avatar's body instead (`import.measurements`: `body`, `sizes`,
    /// `variables`). Off the UI thread (a big PDF takes a while).
    pub fn import_pattern(&self, path: String, units: Option<String>) -> Result<String, ApiError> {
        self.long("import", |_| self.import_from(&path, units))
    }

    fn import_from(&self, path: &str, units: Option<String>) -> Result<String, ApiError> {
        let mut ws = self.workspace()?;
        let file = std::path::Path::new(path);
        let ext = file
            .extension()
            .and_then(|e| e.to_str())
            .map(str::to_lowercase)
            .unwrap_or_default();
        let step = if matches!(ext.as_str(), "vit" | "vst" | "smis" | "smms") {
            let rel = ws.adopt(file, "imports").map_err(err)?;
            serde_json::json!({ "type": "import.measurements", "path": rel })
        } else {
            let (rel, measurements) = ws.adopt_pattern(file).map_err(err)?;
            let mut step = serde_json::json!({ "type": "import.pattern", "path": rel });
            if let Some(m) = measurements {
                step["measurements"] = serde_json::Value::from(m);
            }
            if let Some(u) = units {
                step["units"] = serde_json::Value::from(u);
            }
            step
        };
        let step = Step::from_value(step).map_err(err)?;
        let result = ws.run_step(&step).map_err(err)?;
        self.edited()?;
        if ws.session().is_dirty() {
            ws.save().map_err(err)?;
        }
        self.forget_missing(ws.session().project())?;
        Ok(result.to_string())
    }

    /// Drape on a body the user chose (anywhere; OBJ, glTF, GLB, PLY or STL): copied
    /// into the project's `avatars/` folder, read, its units, up axis and
    /// facing detected, its arrangement points guessed (`avatar.import`,
    /// one undo step). Returns that action's JSON result: `body` (the
    /// measurements taken) and `check` (as `avatar.check`). Off the UI
    /// thread (a large scan takes a while to read and prepare).
    pub fn import_body(&self, path: String) -> Result<String, ApiError> {
        self.long("import", |_| {
            let result = {
                let mut ws = self.workspace()?;
                let rel = ws.adopt_body(Path::new(&path)).map_err(err)?;
                let step =
                    Step::from_value(serde_json::json!({ "type": "avatar.import", "path": rel }))
                        .map_err(err)?;
                let result = ws.run_step(&step).map_err(err)?;
                ws.save().map_err(err)?;
                result
            };
            self.edited()?;
            let key = FormKey::of(self.workspace()?.session().project());
            self.report("body.fit");
            self.form_now(key)?;
            Ok(result.to_string())
        })
    }

    /// Copy the BVH motion capture at `path` into the project's `motions/`
    /// folder after checking that the avatar can play it; returns its
    /// path in the project, the name [`Engine::set_motion`] takes.
    pub fn import_motion(&self, path: String) -> Result<String, ApiError> {
        self.workspace()?
            .adopt_motion(Path::new(&path))
            .map_err(err)
    }

    /// Use the user's library folder `library_dir`: `library.*` steps
    /// (the app's and attached agents') find saved patterns there.
    pub fn set_library(&self, library_dir: String) -> Result<(), ApiError> {
        self.workspace()?
            .set_library(Some(std::path::PathBuf::from(library_dir)));
        Ok(())
    }

    /// Copy the motion `name` of the user's library (in `library_dir`)
    /// into the project, as [`Engine::import_motion`] does; returns its
    /// path in the project.
    pub fn use_library_motion(
        &self,
        library_dir: String,
        name: String,
    ) -> Result<String, ApiError> {
        let file = super::library::motions(&library_dir)
            .path(&name)
            .map_err(err)?;
        self.workspace()?.adopt_motion(&file).map_err(err)
    }

    /// The captured motions in the project's `motions/` folder, by path
    /// in the project, sorted.
    #[frb(sync)]
    pub fn motions(&self) -> Result<Vec<String>, ApiError> {
        Ok(self.workspace()?.motion_files())
    }

    /// The imported body's arrangement points as seen in 3D view `view`:
    /// where each one is drawn (device pixels) and whether the check flags
    /// it. Empty with the built-in body, or before the view is drawn.
    #[frb(sync)]
    pub fn body_points(&self, view: u32) -> Result<Vec<BodyPointView>, ApiError> {
        let Some(mesh) = self
            .workspace()?
            .session()
            .project()
            .avatar()
            .and_then(|a| a.mesh.clone())
        else {
            return Ok(Vec::new());
        };
        let flagged = r3d_commands::bodies::flagged(&mesh);
        let slot = self.graphics()?;
        let (Some(g), Some(v)) = (
            slot.as_ref(),
            slot.as_ref()
                .and_then(|g| g.views.get(&view))
                .filter(|v| matches!(v.kind, ViewKind::Garment)),
        ) else {
            return Ok(Vec::new());
        };
        Ok(mesh
            .points
            .iter()
            .filter_map(|(point, at)| {
                let p = (glam::DVec3::from(*at) / 1000.0).as_vec3();
                let (pixel, _) = g.camera.project(p, v.width, v.height)?;
                Some(BodyPointView {
                    name: point.name(),
                    x: pixel.x.into(),
                    y: pixel.y.into(),
                    flagged: flagged.contains(point),
                })
            })
            .collect())
    }

    /// The piece the gizmo is on: the first selected one that is placed
    /// and shown, with the middle of its cloth now (m). `None` while the
    /// drape runs, or when nothing fits.
    fn gizmo_target(&self) -> Result<Option<(PanelId, glam::Vec3)>, ApiError> {
        if self.simulation_status()?.running {
            return Ok(None);
        }
        let selected = self.selected()?.clone();
        let positions = self
            .sim
            .lock()
            .map_err(|_| poisoned())?
            .as_ref()
            .map(|t| t.latest().positions)
            .unwrap_or_default();
        let ws = self.workspace()?;
        let project = ws.session().project();
        let cloth = self.cloth.lock().map_err(|_| poisoned())?;
        for panel in selected {
            if project.panel(panel).and_then(|p| p.placement).is_none() {
                continue;
            }
            let Some(piece) = cloth
                .iter()
                .flat_map(|d| &d.pieces)
                .find(|p| p.panel == panel)
            else {
                continue;
            };
            let Some(points) = positions.get(piece.particles.clone()) else {
                continue;
            };
            if points.is_empty() {
                continue;
            }
            return Ok(Some((
                panel,
                points.iter().sum::<glam::Vec3>() / points.len() as f32,
            )));
        }
        Ok(None)
    }

    /// The gizmo to draw on the selected piece in 3D view `view`, with
    /// the arrow tips and rings at a constant size on screen. `None`
    /// while the drape runs, with nothing placed selected, or before the
    /// view is drawn.
    #[frb(sync)]
    pub fn gizmo(&self, view: u32) -> Result<Option<GizmoView>, ApiError> {
        let Some((_, centre)) = self.gizmo_target()? else {
            return Ok(None);
        };
        let slot = self.graphics()?;
        let (Some(g), Some(v)) = (
            slot.as_ref(),
            slot.as_ref()
                .and_then(|g| g.views.get(&view))
                .filter(|v| matches!(v.kind, ViewKind::Garment)),
        ) else {
            return Ok(None);
        };
        let project = |p: glam::Vec3| g.camera.project(p, v.width, v.height).map(|(px, _)| px);
        let (Some(at), Some(size)) = (project(centre), gizmo::world_size(&project, centre)) else {
            return Ok(None);
        };
        let flat = |ps: &[glam::Vec2]| -> Vec<f64> {
            ps.iter()
                .flat_map(|p| [f64::from(p.x), f64::from(p.y)])
                .collect()
        };
        let tips: Vec<glam::Vec2> = (0..3)
            .map(|i| project(centre + gizmo::axis(i) * size).unwrap_or(at))
            .collect();
        let rings = (0..3)
            .map(|i| {
                let points: Vec<glam::Vec2> = gizmo::ring(centre, i, size)
                    .into_iter()
                    .filter_map(|p| project(p))
                    .collect();
                flat(&points)
            })
            .collect();
        Ok(Some(GizmoView {
            centre_x: f64::from(at.x),
            centre_y: f64::from(at.y),
            tips: flat(&tips),
            rings,
        }))
    }

    /// Pointer down at (`x`, `y`) of 3D view `view`: take the gizmo's
    /// handle under it (the arrows, or with `rotate` the rings) and get
    /// ready to drag it (`pull` moves it; [`Engine::release`] ends the
    /// undo step). Returns whether a handle was taken; otherwise the
    /// press is for something else.
    #[frb(sync)]
    pub fn gizmo_press(&self, view: u32, x: f64, y: f64, rotate: bool) -> Result<bool, ApiError> {
        let Some((panel, centre)) = self.gizmo_target()? else {
            return Ok(false);
        };
        let from = self
            .workspace()?
            .session()
            .project()
            .panel(panel)
            .and_then(|p| p.placement)
            .and_then(|p| p.pose)
            .unwrap_or(r3d_core::Pose::IDENTITY);
        let slot = self.graphics()?;
        let (Some(g), Some(v)) = (
            slot.as_ref(),
            slot.as_ref()
                .and_then(|g| g.views.get(&view))
                .filter(|v| matches!(v.kind, ViewKind::Garment)),
        ) else {
            return Ok(false);
        };
        let project = |p: glam::Vec3| g.camera.project(p, v.width, v.height).map(|(px, _)| px);
        let (Some(at), Some(size)) = (project(centre), gizmo::world_size(&project, centre)) else {
            return Ok(false);
        };
        let cursor = glam::Vec2::new(x as f32, y as f32);
        let near = |points: Vec<glam::Vec2>| {
            points
                .windows(2)
                .filter_map(|w| match w {
                    [a, b] => Some(gizmo::distance_to_segment(cursor, *a, *b)),
                    _ => None,
                })
                .fold(f32::MAX, f32::min)
        };
        let handle = (0..3)
            .map(|i| {
                if rotate {
                    let ring = gizmo::ring(centre, i, size);
                    (
                        near(ring.into_iter().filter_map(|p| project(p)).collect()),
                        gizmo::Handle::Ring(i),
                    )
                } else {
                    let tip = project(centre + gizmo::axis(i) * size).unwrap_or(at);
                    (near(vec![at, tip]), gizmo::Handle::Arrow(i))
                }
            })
            .filter(|(d, _)| *d <= gizmo::GRAB_PX)
            .min_by(|a, b| a.0.total_cmp(&b.0))
            .map(|(_, h)| h);
        let Some(handle) = handle else {
            return Ok(false);
        };
        let (origin, dir) = g.camera.ray(x as f32, y as f32, v.width, v.height);
        let last = match handle {
            gizmo::Handle::Arrow(i) => gizmo::along_axis(origin, dir, centre, gizmo::axis(i)),
            gizmo::Handle::Ring(i) => gizmo::around_axis(origin, dir, centre, gizmo::axis(i)),
        };
        drop(slot);
        let Some(last) = last else {
            return Ok(false);
        };
        *self.held.lock().map_err(|_| poisoned())? = Some(Held {
            particle: 0,
            anchor: centre,
            tool: Tool::Gizmo {
                panel,
                handle,
                from,
                centre,
                last,
                total: 0.0,
            },
        });
        Ok(true)
    }

    /// The pointer moved after [`Engine::gizmo_press`]: move or turn the
    /// piece as far as the handle was dragged (`panel.transform`, merged
    /// into one undo step), and lay the cloth out again there.
    fn pull_gizmo(&self, view: u32, tool: Tool, x: f64, y: f64) -> Result<(), ApiError> {
        let Tool::Gizmo {
            panel,
            handle,
            from,
            centre,
            last,
            total,
        } = tool
        else {
            return Ok(());
        };
        let (origin, dir) = {
            let slot = self.graphics()?;
            let (Some(g), Some(v)) = (
                slot.as_ref(),
                slot.as_ref().and_then(|g| g.views.get(&view)),
            ) else {
                return Ok(());
            };
            g.camera.ray(x as f32, y as f32, v.width, v.height)
        };
        let now = match handle {
            gizmo::Handle::Arrow(i) => gizmo::along_axis(origin, dir, centre, gizmo::axis(i)),
            gizmo::Handle::Ring(i) => gizmo::around_axis(origin, dir, centre, gizmo::axis(i)),
        };
        let Some(now) = now else {
            return Ok(());
        };
        let step = now - last;
        // A ring's angle jumps by a turn past ±180°.
        let step = match handle {
            gizmo::Handle::Ring(_) => {
                (step + std::f32::consts::PI).rem_euclid(std::f32::consts::TAU)
                    - std::f32::consts::PI
            }
            gizmo::Handle::Arrow(_) => step,
        };
        let total = total + step;
        let pose = match handle {
            gizmo::Handle::Arrow(i) => {
                r3d_core::Pose::new(from.shift() + gizmo::shift_mm(i, total), from.turn())
            }
            gizmo::Handle::Ring(i) => r3d_core::Pose::new(
                from.shift(),
                gizmo::turned(from.turn(), i, f64::from(total)),
            ),
        };
        let (axis, angle) = pose.turn().to_axis_angle();
        let command = serde_json::json!({
            "type": "panel.transform",
            "panel": panel,
            "shift_mm": pose.shift_mm,
            "axis": axis.to_array(),
            "angle_deg": angle.to_degrees(),
        });
        self.run_dragging(command.to_string())?;
        self.rebuild(false)?;
        if let Some(h) = self.held.lock().map_err(|_| poisoned())?.as_mut() {
            h.tool = Tool::Gizmo {
                panel,
                handle,
                from,
                centre,
                last: now,
                total,
            };
        }
        Ok(())
    }

    /// Move the imported body's arrangement point `name` (`left_elbow`…)
    /// under pixel (`x`, `y`) of 3D view `view`, in the plane facing the
    /// camera through where it is (`avatar.set_point`; a drag is one undo
    /// step once [`Engine::release`] ends it).
    #[frb(sync)]
    pub fn move_body_point(&self, view: u32, name: String, x: f64, y: f64) -> Result<(), ApiError> {
        let point: BodyPoint = serde_json::from_value(serde_json::Value::String(name.clone()))
            .map_err(|e| ApiError::new("malformed", e.to_string()))?;
        let Some(at) = self
            .workspace()?
            .session()
            .project()
            .avatar()
            .and_then(|a| a.mesh.as_ref())
            .and_then(|m| m.points.get(&point).copied())
        else {
            return Ok(());
        };
        let anchor = (glam::DVec3::from(at) / 1000.0).as_vec3();
        let target = {
            let slot = self.graphics()?;
            let (Some(g), Some(v)) = (
                slot.as_ref(),
                slot.as_ref().and_then(|g| g.views.get(&view)),
            ) else {
                return Ok(());
            };
            let (origin, dir) = g.camera.ray(x as f32, y as f32, v.width, v.height);
            let normal = g.camera.forward();
            let facing = dir.dot(normal);
            if facing.abs() < 1e-6 {
                return Ok(());
            }
            origin + dir * ((anchor - origin).dot(normal) / facing)
        };
        let mm = (target.as_dvec3() * 1000.0).to_array().map(|c| c.round());
        let step = serde_json::json!({ "type": "avatar.set_point", "point": name, "at_mm": mm });
        self.run(step.to_string())?;
        Ok(())
    }

    /// Copy a print image the user chose (anywhere; PNG or JPEG) into the
    /// project's `textures/` folder. Returns its path in the project, for
    /// `garment.set_print`. Refused (`texture.format`, `texture.bad`) when
    /// it is not an image that can be read.
    pub fn adopt_texture(&self, path: String) -> Result<String, ApiError> {
        let ws = self.workspace()?;
        ws.adopt_texture(Path::new(&path)).map_err(err)
    }

    /// The environments a photo can be lit by (spec 35): the built-in
    /// ones by name, then the project's `.hdr` files by path.
    #[frb(sync)]
    pub fn environments(&self) -> Result<Vec<String>, ApiError> {
        let ws = self.workspace()?;
        let mut out: Vec<String> = r3d_commands::environments::builtin_names()
            .map(str::to_owned)
            .to_vec();
        out.extend(ws.environment_files());
        Ok(out)
    }

    /// Copy a `.hdr` environment the user picked into the project's
    /// `environments/` folder; returns its path in the project.
    pub fn adopt_environment(&self, path: String) -> Result<String, ApiError> {
        let ws = self.workspace()?;
        ws.adopt_environment(Path::new(&path)).map_err(err)
    }

    /// One repeat of a print as PNG, for the inspector: the built-in
    /// `builtin` (`stripes`, `gingham`, `dots`, `twill`) in `garment`'s
    /// colour, or without it the garment's own print. Empty when the
    /// garment has no print or its image cannot be read.
    #[frb(sync)]
    pub fn print_preview(
        &self,
        garment: String,
        builtin: Option<String>,
    ) -> Result<Vec<u8>, ApiError> {
        let id = garment
            .parse::<r3d_core::GarmentId>()
            .map_err(|_| ApiError::new("malformed", format!("not a garment: {garment}")))?;
        let ws = self.workspace()?;
        let project = ws.session().project();
        let texture = match builtin {
            Some(name) => {
                let kind: r3d_core::BuiltinPrint = serde_json::from_value(serde_json::json!(name))
                    .map_err(|_| ApiError::new("malformed", format!("no built-in print {name}")))?;
                let rgb = project
                    .garments()
                    .get(&id)
                    .ok_or_else(|| ApiError::new("not_found", format!("no garment {garment}")))?
                    .rgb();
                r3d_core::print::builtin(kind, rgb)
            }
            None => match self.looks_of(project, ws.dir())?.prints.get(&id) {
                Some(print) => (*print.texture).clone(),
                None => return Ok(Vec::new()),
            },
        };
        Ok(r3d_io::texture::encode_png(&texture.fitted(PREVIEW_SIDE)))
    }

    /// The fabrics the UI offers, with the colour each one renders with by
    /// default (ARGB), so swatches match the 3D view.
    #[frb(sync)]
    pub fn fabrics() -> Vec<FabricSwatch> {
        Fabric::ALL
            .into_iter()
            .map(|f| {
                let [r, g, b, _] = Material::fabric(f, None).base;
                let byte = |c: f32| (c.clamp(0.0, 1.0) * 255.0).round() as u32;
                FabricSwatch {
                    id: serde_json::to_value(f)
                        .ok()
                        .and_then(|v| v.as_str().map(str::to_owned))
                        .unwrap_or_default(),
                    argb: 0xFF00_0000 | byte(r) << 16 | byte(g) << 8 | byte(b),
                }
            })
            .collect()
    }

    /// Attach a view rendering into a UI texture (`surface`: platform handle
    /// from the UI side, an `IOSurfaceRef` pointer on macOS, a shared NT
    /// handle on Windows, a pointer to the runner's dma-buf descriptor on
    /// Linux), or without
    /// one into a texture of its own, read back with `read_view`. Returns
    /// the view id.
    #[frb(sync)]
    pub fn attach_view(
        &self,
        kind: ViewKind,
        surface: Option<u64>,
        width: u32,
        height: u32,
    ) -> Result<u32, ApiError> {
        let mut slot = self.graphics()?;
        if slot.is_none() {
            *slot = Some(Graphics::new()?);
        }
        let g = slot.as_mut().ok_or_else(poisoned)?;
        let texture = match surface {
            Some(surface) => crate::surface::wrap_ui_surface(&g.gpu.device, surface, width, height)
                .map_err(|e| ApiError::new("ui_surface", e))?,
            None => g.gpu.device.create_texture(&wgpu::TextureDescriptor {
                label: Some("view pixels"),
                size: wgpu::Extent3d {
                    width: width.max(1),
                    height: height.max(1),
                    depth_or_array_layers: 1,
                },
                mip_level_count: 1,
                sample_count: 1,
                dimension: wgpu::TextureDimension::D2,
                format: wgpu::TextureFormat::Bgra8Unorm,
                usage: wgpu::TextureUsages::RENDER_ATTACHMENT | wgpu::TextureUsages::COPY_SRC,
                view_formats: &[],
            }),
        };
        let target = texture.create_view(&wgpu::TextureViewDescriptor::default());
        let id = g.next_view;
        g.next_view += 1;
        g.views.insert(
            id,
            View {
                kind,
                texture,
                target,
                width,
                height,
                shared: surface.is_some(),
                framing: match kind {
                    ViewKind::Board => g.framing.take(),
                    ViewKind::Garment => None,
                }
                .map_or_else(
                    || Framing::new(self.agent_changes.load(Ordering::SeqCst)),
                    Framing::resized,
                ),
                drawn: None,
            },
        );
        Ok(id)
    }

    /// The last frame of a view attached without a UI surface, as BGRA
    /// pixels, row after row (platforms without shared textures).
    pub fn read_view(&self, view: u32) -> Result<Vec<u8>, ApiError> {
        let (gpu, texture) = {
            let slot = self.graphics()?;
            let g = slot
                .as_ref()
                .ok_or_else(|| ApiError::new("no_view", "no view attached"))?;
            let v = g
                .views
                .get(&view)
                .ok_or_else(|| ApiError::new("no_view", format!("unknown view {view}")))?;
            (g.gpu.clone(), v.texture.clone())
        };
        // Read without the lock: it waits for the GPU, and the UI thread
        // takes it for clicks and drags.
        r3d_render::offscreen::read_pixels(&gpu, &texture)
            .map_err(|e| ApiError::new("gpu", e.to_string()))
    }

    /// Stop rendering into a view (its UI texture is about to go away).
    #[frb(sync)]
    pub fn detach_view(&self, view: u32) -> Result<(), ApiError> {
        if let Some(g) = self.graphics()?.as_mut() {
            if let Some(v) = g.views.remove(&view) {
                if v.kind == ViewKind::Board {
                    g.framing = Some(v.framing);
                }
            }
        }
        Ok(())
    }

    /// Set the canvas colours from the UI design system, so the board and
    /// the 3D view match the app theme.
    #[frb(sync)]
    pub fn set_canvas(&self, colors: CanvasColors) -> Result<(), ApiError> {
        let theme = colors.to_theme()?;
        let mut slot = self.graphics()?;
        if slot.is_none() {
            *slot = Some(Graphics::new()?);
        }
        if let Some(g) = slot.as_mut() {
            g.theme = theme;
        }
        Ok(())
    }

    /// Render a view and wait until the GPU is done, so the UI never shows
    /// a half-drawn frame. Returns the CPU + GPU time in milliseconds, or
    /// `None` when nothing it shows changed since its last frame (which
    /// stays shown). Asynchronous for the UI: the wait never blocks its
    /// thread.
    pub fn render_view(&self, view: u32) -> Result<Option<f64>, ApiError> {
        let start = Instant::now();
        self.fall_back_if_failed()?;
        self.resync_if_due()?;
        self.follow_agent_drape()?;
        let selected = self.selected()?.clone();
        let edges = self.selected_edges.lock().map_err(|_| poisoned())?.clone();
        let ws = self.workspace()?;
        let project = ws.session().project();
        let mut slot = self.graphics()?;
        let g = slot
            .as_mut()
            .ok_or_else(|| ApiError::new("no_view", "no view attached"))?;
        let looks = self.looks_of(project, ws.dir())?;
        let kind = g
            .views
            .get(&view)
            .ok_or_else(|| ApiError::new("no_view", format!("unknown view {view}")))?
            .kind;
        if kind == ViewKind::Garment {
            self.refresh_avatar(g, project)?;
        }
        let changes = self.agent_changes.load(Ordering::SeqCst);
        if let Some(v) = g
            .views
            .get_mut(&view)
            .filter(|v| v.kind == ViewKind::Board && v.framing.behind(changes))
        {
            let bounds = self.board_scene(project, &[]).bounds();
            v.framing
                .follow(changes, bounds, v.width, v.height, Instant::now());
        }
        let key = self.frame_key(g, view, &ws, selected.clone(), edges.clone(), &looks)?;
        let theme = g.theme;
        let v = g
            .views
            .get_mut(&view)
            .ok_or_else(|| ApiError::new("no_view", format!("unknown view {view}")))?;
        if key.is_some() && v.drawn == key {
            return Ok(None);
        }
        let target = Target {
            view: &v.target,
            width: v.width,
            height: v.height,
        };
        match v.kind {
            ViewKind::Board => {
                let prints = crate::cloth::board_prints(&looks.prints);
                let scene = self
                    .board_scene(project, &selected)
                    .with_selected_edges(&edges)
                    .with_prints(project, prints);
                let board_view = v
                    .framing
                    .shown(Instant::now())
                    .unwrap_or_else(|| BoardView::fit(scene.bounds(), v.width, v.height));
                // An empty board's first pieces are fitted at once.
                if scene.bounds().is_some() {
                    v.framing.drew(board_view);
                }
                g.board.render(&g.gpu, target, &scene, &board_view, &theme);
            }
            ViewKind::Garment => {
                let photo = self.photo.lock().map_err(|_| poisoned())?;
                if let Some(job) = photo.as_ref().filter(|j| j.is_live()) {
                    // The scene's photo follows the camera and the view.
                    let scene = self.scene.lock().map_err(|_| poisoned())?;
                    if let Some(open) = scene.as_ref() {
                        job.aim(open.settings.look(g.camera, (v.width, v.height)));
                    }
                }
                if let Some(image) = photo.as_ref().and_then(PhotoJob::image) {
                    let blit = g.blit.get_or_insert_with(|| {
                        ImageBlit::new(&g.gpu, wgpu::TextureFormat::Bgra8Unorm)
                    });
                    blit.draw(&g.gpu, target, &image, theme.sky_bottom);
                } else {
                    drop(photo);
                    let revision = ws.session().revision();
                    self.render_garment(g, project, revision, &looks, &selected, view)?;
                }
            }
        }
        if let Some(v) = g.views.get_mut(&view) {
            v.drawn = key;
        }
        if let Some(v) = g.views.get(&view).filter(|v| v.shared) {
            // The compositor reads the texture on its own device: leave it
            // in the common state, uncompressed (D3D12; no-op on Metal).
            let mut encoder = g
                .gpu
                .device
                .create_command_encoder(&wgpu::CommandEncoderDescriptor::default());
            encoder.transition_resources(
                std::iter::empty(),
                std::iter::once(wgpu::TextureTransition {
                    texture: &v.texture,
                    selector: None,
                    state: wgpu::TextureUses::PRESENT,
                }),
            );
            g.gpu.queue.submit([encoder.finish()]);
        }
        // Wait without the locks: the GPU may be busy with the drape for a
        // while, and the UI thread (which also takes the clicks on Windows)
        // calls in synchronously for these.
        let device = g.gpu.device.clone();
        drop(slot);
        drop(ws);
        device
            .poll(wgpu::PollType::wait_indefinitely())
            .map_err(|e| ApiError::new("gpu", e.to_string()))?;
        Ok(Some(start.elapsed().as_secs_f64() * 1000.0))
    }

    /// What `view`'s next frame would be drawn from; `None` when it
    /// changes on its own (a photo taking samples, the live photo scene),
    /// so that it is drawn every time.
    fn frame_key(
        &self,
        g: &Graphics,
        view: u32,
        ws: &Workspace,
        selected: Vec<PanelId>,
        edges: Vec<EdgeId>,
        looks: &Looks,
    ) -> Result<Option<FrameKey>, ApiError> {
        let Some(v) = g.views.get(&view) else {
            return Ok(None);
        };
        let shown = match v.kind {
            ViewKind::Board => Shown::Board {
                view: v.framing.shown(Instant::now()),
                sizes: self.show_sizes.load(Ordering::Relaxed),
            },
            ViewKind::Garment => {
                let photo = match self.photo.lock().map_err(|_| poisoned())?.as_ref() {
                    None => None,
                    Some(job) => {
                        let progress = job.progress();
                        if job.is_live() || !progress.finished {
                            return Ok(None);
                        }
                        Some(progress.samples)
                    }
                };
                Shown::Garment {
                    camera: g.camera,
                    sim: self.sim()?.as_ref().map_or(0, SimThread::serial),
                    avatar: g.avatar.as_ref().map(|(id, _)| *id),
                    fit_map: *self.fit_map.lock().map_err(|_| poisoned())?,
                    tape: self.tape.lock().map_err(|_| poisoned())?.clone(),
                    hidden: self.hidden.lock().map_err(|_| poisoned())?.clone(),
                    photo,
                }
            }
        };
        let mut prints: Vec<_> = looks.prints.iter().map(|(id, p)| (*id, p.key)).collect();
        prints.sort_unstable();
        let mut reliefs: Vec<_> = looks
            .reliefs
            .iter()
            .map(|(id, r)| (*id, r.image.key))
            .collect();
        reliefs.sort_unstable();
        Ok(Some(FrameKey {
            revision: ws.session().revision(),
            size: (v.width, v.height),
            theme: g.theme,
            selected,
            edges,
            prints,
            reliefs,
            shown,
        }))
    }

    /// The fitted avatar mesh for the project's measurements. New ones
    /// are fitted on a thread of their own: the old body stays until then.
    fn refresh_avatar(
        &self,
        g: &mut Graphics,
        project: &r3d_core::Project,
    ) -> Result<(), ApiError> {
        let key = FormKey::of(project);
        if key.as_ref().map(FormKey::id) == g.avatar.as_ref().map(|(k, _)| *k) {
            return Ok(());
        }
        let Some(key) = key else {
            g.avatar = None;
            return Ok(());
        };
        let id = key.id();
        if let Some(form) = self.form_soon(key)? {
            let mut mesh = Mesh {
                positions: form.positions.clone(),
                indices: form.triangles.iter().flatten().copied().collect(),
                ..Default::default()
            };
            mesh.recompute_normals();
            // A body of another height (a child's after an adult's) is
            // framed as the last one was.
            let (old, new) = (
                g.avatar
                    .as_ref()
                    .map_or(OrbitCamera::FRAMED_HEIGHT_M, |(_, m)| top(m)),
                top(&mesh),
            );
            if old > 0.0 && new > 0.0 && (new / old - 1.0).abs() > 0.02 {
                g.camera = g.camera.scaled(new / old);
            }
            g.avatar = Some((id, mesh));
        }
        Ok(())
    }

    /// The avatar as it is at `time` while it moves; `None` while it
    /// stands still (the fitted mesh is drawn then).
    fn moving_avatar(
        &self,
        project: &r3d_core::Project,
        time: f32,
    ) -> Result<Option<Mesh>, ApiError> {
        let animation = self.animation.lock().map_err(|_| poisoned())?.clone();
        let Some(animation) = animation.and_then(|a| a.settled(time)) else {
            return Ok(None);
        };
        if time < animation.start {
            return Ok(None);
        }
        let Some(key) = FormKey::of(project) else {
            return Ok(None);
        };
        let Some(form) = self.form_soon(key)? else {
            return Ok(None);
        };
        let mut mesh = Mesh {
            positions: form.posed(Some(&animation), time),
            indices: form.triangles.iter().flatten().copied().collect(),
            ..Default::default()
        };
        mesh.recompute_normals();
        Ok(Some(mesh))
    }

    /// The garments' prints and reliefs (images read from `dir`, the
    /// project folder).
    fn looks_of(&self, project: &r3d_core::Project, dir: &Path) -> Result<Looks, ApiError> {
        Ok(Looks {
            prints: self
                .prints
                .lock()
                .map_err(|_| poisoned())?
                .all(project, Some(dir)),
            reliefs: self
                .reliefs
                .lock()
                .map_err(|_| poisoned())?
                .all(project, Some(dir)),
        })
    }

    /// Where `project`'s marks lie on `drape` (the loaded cloth), found
    /// again only when the document or the drape changed.
    fn marks_of(
        &self,
        drape: &Drape,
        project: &r3d_core::Project,
        revision: u64,
        hidden: &BTreeSet<GarmentId>,
    ) -> Result<Arc<ClothMarks>, ApiError> {
        let mut slot = self.marks.lock().map_err(|_| poisoned())?;
        if let Some(found) = slot.as_ref()
            && found.revision == revision
            && found.hidden == *hidden
        {
            return Ok(found.marks.clone());
        }
        let mut marks = ClothMarks::new(drape, project);
        marks.retain(|panel| shown_in_3d(project, hidden, panel));
        let marks = Arc::new(marks);
        *slot = Some(MarksFor {
            revision,
            hidden: hidden.clone(),
            marks: marks.clone(),
        });
        Ok(marks)
    }

    /// The particles of the pieces whose garment is hidden in the 3D view
    /// (spec 60), piece by piece.
    fn hidden_particles(&self, project: &r3d_core::Project) -> Result<Vec<Range<usize>>, ApiError> {
        let hidden = self.hidden.lock().map_err(|_| poisoned())?.clone();
        if hidden.is_empty() {
            return Ok(Vec::new());
        }
        Ok(self
            .cloth
            .lock()
            .map_err(|_| poisoned())?
            .iter()
            .flat_map(|d| &d.pieces)
            .filter(|piece| !shown_in_3d(project, &hidden, piece.panel))
            .map(|piece| piece.particles.clone())
            .collect())
    }

    /// Hide `garment` in the 3D view, or show it again (spec 60): a hidden
    /// garment is not drawn nor picked there, and keeps draping and
    /// touching the others. Not saved in the project; photos and exports
    /// still show it.
    #[frb(sync)]
    pub fn set_garment_hidden(&self, garment: String, hidden: bool) -> Result<(), ApiError> {
        let id = garment
            .parse::<GarmentId>()
            .map_err(|_| ApiError::new("malformed", format!("not a garment: {garment}")))?;
        let mut set = self.hidden.lock().map_err(|_| poisoned())?;
        if hidden {
            set.insert(id);
        } else {
            set.remove(&id);
        }
        Ok(())
    }

    /// Pictures of the avatar's head in every hairstyle (spec 61), with
    /// its body, skin and hair colour, `size` pixels square (32 to 512),
    /// for the Body panel; empty without an avatar.
    pub fn hair_previews(&self, size: u32) -> Result<Vec<HairPreview>, ApiError> {
        let size = size.clamp(32, 512);
        let project = self.workspace()?.session().project().clone();
        let Some(form) = self.form_now(FormKey::of(&project))? else {
            return Ok(Vec::new());
        };
        let mut body = Mesh {
            positions: form.posed(None, 0.0),
            indices: form.triangles.iter().flatten().copied().collect(),
            ..Default::default()
        };
        body.recompute_normals();
        let gpu = crate::surface::ui_gpu().map_err(|e| ApiError::new("gpu", e.to_string()))?;
        let pictures = crate::portrait::hairstyles(&gpu, &body, Appearance::of(&project), size)
            .map_err(|e| ApiError::new("gpu", e))?;
        Ok(pictures
            .into_iter()
            .map(|(style, png)| HairPreview {
                style: serde_json::to_value(style)
                    .ok()
                    .and_then(|v| v.as_str().map(str::to_owned))
                    .unwrap_or_default(),
                png,
            })
            .collect())
    }

    /// Pictures of the avatar's head with each face offered it (spec 62),
    /// with its skin and without hair, `size` pixels square (32 to 512), for the
    /// Body panel; empty without an avatar, for a child or an imported
    /// body.
    pub fn face_previews(&self, size: u32) -> Result<Vec<FacePreview>, ApiError> {
        let size = size.clamp(32, 512);
        let project = self.workspace()?.session().project().clone();
        let Some(form) = self.form_now(FormKey::of(&project))? else {
            return Ok(Vec::new());
        };
        let bodies: Vec<(r3d_core::Face, Mesh)> = r3d_commands::drape::faces_offered(&project)
            .map_err(err)?
            .into_iter()
            .map(|(face, positions)| {
                let mut body = Mesh {
                    positions,
                    indices: form.triangles.iter().flatten().copied().collect(),
                    ..Default::default()
                };
                body.recompute_normals();
                (face, body)
            })
            .collect();
        if bodies.is_empty() {
            return Ok(Vec::new());
        }
        let gpu = crate::surface::ui_gpu().map_err(|e| ApiError::new("gpu", e.to_string()))?;
        let pictures = crate::portrait::faces(&gpu, &bodies, Appearance::of(&project), size)
            .map_err(|e| ApiError::new("gpu", e))?;
        Ok(pictures
            .into_iter()
            .map(|(face, png)| FacePreview {
                face: u32::from(face.number()),
                png,
            })
            .collect())
    }

    /// Whether `garment` is hidden in the 3D view.
    #[frb(sync)]
    pub fn garment_hidden(&self, garment: String) -> Result<bool, ApiError> {
        let id = garment
            .parse::<GarmentId>()
            .map_err(|_| ApiError::new("malformed", format!("not a garment: {garment}")))?;
        Ok(self.hidden.lock().map_err(|_| poisoned())?.contains(&id))
    }

    /// Draw the live garment on the avatar into `view`.
    fn render_garment(
        &self,
        g: &mut Graphics,
        project: &r3d_core::Project,
        revision: u64,
        looks: &Looks,
        selected: &[PanelId],
        view: u32,
    ) -> Result<(), ApiError> {
        let theme = g.theme;
        let v = g
            .views
            .get(&view)
            .ok_or_else(|| ApiError::new("no_view", format!("unknown view {view}")))?;
        let target = Target {
            view: &v.target,
            width: v.width,
            height: v.height,
        };
        let published = self
            .sim
            .lock()
            .map_err(|_| poisoned())?
            .as_ref()
            .map(SimThread::latest)
            .unwrap_or_default();
        let hidden = self.hidden.lock().map_err(|_| poisoned())?.clone();
        let cloth = self.cloth.lock().map_err(|_| poisoned())?;
        let edge = self
            .selected_edges
            .lock()
            .map_err(|_| poisoned())?
            .first()
            .copied()
            .filter(|e| {
                project
                    .edge(*e)
                    .is_none_or(|edge| shown_in_3d(project, &hidden, edge.panel))
            });
        // The cloth as drawn (quilted parts puffed), for the pieces and
        // the marks on them.
        let at = cloth
            .as_ref()
            .map(|d| ClothAt::new(d, &published.positions));
        let (lines, edge_line, trims) = match (cloth.as_ref(), at.as_ref()) {
            (Some(d), Some(at)) => {
                let marks = self.marks_of(d, project, revision, &hidden)?;
                let lines: Vec<Mesh> = marks
                    .internal_lines(at)
                    .iter()
                    .map(|l| Mesh::ribbon(l, LINE_WIDTH_M, LINE_LIFT_M))
                    .collect();
                let edge = edge
                    .and_then(|e| at.edge(d, e))
                    .map(|l| Mesh::ribbon(&l, EDGE_WIDTH_M, LINE_LIFT_M));
                let trims = r3d_render::trims::meshes(
                    &marks.buttons(at),
                    &marks.zippers(at),
                    &marks.stitches(at),
                );
                (lines, edge, trims)
            }
            _ => Default::default(),
        };
        let fit_map = *self.fit_map.lock().map_err(|_| poisoned())?;
        let paint = match (fit_map, cloth.as_ref()) {
            (Some(map), Some(d)) => {
                let body = match map {
                    FitMap::Gap => self.live_body(project, published.time)?,
                    FitMap::Strain => None,
                };
                let body = body.as_ref().map(|(p, f)| (&p[..], &f.triangles[..]));
                let values = map.values(d, &published.positions, body);
                Some(
                    values
                        .iter()
                        .map(|v| fitmap::color(map.level(*v)))
                        .collect::<Vec<_>>(),
                )
            }
            _ => None,
        };
        let mut pieces = match (cloth.as_ref(), at.as_ref()) {
            (Some(d), Some(at)) => piece_meshes(d, at, paint.as_deref(), project, looks),
            _ => Vec::new(),
        };
        pieces.retain(|piece| shown_in_3d(project, &hidden, piece.panel));
        drop(cloth);
        let tape = self
            .tape
            .lock()
            .map_err(|_| poisoned())?
            .as_deref()
            .map(|band| Mesh::ribbon(band, TAPE_WIDTH_M, TAPE_LIFT_M));
        // An object has no body to frame: the camera frames its cloth,
        // once; back to a garment, it frames a standing body again.
        if project.object().is_some() {
            let mut points = pieces.iter().flat_map(|p| p.mesh.positions.iter());
            if !g.framed_object
                && let Some(first) = points.next()
            {
                let (lo, hi) =
                    points.fold((*first, *first), |(lo, hi), p| (lo.min(*p), hi.max(*p)));
                g.camera = OrbitCamera::framing(lo, hi, g.camera.yaw);
                g.framed_object = true;
            }
        } else if g.framed_object {
            g.camera = OrbitCamera::facing(g.camera.yaw);
            g.framed_object = false;
        }
        let moving = self.moving_avatar(project, published.time)?;
        let avatar = moving
            .as_ref()
            .or(g.avatar.as_ref().map(|(_, m)| m))
            .map(|m| r3d_render::avatar::parts(m, Appearance::of(project)))
            .unwrap_or_default();
        let mut draws = Vec::with_capacity(pieces.len() + avatar.len());
        draws.extend(avatar.iter().map(|part| {
            Draw {
                mesh: &part.mesh,
                material: part.material(&theme),
                print: part
                    .image
                    .as_ref()
                    .map(|(key, texture)| Printed { key: *key, texture }),
                relief: None,
            }
        }));
        for piece in &pieces {
            let (material, print, relief) = if !piece.mesh.colors.is_empty() {
                // A fit map: its colours, no sheen, print nor relief over
                // them.
                let plain = ClothPiece {
                    print: None,
                    relief: None,
                    mesh: Mesh::default(),
                    panel: piece.panel,
                };
                let material = Material {
                    sheen_amount: 0.0,
                    ..plain.material(project)
                };
                (material, None, None)
            } else if selected.contains(&piece.panel) {
                (
                    piece.material(project).tinted(theme.selection, 0.45),
                    piece.printed(),
                    piece.relief_map(),
                )
            } else {
                (piece.material(project), piece.printed(), piece.relief_map())
            };
            draws.push(Draw {
                mesh: &piece.mesh,
                material,
                print,
                relief,
            });
        }
        let ink = |base: [f32; 4]| Material::matte(base, base, 0.0);
        draws.extend(lines.iter().map(|mesh| Draw {
            mesh,
            material: ink(theme.panel_line),
            print: None,
            relief: None,
        }));
        draws.extend(edge_line.iter().chain(&tape).map(|mesh| Draw {
            mesh,
            material: ink(theme.selection),
            print: None,
            relief: None,
        }));
        draws.extend(trims.iter().map(|(mesh, material)| Draw {
            mesh,
            material: *material,
            print: None,
            relief: None,
        }));
        g.garment.render(&g.gpu, target, &g.camera, &draws, &theme);
        Ok(())
    }

    /// The body's surface as it is at `time` of the drape (posed while it
    /// moves), with its form; `None` without a body or while it is
    /// being fitted.
    fn live_body(
        &self,
        project: &r3d_core::Project,
        time: f32,
    ) -> Result<Option<LiveBody>, ApiError> {
        let Some(key) = FormKey::of(project) else {
            return Ok(None);
        };
        let Some(form) = self.form_soon(key)? else {
            return Ok(None);
        };
        let animation = self.animation.lock().map_err(|_| poisoned())?.clone();
        let surface = match animation.and_then(|a| a.settled(time)) {
            Some(a) if time >= a.start => form.posed(Some(&a), time),
            _ => form.positions.clone(),
        };
        Ok(Some((surface, form)))
    }

    /// Colour the cloth in the 3D view by a fit map: `strain` (stretch
    /// beyond the pattern) or `gap` (distance to the body); `None` for
    /// its fabric again.
    #[frb(sync)]
    pub fn set_fit_map(&self, map: Option<String>) -> Result<(), ApiError> {
        let map = match map {
            None => None,
            Some(name) => Some(FitMap::from_name(&name).ok_or_else(|| {
                ApiError::from(
                    Message::new("malformed", format!("malformed `map`: {name}"))
                        .arg("name", "map")
                        .arg("detail", name),
                )
            })?),
        };
        *self.fit_map.lock().map_err(|_| poisoned())? = map;
        Ok(())
    }

    /// The legend of the fit map shown, if any: its scale and the
    /// tightest value on the cloth now, with its piece.
    #[frb(sync)]
    pub fn fit_legend(&self) -> Result<Option<FitLegend>, ApiError> {
        let Some(map) = *self.fit_map.lock().map_err(|_| poisoned())? else {
            return Ok(None);
        };
        let positions = self
            .sim
            .lock()
            .map_err(|_| poisoned())?
            .as_ref()
            .map(SimThread::latest)
            .unwrap_or_default();
        let ws = self.workspace()?;
        let project = ws.session().project();
        let body = match map {
            FitMap::Gap => self.live_body(project, positions.time)?,
            FitMap::Strain => None,
        };
        let cloth = self.cloth.lock().map_err(|_| poisoned())?;
        let tightest = cloth.as_ref().and_then(|d| {
            let body = body.as_ref().map(|(p, f)| (&p[..], &f.triangles[..]));
            let values = map.values(d, &positions.positions, body);
            let (i, v) = values
                .iter()
                .enumerate()
                .max_by(|a, b| map.level(*a.1).total_cmp(&map.level(*b.1)))?;
            let piece = d
                .pieces
                .iter()
                .find(|p| p.particles.contains(&i))
                .and_then(|p| project.panel(p.panel))
                .map(|p| p.name.clone());
            Some((f64::from(*v), piece))
        });
        let (loose, tight) = map.range();
        let argb = |c: [f32; 4]| {
            c.iter()
                .take(3)
                .fold(0xFF, |acc, v| (acc << 8) | (v * 255.0).round() as u32)
        };
        Ok(Some(FitLegend {
            map: map.name().to_owned(),
            colors: (0..fitmap::STOPS.len())
                .map(|i| argb(fitmap::color(i as f32 / (fitmap::STOPS.len() - 1) as f32)))
                .collect(),
            loose: f64::from(loose),
            tight: f64::from(tight),
            unit: map.unit().to_owned(),
            tightest: tightest.as_ref().map(|(v, _)| *v),
            tightest_piece: tightest.and_then(|(_, p)| p),
        }))
    }

    /// Take the tape measure on the cloth under pixel (`x`, `y`) of a 3D
    /// view: the circumference around the cloth at that height, the
    /// body's inside it, the ease and the gap to the body there. The loop
    /// is drawn on the cloth until [`Engine::clear_tape`]. `None` when no
    /// cloth is under the pointer.
    #[frb(sync)]
    pub fn tape_at(&self, view: u32, x: f64, y: f64) -> Result<Option<TapeReading>, ApiError> {
        let hidden = self.hidden_particles(self.workspace()?.session().project())?;
        let hit = {
            let slot = self.graphics()?;
            let Some(v) = slot.as_ref().and_then(|g| g.views.get(&view)) else {
                return Ok(None);
            };
            self.cloth_hit(v, &slot, x, y, &hidden)?
        };
        let Some(hit) = hit else {
            return Ok(None);
        };
        let published = self
            .sim
            .lock()
            .map_err(|_| poisoned())?
            .as_ref()
            .map(SimThread::latest)
            .unwrap_or_default();
        let ws = self.workspace()?;
        let body = self.live_body(ws.session().project(), published.time)?;
        drop(ws);
        let cloth = self.cloth.lock().map_err(|_| poisoned())?;
        let Some(drape) = cloth.as_ref() else {
            return Ok(None);
        };
        let body = body.as_ref().map(|(p, f)| (&p[..], &f.triangles[..]));
        let g = fit::girth(drape, &published.positions, body, Probe::Near(hit.point));
        drop(cloth);
        let cm = |m: f32| f64::from(m) * 100.0;
        let reading = TapeReading {
            height_cm: cm(g.height),
            garment_cm: g.garment.as_ref().map(|l| cm(l.length())),
            closed: g.garment.as_ref().is_some_and(|l| l.closed),
            body_cm: g.body.map(cm),
            ease_cm: g.ease().map(cm),
            gap_mm: g.gap.map(|v| f64::from(v) * 1000.0),
        };
        *self.tape.lock().map_err(|_| poisoned())? = g.garment.map(|l| l.band());
        Ok(Some(reading))
    }

    /// The point of the cloth under pixel (`x`, `y`) of a 3D view, in
    /// metres (x, y, z), for [`Engine::length_between`]; `None` when no
    /// cloth is under the pointer.
    #[frb(sync)]
    pub fn cloth_point(&self, view: u32, x: f64, y: f64) -> Result<Option<Vec<f64>>, ApiError> {
        let hidden = self.hidden_particles(self.workspace()?.session().project())?;
        let slot = self.graphics()?;
        let Some(v) = slot.as_ref().and_then(|g| g.views.get(&view)) else {
            return Ok(None);
        };
        Ok(self
            .cloth_hit(v, &slot, x, y, &hidden)?
            .map(|hit| hit.point.to_array().map(f64::from).to_vec()))
    }

    /// The length between two points of the cloth (from
    /// [`Engine::cloth_point`]): straight, along the cloth and pulled taut
    /// over it. The way along the cloth is drawn on it until
    /// [`Engine::clear_tape`].
    #[frb(sync)]
    pub fn length_between(&self, from: Vec<f64>, to: Vec<f64>) -> Result<LengthReading, ApiError> {
        let point = |p: &[f64]| match p {
            [x, y, z] => Ok(glam::Vec3::new(*x as f32, *y as f32, *z as f32)),
            _ => Err(ApiError::from(
                Message::new("malformed", "malformed `point`: expected x, y and z")
                    .arg("name", "point")
                    .arg("detail", "expected x, y and z"),
            )),
        };
        let (a, b) = (point(&from)?, point(&to)?);
        let published = self
            .sim
            .lock()
            .map_err(|_| poisoned())?
            .as_ref()
            .map(SimThread::latest)
            .unwrap_or_default();
        let ws = self.workspace()?;
        let body = self.live_body(ws.session().project(), published.time)?;
        drop(ws);
        let cloth = self.cloth.lock().map_err(|_| poisoned())?;
        let cm = |m: f32| f64::from(m) * 100.0;
        let Some(drape) = cloth.as_ref() else {
            return Ok(LengthReading {
                straight_cm: cm(a.distance(b)),
                along_cm: None,
                tape_cm: None,
            });
        };
        let body = body.as_ref().map(|(p, f)| (&p[..], &f.triangles[..]));
        let span = fit::span(drape, &published.positions, body, a, b);
        drop(cloth);
        *self.tape.lock().map_err(|_| poisoned())? = span.path.is_some().then(|| span.band());
        Ok(LengthReading {
            straight_cm: cm(span.straight),
            along_cm: span.along().map(cm),
            tape_cm: span.tape.map(cm),
        })
    }

    /// Take the tape measure's loop off the cloth.
    #[frb(sync)]
    pub fn clear_tape(&self) -> Result<(), ApiError> {
        *self.tape.lock().map_err(|_| poisoned())? = None;
        Ok(())
    }

    /// What a photo shows now: the drape as the 3D view shows it, through
    /// the 3D view's camera, lit by `environment` if given.
    fn subject(
        &self,
        g: &mut Graphics,
        ws: &Workspace,
        environment: Option<r3d_render::photo::Environment>,
    ) -> Result<Subject, ApiError> {
        let project = ws.session().project();
        self.refresh_avatar(g, project)?;
        let looks = self.looks_of(project, ws.dir())?;
        let published = self
            .sim
            .lock()
            .map_err(|_| poisoned())?
            .as_ref()
            .map(SimThread::latest)
            .unwrap_or_default();
        let (cloth, trims) = self
            .cloth
            .lock()
            .map_err(|_| poisoned())?
            .as_ref()
            .map(|d| {
                let at = ClothAt::new(d, &published.positions);
                let marks = ClothMarks::new(d, project);
                let trims = r3d_render::trims::meshes(
                    &marks.buttons(&at),
                    &marks.zippers(&at),
                    &marks.stitches(&at),
                );
                (piece_meshes(d, &at, None, project, &looks), trims)
            })
            .unwrap_or_default();
        let body = match self.moving_avatar(project, published.time)? {
            Some(moving) => Some(moving),
            None => g.avatar.as_ref().map(|(_, m)| m.clone()),
        };
        Ok(Subject {
            trims: trims
                .into_iter()
                .map(|(mesh, material)| (mesh, r3d_render::photo::Surface::plain(material.base)))
                .collect(),
            cloth: cloth
                .into_iter()
                .map(|p| {
                    let surface = p.surface(project);
                    crate::photo::PhotoCloth {
                        mesh: p.mesh,
                        surface,
                        print: p.print,
                        relief: p.relief,
                    }
                })
                .collect(),
            body,
            appearance: Appearance::of(project),
            camera: g.camera,
            environment,
        })
    }

    /// The environment called `name` (a built-in one or a `.hdr` file in
    /// the project).
    fn environment(ws: &Workspace, name: &str) -> Result<r3d_render::photo::Environment, ApiError> {
        r3d_mcp::render::environment(ws, name).map_err(|e| ApiError::from(e.message()))
    }

    /// Start a photo of the garment as the 3D view shows it now (camera,
    /// drape), replacing any other; the 3D view shows it while it
    /// refines. A size of 0 takes the 3D view's size. In the photo scene,
    /// the scene is saved in the project first.
    #[frb(sync)]
    pub fn start_photo(&self, request: PhotoRequest) -> Result<PhotoStatus, ApiError> {
        let malformed = |name: &str, detail: &str| {
            ApiError::from(
                Message::new("malformed", format!("malformed `{name}`: {detail}"))
                    .arg("name", name)
                    .arg("detail", detail),
            )
        };
        let quality = Quality::from_name(&request.quality)
            .ok_or_else(|| malformed("quality", "expected quick, good or best"))?;
        let lighting = Lighting::from_name(&request.lighting)
            .ok_or_else(|| malformed("lighting", "expected studio, soft or dramatic"))?;
        let mut settings = Settings::new(quality, lighting);
        if let Some(n) = request.samples {
            settings.samples = n.clamp(1, r3d_render::photo::MAX_SAMPLES);
        }
        if let Some(n) = request.bounces {
            settings.bounces = n.min(r3d_render::photo::MAX_BOUNCES);
        }
        settings.denoise = request.denoise;
        settings.turn_deg = request.turn_deg as f32;
        settings.brightness = request.brightness as f32;
        settings.place_size_m = request.place_size_m as f32;
        self.save_scene()?;
        // The previous photo goes first (its thread lets go of the GPU).
        self.photo.lock().map_err(|_| poisoned())?.take();

        let ws = self.workspace()?;
        let environment = request
            .environment
            .as_deref()
            .map(|name| Self::environment(&ws, name))
            .transpose()?;
        let mut slot = self.graphics()?;
        let g = slot
            .as_mut()
            .ok_or_else(|| ApiError::new("no_view", "no view attached"))?;
        let (vw, vh) = garment_view_size(g)?;
        let (width, height) = if request.width == 0 || request.height == 0 {
            (vw, vh)
        } else {
            (request.width, request.height)
        };
        let pixels = u64::from(width) * u64::from(height);
        if width > r3d_render::photo::MAX_SIDE
            || height > r3d_render::photo::MAX_SIDE
            || pixels > r3d_render::photo::MAX_PIXELS
        {
            return Err(ApiError::from(
                Message::new(
                    "photo_too_large",
                    format!("a photo of {width} × {height} pixels is too large"),
                )
                .arg("width", width)
                .arg("height", height),
            ));
        }
        let subject = self.subject(g, &ws, environment)?;
        let job = PhotoJob::start(g.gpu.clone(), subject, settings, width, height)
            .map_err(|e| ApiError::new("internal", e.to_string()))?;
        let status = PhotoStatus::from(job.progress());
        *self.photo.lock().map_err(|_| poisoned())? = Some(job);
        Ok(status)
    }

    /// The project's photo scene (spec 35), for the scene panel; without
    /// one, a studio seen through the 3D view's lens.
    #[frb(sync)]
    pub fn photo_scene(&self) -> Result<SceneSettings, ApiError> {
        let ws = self.workspace()?;
        if let Some(s) = ws.session().project().photo() {
            let (light, environment) = match &s.light {
                r3d_core::PhotoLight::Studio => ("studio", String::new()),
                r3d_core::PhotoLight::Soft => ("soft", String::new()),
                r3d_core::PhotoLight::Dramatic => ("dramatic", String::new()),
                r3d_core::PhotoLight::Environment { name } => ("environment", name.clone()),
            };
            let [width, height] = s.size.unwrap_or([0, 0]);
            return Ok(SceneSettings {
                light: light.into(),
                environment,
                turn_deg: s.turn_deg,
                brightness: s.brightness,
                place_size_m: s.place_size_m,
                focal_mm: s.camera.focal_mm,
                width,
                height,
            });
        }
        drop(ws);
        let focal_mm = self
            .graphics()?
            .as_ref()
            .map_or(OrbitCamera::default(), |g| g.camera)
            .to_photo()
            .focal_mm;
        Ok(SceneSettings {
            light: "studio".into(),
            environment: String::new(),
            turn_deg: 0.0,
            brightness: 1.0,
            place_size_m: f64::from(r3d_render::photo::PLACE_SIZE_DEFAULT),
            focal_mm: focal_mm.round(),
            width: 0,
            height: 0,
        })
    }

    /// Open the photo scene: the 3D view looks through the photo's camera
    /// (the project's, else its own) and shows the photo as it will be,
    /// refining again at each change of `settings`, of the camera or of
    /// the view's size.
    #[frb(sync)]
    pub fn open_scene(&self, settings: SceneSettings) -> Result<(), ApiError> {
        settings.check()?;
        let saved = self
            .workspace()?
            .session()
            .project()
            .photo()
            .map(|s| s.camera);
        {
            let mut slot = self.graphics()?;
            let g = slot
                .as_mut()
                .ok_or_else(|| ApiError::new("no_view", "no view attached"))?;
            let before = g.camera;
            if let Some(camera) = saved {
                g.camera = OrbitCamera::from_photo(&camera);
            }
            g.camera.fov_y = settings.field_of_view();
            *self.scene.lock().map_err(|_| poisoned())? = Some(OpenScene { settings, before });
        }
        self.start_scene_photo()
    }

    /// Change the photo scene's settings.
    #[frb(sync)]
    pub fn set_scene(&self, settings: SceneSettings) -> Result<(), ApiError> {
        settings.check()?;
        let relit = {
            let mut scene = self.scene.lock().map_err(|_| poisoned())?;
            let Some(open) = scene.as_mut() else {
                return Err(ApiError::new("no_scene", "the photo scene is not open"));
            };
            let relit = open.settings.light != settings.light
                || open.settings.environment != settings.environment;
            open.settings = settings.clone();
            relit
        };
        if let Some(g) = self.graphics()?.as_mut() {
            g.camera.fov_y = settings.field_of_view();
        }
        // A new light makes a new scene; the rest follows the view.
        let live = self
            .photo
            .lock()
            .map_err(|_| poisoned())?
            .as_ref()
            .is_some_and(PhotoJob::is_live);
        if relit && live {
            self.start_scene_photo()?;
        }
        Ok(())
    }

    /// Close the photo scene: save it in the project (one step to undo)
    /// and give the 3D view its own camera back.
    #[frb(sync)]
    pub fn close_scene(&self) -> Result<(), ApiError> {
        let saved = self.save_scene();
        let open = self.scene.lock().map_err(|_| poisoned())?.take();
        {
            let mut photo = self.photo.lock().map_err(|_| poisoned())?;
            if photo.as_ref().is_some_and(PhotoJob::is_live) {
                photo.take();
            }
        }
        if let (Some(open), Some(g)) = (open, self.graphics()?.as_mut()) {
            g.camera = open.before;
        }
        saved
    }

    /// Save the open photo scene in the project when it changed.
    fn save_scene(&self) -> Result<(), ApiError> {
        let Some(settings) = self
            .scene
            .lock()
            .map_err(|_| poisoned())?
            .as_ref()
            .map(|s| s.settings.clone())
        else {
            return Ok(());
        };
        let camera = self
            .graphics()?
            .as_ref()
            .map_or(OrbitCamera::default(), |g| g.camera);
        let light = match settings.light.as_str() {
            "soft" => r3d_core::PhotoLight::Soft,
            "dramatic" => r3d_core::PhotoLight::Dramatic,
            "environment" => r3d_core::PhotoLight::Environment {
                name: settings.environment.clone(),
            },
            _ => r3d_core::PhotoLight::Studio,
        };
        let setup = r3d_core::PhotoSetup {
            light,
            turn_deg: settings.turn_deg,
            brightness: settings.brightness,
            place_size_m: settings.place_size_m,
            camera: r3d_core::PhotoCamera {
                focal_mm: settings.focal_mm,
                ..camera.to_photo()
            },
            size: (settings.width > 0 && settings.height > 0)
                .then_some([settings.width, settings.height]),
        };
        if self.workspace()?.session().project().photo() == Some(&setup) {
            return Ok(());
        }
        let step = serde_json::json!({ "type": "photo.set_scene", "scene": setup });
        self.run(step.to_string()).map(drop)
    }

    /// Start the photo scene's live photo, replacing any other photo.
    fn start_scene_photo(&self) -> Result<(), ApiError> {
        let Some(settings) = self
            .scene
            .lock()
            .map_err(|_| poisoned())?
            .as_ref()
            .map(|s| s.settings.clone())
        else {
            return Ok(());
        };
        self.photo.lock().map_err(|_| poisoned())?.take();
        let ws = self.workspace()?;
        let environment = (settings.light == "environment")
            .then(|| Self::environment(&ws, &settings.environment))
            .transpose()?;
        let lighting = Lighting::from_name(&settings.light).unwrap_or_default();
        let mut slot = self.graphics()?;
        let g = slot
            .as_mut()
            .ok_or_else(|| ApiError::new("no_view", "no view attached"))?;
        let look = settings.look(g.camera, garment_view_size(g)?);
        let subject = self.subject(g, &ws, environment)?;
        let preview = Settings {
            samples: SCENE_SAMPLES,
            ..Settings::new(Quality::Good, lighting)
        };
        let job = PhotoJob::live(g.gpu.clone(), subject, preview, look)
            .map_err(|e| ApiError::new("internal", e.to_string()))?;
        *self.photo.lock().map_err(|_| poisoned())? = Some(job);
        Ok(())
    }

    /// How the photo is coming along; `None` when the 3D view shows the
    /// live garment.
    #[frb(sync)]
    pub fn photo_status(&self) -> Result<Option<PhotoStatus>, ApiError> {
        let photo = self.photo.lock().map_err(|_| poisoned())?;
        Ok(photo.as_ref().map(|j| PhotoStatus::from(j.progress())))
    }

    /// Stop refining the photo; it keeps the samples taken so far.
    #[frb(sync)]
    pub fn stop_photo(&self) -> Result<(), ApiError> {
        if let Some(job) = self.photo.lock().map_err(|_| poisoned())?.as_ref() {
            job.stop();
        }
        Ok(())
    }

    /// Put the photo away: the 3D view shows the live garment again, or
    /// in the photo scene the scene's live photo.
    #[frb(sync)]
    pub fn close_photo(&self) -> Result<(), ApiError> {
        self.photo.lock().map_err(|_| poisoned())?.take();
        self.start_scene_photo()
    }

    /// Save the photo as it is now as a PNG file at `path` (anywhere the
    /// user chose).
    pub fn save_photo(&self, path: String) -> Result<(), ApiError> {
        let image = self
            .photo
            .lock()
            .map_err(|_| poisoned())?
            .as_ref()
            .and_then(PhotoJob::image)
            .ok_or_else(|| ApiError::new("no_photo", "there is no photo to save"))?;
        let gpu = self
            .graphics()?
            .as_ref()
            .map(|g| g.gpu.clone())
            .ok_or_else(|| ApiError::new("no_view", "no view attached"))?;
        let gpu_error = |e: r3d_render::RenderError| ApiError::new("gpu", e.to_string());
        let pixels = r3d_render::offscreen::read_pixels(&gpu, &image).map_err(gpu_error)?;
        let png = r3d_render::offscreen::encode_png(image.width(), image.height(), &pixels)
            .map_err(gpu_error)?;
        std::fs::write(&path, png).map_err(|e| {
            ApiError::from(
                Message::new("write_failed", format!("cannot write {path}: {e}"))
                    .arg("path", &path),
            )
        })
    }

    /// A click at pixel (`x`, `y`) of a view. Updates the shared selection
    /// and returns it (panel ids).
    #[frb(sync)]
    pub fn click(&self, view: u32, x: f64, y: f64, extend: bool) -> Result<Vec<String>, ApiError> {
        let frozen = self.frozen_board(view)?;
        let ws = self.workspace()?;
        let project = ws.session().project();
        let hidden = self.hidden_particles(project)?;
        let slot = self.graphics()?;
        let v = slot
            .as_ref()
            .and_then(|g| g.views.get(&view))
            .ok_or_else(|| ApiError::new("no_view", format!("unknown view {view}")))?;
        // The piece under the cursor, and its edge when close to one (or
        // the corner, on the board).
        let mut corner = None;
        let (panel, edge) = match (v.kind, frozen) {
            (ViewKind::Board, Some((board_view, w, h))) => {
                let scene = BoardScene::from_project(project, &[]);
                let p = board_view.to_board(x, y, w, h);
                corner = corner_at(project, p, CORNER_PICK_PX * board_view.mm_per_px);
                match (
                    corner,
                    scene.edge_at(p, EDGE_PICK_PX * board_view.mm_per_px),
                ) {
                    (Some((panel, _, _)), _) => (Some(panel), None),
                    (None, Some(e)) => (Some(e.panel), Some(e.id)),
                    (None, None) => (scene.panel_at(p), None),
                }
            }
            (ViewKind::Board, None) => (None, None),
            (ViewKind::Garment, _) => match self.cloth_hit(v, &slot, x, y, &hidden)? {
                Some(hit) => (
                    Some(hit.panel),
                    project.edge_near(
                        hit.panel,
                        project.from_shown(hit.panel, hit.at),
                        EDGE_PICK_MM,
                    ),
                ),
                None => (None, None),
            },
        };
        // On the board, a notch near the pointer comes before its edge, and
        // a construction line where nothing else is (or added to picks).
        let mut notch = None;
        let mut guide = None;
        if let (ViewKind::Board, Some((bv, w, h))) = (v.kind, frozen) {
            let p = bv.to_board(x, y, w, h);
            if corner.is_none() {
                notch = project
                    .notches()
                    .keys()
                    .filter_map(|n| Some((*n, project.notch_placement(*n)?.pos.distance(p))))
                    .filter(|(_, d)| *d <= CORNER_PICK_PX * bv.mm_per_px)
                    .min_by(|a, b| a.1.total_cmp(&b.1))
                    .map(|(n, _)| n);
            }
            if corner.is_none() && notch.is_none() && edge.is_none() && (panel.is_none() || extend)
            {
                guide = project
                    .guides()
                    .iter()
                    .map(|(id, g)| (*id, crate::snap::distance_to_line(p, g.a, g.b)))
                    .filter(|(_, d)| *d <= EDGE_PICK_PX * bv.mm_per_px)
                    .min_by(|a, b| a.1.total_cmp(&b.1))
                    .map(|(id, _)| id);
            }
        }
        let edge = if notch.is_some() { None } else { edge };
        let mut points = self.selected_points.lock().map_err(|_| poisoned())?;
        let mut edges = self.selected_edges.lock().map_err(|_| poisoned())?;
        let mut notches = self.selected_notches.lock().map_err(|_| poisoned())?;
        let mut guides = self.selected_guides.lock().map_err(|_| poisoned())?;
        /// Add `item`, or take it away if it is there.
        fn toggle<T: PartialEq>(list: &mut Vec<T>, item: T) {
            match list.iter().position(|x| *x == item) {
                Some(i) => {
                    list.remove(i);
                }
                None => list.push(item),
            }
        }
        let picked = corner.is_some() || notch.is_some() || edge.is_some() || guide.is_some();
        // ⇧- or ⌘/Ctrl-click adds a corner, an edge, a notch or a line to
        // what is picked (or takes it away); a plain click picks it alone.
        if !(extend && picked) {
            points.clear();
            edges.clear();
            notches.clear();
            guides.clear();
        }
        if let Some((_, point, _)) = corner {
            toggle(&mut points, point);
        } else if let Some(n) = notch {
            toggle(&mut notches, n);
        } else if let Some(e) = edge {
            toggle(&mut edges, e);
        } else if let Some(g) = guide {
            toggle(&mut guides, g);
        }
        let notch_panel = notch
            .and_then(|n| project.notch(n))
            .and_then(|n| project.edge(n.edge))
            .map(|e| e.panel);
        let panel = panel.or(notch_panel);
        let mut selected = self.selected()?;
        // Extending keeps the piece picked first.
        if !(extend && !selected.is_empty() && picked) {
            *selected = panel.into_iter().collect();
        }
        Ok(selected.iter().map(ToString::to_string).collect())
    }

    /// The corners picked on the board: one, or two to measure between.
    #[frb(sync)]
    pub fn selected_points(&self) -> Result<Vec<PickedPoint>, ApiError> {
        let ws = self.workspace()?;
        let project = ws.session().project();
        let mut points = self.selected_points.lock().map_err(|_| poisoned())?;
        points.retain(|p| project.point(*p).is_some());
        Ok(points
            .iter()
            .filter_map(|id| {
                let p = project.point(*id)?;
                Some(PickedPoint {
                    id: id.to_string(),
                    x_mm: p.pos.x,
                    y_mm: p.pos.y,
                })
            })
            .collect())
    }

    /// Pick the edge within `max_mm` of pattern point (`x_mm`, `y_mm`), as
    /// a click on it would (its piece selected). Returns the edge.
    #[frb(sync)]
    pub fn pick_edge_near(
        &self,
        x_mm: f64,
        y_mm: f64,
        max_mm: f64,
    ) -> Result<Option<String>, ApiError> {
        let at = r3d_geom::DVec2::new(x_mm, y_mm);
        let found = {
            let ws = self.workspace()?;
            let scene = BoardScene::from_project(ws.session().project(), &[]);
            scene.edge_at(at, max_mm).map(|e| (e.panel, e.id))
        };
        *self.selected()? = found.map(|(panel, _)| panel).into_iter().collect();
        *self.selected_edges.lock().map_err(|_| poisoned())? =
            found.map(|(_, e)| e).into_iter().collect();
        self.selected_points.lock().map_err(|_| poisoned())?.clear();
        Ok(found.map(|(_, e)| e.to_string()))
    }

    /// The piece under pattern point (`x_mm`, `y_mm`), if any, selected as
    /// a click would (the Button tool's two clicks).
    #[frb(sync)]
    pub fn pick_piece_at(&self, x_mm: f64, y_mm: f64) -> Result<Option<String>, ApiError> {
        let at = r3d_geom::DVec2::new(x_mm, y_mm);
        let found = {
            let ws = self.workspace()?;
            BoardScene::from_project(ws.session().project(), &[]).panel_at(at)
        };
        *self.selected()? = found.into_iter().collect();
        self.selected_edges.lock().map_err(|_| poisoned())?.clear();
        self.selected_points.lock().map_err(|_| poisoned())?.clear();
        Ok(found.map(|p| p.to_string()))
    }

    /// The board's pan and zoom, fixed from now on if it was fitting the
    /// pattern (so points keep their place while the pattern changes);
    /// `None` for a 3D view. On its way to an agent's pieces, it goes on.
    fn frozen_board(&self, view: u32) -> Result<Option<(BoardView, u32, u32)>, ApiError> {
        let shown = self
            .graphics()?
            .as_ref()
            .and_then(|g| g.views.get(&view))
            .filter(|v| v.kind == ViewKind::Board)
            .map(|v| (v.framing.shown(Instant::now()), v.width, v.height));
        let Some((board_view, w, h)) = shown else {
            return Ok(None);
        };
        if let Some(bv) = board_view {
            return Ok(Some((bv, w, h)));
        }
        let bounds = self
            .board_scene(self.workspace()?.session().project(), &[])
            .bounds();
        let bv = BoardView::fit(bounds, w, h);
        if let Some(v) = self
            .graphics()?
            .as_mut()
            .and_then(|g| g.views.get_mut(&view))
        {
            v.framing.hold(bv);
        }
        Ok(Some((bv, w, h)))
    }

    /// The pattern point (mm) under pixel (`x`, `y`) of a board.
    #[frb(sync)]
    pub fn to_pattern(&self, view: u32, x: f64, y: f64) -> Result<Option<Vec<f64>>, ApiError> {
        Ok(self
            .frozen_board(view)?
            .map(|(bv, w, h)| bv.to_board(x, y, w, h).to_array().to_vec()))
    }

    /// The pixel of a board showing pattern point (`x_mm`, `y_mm`).
    #[frb(sync)]
    pub fn to_view(&self, view: u32, x_mm: f64, y_mm: f64) -> Result<Option<Vec<f64>>, ApiError> {
        Ok(self.frozen_board(view)?.map(|(bv, w, h)| {
            bv.to_pixels(r3d_geom::DVec2::new(x_mm, y_mm), w, h)
                .to_array()
                .to_vec()
        }))
    }

    /// The editable edge within `max_mm` of pattern point `at`, and how far
    /// along it that point is (mm). Linked mirror copies follow their
    /// source, so their edges are left out.
    fn edge_spot(
        &self,
        at: r3d_geom::DVec2,
        max_mm: f64,
    ) -> Result<Option<(EdgeId, f64, f64)>, ApiError> {
        let ws = self.workspace()?;
        let project = ws.session().project();
        let scene = BoardScene::from_project(project, &[]);
        Ok(scene
            .edge_at(at, max_mm)
            .filter(|e| {
                project
                    .panel(e.panel)
                    .is_some_and(|p| p.mirror_of.is_none())
                    && !project.is_derived_edge(e.id)
            })
            .map(|e| {
                let length = project.edge_length(e.id).unwrap_or_default();
                (e.id, offset_along(&e.points, at), length)
            }))
    }

    /// The editable edge within `max_mm` of pattern point (`x_mm`, `y_mm`)
    /// and how far along it that point is: where a dart or a pleat clicked
    /// there goes. `None` off the edges.
    #[frb(sync)]
    pub fn edge_spot_near(
        &self,
        x_mm: f64,
        y_mm: f64,
        max_mm: f64,
    ) -> Result<Option<EdgeSpot>, ApiError> {
        Ok(self
            .edge_spot(r3d_geom::DVec2::new(x_mm, y_mm), max_mm)?
            .map(|(edge, offset_mm, length_mm)| EdgeSpot {
                edge: edge.to_string(),
                offset_mm,
                length_mm,
            }))
    }

    /// Where a seam side picked at pattern point (`x_mm`, `y_mm`) would
    /// start or end: on the outline edge or internal line within `max_mm`,
    /// or, given `along` (`edge:N` or `line:N`, the track being dragged
    /// along), anywhere along it; snapped within `max_mm` to the track's
    /// ends, notches and the ends of the seams already on it. `None` off
    /// the tracks.
    #[frb(sync)]
    pub fn sew_spot_near(
        &self,
        x_mm: f64,
        y_mm: f64,
        max_mm: f64,
        along: Option<String>,
    ) -> Result<Option<SewSpot>, ApiError> {
        let ws = self.workspace()?;
        let project = ws.session().project();
        let at = r3d_geom::DVec2::new(x_mm, y_mm);
        let spot = match along {
            Some(track) => crate::sew::spot_on(project, parse_track(&track)?, at, max_mm),
            None => crate::sew::spot_near(project, at, max_mm),
        };
        Ok(spot.map(|s| SewSpot {
            track: match s.track {
                Track::Edge(e) => e.to_string(),
                Track::Line(l) => l.to_string(),
            },
            panel: s.panel.to_string(),
            offset_mm: s.offset,
            length_mm: s.length,
            x_mm: s.at.x,
            y_mm: s.at.y,
        }))
    }

    /// Edges of one piece in their order around it (a run picked in any
    /// order with the Sew tool, sewn as one side).
    #[frb(sync)]
    pub fn sew_chain(&self, edges: Vec<String>) -> Result<Vec<String>, ApiError> {
        let ids = edges
            .iter()
            .map(|e| {
                e.parse::<EdgeId>()
                    .map_err(|_| ApiError::new("bad_id", format!("not an edge: {e}")))
            })
            .collect::<Result<Vec<_>, _>>()?;
        let ws = self.workspace()?;
        Ok(crate::sew::chain_order(ws.session().project(), &ids)
            .iter()
            .map(ToString::to_string)
            .collect())
    }

    /// Where a seam side (as `seam.add` takes it, JSON) runs on the board,
    /// as `[x0, y0, x1, y1, …]` (mm); empty when it names something
    /// missing.
    #[frb(sync)]
    pub fn sew_side_points(&self, side_json: String) -> Result<Vec<f64>, ApiError> {
        let side: SeamSide = serde_json::from_str(&side_json)
            .map_err(|e| ApiError::new("bad_side", e.to_string()))?;
        let ws = self.workspace()?;
        Ok(ws
            .session()
            .project()
            .side_polyline(&side)
            .unwrap_or_default()
            .iter()
            .flat_map(|p| [p.x, p.y])
            .collect())
    }

    /// The corner within `max_mm` of pattern point (`x_mm`, `y_mm`), or
    /// else the edge, without changing what is picked (the Dimension tool
    /// measures them). `None` off both.
    #[frb(sync)]
    pub fn corner_or_edge_near(
        &self,
        x_mm: f64,
        y_mm: f64,
        max_mm: f64,
    ) -> Result<Option<BoardPick>, ApiError> {
        let ws = self.workspace()?;
        let project = ws.session().project();
        let at = r3d_geom::DVec2::new(x_mm, y_mm);
        if let Some((panel, point, pos)) = corner_at(project, at, max_mm) {
            return Ok(Some(BoardPick {
                id: point.to_string(),
                panel: panel.to_string(),
                points: vec![pos.x, pos.y],
            }));
        }
        let scene = BoardScene::from_project(project, &[]);
        Ok(scene.edge_at(at, max_mm).map(|e| BoardPick {
            id: e.id.to_string(),
            panel: e.panel.to_string(),
            points: e.points.iter().flat_map(|p| [p.x, p.y]).collect(),
        }))
    }

    /// Run a step and return the first ID it created.
    fn run_created(&self, step: serde_json::Value) -> Result<Option<String>, ApiError> {
        let out: serde_json::Value = serde_json::from_str(&self.run(step.to_string())?)
            .map_err(|e| ApiError::new("internal", e.to_string()))?;
        Ok(out["created"][0].as_str().map(str::to_owned))
    }

    /// Add a notch on the edge within `max_mm` of pattern point (`x_mm`,
    /// `y_mm`), where that point is along it (`notch.add`). Returns the
    /// notch, or `None` off the edges (and on linked mirror copies, which
    /// follow their source).
    #[frb(sync)]
    pub fn add_notch_near(
        &self,
        x_mm: f64,
        y_mm: f64,
        max_mm: f64,
    ) -> Result<Option<String>, ApiError> {
        let Some((edge, offset, _)) = self.edge_spot(r3d_geom::DVec2::new(x_mm, y_mm), max_mm)?
        else {
            return Ok(None);
        };
        self.run_created(
            serde_json::json!({ "type": "notch.add", "edge": edge, "offset_mm": offset }),
        )
    }

    /// Insert a point on the edge within `max_mm` of pattern point
    /// (`x_mm`, `y_mm`), where that point is along it (`edge.split`; the
    /// curve keeps its shape). Returns the new point, or `None` off the
    /// edges or within `max_mm` of an edge's ends.
    #[frb(sync)]
    pub fn add_point_near(
        &self,
        x_mm: f64,
        y_mm: f64,
        max_mm: f64,
    ) -> Result<Option<String>, ApiError> {
        let Some((edge, offset, length)) =
            self.edge_spot(r3d_geom::DVec2::new(x_mm, y_mm), max_mm)?
        else {
            return Ok(None);
        };
        if offset < max_mm || offset > length - max_mm {
            return Ok(None);
        }
        self.run_created(serde_json::json!({ "type": "edge.split", "edge": edge, "at_mm": offset }))
    }

    /// Start drawing a line at (`x`, `y`) of a view: on the 3D garment,
    /// or on a piece of the board. Returns whether the pointer is on a
    /// piece.
    #[frb(sync)]
    pub fn stroke_start(&self, view: u32, x: f64, y: f64) -> Result<bool, ApiError> {
        let hit = self.stroke_hit(view, x, y)?;
        let started = hit.is_some();
        *self.stroke.lock().map_err(|_| poisoned())? = hit.map(|(panel, at)| (panel, vec![at]));
        Ok(started)
    }

    /// Continue the line to (`x`, `y`): points on other pieces, or off the
    /// cloth, are skipped.
    #[frb(sync)]
    pub fn stroke_to(&self, view: u32, x: f64, y: f64) -> Result<(), ApiError> {
        match self.stroke_hit(view, x, y)? {
            Some((panel, at)) => self.extend_stroke(panel, at),
            None => Ok(()),
        }
    }

    fn extend_stroke(&self, panel: PanelId, at: r3d_geom::DVec2) -> Result<(), ApiError> {
        let mut stroke = self.stroke.lock().map_err(|_| poisoned())?;
        if let Some((started_on, points)) = stroke.as_mut()
            && panel == *started_on
            && points
                .last()
                .is_none_or(|p| p.distance(at) >= STROKE_STEP_MM)
        {
            points.push(at);
        }
        Ok(())
    }

    /// The piece under (`x`, `y`) of a view and the point there on its
    /// pattern, in the shown size (mm): through the draped cloth in 3D,
    /// straight under the pointer on the board.
    fn stroke_hit(
        &self,
        view: u32,
        x: f64,
        y: f64,
    ) -> Result<Option<(PanelId, r3d_geom::DVec2)>, ApiError> {
        if let Some((board_view, w, h)) = self.frozen_board(view)? {
            let at = board_view.to_board(x, y, w, h);
            let ws = self.workspace()?;
            let panel = BoardScene::from_project(ws.session().project(), &[]).panel_at(at);
            return Ok(panel.map(|panel| (panel, at)));
        }
        let hidden = self.hidden_particles(self.workspace()?.session().project())?;
        let slot = self.graphics()?;
        let Some(v) = slot.as_ref().and_then(|g| g.views.get(&view)) else {
            return Ok(None);
        };
        Ok(self
            .cloth_hit(v, &slot, x, y, &hidden)?
            .map(|hit| (hit.panel, hit.at)))
    }

    /// Finish the line: it becomes an internal line on the pattern
    /// (`internal_line.add`; a style line, a pocket placement…), on the
    /// source piece when drawn on a linked mirror copy. Returns the new
    /// line's id, or `None` when the stroke was too short.
    #[frb(sync)]
    pub fn stroke_end(&self) -> Result<Option<String>, ApiError> {
        let Some((panel, mut points)) = self.stroke.lock().map_err(|_| poisoned())?.take() else {
            return Ok(None);
        };
        // On a linked mirror copy, the line goes on its source (the copy
        // follows): copy = reflect(source) + offset.
        let link = {
            let ws = self.workspace()?;
            let project = ws.session().project();
            // Drawn on the shown size; the pattern is in the base size.
            for p in &mut points {
                *p = project.from_shown(panel, *p);
            }
            project.panel(panel).and_then(|p| p.mirror_of.clone())
        };
        let panel = match link {
            Some(link) => {
                if let Some(m) = r3d_geom::Mirror::new(link.origin, link.dir) {
                    for p in &mut points {
                        *p = m.apply(*p - link.offset);
                    }
                }
                link.source
            }
            None => panel,
        };
        let (Some(start), true) = (points.first(), points.len() >= 2) else {
            return Ok(None);
        };
        let segments: Vec<_> = points[1..]
            .iter()
            .map(|p| serde_json::json!({ "kind": "line", "to": [p.x, p.y] }))
            .collect();
        let step = serde_json::json!({
            "type": "internal_line.add", "panel": panel,
            "start": [start.x, start.y], "segments": segments,
        });
        let out: serde_json::Value = serde_json::from_str(&self.run(step.to_string())?)
            .map_err(|e| ApiError::new("internal", e.to_string()))?;
        Ok(out["created"][0].as_str().map(str::to_owned))
    }

    /// The edge picked within the selection (by a click near a border, in
    /// either view), if any.
    #[frb(sync)]
    pub fn selected_edge(&self) -> Result<Option<String>, ApiError> {
        Ok(self
            .selected_edges
            .lock()
            .map_err(|_| poisoned())?
            .first()
            .map(|e| e.to_string()))
    }

    /// Every edge picked (one, or two picked with ⇧).
    #[frb(sync)]
    pub fn selected_edges(&self) -> Result<Vec<String>, ApiError> {
        Ok(self
            .selected_edges
            .lock()
            .map_err(|_| poisoned())?
            .iter()
            .map(ToString::to_string)
            .collect())
    }

    /// The construction lines picked on the board.
    #[frb(sync)]
    pub fn selected_guides(&self) -> Result<Vec<String>, ApiError> {
        Ok(self
            .selected_guides
            .lock()
            .map_err(|_| poisoned())?
            .iter()
            .map(ToString::to_string)
            .collect())
    }

    /// The notches picked on the board, each with where it is (mm).
    #[frb(sync)]
    pub fn selected_notches(&self) -> Result<Vec<PickedPoint>, ApiError> {
        let ws = self.workspace()?;
        let project = ws.session().project();
        Ok(self
            .selected_notches
            .lock()
            .map_err(|_| poisoned())?
            .iter()
            .filter_map(|id| {
                let at = project.notch_placement(*id)?.pos;
                Some(PickedPoint {
                    id: id.to_string(),
                    x_mm: at.x,
                    y_mm: at.y,
                })
            })
            .collect())
    }

    /// Where a pointer at pattern point (`x_mm`, `y_mm`) lands within
    /// `max_mm`: on a corner or one of `aim.points`, an edge's middle,
    /// where lines cross, level or upright with one of `aim.align` (or
    /// two), square or parallel to one of `aim.refs` from `aim.from`, on
    /// an edge, a construction line or a symmetry axis.
    #[frb(sync)]
    pub fn snap(&self, x_mm: f64, y_mm: f64, max_mm: f64, aim: SnapAim) -> Result<Snap, ApiError> {
        let ws = self.workspace()?;
        let pts = |v: &[f64]| -> Vec<r3d_geom::DVec2> {
            v.chunks_exact(2)
                .map(|c| r3d_geom::DVec2::new(c[0], c[1]))
                .collect()
        };
        let (points, align) = (pts(&aim.points), pts(&aim.align));
        let refs: Vec<(r3d_geom::DVec2, r3d_geom::DVec2)> = aim
            .refs
            .chunks_exact(4)
            .map(|c| {
                (
                    r3d_geom::DVec2::new(c[0], c[1]),
                    r3d_geom::DVec2::new(c[2], c[3]),
                )
            })
            .collect();
        let from = aim.from.as_deref().and_then(|f| pts(f).first().copied());
        let at = r3d_geom::DVec2::new(x_mm, y_mm);
        let aim = crate::snap::Aim {
            points: &points,
            align: &align,
            from,
            refs: &refs,
            skip: None,
        };
        Ok(Snap::from(crate::snap::land(
            ws.session().project(),
            at,
            max_mm,
            &aim,
        )))
    }

    /// Where the corner being dragged on the board last landed, if it
    /// snapped to something.
    #[frb(sync)]
    pub fn drag_snap(&self) -> Result<Option<Snap>, ApiError> {
        Ok(self.drag_snap.lock().map_err(|_| poisoned())?.clone())
    }

    /// Where the ray through pixel (`x`, `y`) of a 3D view first meets the
    /// cloth: the panel and the point on its pattern (mm), interpolated in
    /// the hit triangle (Möller & Trumbore 1997).
    fn cloth_hit(
        &self,
        v: &View,
        graphics: &Option<Graphics>,
        x: f64,
        y: f64,
        hidden: &[Range<usize>],
    ) -> Result<Option<ClothHit>, ApiError> {
        let Some(g) = graphics.as_ref() else {
            return Ok(None);
        };
        let positions = self
            .sim
            .lock()
            .map_err(|_| poisoned())?
            .as_ref()
            .map(|t| t.latest().positions)
            .unwrap_or_default();
        let (origin, dir) = g.camera.ray(x as f32, y as f32, v.width, v.height);
        let cloth = self.cloth.lock().map_err(|_| poisoned())?;
        let Some(drape) = cloth.as_ref() else {
            return Ok(None);
        };
        let mut best: Option<(f32, ClothHit)> = None;
        for piece in drape
            .pieces
            .iter()
            .filter(|p| !hidden.contains(&p.particles))
        {
            for t in piece.indices.as_chunks::<3>().0 {
                let idx = t.map(|i| piece.particles.start + i as usize);
                let (Some(a), Some(b), Some(c)) = (
                    positions.get(idx[0]),
                    positions.get(idx[1]),
                    positions.get(idx[2]),
                ) else {
                    continue;
                };
                let Some((dist, u, w)) = ray_triangle(origin, dir, *a, *b, *c) else {
                    continue;
                };
                if best.as_ref().is_some_and(|(d, _)| *d <= dist) {
                    continue;
                }
                let rest = |i: usize| {
                    drape
                        .scene
                        .particles
                        .get(i)
                        .map(|p| p.rest)
                        .unwrap_or_default()
                };
                let at = rest(idx[0]) * (1.0 - u - w) + rest(idx[1]) * u + rest(idx[2]) * w;
                best = Some((
                    dist,
                    ClothHit {
                        point: *a * (1.0 - u - w) + *b * u + *c * w,
                        panel: piece.panel,
                        at: r3d_geom::DVec2::new(f64::from(at.x), f64::from(at.y)) * 1000.0,
                    },
                ));
            }
        }
        Ok(best.map(|(_, hit)| hit))
    }

    /// The cloth particle under pixel (`x`, `y`) of a 3D view: the front
    /// one within `PICK_PX` pixels, of the shown garments.
    fn pick_cloth(
        &self,
        v: &View,
        graphics: &Option<Graphics>,
        x: f64,
        y: f64,
        hidden: &[Range<usize>],
        only: &dyn Fn(usize) -> bool,
    ) -> Result<Option<Hit>, ApiError> {
        let Some(g) = graphics.as_ref() else {
            return Ok(None);
        };
        let positions = self
            .sim
            .lock()
            .map_err(|_| poisoned())?
            .as_ref()
            .map(|t| t.latest().positions)
            .unwrap_or_default();
        let cursor = glam::Vec2::new(x as f32, y as f32);
        let best = positions
            .iter()
            .enumerate()
            .filter(|(i, _)| only(*i) && !hidden.iter().any(|r| r.contains(i)))
            .filter_map(|(i, p)| {
                let (pixel, depth) = g.camera.project(*p, v.width, v.height)?;
                (pixel.distance(cursor) < PICK_PX).then_some((i, *p, depth))
            })
            .min_by(|a, b| a.2.total_cmp(&b.2));
        let Some((particle, position, _)) = best else {
            return Ok(None);
        };
        let panel = self
            .cloth
            .lock()
            .map_err(|_| poisoned())?
            .iter()
            .flat_map(|d| &d.pieces)
            .find(|piece| piece.particles.contains(&particle))
            .map(|piece| piece.panel);
        Ok(Some(Hit {
            particle,
            position,
            panel,
        }))
    }

    /// Pointer down at (`x`, `y`): in the 3D view, on the cloth, get ready
    /// to drag it. With `Adjust` (⇧ held) the drag changes the pattern at
    /// the contour edge under the cursor: an open edge (a hem) is
    /// lengthened, a seam is taken in or let out (at the nearer end when
    /// grabbed near one). With `Move` (⌘ held) it moves the piece around
    /// the body (its placement). Otherwise the drag pulls the cloth. Returns
    /// whether there is something to drag (then moves should call `pull`);
    /// otherwise drags orbit as usual.
    #[frb(sync)]
    pub fn press(&self, view: u32, x: f64, y: f64, gesture: Gesture) -> Result<bool, ApiError> {
        let adjust = gesture == Gesture::Adjust;
        let hidden = self.hidden_particles(self.workspace()?.session().project())?;
        // Particles on contour edges, and what dragging them adjusts.
        let mut open: HashMap<usize, Adjust> = HashMap::new();
        if adjust {
            let ws = self.workspace()?;
            let project = ws.session().project();
            let cloth = self.cloth.lock().map_err(|_| poisoned())?;
            for (e, particles) in cloth.iter().flat_map(|d| &d.edges) {
                let n = particles.len().max(2) - 1;
                for (k, i) in particles.iter().enumerate() {
                    let tool = match project.seam_of(*e) {
                        None => Adjust::Length(*e),
                        Some(seam) => {
                            let t = k as f32 / n as f32;
                            let edge = project.edge(*e);
                            let at = match edge {
                                Some(edge) if t < SEAM_END => Some(edge.start),
                                Some(edge) if t > 1.0 - SEAM_END => Some(edge.end),
                                _ => None,
                            };
                            Adjust::Fit(seam, at)
                        }
                    };
                    open.insert(*i, tool);
                }
            }
        }
        let slot = self.graphics()?;
        let Some(v) = slot.as_ref().and_then(|g| g.views.get(&view)) else {
            return Ok(false);
        };
        if v.kind == ViewKind::Board {
            // ⇧ and ⌘/Ctrl add to the selection on the board: nothing is
            // held.
            if gesture != Gesture::Pull {
                return Ok(false);
            }
            drop(slot);
            return self.press_board(view, x, y);
        }
        let only = |i: usize| !adjust || open.contains_key(&i);
        let Some(hit) = self.pick_cloth(v, &slot, x, y, &hidden, &only)? else {
            return Ok(false);
        };
        drop(slot);
        if gesture == Gesture::Move {
            let placement = hit.panel.and_then(|panel| {
                let ws = self.workspace().ok()?;
                let place = ws.session().project().panel(panel)?.placement?;
                Some((panel, place))
            });
            let Some((panel, from)) = placement else {
                return Ok(false);
            };
            *self.selected()? = vec![panel];
            let running = self.simulation_status()?.running;
            *self.held.lock().map_err(|_| poisoned())? = Some(Held {
                particle: hit.particle,
                anchor: hit.position,
                tool: Tool::Move {
                    panel,
                    from,
                    running,
                },
            });
            return Ok(true);
        }
        let tool = match open.get(&hit.particle) {
            Some(adjust) => {
                // Show the panel being changed in both views.
                *self.selected()? = hit.panel.into_iter().collect();
                match *adjust {
                    Adjust::Length(edge) => Tool::Length { edge, applied: 0.0 },
                    Adjust::Fit(seam, at) => Tool::Fit {
                        seam,
                        at,
                        applied: 0.0,
                    },
                }
            }
            None => Tool::Pull { pulling: false },
        };
        *self.held.lock().map_err(|_| poisoned())? = Some(Held {
            particle: hit.particle,
            anchor: hit.position,
            tool,
        });
        Ok(true)
    }

    /// Pointer moved to (`x`, `y`) after `press`: pull the cloth there (on
    /// the plane facing the camera through the grabbed point; the
    /// simulation runs while it is held); with the Length tool, move the
    /// edge by the vertical distance dragged (down = longer); with the Fit
    /// tool, take the seam in by twice the distance dragged towards the
    /// body (away lets it out). Returns the change so far (mm) for the
    /// pattern tools.
    #[frb(sync)]
    pub fn pull(&self, view: u32, x: f64, y: f64) -> Result<Option<PatternChange>, ApiError> {
        let Some(held) = *self.held.lock().map_err(|_| poisoned())? else {
            return Ok(None);
        };
        if let Tool::Corner { .. } | Tool::Edge { .. } | Tool::Piece { .. } = held.tool {
            return self.pull_board(view, held.tool, x, y);
        }
        if let Tool::Gizmo { .. } = held.tool {
            self.pull_gizmo(view, held.tool, x, y)?;
            return Ok(None);
        }
        let anchor = held.anchor;
        let slot = self.graphics()?;
        let (Some(g), Some(v)) = (
            slot.as_ref(),
            slot.as_ref().and_then(|g| g.views.get(&view)),
        ) else {
            return Ok(None);
        };
        let (origin, dir) = g.camera.ray(x as f32, y as f32, v.width, v.height);
        let normal = g.camera.forward();
        let facing = dir.dot(normal);
        if facing.abs() < 1e-6 {
            return Ok(None);
        }
        let target = origin + dir * ((anchor - origin).dot(normal) / facing);
        drop(slot);
        let tool = match held.tool {
            Tool::Pull { pulling } => {
                if !pulling {
                    self.own_drape()?;
                }
                if let Some(thread) = self.sim()?.as_ref() {
                    if !pulling {
                        thread.grab(held.particle);
                    }
                    thread.grab_to(target);
                }
                Tool::Pull { pulling: true }
            }
            Tool::Length { edge, applied } => {
                let total = (f64::from(anchor.y - target.y) * 1000.0).round();
                let step = serde_json::json!({ "type": "edge.lengthen", "edge": edge });
                Tool::Length {
                    edge,
                    applied: self.adjust_by(step, applied, total),
                }
            }
            Tool::Fit { seam, at, applied } => {
                // Towards the body's vertical axis takes in.
                let radius = |p: glam::Vec3| glam::Vec2::new(p.x, p.z).length();
                let total = (f64::from(radius(anchor) - radius(target)) * 2000.0).round();
                let mut step = serde_json::json!({ "type": "seam.take_in", "seam": seam });
                if let Some(at) = at {
                    step["at"] = serde_json::json!(at);
                }
                Tool::Fit {
                    seam,
                    at,
                    applied: self.adjust_by(step, applied, total),
                }
            }
            // Board tools and the gizmo are handled above.
            Tool::Corner { .. } | Tool::Edge { .. } | Tool::Piece { .. } | Tool::Gizmo { .. } => {
                held.tool
            }
            Tool::Move { panel, from, .. } => {
                // Around the vertical axis by the angle swept, up or down
                // by the height dragged; the pieces start again there.
                let angle = |p: glam::Vec3| p.x.atan2(p.z).to_degrees();
                let swept = f64::from(angle(target) - angle(anchor));
                let step = serde_json::json!({
                    "type": "panel.place",
                    "panel": panel,
                    "around": from.around,
                    "angle_deg": (from.angle_deg + swept).round(),
                    "top_cm": (from.top_cm + f64::from(target.y - anchor.y) * 100.0).round().max(1.0),
                    "offset_mm": from.offset_mm,
                    "centre_x_mm": from.centre_x_mm,
                });
                self.run_dragging(step.to_string())?;
                self.rebuild(false)?;
                held.tool
            }
        };
        if let Some(h) = self.held.lock().map_err(|_| poisoned())?.as_mut() {
            h.tool = tool;
        }
        let change = |kind: &str, mm: f64| PatternChange {
            kind: kind.into(),
            mm,
        };
        Ok(match tool {
            Tool::Length { applied, .. } => Some(change("length", applied)),
            Tool::Fit { applied, .. } => Some(change("fit", applied)),
            Tool::Pull { .. }
            | Tool::Move { .. }
            | Tool::Corner { .. }
            | Tool::Edge { .. }
            | Tool::Piece { .. }
            | Tool::Gizmo { .. } => None,
        })
    }

    /// A press at pixel (`x`, `y`) of a board: hold the corner, else the
    /// edge, else the whole piece under the pointer, to drag it, and
    /// select its piece. The corners and edges of a linked mirror copy
    /// follow its source and are not held (the copy itself moves).
    /// The board stops fitting the pattern while it changes under the
    /// pointer (as shown, so the press lands where a click would).
    fn press_board(&self, view: u32, x: f64, y: f64) -> Result<bool, ApiError> {
        let Some((bv, width, height)) = self.frozen_board(view)? else {
            return Ok(false);
        };
        let ws = self.workspace()?;
        let project = ws.session().project();
        let scene = BoardScene::from_project(project, &[]);
        let at = bv.to_board(x, y, width, height);
        let editable = |panel: PanelId| project.panel(panel).is_some_and(|p| p.mirror_of.is_none());
        let corner = corner_at(project, at, CORNER_PICK_PX * bv.mm_per_px)
            .filter(|(panel, point, _)| editable(*panel) && !project.is_derived_point(*point));
        let (panel, edge, tool) = match corner {
            Some((panel, point, from)) => (
                panel,
                None,
                Tool::Corner {
                    point,
                    from,
                    grab: at,
                },
            ),
            None => match scene
                .edge_at(at, EDGE_PICK_PX * bv.mm_per_px)
                .filter(|e| editable(e.panel) && !project.is_derived_edge(e.id))
            {
                Some(e) => (
                    e.panel,
                    Some(e.id),
                    Tool::Edge {
                        edge: e.id,
                        grab: at,
                        applied: r3d_geom::DVec2::ZERO,
                    },
                ),
                // Inside a piece: the whole piece (a linked copy too).
                None => match scene.panel_at(at) {
                    Some(panel) => (
                        panel,
                        None,
                        Tool::Piece {
                            panel,
                            grab: at,
                            applied: r3d_geom::DVec2::ZERO,
                        },
                    ),
                    None => return Ok(false),
                },
            },
        };
        drop(ws);
        *self.selected()? = vec![panel];
        *self.selected_edges.lock().map_err(|_| poisoned())? = edge.into_iter().collect();
        *self.held.lock().map_err(|_| poisoned())? = Some(Held {
            particle: 0,
            anchor: glam::Vec3::ZERO,
            tool,
        });
        Ok(true)
    }

    /// Pointer moved to (`x`, `y`) on the board while holding a corner or
    /// an edge: move it by the distance dragged, in whole mm (one undo
    /// step for the whole drag). Returns the distance moved so far.
    fn pull_board(
        &self,
        view: u32,
        tool: Tool,
        x: f64,
        y: f64,
    ) -> Result<Option<PatternChange>, ApiError> {
        let Some(at) = self
            .graphics()?
            .as_ref()
            .and_then(|g| g.views.get(&view))
            .and_then(|v| {
                let shown = v.framing.shown(Instant::now())?;
                Some(shown.to_board(x, y, v.width, v.height))
            })
        else {
            return Ok(None);
        };
        let (step, next, moved) = match tool {
            Tool::Corner { point, from, grab } => {
                let landing = self.corner_landing(view, point, from + (at - grab))?;
                // Whole millimetres, unless it landed on something.
                let to = match &landing {
                    Some(l) => l.at,
                    None => from + (at - grab).round(),
                };
                *self.drag_snap.lock().map_err(|_| poisoned())? = landing.map(Snap::from);
                let d = to - from;
                let step = serde_json::json!({
                    "type": "point.move", "point": point, "to": [to.x, to.y],
                });
                (step, tool, d)
            }
            Tool::Edge {
                edge,
                grab,
                applied,
            } => {
                let d = (at - grab).round();
                let by = d - applied;
                let step = serde_json::json!({
                    "type": "edge.move", "edge": edge, "by": [by.x, by.y],
                });
                (
                    step,
                    Tool::Edge {
                        edge,
                        grab,
                        applied: d,
                    },
                    d,
                )
            }
            Tool::Piece {
                panel,
                grab,
                applied,
            } => {
                let d = (at - grab).round();
                let by = d - applied;
                let step = serde_json::json!({
                    "type": "panel.translate", "panel": panel, "delta": [by.x, by.y],
                });
                (
                    step,
                    Tool::Piece {
                        panel,
                        grab,
                        applied: d,
                    },
                    d,
                )
            }
            _ => return Ok(None),
        };
        // A move the pattern refuses leaves the hold where it was.
        let moved_ok = self.run_dragging(step.to_string()).is_ok();
        if let (true, Some(h)) = (moved_ok, self.held.lock().map_err(|_| poisoned())?.as_mut()) {
            h.tool = next;
        }
        Ok(Some(PatternChange {
            kind: "move".into(),
            mm: moved.length(),
        }))
    }

    /// Where a corner dragged to `to` lands, if it snaps: on another
    /// corner, an edge, a construction line, an axis, or level with its
    /// two neighbours along the outline.
    fn corner_landing(
        &self,
        view: u32,
        point: PointId,
        to: r3d_geom::DVec2,
    ) -> Result<Option<crate::snap::Landing>, ApiError> {
        let max_mm = self
            .graphics()?
            .as_ref()
            .and_then(|g| g.views.get(&view))
            .and_then(|v| v.framing.shown(Instant::now()))
            .map_or(0.0, |bv| SNAP_PX * bv.mm_per_px);
        let ws = self.workspace()?;
        let project = ws.session().project();
        let neighbours: Vec<r3d_geom::DVec2> = project
            .edges()
            .values()
            .filter_map(|e| {
                let other = if e.start == point {
                    e.end
                } else if e.end == point {
                    e.start
                } else {
                    return None;
                };
                project.point(other).map(|p| p.pos)
            })
            .collect();
        let aim = crate::snap::Aim {
            align: &neighbours,
            skip: Some(point),
            ..Default::default()
        };
        let l = crate::snap::land(project, to, max_mm, &aim);
        Ok((l.kind != "free").then_some(l))
    }

    /// Run `step` with `"mm"` = `total - applied` and return the new total
    /// applied. Past a limit (a hem crossing the waist) the pattern simply
    /// stops following.
    fn adjust_by(&self, mut step: serde_json::Value, applied: f64, total: f64) -> f64 {
        if total == applied {
            return applied;
        }
        step["mm"] = serde_json::json!(total - applied);
        if self.run_dragging(step.to_string()).is_ok() {
            total
        } else {
            applied
        }
    }

    /// ⌥-click at (`x`, `y`) in the 3D view: pin the cloth there, where it
    /// is now (a `pin.add` command, so it is saved and undoable; the running
    /// simulation follows). Returns the new pin's id, or `None` when there
    /// is no cloth under the cursor.
    #[frb(sync)]
    pub fn pin_at(&self, view: u32, x: f64, y: f64) -> Result<Option<String>, ApiError> {
        let hidden = self.hidden_particles(self.workspace()?.session().project())?;
        let slot = self.graphics()?;
        let Some(v) = slot.as_ref().and_then(|g| g.views.get(&view)) else {
            return Ok(None);
        };
        let Some(hit) = self.pick_cloth(v, &slot, x, y, &hidden, &|_| true)? else {
            return Ok(None);
        };
        drop(slot);
        let Some(panel) = hit.panel else {
            return Ok(None);
        };
        let at = self
            .cloth
            .lock()
            .map_err(|_| poisoned())?
            .as_ref()
            .and_then(|d| d.scene.particles.get(hit.particle))
            .map(|p| p.rest)
            .unwrap_or_default();
        let at = self.workspace()?.session().project().from_shown(
            panel,
            r3d_geom::DVec2::new(f64::from(at.x), f64::from(at.y)) * 1000.0,
        );
        let p = hit.position;
        let step = serde_json::json!({
            "type": "pin.add",
            "panel": panel,
            "at": [at.x, at.y],
            "position": [p.x, p.y, p.z],
        });
        let out: serde_json::Value = serde_json::from_str(&self.run(step.to_string())?)
            .map_err(|e| ApiError::new("internal", e.to_string()))?;
        Ok(out["created"][0].as_str().map(str::to_owned))
    }

    /// Remove a pin (`pin.remove`); the cloth there moves again.
    #[frb(sync)]
    pub fn unpin(&self, pin: String) -> Result<(), ApiError> {
        let step = serde_json::json!({ "type": "pin.remove", "pin": pin });
        self.run(step.to_string())?;
        Ok(())
    }

    /// Pointer up: let go of the cloth, and end the gesture's undo step
    /// (a drag is one step, the next one another).
    #[frb(sync)]
    pub fn release(&self) -> Result<(), ApiError> {
        {
            // The drag's moves are saved now.
            let mut ws = self.workspace()?;
            ws.seal_history();
            if ws.session().is_dirty() {
                ws.save().map_err(err)?;
            }
        }
        *self.drag_snap.lock().map_err(|_| poisoned())? = None;
        let held = self.held.lock().map_err(|_| poisoned())?.take();
        let was_pulling = held.is_some_and(|h| matches!(h.tool, Tool::Pull { pulling: true }));
        // A moved piece drapes again if the drape was running.
        if held.is_some_and(|h| matches!(h.tool, Tool::Move { running: true, .. })) {
            self.run_simulation(true)?;
        }
        // (No let-chain: the bridge macro parses this function as Rust 2021.)
        if was_pulling {
            if let Some(thread) = self.sim()?.as_ref() {
                thread.release();
            }
        }
        Ok(())
    }

    /// A drag of (`dx`, `dy`) pixels: orbit the 3D camera, pan the board.
    #[frb(sync)]
    pub fn drag(&self, view: u32, dx: f64, dy: f64) -> Result<(), ApiError> {
        // Fixes the board's view first (the pattern is only read then).
        let board = self.frozen_board(view)?;
        let mut slot = self.graphics()?;
        let Some(g) = slot.as_mut() else {
            return Ok(());
        };
        let Some(v) = g.views.get_mut(&view) else {
            return Ok(());
        };
        match (v.kind, board) {
            (ViewKind::Garment, _) => g.camera.orbit(dx as f32, dy as f32),
            (ViewKind::Board, Some((mut bv, ..))) => {
                bv.center -= r3d_geom::DVec2::new(dx, -dy) * bv.mm_per_px;
                v.framing.move_to(bv);
            }
            (ViewKind::Board, None) => {}
        }
        Ok(())
    }

    /// A scroll of `amount` (positive = zoom in) at pixel (`x`, `y`).
    #[frb(sync)]
    pub fn zoom(&self, view: u32, x: f64, y: f64, amount: f64) -> Result<(), ApiError> {
        let board = self.frozen_board(view)?;
        let mut slot = self.graphics()?;
        let Some(g) = slot.as_mut() else {
            return Ok(());
        };
        let Some(v) = g.views.get_mut(&view) else {
            return Ok(());
        };
        match (v.kind, board) {
            (ViewKind::Garment, _) => g.camera.zoom(amount as f32),
            (ViewKind::Board, None) => {}
            (ViewKind::Board, Some((mut bv, ..))) => {
                // Keep the board point under the cursor fixed while zooming.
                let anchor = bv.to_board(x, y, v.width, v.height);
                bv.mm_per_px = (bv.mm_per_px * (1.0 - amount * 0.1)).clamp(0.02, 50.0);
                let moved = bv.to_board(x, y, v.width, v.height);
                bv.center += anchor - moved;
                v.framing.move_to(bv);
            }
        }
        Ok(())
    }

    /// Fit the board to the pattern again, and follow agents' pieces again.
    #[frb(sync)]
    pub fn fit_board(&self, view: u32) -> Result<(), ApiError> {
        if let Some(v) = self
            .graphics()?
            .as_mut()
            .and_then(|g| g.views.get_mut(&view))
        {
            v.framing.fit();
        }
        Ok(())
    }

    /// Look at the body from one side, framed head to toe.
    #[frb(sync)]
    pub fn look_from(&self, side: CameraSide) -> Result<(), ApiError> {
        use std::f32::consts::{FRAC_PI_2, PI};
        let yaw = match side {
            CameraSide::Front => 0.0,
            CameraSide::ThreeQuarter => OrbitCamera::default().yaw,
            CameraSide::Left => FRAC_PI_2,
            CameraSide::Back => PI,
            CameraSide::Right => -FRAC_PI_2,
        };
        if let Some(g) = self.graphics()?.as_mut() {
            frame_from(g, yaw);
        }
        Ok(())
    }

    /// The default framing again, from the side looked at: undoes pans
    /// and zooms.
    #[frb(sync)]
    pub fn frame_body(&self) -> Result<(), ApiError> {
        if let Some(g) = self.graphics()?.as_mut() {
            frame_from(g, g.camera.yaw);
        }
        Ok(())
    }

    /// Slide a 3D view by a pointer drag (pixels): the point it turns
    /// about moves with the pointer.
    #[frb(sync)]
    pub fn pan(&self, view: u32, dx: f64, dy: f64) -> Result<(), ApiError> {
        let mut slot = self.graphics()?;
        let Some(g) = slot.as_mut() else {
            return Ok(());
        };
        let Some((w, h)) = g
            .views
            .get(&view)
            .filter(|v| v.kind == ViewKind::Garment)
            .map(|v| (v.width, v.height))
        else {
            return Ok(());
        };
        g.camera.pan(dx as f32, dy as f32, w, h);
        Ok(())
    }

    /// Replace the shared selection with these panel ids (nothing on them
    /// picked); unknown ids are ignored. Returns the resulting selection.
    #[frb(sync)]
    pub fn select(&self, panels: Vec<String>) -> Result<Vec<String>, ApiError> {
        let ws = self.workspace()?;
        let project = ws.session().project();
        self.selected_edges.lock().map_err(|_| poisoned())?.clear();
        self.selected_points.lock().map_err(|_| poisoned())?.clear();
        self.selected_guides.lock().map_err(|_| poisoned())?.clear();
        self.selected_notches
            .lock()
            .map_err(|_| poisoned())?
            .clear();
        let mut selected = self.selected()?;
        *selected = panels
            .iter()
            .filter_map(|p| p.parse::<PanelId>().ok())
            .filter(|id| project.panel(*id).is_some())
            .collect();
        Ok(selected.iter().map(ToString::to_string).collect())
    }

    /// The shared selection (panel ids).
    #[frb(sync)]
    pub fn selection(&self) -> Result<Vec<String>, ApiError> {
        Ok(self.selected()?.iter().map(ToString::to_string).collect())
    }
}

/// How tall a standing body's mesh is (m, feet at y = 0).
/// The size of the largest 3D view.
fn garment_view_size(g: &Graphics) -> Result<(u32, u32), ApiError> {
    g.views
        .values()
        .filter(|v| v.kind == ViewKind::Garment)
        .map(|v| (v.width, v.height))
        .max_by_key(|(w, h)| u64::from(*w) * u64::from(*h))
        .ok_or_else(|| ApiError::new("no_view", "no 3D view attached"))
}

/// The default framing of the body, looked at from `yaw` (radians).
fn frame_from(g: &mut Graphics, yaw: f32) {
    let height = g.avatar.as_ref().map_or(0.0, |(_, m)| top(m));
    g.camera = OrbitCamera::facing(yaw).for_height(height);
    // An object is framed on its cloth at the next frame.
    g.framed_object = false;
}

fn top(mesh: &Mesh) -> f32 {
    mesh.positions.iter().map(|p| p.y).fold(0.0, f32::max)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn open_run_and_structured_errors() {
        let tmp = tempfile::tempdir().unwrap();
        let path = tmp.path().join("P.r3d").to_string_lossy().into_owned();
        let engine = Engine::open(path.clone()).unwrap();
        let out = engine
            .run(r#"{"type":"panel.create_rect","width":100,"height":200}"#.into())
            .unwrap();
        assert!(out.contains("panel:2"));
        let e = engine
            .run(r#"{"type":"panel.create_rect","width":-1,"height":2}"#.into())
            .err()
            .unwrap();
        assert_eq!(e.code, "invalid.not_positive");
        // Saved: reopening sees the panel.
        drop(engine);
        let again = Engine::open(path).unwrap();
        assert!(
            again
                .run(r#"{"type":"panel.list"}"#.into())
                .unwrap()
                .contains("panel:2")
        );
    }

    #[test]
    fn long_steps_run_and_leave_no_progress_behind() {
        let tmp = tempfile::tempdir().unwrap();
        let engine = Engine::open(tmp.path().join("P.r3d").to_string_lossy().into()).unwrap();
        assert!(engine.progress().unwrap().is_none());
        // A cancel asked before a step does not stop it.
        engine.cancel();
        let out = engine
            .run_long(r#"{"type":"template.apply","template":"tote_bag"}"#.into())
            .unwrap();
        assert!(out.contains("panel:"));
        assert!(engine.progress().unwrap().is_none());
        assert!(!engine.body_fitting().unwrap());
        // Errors come back as from `run`, and leave no progress either.
        let e = engine
            .run_long(r#"{"type":"template.apply","template":"cape"}"#.into())
            .unwrap_err();
        assert_eq!(e.code, "malformed");
        assert!(engine.progress().unwrap().is_none());
    }

    #[test]
    fn the_avatar_moves_while_the_garment_drapes() {
        let tmp = tempfile::tempdir().unwrap();
        let engine = Engine::open(tmp.path().join("P.r3d").to_string_lossy().into()).unwrap();
        engine.cpu_only.store(true, Ordering::Relaxed);
        for step in [
            r#"{"type":"avatar.set","preset":"Women M","body":{"masculinity":0,"height_cm":168,"bust_cm":90,"waist_cm":73,"hips_cm":98}}"#,
            r#"{"type":"template.apply","template":"a_line_skirt"}"#,
        ] {
            engine.run_long(step.into()).unwrap();
        }
        assert_eq!(engine.simulation_status().unwrap().motion, None);
        let status = engine.set_motion(Some("walk".into())).unwrap();
        assert!(status.loaded && status.running);
        assert_eq!(status.motion.as_deref(), Some("walk"));
        let bad = engine.set_motion(Some("dance".into())).unwrap_err();
        assert_eq!(bad.code, "invalid_motion");
        // Once the motion has begun, the 3D view draws the body moving.
        let deadline = Instant::now() + std::time::Duration::from_secs(60);
        let mut time = 0.0;
        while time < 1.7 && Instant::now() < deadline {
            std::thread::sleep(std::time::Duration::from_millis(20));
            time = engine.simulation_status().unwrap().time_s;
        }
        let project = engine.workspace().unwrap().session().project().clone();
        let moving = engine
            .moving_avatar(&project, time as f32)
            .unwrap()
            .unwrap();
        let rest = engine.moving_avatar(&project, 1.0).unwrap();
        assert!(rest.is_none() && !moving.positions.is_empty());
        // Standing still again: nothing chosen, the body comes back to rest.
        let status = engine.set_motion(None).unwrap();
        assert_eq!(status.motion, None);
    }

    /// Pattern edits carry the cloth over; another body (here new
    /// measurements) starts the drape again around it, still running.
    #[test]
    fn a_new_body_starts_the_drape_again() {
        let tmp = tempfile::tempdir().unwrap();
        let engine = Engine::open(tmp.path().join("P.r3d").to_string_lossy().into()).unwrap();
        engine.cpu_only.store(true, Ordering::Relaxed);
        for step in [
            r#"{"type":"avatar.set","preset":"Women M","body":{"masculinity":0,"height_cm":168,"bust_cm":90,"waist_cm":73,"hips_cm":98}}"#,
            r#"{"type":"template.apply","template":"a_line_skirt"}"#,
        ] {
            engine.run_long(step.into()).unwrap();
        }
        engine.run_simulation(true).unwrap();
        let deadline = Instant::now() + std::time::Duration::from_secs(60);
        let draped = || {
            while engine.simulation_status().unwrap().time_s < 0.3 && Instant::now() < deadline {
                std::thread::sleep(std::time::Duration::from_millis(20));
            }
            engine.simulation_status().unwrap().time_s
        };
        // The time once the rebuilt solver has stepped.
        let after_rebuild = || {
            engine.rebuild(true).unwrap();
            std::thread::sleep(std::time::Duration::from_millis(200));
            engine.simulation_status().unwrap()
        };
        let before = draped();
        // The same body: the cloth carries over, its time goes on.
        let same = after_rebuild();
        assert!(same.time_s >= before, "{} vs {before}", same.time_s);
        engine
            .run_long(r#"{"type":"avatar.set","body":{"masculinity":0,"height_cm":168,"bust_cm":110,"waist_cm":92,"hips_cm":118}}"#.into())
            .unwrap();
        let status = after_rebuild();
        assert!(status.time_s < before, "{} vs {before}", status.time_s);
        assert!(status.loaded && status.running);
    }

    /// An agent's drape shows in the 3D view as it is computed, and is the
    /// app's own afterwards.
    #[test]
    fn an_agents_drape_is_shown_and_taken_over() {
        let tmp = tempfile::tempdir().unwrap();
        let engine = Engine::open(tmp.path().join("P.r3d").to_string_lossy().into()).unwrap();
        engine.cpu_only.store(true, Ordering::Relaxed);
        for step in [
            r#"{"type":"avatar.set","preset":"Women M","body":{"masculinity":0,"height_cm":168,"bust_cm":90,"waist_cm":73,"hips_cm":98}}"#,
            r#"{"type":"template.apply","template":"a_line_skirt"}"#,
        ] {
            engine.run_long(step.into()).unwrap();
        }
        engine.reset_simulation().unwrap();
        let time = || engine.simulation_status().unwrap().time_s;
        // As `simulate` does on the agent's thread; `at` is called after
        // each frame, in the place of the views.
        let drape = |at: &dyn Fn(u32)| {
            let project = engine.workspace().unwrap().session().project().clone();
            let cancel = Arc::new(AtomicBool::new(false));
            std::thread::scope(|s| {
                let (frame_tx, frame_rx) = std::sync::mpsc::sync_channel(0);
                let to = engine.agent_drape.clone();
                let watch: r3d_commands::Watch = Arc::new(move |now| {
                    to.draping(now);
                    if let drape::Draping::Frame { .. } = now {
                        let _ = frame_tx.send(());
                        // Until the views have looked.
                        let _ = frame_tx.send(());
                    }
                });
                let job = s.spawn(move || {
                    let progress = Progress::new(|_| {}, cancel).watched(Some(watch));
                    drape::simulate(&project, 6, None, &progress).unwrap()
                });
                let mut frame = 0;
                while frame_rx.recv().is_ok() {
                    frame += 1;
                    engine.follow_agent_drape().unwrap();
                    at(frame);
                    let _ = frame_rx.recv();
                    if frame == 6 {
                        break;
                    }
                }
                job.join().unwrap().positions
            })
        };
        let shown = || engine.sim().unwrap().as_ref().unwrap().latest().positions;

        // Frame by frame, then the app's solver stands where it ended.
        let end = drape(&|frame| assert!((time() - f64::from(frame) / 60.0).abs() < 1e-6));
        assert!(engine.agent_drape.shown());
        engine.follow_agent_drape().unwrap();
        assert!(!engine.agent_drape.shown());
        let far = |a: &[glam::Vec3], b: &[glam::Vec3]| {
            assert_eq!(a.len(), b.len());
            a.iter()
                .zip(b)
                .map(|(a, b)| a.distance(*b))
                .fold(0.0, f32::max)
        };
        assert!(far(&shown(), &end) < 1e-4);
        assert!(!engine.simulation_status().unwrap().running);

        // An edit on the way: the app's drape goes on from there alone.
        drape(&|frame| {
            if frame == 3 {
                engine
                    .run(r#"{"type":"project.rename","name":"Q"}"#.into())
                    .unwrap();
                engine.rebuild(true).unwrap();
            }
            assert!(time() < 3.5 / 60.0);
        });
        engine.follow_agent_drape().unwrap();
        assert!((time() - 3.0 / 60.0).abs() < 1e-6);

        // The user runs the drape on the way: it is theirs.
        drape(&|frame| {
            if frame == 2 {
                engine.run_simulation(true).unwrap();
            }
        });
        engine.follow_agent_drape().unwrap();
        assert!(engine.simulation_status().unwrap().running);
        engine.run_simulation(false).unwrap();
    }

    #[test]
    fn a_drag_is_saved_on_release() {
        let tmp = tempfile::tempdir().unwrap();
        let dir = tmp.path().join("P.r3d");
        let engine = Engine::open(dir.to_string_lossy().into()).unwrap();
        let saved =
            || std::fs::read_to_string(dir.join(r3d_core::project_dir::PROJECT_FILE)).unwrap();
        engine
            .run_dragging(r#"{"type":"project.rename","name":"Moved"}"#.into())
            .unwrap();
        assert!(!saved().contains("Moved"));
        engine.release().unwrap();
        assert!(saved().contains("Moved"));
    }

    #[test]
    fn an_unchanged_view_is_not_drawn_again() {
        let tmp = tempfile::tempdir().unwrap();
        let engine = Engine::open(tmp.path().join("P.r3d").to_string_lossy().into()).unwrap();
        // Without a GPU (some CI machines) there is no view to draw.
        let Ok(board) = engine.attach_view(ViewKind::Board, None, 64, 48) else {
            return;
        };
        let garment = engine.attach_view(ViewKind::Garment, None, 64, 48).unwrap();
        for view in [board, garment] {
            assert!(engine.render_view(view).unwrap().is_some());
            assert!(engine.render_view(view).unwrap().is_none());
            engine.drag(view, 5.0, 0.0).unwrap();
            assert!(engine.render_view(view).unwrap().is_some());
        }
        // An edit redraws the board.
        engine
            .run(r#"{"type":"project.rename","name":"Q"}"#.into())
            .unwrap();
        assert!(engine.render_view(board).unwrap().is_some());
        assert!(engine.render_view(board).unwrap().is_none());
    }

    /// One picture per hairstyle, each a PNG of the size asked; none
    /// without an avatar.
    #[test]
    fn hair_previews_show_every_style() {
        let tmp = tempfile::tempdir().unwrap();
        let engine = Engine::open(tmp.path().join("P.r3d").to_string_lossy().into()).unwrap();
        assert!(engine.hair_previews(64).unwrap().is_empty());
        for step in [
            r#"{"type":"avatar.set","preset":"Women M","body":{"masculinity":0,"height_cm":168,"bust_cm":90,"waist_cm":73,"hips_cm":98}}"#,
            r#"{"type":"avatar.set_skin","skin":"medium"}"#,
        ] {
            engine.run_long(step.into()).unwrap();
        }
        // Without a GPU (some CI machines) there is nothing to draw.
        let Ok(previews) = engine.hair_previews(64) else {
            return;
        };
        let styles: Vec<&str> = previews.iter().map(|p| p.style.as_str()).collect();
        assert_eq!(styles.len(), r3d_core::Hairstyle::ALL.len());
        assert_eq!(styles.first(), Some(&"none"));
        assert!(styles.contains(&"braid"));
        for p in &previews {
            assert_eq!(&p.png[1..4], b"PNG", "{}", p.style);
        }
        // The styles differ on the picture.
        assert_ne!(previews[0].png, previews[1].png);
    }

    /// One picture per face offered the body, each a PNG, the faces
    /// different; none without an avatar or for a child.
    #[test]
    fn face_previews_show_the_faces_offered() {
        let tmp = tempfile::tempdir().unwrap();
        let engine = Engine::open(tmp.path().join("P.r3d").to_string_lossy().into()).unwrap();
        assert!(engine.face_previews(64).unwrap().is_empty());
        for step in [
            r#"{"type":"avatar.set","preset":"Men M","body":{"masculinity":1,"height_cm":178,"bust_cm":100,"waist_cm":88,"hips_cm":100}}"#,
            r#"{"type":"avatar.set_skin","skin":"medium"}"#,
        ] {
            engine.run_long(step.into()).unwrap();
        }
        // Without a GPU (some CI machines) there is nothing to draw.
        let Ok(previews) = engine.face_previews(64) else {
            return;
        };
        let faces: Vec<u32> = previews.iter().map(|p| p.face).collect();
        assert_eq!(faces, (1..=12).collect::<Vec<_>>());
        for p in &previews {
            assert_eq!(&p.png[1..4], b"PNG", "{}", p.face);
        }
        assert_ne!(previews[0].png, previews[1].png);
        engine
            .run_long(r#"{"type":"avatar.set","body":{"masculinity":0,"height_cm":140,"bust_cm":70,"waist_cm":62,"hips_cm":74,"age_years":10}}"#.into())
            .unwrap();
        assert!(engine.face_previews(64).unwrap().is_empty());
    }

    /// A garment hidden in the 3D view is neither drawn nor picked there,
    /// and shows again (spec 60).
    #[test]
    fn a_hidden_garment_is_not_drawn_nor_picked() {
        let tmp = tempfile::tempdir().unwrap();
        let engine = Engine::open(tmp.path().join("P.r3d").to_string_lossy().into()).unwrap();
        engine.cpu_only.store(true, Ordering::Relaxed);
        for step in [
            r#"{"type":"avatar.set","preset":"Women M","body":{"masculinity":0,"height_cm":168,"bust_cm":90,"waist_cm":73,"hips_cm":98}}"#,
            r#"{"type":"template.apply","template":"a_line_skirt"}"#,
        ] {
            engine.run_long(step.into()).unwrap();
        }
        // Without a GPU (some CI machines) there is no view to draw.
        let Ok(view) = engine.attach_view(ViewKind::Garment, None, 160, 240) else {
            return;
        };
        engine.reset_simulation().unwrap();
        let garment = engine
            .workspace()
            .unwrap()
            .session()
            .project()
            .garments()
            .keys()
            .next()
            .copied()
            .unwrap()
            .to_string();
        // A pixel on the skirt.
        let on_cloth = (0..240)
            .step_by(4)
            .flat_map(|y| {
                (0..160)
                    .step_by(4)
                    .map(move |x| (f64::from(x), f64::from(y)))
            })
            .find(|(x, y)| engine.cloth_point(view, *x, *y).unwrap().is_some())
            .unwrap();
        assert!(engine.render_view(view).unwrap().is_some());
        assert!(engine.render_view(view).unwrap().is_none());

        engine.set_garment_hidden(garment.clone(), true).unwrap();
        assert!(engine.garment_hidden(garment.clone()).unwrap());
        assert!(engine.render_view(view).unwrap().is_some());
        let (x, y) = on_cloth;
        assert!(engine.cloth_point(view, x, y).unwrap().is_none());
        assert!(!engine.press(view, x, y, Gesture::Pull).unwrap());
        assert!(engine.click(view, x, y, false).unwrap().is_empty());

        engine.set_garment_hidden(garment.clone(), false).unwrap();
        assert!(engine.render_view(view).unwrap().is_some());
        assert!(engine.cloth_point(view, x, y).unwrap().is_some());
        assert_eq!(
            engine
                .set_garment_hidden("panel:1".into(), true)
                .err()
                .unwrap()
                .code,
            "malformed"
        );
    }

    #[test]
    fn views_need_attaching_first() {
        let tmp = tempfile::tempdir().unwrap();
        let engine = Engine::open(tmp.path().join("P.r3d").to_string_lossy().into()).unwrap();
        assert_eq!(engine.render_view(1).err().unwrap().code, "no_view");
        assert_eq!(
            engine.click(1, 0.0, 0.0, false).err().unwrap().code,
            "no_view"
        );
        assert!(engine.selection().unwrap().is_empty());
    }
}
