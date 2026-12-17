//! GarmentCode sewing patterns: the JSON pattern specification of
//! GarmentCode (Korosteleva & Sorkine-Hornung, "GarmentCode: Programming
//! Parametric Sewing Patterns", SIGGRAPH Asia 2023; MIT-licensed code)
//! and of the GarmentCodeData dataset (Korosteleva et al., ECCV 2024,
//! CC BY 4.0). Read from the format as the open code writes it; no code
//! copied.
//!
//! A file holds panels (2D outlines in a local frame, placed in 3D
//! around the author's body by a rotation and a translation) and
//! stitches (pairs of panel edges). Each panel becomes a piece seen from
//! outside, its pattern's +y up the body (or up the arm towards the
//! shoulder), and gets a [`Placement`] read from where it sits in 3D;
//! each stitch becomes a seam between runs of the pieces' edges, matched
//! end to end as the panels lie in 3D. Lengths are as stated by
//! `units_in_meter` (100: centimetres); the author's body stands on
//! y = 0, y up, facing +z, its left towards +x, as ours.

use std::collections::{BTreeMap, HashSet};
use std::f64::consts::{FRAC_PI_2, PI};

use glam::{DMat3, DVec3};
use r3d_core::{Around, PathSegment, Placement};
use r3d_geom::{DVec2, polygon};
use serde_json::Value;

use super::{
    ImportError, ImportedPattern, ImportedPiece, ImportedSeam, Path, ScaleSource, SeamRun,
};

const FORMAT: &str = "GarmentCode";
/// Angle of the author's arms below the horizontal (degrees): the
/// dataset's bodies hold their arms at about 45°.
const ARM_DROP_DEG: f64 = 45.0;
/// Distance between the body and a placed piece when the drape starts
/// (mm), as for drawn pieces.
const OFFSET_MM: f64 = 30.0;
/// The lowest top a placed piece may have (cm).
const MIN_TOP_CM: f64 = 1.0;
/// Below this length (in the file's units), a direction is not one.
const TINY: f64 = 1e-6;

