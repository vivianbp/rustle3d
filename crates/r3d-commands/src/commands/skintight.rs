//! A pattern cut from the body itself: leggings, a catsuit, sleeves
//! (docs/specs/64-pattern-from-body.md).

use r3d_core::{AnyId, Around, Fabric, PanelId, Project, Transaction};
use r3d_geom::DVec2;
use r3d_geom::skintight::{self, BodyMesh, Edge, Kind, Landmarks, Options, Piece, Skintight};
use schemars::JsonSchema;
use serde::{Deserialize, Serialize};
use serde_json::{Value, json};

use super::{
    DEFAULT_SEAM_ALLOWANCE_MM, PanelCreatePolygon, PanelPlace, PanelSetSeamAllowance, SeamAdd,
    SeamSideSpec, waist_height_cm,
};
use crate::drape::{Form, Parts};
use crate::error::{CommandError, Invalid, finite};
use crate::spec::{CommandOutput, CommandSpec, Described, QuerySpec, to_value};

/// Space between two pieces on the board (mm).
const BOARD_GAP_MM: f64 = 80.0;
/// The most a pattern may be reduced (percent).
const MAX_REDUCTION_PCT: f64 = 30.0;
/// The reduction when none is given (percent): a jersey that stretches
/// over the body.
const DEFAULT_REDUCTION_PCT: f64 = 10.0;

/// A part of the body to cut a pattern for.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize, JsonSchema)]
#[serde(rename_all = "snake_case")]
pub enum BodyRegion {
    /// Each leg from the ankle, in a front and a back piece joined at the
    /// inseam and the side seam; up to the waist (or to `top_cm`).
    Legs,
    /// The trunk up to the armpits, in the same pieces as the legs when
    /// both are asked for (a bodysuit), else from the crotch.
    Torso,
    /// Each arm from the wrist to the armpit: a sleeve closed by an
    /// underarm seam. Not sewn to the trunk.
    Arms,
}

/// What `pattern.from_body` and its preview take.
#[derive(Clone, Debug, PartialEq)]
struct BodyCut {
    regions: Vec<BodyRegion>,
    reduction_circumference_pct: Option<f64>,
    reduction_length_pct: Option<f64>,
    top_cm: Option<f64>,
    seam_allowance_mm: Option<f64>,
    fabric: Option<Fabric>,
    from_pose: bool,
}

impl BodyCut {
    fn wants(&self, region: BodyRegion) -> bool {
        self.regions.is_empty() || self.regions.contains(&region)
    }

    /// The garment's name.
    fn title(&self) -> &'static str {
        match (
            self.wants(BodyRegion::Legs),
            self.wants(BodyRegion::Torso),
            self.wants(BodyRegion::Arms),
        ) {
            (true, false, false) => "Leggings",
            (false, false, true) => "Sleeves",
            (false, true, _) => "Top",
            _ => "Bodysuit",
        }
    }

    fn options(&self, project: &Project) -> Result<Options, CommandError> {
        let pct = |field: &'static str, v: Option<f64>| -> Result<f64, CommandError> {
            let v = v.unwrap_or(DEFAULT_REDUCTION_PCT);
            finite(field, &[v])?;
            if !(0.0..=MAX_REDUCTION_PCT).contains(&v) {
                return Err(CommandError::invalid(
                    field,
                    Invalid::Range(0.0, MAX_REDUCTION_PCT),
                ));
            }
            Ok(v / 100.0)
        };
        let top = match self.top_cm {
            Some(t) => {
                crate::error::positive("top_cm", t)?;
                Some((t / 100.0) as f32)
            }
            None => None,
        };
        Ok(Options {
            legs: self.wants(BodyRegion::Legs),
            torso: self.wants(BodyRegion::Torso),
            arms: self.wants(BodyRegion::Arms),
            top,
            waist: (waist_height_cm(project)? / 100.0) as f32,
            reduction_circumference: pct(
                "reduction_circumference_pct",
                self.reduction_circumference_pct,
            )?,
            reduction_length: pct("reduction_length_pct", self.reduction_length_pct)?,
            simplify_mm: skintight::SIMPLIFY_MM,
        })
    }

    /// The pieces cut from the project's body at rest.
    fn cut(&self, project: &Project) -> Result<Skintight, CommandError> {
        let form = Form::of_project(project)?
            .ok_or_else(|| CommandError::invalid("avatar", Invalid::NoBody))?;
        let parts = Parts::find(&form.positions);
        let landmarks = Landmarks {
            legs: parts.legs,
            arms: parts.arms,
            crotch: parts.crotch,
        };
        let options = self.options(project)?;
        // The body as posed when asked, at the end of its pose's ease.
        let posed = self
            .from_pose
            .then(|| crate::drape::pose_animation(project))
            .flatten()
            .map(|a| form.posed(Some(&a), a.start + a.motion.ease_in_s()));
        skintight::from_body(
            &BodyMesh {
                positions: &form.positions,
                triangles: &form.triangles,
                posed: posed.as_deref(),
            },
            &landmarks,
            &options,
        )
        .map_err(|e| CommandError::Skintight { why: e.to_string() })
    }
}