/// Read a GarmentCode pattern specification.
pub fn read(bytes: &[u8]) -> Result<ImportedPattern, ImportError> {
    let malformed = |detail: &str| ImportError::Malformed {
        format: FORMAT,
        detail: detail.to_owned(),
    };
    let root: Value = serde_json::from_slice(bytes).map_err(|e| malformed(&e.to_string()))?;
    let pattern = root
        .get("pattern")
        .ok_or_else(|| malformed("no `pattern`"))?;
    let panels = pattern
        .get("panels")
        .and_then(Value::as_object)
        .ok_or_else(|| malformed("no `pattern.panels`"))?;
    let properties = root.get("properties");
    let units_in_meter = properties
        .and_then(|p| p.get("units_in_meter"))
        .and_then(Value::as_f64)
        .unwrap_or(100.0);
    if !(units_in_meter.is_finite() && units_in_meter > 0.0) {
        return Err(malformed("`units_in_meter` is not a positive number"));
    }
    let absolute = properties
        .and_then(|p| p.get("curvature_coords"))
        .and_then(Value::as_str)
        == Some("absolute");
    // The stated order, then any panel it leaves out.
    let mut names: Vec<&str> = pattern
        .get("panel_order")
        .and_then(Value::as_array)
        .map(|o| o.iter().filter_map(Value::as_str).collect())
        .unwrap_or_default();
    names.retain(|n| panels.contains_key(*n));
    for name in panels.keys() {
        if !names.contains(&name.as_str()) {
            names.push(name);
        }
    }

    let mut ignored = 0;
    let mut read: Vec<Panel> = Vec::new();
    for name in names {
        match panels
            .get(name)
            .and_then(|p| Panel::read(name, p, absolute))
        {
            Some(p) => read.push(p),
            None => ignored += 1,
        }
    }
    if read.is_empty() {
        return Err(ImportError::NoPieces);
    }
    let units = Units {
        mm: 1000.0 / units_in_meter,
        cm: 100.0 / units_in_meter,
    };
    let axes = Axes::of(&read);
    let mut pieces = Vec::with_capacity(read.len());
    let mut laid = Vec::with_capacity(read.len());
    for panel in &read {
        match panel.lay(&axes, units) {
            Some((piece, l)) => {
                pieces.push(piece);
                laid.push(Some(l));
            }
            None => {
                ignored += 1;
                laid.push(None);
            }
        }
    }
    // Index among the pieces kept, by panel name.
    let mut index: BTreeMap<&str, usize> = BTreeMap::new();
    for (panel, l) in read.iter().zip(&laid) {
        if l.is_some() {
            index.insert(panel.name.as_str(), index.len());
        }
    }
    let laid: Vec<Laid> = laid.into_iter().flatten().collect();
    let mut seams = Vec::new();
    let mut used: HashSet<(usize, usize)> = HashSet::new();
    for stitch in pattern
        .get("stitches")
        .and_then(Value::as_array)
        .map(Vec::as_slice)
        .unwrap_or_default()
    {
        let side = |k: usize| -> Option<(usize, usize)> {
            let s = stitch.get(k)?;
            let piece = *index.get(s.get("panel")?.as_str()?)?;
            let edge = usize::try_from(s.get("edge")?.as_u64()?).ok()?;
            laid.get(piece)?.runs.get(edge)?;
            Some((piece, edge))
        };
        let (Some(a), Some(b)) = (side(0), side(1)) else {
            ignored += 1;
            continue;
        };
        if a == b || used.contains(&a) || used.contains(&b) {
            ignored += 1;
            continue;
        }
        let (Some(ra), Some(rb)) = (
            laid.get(a.0).and_then(|l| l.runs.get(a.1)),
            laid.get(b.0).and_then(|l| l.runs.get(b.1)),
        ) else {
            ignored += 1;
            continue;
        };
        used.insert(a);
        used.insert(b);
        // Start to start unless the ends lie closer crossed, as the
        // panels lie in 3D.
        let straight = ra.from.distance(rb.from) + ra.to.distance(rb.to);
        let crossed = ra.from.distance(rb.to) + ra.to.distance(rb.from);
        seams.push(ImportedSeam {
            a: SeamRun {
                piece: a.0,
                first: ra.first,
                count: ra.count,
            },
            b: SeamRun {
                piece: b.0,
                first: rb.first,
                count: rb.count,
            },
            reversed: crossed < straight,
        });
    }
    // Side by side on the board, as other imports.
    super::lay_out(&mut pieces);
    Ok(ImportedPattern {
        pieces,
        seams,
        ignored,
        mm_per_unit: units.mm,
        scale: ScaleSource::File,
    })
}

#[derive(Clone, Copy)]
struct Units {
    /// Millimetres per unit of the file.
    mm: f64,
    /// Centimetres per unit.
    cm: f64,
}

/// What a panel goes around.
#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
enum Group {
    Body,
    /// A trouser leg: +1 the body's left (+x), −1 its right.
    Leg(i8),
    /// A sleeve or cuff, on that side.
    Arm(i8),
}

impl Group {
    fn side(self) -> f64 {
        match self {
            Group::Body => 0.0,
            Group::Leg(s) | Group::Arm(s) => f64::from(s),
        }
    }
}

/// A panel as read, in its local frame and file units.
struct Panel {
    name: String,
    group: Group,
    rotation: DMat3,
    translation: DVec3,
    /// Per edge: its start (local 2D) and segments.
    edges: Vec<(DVec2, Vec<PathSegment>)>,
    centre: DVec3,
}

/// An edge of a laid piece: its run of segments on the piece's outline,
/// and its ends in 3D as the outline walks it.
struct Run {
    first: usize,
    count: usize,
    from: DVec3,
    to: DVec3,
}

struct Laid {
    /// Per edge of the file.
    runs: Vec<Run>,
}