/// Length of a run of a piece's outline (mm).
fn run_length(piece: &Piece, first: usize, edges: usize) -> f64 {
    let n = piece.outline.len();
    (first..first + edges)
        .filter_map(|k| {
            Some(
                piece
                    .outline
                    .get(k % n)?
                    .distance(*piece.outline.get((k + 1) % n)?),
            )
        })
        .sum()
}

fn run_of(piece: &Piece, edge: Edge) -> Option<skintight::Run> {
    piece.runs.iter().copied().find(|r| r.edge == edge)
}

/// Whether a run of the outline goes up the body.
fn goes_up(piece: &Piece, run: skintight::Run) -> bool {
    let n = piece.outline.len();
    let y = |k: usize| piece.outline.get(k % n).map_or(0.0, |p| p.y);
    y(run.first + run.edges) > y(run.first)
}

/// Cut a pattern from the body: leggings, a bodysuit, sleeves.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize, JsonSchema)]
#[serde(deny_unknown_fields)]
pub struct PatternFromBody {
    /// The parts of the body, `legs`, `torso`, `arms`. Default: all three
    /// (a catsuit).
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub regions: Vec<BodyRegion>,
    /// How much smaller than the body the pieces are around it, in
    /// percent (0 to 30), so that a stretch fabric fits tight. Default 10.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub reduction_circumference_pct: Option<f64>,
    /// The same along the body (0 to 30). Default 10.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub reduction_length_pct: Option<f64>,
    /// Height of the top of the legs and trunk pieces (cm). Default: the
    /// waist with `legs` alone, the armpits with `torso`.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub top_cm: Option<f64>,
    /// Seam allowance of every piece (mm). Default: the usual one.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub seam_allowance_mm: Option<f64>,
    /// Fabric. Default: jersey.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub fabric: Option<Fabric>,
    /// Flatten the body as the document's pose holds it (a bent knee)
    /// instead of straight: the front of the knee is cut longer and the
    /// back shorter, so the piece fits the bent limb. The cuts are the
    /// same; only their lengths come from the posed body. Default false.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub from_pose: Option<bool>,
}

impl PatternFromBody {
    fn body_cut(&self) -> BodyCut {
        BodyCut {
            regions: self.regions.clone(),
            reduction_circumference_pct: self.reduction_circumference_pct,
            reduction_length_pct: self.reduction_length_pct,
            top_cm: self.top_cm,
            seam_allowance_mm: self.seam_allowance_mm,
            fabric: self.fabric,
            from_pose: self.from_pose.unwrap_or(false),
        }
    }
}

impl Described for PatternFromBody {
    const SUMMARY: &'static str = "Cut a skintight pattern from the avatar's body itself, as it stands at rest, or with `from_pose: true` as the document's pose holds it (a bent knee: the front cut longer, the back shorter, the cuts being the rest body's): `regions` (legs, torso, arms; all three by default) are flattened into pieces whose widths and lengths are the body's own, with a negative ease (`reduction_circumference_pct` and `reduction_length_pct`, 0 to 30, default 10 each, for a stretch fabric). Legs and torso make a front and a back piece for each side, sewn at the sides, the inseams and the centre front and back; each arm a sleeve closed at the underarm (not sewn to the trunk: the armhole is not cut yet). The pieces are placed around the body, sewn and given a fabric (jersey by default), as one garment, ready to simulate. `pattern.from_body_preview` reports their distortion. Returns the garment if one was added, then the panels and seams.";
}