impl Panel {
    fn read(name: &str, v: &Value, absolute: bool) -> Option<Panel> {
        let vertices: Vec<DVec2> = v
            .get("vertices")?
            .as_array()?
            .iter()
            .map(pair)
            .collect::<Option<_>>()?;
        let mut edges = Vec::new();
        let mut previous_end = None;
        let mut first_start = None;
        for e in v.get("edges")?.as_array()? {
            let ends = e.get("endpoints")?.as_array()?;
            let index =
                |k: usize| -> Option<usize> { usize::try_from(ends.get(k)?.as_u64()?).ok() };
            let (i, j) = (index(0)?, index(1)?);
            // A closed loop, edge after edge.
            if previous_end.is_some_and(|p| p != i) {
                return None;
            }
            first_start.get_or_insert(i);
            previous_end = Some(j);
            let (s, t) = (*vertices.get(i)?, *vertices.get(j)?);
            edges.push((s, curve(s, t, e.get("curvature"), absolute)?));
        }
        if edges.len() < 2 || previous_end != first_start {
            return None;
        }
        let rotation = euler_xyz(triple(v.get("rotation")?)?);
        let translation = triple(v.get("translation")?)?;
        // The middle of its bounding box, as our pieces are centred (the
        // mean of the corners leans towards the side with more of them).
        let bounds = polygon::bounding_box(&vertices)?;
        let centre = rotation * ((bounds.min + bounds.max) / 2.0).extend(0.0) + translation;
        let label = v.get("label").and_then(Value::as_str).unwrap_or("body");
        let side = if centre.x >= 0.0 { 1 } else { -1 };
        let group = match label {
            "arm" => Group::Arm(side),
            "leg" if name.starts_with("pant") => Group::Leg(side),
            _ => Group::Body,
        };
        Some(Panel {
            name: name.to_owned(),
            group,
            rotation,
            translation,
            edges,
            centre,
        })
    }

    fn world(&self, p: DVec2) -> DVec3 {
        self.rotation * p.extend(0.0) + self.translation
    }

    /// The piece seen from outside, and where its edges went.
    fn lay(&self, axes: &Axes, units: Units) -> Option<(ImportedPiece, Laid)> {
        let normal = self.rotation * DVec3::Z;
        let axis = axes.centre(self.group);
        let arm = axes.arm(self.group);
        // From the axis the panel goes around to a point of the panel.
        let away = |p: DVec3| {
            let mut d = p - axis;
            match arm {
                Some(a) => d -= a.along * d.dot(a.along),
                None => d.y = 0.0,
            }
            if d.length() > TINY { d } else { normal }
        };
        let outward = if normal.dot(away(self.centre)) >= 0.0 {
            normal
        } else {
            -normal
        };
        // The pattern's +y: up, or up the arm towards the shoulder.
        let up = arm.map_or(DVec3::Y, |a| -a.along);
        let in_plane = up - outward * up.dot(outward);
        let e_y = if in_plane.length() > 0.1 {
            in_plane.normalize()
        } else {
            // A panel across that direction keeps its own +y.
            self.rotation * DVec3::Y
        };
        let e_x = e_y.cross(outward);
        let map = |p: DVec2| {
            let w = self.rotation * p.extend(0.0);
            DVec2::new(w.dot(e_x), w.dot(e_y)) * units.mm
        };

        let mut start = None;
        let mut segments = Vec::new();
        let mut runs = Vec::with_capacity(self.edges.len());
        for (from, segs) in &self.edges {
            start.get_or_insert(map(*from));
            let end = segs.last().map_or(*from, PathSegment::end);
            runs.push(Run {
                first: segments.len(),
                count: segs.len(),
                from: self.world(*from),
                to: self.world(end),
            });
            segments.extend(segs.iter().map(|s| mapped(s, &map)));
        }
        let mut outline = Path {
            start: start?,
            segments,
        };
        // Stored counter-clockwise: walked the other way, each edge's run
        // is mirrored on the outline and its ends swap.
        if polygon::signed_area(&outline.polyline()) < 0.0 {
            outline = reversed(&outline);
            let n = outline.segments.len();
            for r in &mut runs {
                r.first = n - r.first - r.count;
                std::mem::swap(&mut r.from, &mut r.to);
            }
        }

        let corners: Vec<DVec3> = self.edges.iter().map(|(s, _)| self.world(*s)).collect();
        let top_cm = match arm {
            // The top along the arm: the corner furthest towards the
            // shoulder.
            Some(_) => {
                corners
                    .iter()
                    .max_by(|a, b| a.dot(e_y).total_cmp(&b.dot(e_y)))?
                    .y
            }
            None => corners
                .iter()
                .map(|c| c.y)
                .fold(f64::NEG_INFINITY, f64::max),
        } * units.cm;
        // A panel laid out below the floor (a long ruffle) starts just
        // above it.
        let top_cm = top_cm.max(MIN_TOP_CM);
        // The piece's horizontal centre goes to the angle: the middle of
        // its outline's bounding box, back in 3D.
        let b = polygon::bounding_box(&outline.polyline())?;
        let mid = (b.min + b.max) / 2.0 / units.mm;
        let to = away(self.translation + e_x * mid.x + e_y * mid.y);
        let angle = match arm {
            Some(a) => to.dot(a.across).atan2(to.dot(a.out)),
            None => to.x.atan2(to.z),
        };
        let around = match self.group {
            Group::Body => Around::Body,
            Group::Leg(s) if s > 0 => Around::LeftLeg,
            Group::Leg(_) => Around::RightLeg,
            Group::Arm(s) if s > 0 => Around::LeftArm,
            Group::Arm(_) => Around::RightArm,
        };
        let placement = Placement {
            around,
            angle_deg: angle.to_degrees().rem_euclid(360.0),
            top_cm,
            offset_mm: OFFSET_MM,
            centre_x_mm: None,
            pose: None,
        };
        let piece = ImportedPiece {
            name: Some(self.name.clone()),
            outline,
            seam_allowance_mm: 0.0,
            grain: None,
            notches: Vec::new(),
            internal_lines: Vec::new(),
            placement: Some(placement),
        };
        Some((piece, Laid { runs }))
    }
}

/// An arm's frame (as `drape`'s arm wrap): `along` down the arm, `out`
/// its outer side, `across` a quarter turn from it towards the back.
#[derive(Clone, Copy)]
struct ArmFrame {
    along: DVec3,
    out: DVec3,
    across: DVec3,
}

/// The axes the panels go around: the middle of each group's centres
/// (not their mean, which leans towards the side with more panels); the
/// body's on its own axis, x = 0.
struct Axes {
    centres: BTreeMap<Group, DVec3>,
}

impl Axes {
    fn of(panels: &[Panel]) -> Axes {
        let mut spans: BTreeMap<Group, (DVec3, DVec3)> = BTreeMap::new();
        for p in panels {
            let s = spans.entry(p.group).or_insert((p.centre, p.centre));
            s.0 = s.0.min(p.centre);
            s.1 = s.1.max(p.centre);
        }
        Axes {
            centres: spans
                .into_iter()
                .map(|(g, (lo, hi))| {
                    let mut mid = (lo + hi) / 2.0;
                    if g == Group::Body {
                        mid.x = 0.0;
                    }
                    (g, mid)
                })
                .collect(),
        }
    }

    fn centre(&self, group: Group) -> DVec3 {
        self.centres.get(&group).copied().unwrap_or_default()
    }

    fn arm(&self, group: Group) -> Option<ArmFrame> {
        let Group::Arm(_) = group else {
            return None;
        };
        let side = group.side();
        let drop = ARM_DROP_DEG.to_radians();
        let along = DVec3::new(side * drop.cos(), -drop.sin(), 0.0);
        let out = (DVec3::X * side - along * (along.x * side)).normalize_or(DVec3::X * side);
        let front = (DVec3::Z - along * along.z - out * out.z).normalize_or(DVec3::Z);
        Some(ArmFrame {
            along,
            out,
            across: -front * side,
        })
    }
}

/// GarmentCode's rotation: intrinsic x, y, z Euler angles in degrees
/// (R = Rz · Ry · Rx).
fn euler_xyz(deg: DVec3) -> DMat3 {
    DMat3::from_rotation_z(deg.z.to_radians())
        * DMat3::from_rotation_y(deg.y.to_radians())
        * DMat3::from_rotation_x(deg.x.to_radians())
}

fn pair(v: &Value) -> Option<DVec2> {
    let a = v.as_array()?;
    let p = DVec2::new(a.first()?.as_f64()?, a.get(1)?.as_f64()?);
    p.is_finite().then_some(p)
}