impl CommandSpec for PatternFromBody {
    fn apply(&self, tx: &mut Transaction<'_>) -> Result<CommandOutput, CommandError> {
        let body = self.body_cut();
        let cut = body.cut(tx.project())?;
        let allowance = match self.seam_allowance_mm {
            Some(a) => {
                crate::error::non_negative("seam_allowance_mm", a)?;
                a
            }
            None => DEFAULT_SEAM_ALLOWANCE_MM,
        };
        let fabric = self.fabric.unwrap_or(Fabric::Jersey);
        let fresh = tx.project().panels().is_empty();
        let mut x = tx
            .project()
            .panels()
            .keys()
            .filter_map(|id| tx.project().panel_bounding_box(*id))
            .fold(None, |m: Option<f64>, b| {
                Some(m.map_or(b.max.x, |m| m.max(b.max.x)))
            })
            .map_or(0.0, |right| right + BOARD_GAP_MM);
        let mut created: Vec<AnyId> = Vec::new();
        // Each piece: its panel, its edges in outline order, where its
        // centre line lies on the board.
        let mut made: Vec<(PanelId, Vec<r3d_core::EdgeId>, f64)> = Vec::new();
        for piece in &cut.pieces {
            let (lo, hi) = piece
                .outline
                .iter()
                .fold((f64::MAX, f64::MIN), |(lo, hi), p| {
                    (lo.min(p.x), hi.max(p.x))
                });
            let shift = DVec2::new(x - lo, 0.0);
            x += hi - lo + BOARD_GAP_MM;
            let out = PanelCreatePolygon {
                name: Some(piece.name.clone()),
                points: piece.outline.iter().map(|p| [p.x + shift.x, p.y]).collect(),
                grain_angle_deg: 90.0,
                symmetric: false,
            }
            .apply(tx)?;
            let panel = out
                .created
                .iter()
                .find_map(|a| match a {
                    AnyId::Panel(p) => Some(*p),
                    _ => None,
                })
                .ok_or_else(|| CommandError::internal("no panel created"))?;
            let edges = out
                .created
                .iter()
                .filter_map(|a| match a {
                    AnyId::Edge(e) => Some(*e),
                    _ => None,
                })
                .collect();
            PanelSetSeamAllowance {
                panel,
                mm: allowance,
            }
            .apply(tx)?;
            created.push(panel.into());
            made.push((panel, edges, shift.x));
        }
        for join in &cut.joins {
            let side = |(i, edge): (usize, Edge), up_is_forward: bool| -> Result<_, CommandError> {
                let piece = cut
                    .pieces
                    .get(i)
                    .ok_or_else(|| CommandError::internal("a seam outside the pieces"))?;
                let run = run_of(piece, edge)
                    .ok_or_else(|| CommandError::internal("a seam without its edges"))?;
                let (_, ids, _) = made
                    .get(i)
                    .ok_or_else(|| CommandError::internal("a seam outside the pieces"))?;
                let edges = ids
                    .get(run.first..run.first + run.edges)
                    .ok_or_else(|| CommandError::internal("a run outside its piece"))?
                    .to_vec();
                // Walked from the bottom of the body up.
                let reversed = goes_up(piece, run) != up_is_forward;
                Ok(SeamSideSpec {
                    edges,
                    reversed: Some(reversed),
                    ..SeamSideSpec::default()
                })
            };
            let out = SeamAdd {
                a: side(join.a, true)?,
                b: side(join.b, true)?,
                ease_mm: None,
            }
            .apply(tx)?;
            created.extend(out.created);
        }
        for (piece, (panel, _, origin)) in cut.pieces.iter().zip(&made) {
            let (around, angle) = match (piece.kind, piece.side > 0) {
                (Kind::Sleeve, true) => (Around::LeftArm, 0.0),
                (Kind::Sleeve, false) => (Around::RightArm, 0.0),
                (Kind::Front, left) => (
                    if left {
                        Around::LeftLeg
                    } else {
                        Around::RightLeg
                    },
                    0.0,
                ),
                (Kind::Back, left) => (
                    if left {
                        Around::LeftLeg
                    } else {
                        Around::RightLeg
                    },
                    180.0,
                ),
            };
            PanelPlace {
                panel: *panel,
                around,
                angle_deg: angle,
                top_cm: piece.top * 100.0,
                offset_mm: 30.0,
                centre_x_mm: Some(*origin),
            }
            .apply(tx)?;
        }
        crate::templates::give_garment(tx, body.title(), fabric, fresh, &mut created)?;
        Ok(CommandOutput { created })
    }
}

/// Measure a pattern cut from the body, without adding it.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize, JsonSchema)]
#[serde(deny_unknown_fields)]
pub struct PatternFromBodyPreview {
    /// The parts of the body, `legs`, `torso`, `arms`. Default: all three
    /// (a catsuit).
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub regions: Vec<BodyRegion>,
    /// How much smaller than the body the pieces are around it, in
    /// percent (0 to 30), so that a stretch fabric fits tight. Default 10.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub reduction_circumference_pct: Option<f64>,
    /// The same along the body (0 to 30). Default 10.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub reduction_length_pct: Option<f64>,
    /// Height of the top of the legs and trunk pieces (cm). Default: the
    /// waist with `legs` alone, the armpits with `torso`.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub top_cm: Option<f64>,
    /// Seam allowance of every piece (mm). Default: the usual one.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub seam_allowance_mm: Option<f64>,
    /// Fabric. Default: jersey.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub fabric: Option<Fabric>,
    /// Flatten the body as the document's pose holds it (a bent knee)
    /// instead of straight: the front of the knee is cut longer and the
    /// back shorter, so the piece fits the bent limb. The cuts are the
    /// same; only their lengths come from the posed body. Default false.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub from_pose: Option<bool>,
}

impl PatternFromBodyPreview {
    fn body_cut(&self) -> BodyCut {
        BodyCut {
            regions: self.regions.clone(),
            reduction_circumference_pct: self.reduction_circumference_pct,
            reduction_length_pct: self.reduction_length_pct,
            top_cm: self.top_cm,
            seam_allowance_mm: self.seam_allowance_mm,
            fabric: self.fabric,
            from_pose: self.from_pose.unwrap_or(false),
        }
    }
}

impl Described for PatternFromBodyPreview {
    const SUMMARY: &'static str = "What pattern.from_body would cut, without adding it: each piece's size and distortion (the flat piece against the body's surface, the reduction taken out: area ratio and stretch factor, minimum, maximum and 95th percentile, flipped triangles), and each seam's two lengths in mm.";
}

impl QuerySpec for PatternFromBodyPreview {
    fn run(&self, project: &Project) -> Result<Value, CommandError> {
        let cut = self.body_cut().cut(project)?;
        let pieces: Vec<Value> = cut
            .pieces
            .iter()
            .map(|p| {
                let (lo, hi) = p.outline.iter().fold(
                    (DVec2::splat(f64::MAX), DVec2::splat(f64::MIN)),
                    |(lo, hi), q| (lo.min(*q), hi.max(*q)),
                );
                let d = &p.distortion;
                json!({
                    "name": p.name,
                    "width_mm": (hi.x - lo.x).round(),
                    "height_mm": (hi.y - lo.y).round(),
                    "points": p.outline.len(),
                    "area_ratio": {
                        "min": round3(d.area_min), "max": round3(d.area_max), "p95": round3(d.area_p95),
                    },
                    "stretch": {
                        "max": round3(d.stretch_max), "p95": round3(d.stretch_p95), "mean": round3(d.stretch_mean),
                    },
                    "flipped": d.flipped,
                    "crotch_cells": d.crotch_cells,
                    "worst_ring": d.worst_ring,
                })
            })
            .collect();
        let seams: Vec<Value> = cut
            .joins
            .iter()
            .filter_map(|j| {
                let (pa, pb) = (cut.pieces.get(j.a.0)?, cut.pieces.get(j.b.0)?);
                let (ra, rb) = (run_of(pa, j.a.1)?, run_of(pb, j.b.1)?);
                let (la, lb) = (
                    run_length(pa, ra.first, ra.edges),
                    run_length(pb, rb.first, rb.edges),
                );
                Some(json!({
                    "a": format!("{} {:?}", pa.name, j.a.1),
                    "b": format!("{} {:?}", pb.name, j.b.1),
                    "length_a_mm": la.round(),
                    "length_b_mm": lb.round(),
                    "mismatch_mm": round3((la - lb).abs()),
                }))
            })
            .collect();
        to_value(&json!({ "pieces": pieces, "seams": seams }))
    }
}

fn round3(v: f64) -> f64 {
    (v * 1000.0).round() / 1000.0
}