fn triple(v: &Value) -> Option<DVec3> {
    let a = v.as_array()?;
    let p = DVec3::new(
        a.first()?.as_f64()?,
        a.get(1)?.as_f64()?,
        a.get(2)?.as_f64()?,
    );
    p.is_finite().then_some(p)
}

/// The segments of an edge from `s` to `t`. Control points are given
/// relative to the edge unless `absolute`: `[a, b]` is `s + a·(t − s) +
/// b·perp`, `perp` the edge turned a quarter left (same length).
fn curve(
    s: DVec2,
    t: DVec2,
    curvature: Option<&Value>,
    absolute: bool,
) -> Option<Vec<PathSegment>> {
    let chord = t - s;
    let at = |c: DVec2| {
        if absolute {
            c
        } else {
            s + chord * c.x + chord.perp() * c.y
        }
    };
    let line = || vec![PathSegment::Line { to: t }];
    let Some(c) = curvature else {
        return Some(line());
    };
    // An older file: a bare control point, a quadratic curve.
    let (kind, params) = match c {
        Value::Array(_) => ("quadratic", c),
        Value::Null => return Some(line()),
        _ => (c.get("type")?.as_str()?, c.get("params")?),
    };
    match kind {
        "quadratic" => {
            // The control point, alone or as the first parameter.
            let q = at(pair(params).or_else(|| pair(params.get(0)?))?);
            Some(vec![PathSegment::Cubic {
                c1: s + (q - s) * (2.0 / 3.0),
                c2: t + (q - t) * (2.0 / 3.0),
                to: t,
            }])
        }
        "cubic" => Some(vec![PathSegment::Cubic {
            c1: at(pair(params.get(0)?)?),
            c2: at(pair(params.get(1)?)?),
            to: t,
        }]),
        "circle" => {
            let radius = params.get(0)?.as_f64()?;
            let flag = |k: usize| {
                params
                    .get(k)
                    .and_then(|f| f.as_f64().map(|x| x != 0.0).or_else(|| f.as_bool()))
            };
            Some(arc(s, t, radius, flag(1)?, flag(2)?))
        }
        _ => None,
    }
}

/// A circular arc from `s` to `t` of `radius`, bulging to the right of
/// the chord when `right`, the larger arc when `large`, as cubic pieces
/// of at most a quarter turn (Bézier circle approximation, control
/// distance 4/3·tan(θ/4)·r).
fn arc(s: DVec2, t: DVec2, radius: f64, large: bool, right: bool) -> Vec<PathSegment> {
    let chord = t - s;
    let length = chord.length();
    if !(length > TINY && radius.is_finite() && radius > 0.0) {
        return vec![PathSegment::Line { to: t }];
    }
    let half = length / 2.0;
    let r = radius.max(half);
    let left = chord.perp() / length;
    let bulge = if right { -left } else { left };
    let rise = (r * r - half * half).max(0.0).sqrt();
    let mid = (s + t) / 2.0;
    let centre = if large {
        mid + bulge * rise
    } else {
        mid - bulge * rise
    };
    let small = 2.0 * (half / r).clamp(-1.0, 1.0).asin();
    let sweep = if large { 2.0 * PI - small } else { small };
    let apex = centre + bulge * r;
    // Turn from `s` towards the apex.
    let turn = if (s - centre).perp_dot(apex - centre) >= 0.0 {
        1.0
    } else {
        -1.0
    };
    let pieces = (sweep / FRAC_PI_2).ceil().max(1.0);
    let step = turn * sweep / pieces;
    let k = 4.0 / 3.0 * (step / 4.0).tan();
    let a0 = (s - centre).to_angle();
    let at = |a: f64| centre + DVec2::from_angle(a) * r;
    let tangent = |a: f64| DVec2::from_angle(a).perp() * r;
    let n = pieces as usize;
    (0..n)
        .map(|i| {
            let (a, b) = (a0 + step * i as f64, a0 + step * (i + 1) as f64);
            let to = if i + 1 == n { t } else { at(b) };
            PathSegment::Cubic {
                c1: at(a) + tangent(a) * k,
                c2: to - tangent(b) * k,
                to,
            }
        })
        .collect()
}

fn mapped(s: &PathSegment, f: &impl Fn(DVec2) -> DVec2) -> PathSegment {
    match s {
        PathSegment::Line { to } => PathSegment::Line { to: f(*to) },
        PathSegment::Cubic { c1, c2, to } => PathSegment::Cubic {
            c1: f(*c1),
            c2: f(*c2),
            to: f(*to),
        },
    }
}

/// A closed path walked the other way, from the same start.
fn reversed(path: &Path) -> Path {
    let mut starts = vec![path.start];
    starts.extend(path.segments.iter().map(PathSegment::end));
    let segments = path
        .segments
        .iter()
        .enumerate()
        .rev()
        .map(|(i, s)| {
            let to = starts.get(i).copied().unwrap_or(path.start);
            match s {
                PathSegment::Line { .. } => PathSegment::Line { to },
                PathSegment::Cubic { c1, c2, .. } => PathSegment::Cubic {
                    c1: *c2,
                    c2: *c1,
                    to,
                },
            }
        })
        .collect();
    Path {
        start: path.start,
        segments,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A skirt: a front and a back, sewn at both sides; the back drawn
    /// as GarmentCode does, facing the same way as the front.
    const SKIRT: &str = r#"{
      "pattern": {
        "panels": {
          "front": {
            "translation": [-25, 40, 15], "rotation": [0, 0, 0], "label": "leg",
            "vertices": [[0, 0], [50, 0], [45, 60], [5, 60]],
            "edges": [
              {"endpoints": [0, 1], "curvature": {"type": "quadratic", "params": [[0.5, -0.05]]}},
              {"endpoints": [1, 2]},
              {"endpoints": [2, 3], "curvature": {"type": "circle", "params": [40, 0, 1]}},
              {"endpoints": [3, 0]}
            ]
          },
          "back": {
            "translation": [-25, 40, -15], "rotation": [0, 0, 0], "label": "leg",
            "vertices": [[0, 0], [50, 0], [45, 60], [5, 60]],
            "edges": [
              {"endpoints": [0, 1]}, {"endpoints": [1, 2]},
              {"endpoints": [2, 3], "curvature": {"type": "cubic", "params": [[0.3, 0.1], [0.7, 0.1]]}},
              {"endpoints": [3, 0]}
            ]
          }
        },
        "stitches": [
          [{"panel": "front", "edge": 1}, {"panel": "back", "edge": 1}],
          [{"panel": "front", "edge": 3}, {"panel": "back", "edge": 3}],
          [{"panel": "front", "edge": 0}, {"panel": "nowhere", "edge": 0}]
        ],
        "panel_order": ["front", "back"]
      },
      "properties": {"curvature_coords": "relative", "units_in_meter": 100}
    }"#;

    fn skirt() -> ImportedPattern {
        read(SKIRT.as_bytes()).unwrap()
    }

    fn bounds(p: &ImportedPiece) -> r3d_geom::Aabb {
        polygon::bounding_box(&p.outline.polyline()).unwrap()
    }

    #[test]
    fn pieces_in_millimetres_counter_clockwise_and_placed() {
        let p = skirt();
        assert_eq!(p.pieces.len(), 2);
        for piece in &p.pieces {
            assert!(polygon::signed_area(&piece.outline.polyline()) > 0.0);
            let b = bounds(piece);
            assert!((b.max.x - b.min.x - 500.0).abs() < 1.0, "{b:?}");
            assert!(b.max.y - b.min.y >= 600.0, "{b:?}");
        }
        let front = p.pieces[0].placement.unwrap();
        let back = p.pieces[1].placement.unwrap();
        assert_eq!(front.around, Around::Body);
        assert!(front.angle_deg.abs() < 1e-9, "{front:?}");
        assert!((back.angle_deg - 180.0).abs() < 1e-9, "{back:?}");
        assert!((front.top_cm - 100.0).abs() < 1e-9);
    }

    #[test]
    fn the_back_is_seen_from_outside() {
        // From behind, the back's first corner (its local origin, on the
        // body's right) is on the viewer's right: the outline's +x side,
        // as our pieces are drawn.
        let p = skirt();
        let back = &p.pieces[1];
        let b = bounds(back);
        assert!((back.outline.start.x - b.max.x).abs() < 1e-6, "{b:?}");
        let front = &p.pieces[0];
        assert!((front.outline.start.x - bounds(front).min.x).abs() < 1e-6);
    }

    #[test]
    fn stitches_become_seams_matched_end_to_end() {
        let p = skirt();
        // The one to a missing panel is left out.
        assert_eq!(p.seams.len(), 2);
        assert_eq!(p.ignored, 1);
        for seam in &p.seams {
            // The back, turned to be seen from outside, walks its sides
            // the other way: its run starts where the front's ends.
            assert!(seam.reversed, "{seam:?}");
            assert_eq!((seam.a.piece, seam.b.piece), (0, 1));
        }
        // The front's arc (edge 2) is one cubic per quarter turn at most.
        assert_eq!(p.pieces[0].outline.segments.len(), 4);
    }

    #[test]
    fn arcs_bulge_on_the_side_they_say() {
        let s = DVec2::ZERO;
        let t = DVec2::new(10.0, 0.0);
        let mid = |segs: &[PathSegment]| {
            let mut pts = vec![s];
            let mut at = s;
            for seg in segs {
                if let PathSegment::Cubic { c1, c2, to } = seg {
                    r3d_geom::CubicBez::new(at, *c1, *c2, *to).flatten_into(0.01, &mut pts);
                }
                at = seg.end();
            }
            pts.iter()
                .map(|p| p.y)
                .fold(0.0, |a: f64, y| if y.abs() > a.abs() { y } else { a })
        };
        // Radius 5 on a 10 chord: a half circle, 5 to the left (+y).
        let left = arc(s, t, 5.0, false, false);
        assert!((mid(&left) - 5.0).abs() < 0.01, "{left:?}");
        let right = arc(s, t, 5.0, false, true);
        assert!((mid(&right) + 5.0).abs() < 0.01);
        // The large arc of radius 10 rises 10 + √75 to the left.
        let large = arc(s, t, 10.0, true, false);
        assert!((mid(&large) - (10.0 + 75f64.sqrt())).abs() < 0.02);
        assert_eq!(large.last().map(PathSegment::end), Some(t));
    }

    #[test]
    fn sleeves_go_around_their_arm() {
        let json = r#"{"pattern": {"panels": {
            "left_sleeve_f": {"translation": [20, 130, 5], "rotation": [0, 0, 45], "label": "arm",
              "vertices": [[0, 0], [20, 0], [20, 40], [0, 40]],
              "edges": [{"endpoints": [0, 1]}, {"endpoints": [1, 2]}, {"endpoints": [2, 3]}, {"endpoints": [3, 0]}]},
            "left_sleeve_b": {"translation": [20, 130, -5], "rotation": [0, 0, 45], "label": "arm",
              "vertices": [[0, 0], [20, 0], [20, 40], [0, 40]],
              "edges": [{"endpoints": [0, 1]}, {"endpoints": [1, 2]}, {"endpoints": [2, 3]}, {"endpoints": [3, 0]}]}
          }, "stitches": []}}"#;
        let p = read(json.as_bytes()).unwrap();
        let placed = |name: &str| {
            p.pieces
                .iter()
                .find(|x| x.name.as_deref() == Some(name))
                .and_then(|x| x.placement)
                .unwrap()
        };
        let (front, back) = (placed("left_sleeve_f"), placed("left_sleeve_b"));
        assert_eq!(front.around, Around::LeftArm);
        // Our left arm: 270° is its front, 90° its back.
        assert!((front.angle_deg - 270.0).abs() < 1.0, "{front:?}");
        assert!((back.angle_deg - 90.0).abs() < 1.0, "{back:?}");
    }

    #[test]
    fn broken_files_are_refused_not_crashed() {
        assert!(read(b"not json").is_err());
        assert!(read(br#"{"pattern": {}}"#).is_err());
        let open = r#"{"pattern": {"panels": {"p": {"translation": [0,0,0], "rotation": [0,0,0],
            "vertices": [[0,0],[1,0],[1,1]], "edges": [{"endpoints": [0,1]}, {"endpoints": [2,0]}]}}}}"#;
        assert_eq!(read(open.as_bytes()), Err(ImportError::NoPieces));
    }
}
