//! Skintight sewing pieces cut from a body's surface.
//!
//! A garment that clings to the body (leggings, a catsuit, a latex
//! sleeve) is cut from the body itself: its surface is divided into
//! regions and each region is flattened. A body is not developable (its
//! Gaussian curvature is not zero), so every flattening distorts; the
//! stretch fabric the pieces are cut for takes up what remains, and the
//! distortion is measured and reported, never hidden.
//!
//! **Method: a constrained strip, not a general parameterization.**
//! General surface flattenings (LSCM, Lévy, Petitjean, Ray and Maillot,
//! "Least squares conformal maps for automatic texture atlas
//! generation", ACM TOG 21(3), 2002; ARAP, Liu, Zhang, Yin, Xu, "A local
//! / global approach to mesh parameterization", Computer Graphics Forum
//! 27(5), 2008) have no control over the *length of the seams*: two
//! regions sewn along a chain come out with chains that differ by the
//! local shear, and a leg's two halves would not close. A body region
//! here is a tube (a leg, an arm) or a half-tube (the front or the back
//! of the legs and the trunk), and a tailor's skintight block is
//! exactly a strip of such a tube: we slice the surface by parallel
//! planes (the *rings*, 1 cm apart), cut each ring at the seam
//! lines, sample the arc between the cuts at equal arc length (the
//! *columns*), and lay the grid out with
//!
//! * every ring at its true arc length (the circumference direction is
//!   isometric), centred on the piece's vertical axis;
//! * the height of each ring along the two seam edges chosen so that the
//!   edge polyline has *exactly* the length of the body chain it is cut
//!   from (the seam direction is isometric), and the rings between the
//!   edges at the linear blend of the two heights.
//!
//! The two pieces on either side of a seam are cut along the same chain
//! of the body, hence their edges have the same length however they
//! drift (this is what "seams matched" means in the tests, to a
//! millimetre). The price is that the interior is not conformal: the
//! cells are sheared where the two edges of a piece have different
//! lengths (the side seam of a hip is longer than the inseam). That
//! shear is the measured distortion. It is the method of the reference
//! prototype this code was adapted from (a rings × meridians wrap of an
//! implicit body), with the seam edges made exact.
//!
//! Distortion per triangle is the singular values of the map from the
//! body's triangle to its flat image (Hormann, Lévy, Sheffer, "Mesh
//! parameterization: theory and practice", SIGGRAPH 2007 course notes,
//! §4): the area ratio σ1·σ2 and the stretch `max(σ1, 1/σ2)`.
//!
//! Negative ease (the *reduction*) scales the flat pieces: the
//! circumference direction by `1 − rc`, the length direction by `1 − rl`,
//! applied inside the layout so that the seam chains stay equal.
//!
//! The pattern is always cut from the body as given (the rest pose):
//! a bent knee is draped on the simulation side, from a straight-leg
//! pattern, as real leggings are worn.
//!
//! Units: metres (`f32` positions in, `f64` inside), pieces out in
//! millimetres, y up, counter-clockwise, seen from outside the body.

use std::collections::HashMap;
use std::fmt;

use glam::{DVec2, DVec3, Vec3};

/// Distance between two rings (m).
pub const RING_STEP_M: f64 = 0.01;
/// Points across a piece (the arc between its two cuts is sampled at
/// this many equal steps).
pub const COLUMNS: usize = 32;
/// Default tolerance when simplifying an outline (mm).
pub const SIMPLIFY_MM: f64 = 0.6;
/// Marks the height where a leg's loop is the narrowest above the foot
/// (the ankle): searched between these fractions of the stature.
const ANKLE_SEARCH: (f64, f64) = (0.03, 0.14);
/// A ring whose loop is this much longer than the one under it has met
/// another part of the body (an arm against the trunk): the piece stops
/// below it.
const MERGE_RATIO: f64 = 1.1;
/// Rings dropped under the one where another body part joined.
const STOP_MARGIN: usize = 2;
/// A sleeve starts this far up the forearm from the wrist joint (m), the
/// hand's thumb and fingers being no part of it.
/// Where the sleeve ends under the shoulder, as a fraction of the way
/// from the elbow to the shoulder joint.
const ARMPIT_FRACTION: f64 = 0.7;
/// Sections dropped at the top of a sleeve.
const ARMPIT_TRIM: usize = 3;
/// The longest arm followed (sections).
const MAX_ARM_RINGS: usize = 90;
/// A section this much longer than the one above it is the hand's.
const HAND_RATIO: f64 = 1.15;
/// How far from the guide axis a sleeve's section may lie (m).
const ARM_REACH_M: f64 = 0.08;

/// Why a region could not be cut.
#[derive(Debug, Clone, PartialEq)]
pub enum SkintightError {
    /// No closed outline of the body around the region's axis at this
    /// height (mm), for this region.
    NoSection { region: &'static str, at_mm: f64 },
    /// The region ends up too short (fewer than 3 rings).
    TooShort { region: &'static str },
    /// The mesh or the landmarks are not usable.
    BadInput(&'static str),
}

impl fmt::Display for SkintightError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::NoSection { region, at_mm } => write!(
                f,
                "the body has no closed section at {at_mm:.0} mm for the {region}"
            ),
            Self::TooShort { region } => write!(f, "the {region} would be too short to cut"),
            Self::BadInput(why) => write!(f, "{why}"),
        }
    }
}

impl std::error::Error for SkintightError {}

/// The body surface, at rest, in metres, feet on the floor (y = 0), the
/// body facing +z with its left on +x.
#[derive(Debug, Clone, Copy)]
pub struct BodyMesh<'a> {
    pub positions: &'a [Vec3],
    pub triangles: &'a [[u32; 3]],
    /// The same vertices with the body posed (a bent knee), if the pattern
    /// is to be flattened from it: the cuts are chosen on the body at
    /// rest, and the pieces take the lengths of the same cuts on the
    /// posed body, so the front of a bent knee is cut longer and the back
    /// shorter, like pre-curved leather trousers.
    pub posed: Option<&'a [Vec3]>,
}

/// Where the body's limbs are (m): the axes the regions are cut around.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Landmarks {
    /// Each leg's thigh and shin middles, left (+x) first.
    pub legs: [[Vec3; 2]; 2],
    /// Each arm's shoulder, elbow and wrist, left (+x) first.
    pub arms: [[Vec3; 3]; 2],
    /// Height of the crotch.
    pub crotch: f32,
}

/// What to cut.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Options {
    /// The legs, from the ankle.
    pub legs: bool,
    /// The trunk, up to the armpits (with `legs`, in the same pieces).
    pub torso: bool,
    /// Sleeves, from the wrists.
    pub arms: bool,
    /// Height (m) where the legs and trunk pieces end; `None`: the
    /// armpits with `torso`, the waist height given otherwise.
    pub top: Option<f32>,
    /// Height (m) of the waist, where a pair of leggings ends.
    pub waist: f32,
    /// Shrink of the circumferences, 0 to 0.5.
    pub reduction_circumference: f64,
    /// Shrink of the lengths, 0 to 0.5.
    pub reduction_length: f64,
    /// Outline simplification tolerance (mm).
    pub simplify_mm: f64,
}

/// Which part of a piece's outline.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Edge {
    Hem,
    Top,
    /// Down a leg's inner side, ending at the crotch.
    Inseam,
    /// The median line above the crotch, front or back.
    Centre,
    /// The side seam of the legs and the trunk.
    Side,
    /// The short step between the inseam and the centre line at the
    /// crotch: not sewn.
    Crotch,
    /// A sleeve's closing seam: its two sides.
    Underarm(u8),
}

/// A run of an outline's edges: `edges` edges from `first`, around the
/// outline.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Run {
    pub edge: Edge,
    pub first: usize,
    pub edges: usize,
}

/// Which piece of the pattern.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Kind {
    /// The front or the back of one side of the body, from the legs up.
    Front,
    Back,
    Sleeve,
}

/// How far a piece is from an isometric flattening of its body region
/// (the reduction taken out), over its triangles.
#[derive(Debug, Clone, Copy, PartialEq, Default)]
pub struct Distortion {
    pub triangles: usize,
    /// Triangles turned over (should be 0).
    pub flipped: usize,
    /// Flat area over body area.
    pub area_min: f64,
    pub area_max: f64,
    pub area_p95: f64,
    /// The largest length change factor in any direction, at least 1
    /// (1.05 = a length is stretched or squeezed by 5 %).
    pub stretch_max: f64,
    pub stretch_p95: f64,
    pub stretch_mean: f64,
    /// Ring (from the bottom) of the most stretched triangle.
    pub worst_ring: usize,
    /// The cells across the crotch's step, left out of the figures
    /// above.
    pub crotch_cells: usize,
}

/// One flat piece.
#[derive(Debug, Clone, PartialEq)]
pub struct Piece {
    pub name: String,
    pub kind: Kind,
    /// +1 the body's left, -1 its right.
    pub side: i8,
    /// Counter-clockwise outline (mm, y up), the pattern's `x = 0` the
    /// piece's vertical centre line, its lowest point `y = 0`.
    pub outline: Vec<DVec2>,
    pub runs: Vec<Run>,
    pub distortion: Distortion,
    /// Height (m) of the highest point of the piece on the body.
    pub top: f64,
    /// Height (m) of its lowest.
    pub bottom: f64,
}

/// Two outline runs sewn together, each walked from the bottom of the
/// body up.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Join {
    pub a: (usize, Edge),
    pub b: (usize, Edge),
}

/// The pieces and how they join.
#[derive(Debug, Clone, PartialEq, Default)]
pub struct Skintight {
    pub pieces: Vec<Piece>,
    pub joins: Vec<Join>,
}

// ---------------------------------------------------------------------
// Slicing a surface.

/// A plane with a 2D frame: `to2` gives a point's coordinates in it.
#[derive(Debug, Clone, Copy)]
struct Plane {
    origin: DVec3,
    u: DVec3,
    v: DVec3,
}

impl Plane {
    fn normal(&self) -> DVec3 {
        self.u.cross(self.v).normalize_or_zero()
    }

    fn to2(&self, p: DVec3) -> DVec2 {
        let d = p - self.origin;
        DVec2::new(d.dot(self.u), d.dot(self.v))
    }

    /// The plane through `origin` with normal `n`.
    fn through(origin: DVec3, n: DVec3) -> Self {
        let n = n.normalize_or(DVec3::Y);
        let helper = if n.y.abs() < 0.9 { DVec3::Y } else { DVec3::Z };
        let u = n.cross(helper).normalize_or_zero();
        Self {
            origin,
            u,
            v: n.cross(u),
        }
    }

    /// The horizontal plane at height `y`, 2D coordinates (z, x).
    fn horizontal(y: f64) -> Self {
        Self {
            origin: DVec3::new(0.0, y, 0.0),
            u: DVec3::Z,
            v: DVec3::X,
        }
    }
}

/// A closed polyline on a plane.
#[derive(Debug, Clone)]
struct Loop {
    p: Vec<DVec3>,
    /// The same points on the posed body (`p` itself without a pose).
    w: Vec<DVec3>,
    q: Vec<DVec2>,
    /// Arc length at each point; one more entry than points.
    cum: Vec<f64>,
}

impl Loop {
    fn new(p: Vec<DVec3>, w: Vec<DVec3>, plane: &Plane) -> Self {
        let q: Vec<DVec2> = p.iter().map(|x| plane.to2(*x)).collect();
        let mut cum = Vec::with_capacity(p.len() + 1);
        cum.push(0.0);
        let mut at = 0.0;
        for (i, a) in p.iter().enumerate() {
            let b = p.get((i + 1) % p.len()).copied().unwrap_or(*a);
            at += a.distance(b);
            cum.push(at);
        }
        Self { p, w, q, cum }
    }

    fn length(&self) -> f64 {
        self.cum.last().copied().unwrap_or(0.0)
    }

    /// The point at arc length `s` (wrapping).
    fn point(&self, s: f64) -> DVec3 {
        self.point_in(&self.p, s)
    }

    /// [`Loop::point`] on the posed body.
    fn point_w(&self, s: f64) -> DVec3 {
        self.point_in(&self.w, s)
    }

    fn point_in(&self, pts: &[DVec3], s: f64) -> DVec3 {
        let total = self.length();
        if total <= 0.0 || pts.is_empty() {
            return pts.first().copied().unwrap_or_default();
        }
        let s = s.rem_euclid(total);
        let i = self.cum.partition_point(|c| *c <= s).saturating_sub(1);
        let i = i.min(pts.len() - 1);
        let a = pts.get(i).copied().unwrap_or_default();
        let b = pts.get((i + 1) % pts.len()).copied().unwrap_or(a);
        let (c0, c1) = (
            self.cum.get(i).copied().unwrap_or(0.0),
            self.cum.get(i + 1).copied().unwrap_or(total),
        );
        let t = if c1 > c0 { (s - c0) / (c1 - c0) } else { 0.0 };
        a.lerp(b, t)
    }

    /// Whether the 2D point is inside (even-odd rule).
    fn contains(&self, o: DVec2) -> bool {
        let n = self.q.len();
        let mut inside = false;
        for i in 0..n {
            let (a, b) = (self.q[i], self.q[(i + 1) % n]);
            if (a.y > o.y) != (b.y > o.y) {
                let x = a.x + (o.y - a.y) / (b.y - a.y) * (b.x - a.x);
                if x > o.x {
                    inside = !inside;
                }
            }
        }
        inside
    }

    fn area(&self) -> f64 {
        let n = self.q.len();
        (0..n)
            .map(|i| {
                let (a, b) = (self.q[i], self.q[(i + 1) % n]);
                a.x * b.y - b.x * a.y
            })
            .sum::<f64>()
            .abs()
            / 2.0
    }

    /// Every crossing of the line `o + t d` with the loop: `(t, s)`.
    fn hits(&self, o: DVec2, d: DVec2) -> Vec<(f64, f64)> {
        let n = self.q.len();
        let mut out = Vec::new();
        for i in 0..n {
            let (a, b) = (self.q[i], self.q[(i + 1) % n]);
            let e = b - a;
            let den = d.perp_dot(e);
            if den.abs() < 1e-15 {
                continue;
            }
            let w = a - o;
            let t = w.perp_dot(e) / den;
            let u = w.perp_dot(d) / den;
            if (0.0..1.0).contains(&u) {
                out.push((t, self.cum[i] + u * e.length()));
            }
        }
        out
    }

    /// Arc length where the ray from `o` along `d` first leaves the loop.
    fn exit(&self, o: DVec2, d: DVec2) -> Option<f64> {
        self.hits(o, d)
            .into_iter()
            .filter(|(t, _)| *t > 0.0)
            .min_by(|a, b| a.0.total_cmp(&b.0))
            .map(|(_, s)| s)
    }

    /// `n + 1` points at equal arc length from `s0` to `s1`, forward or
    /// backward round the loop.
    fn arc(&self, s0: f64, s1: f64, forward: bool, n: usize) -> Vec<DVec3> {
        self.arc_in(false, s0, s1, forward, n)
    }

    /// [`Loop::arc`] on the posed body (the arc is the rest body's).
    fn arc_w(&self, s0: f64, s1: f64, forward: bool, n: usize) -> Vec<DVec3> {
        self.arc_in(true, s0, s1, forward, n)
    }

    fn arc_in(&self, posed: bool, s0: f64, s1: f64, forward: bool, n: usize) -> Vec<DVec3> {
        let total = self.length();
        let span = if forward {
            (s1 - s0).rem_euclid(total)
        } else {
            (s0 - s1).rem_euclid(total)
        };
        (0..=n)
            .map(|k| {
                let d = span * k as f64 / n as f64;
                let s = if forward { s0 + d } else { s0 - d };
                if posed {
                    self.point_w(s)
                } else {
                    self.point(s)
                }
            })
            .collect()
    }

    /// `n + 1` points at equal arc length once round the loop from `s0`,
    /// back to where it started.
    fn round(&self, s0: f64, n: usize) -> Vec<DVec3> {
        let total = self.length();
        (0..=n)
            .map(|k| self.point(s0 + total * k as f64 / n as f64))
            .collect()
    }

    /// Whether `s` lies on the arc from `s0` to `s1`.
    fn on_arc(&self, s: f64, s0: f64, s1: f64, forward: bool) -> bool {
        let total = self.length();
        let (span, at) = if forward {
            ((s1 - s0).rem_euclid(total), (s - s0).rem_euclid(total))
        } else {
            ((s0 - s1).rem_euclid(total), (s0 - s).rem_euclid(total))
        };
        at <= span
    }
}

/// The closed outlines where `plane` cuts the surface.
fn slice(positions: &[DVec3], triangles: &[[u32; 3]], plane: &Plane) -> Vec<Loop> {
    slice_posed(positions, positions, triangles, plane)
}

/// [`slice`], each point also found on the same triangle edge of the
/// `posed` positions.
fn slice_posed(
    positions: &[DVec3],
    posed: &[DVec3],
    triangles: &[[u32; 3]],
    plane: &Plane,
) -> Vec<Loop> {
    let n = plane.normal();
    let dist: Vec<f64> = positions
        .iter()
        .map(|p| (*p - plane.origin).dot(n))
        .collect();
    type Key = (u32, u32);
    let mut points: HashMap<Key, (DVec3, DVec3)> = HashMap::new();
    let mut segments: Vec<(Key, Key)> = Vec::new();
    for t in triangles {
        let mut hit: [Option<Key>; 2] = [None, None];
        let mut found = 0;
        for k in 0..3 {
            let (a, b) = (t[k], t[(k + 1) % 3]);
            let (da, db) = match (dist.get(a as usize), dist.get(b as usize)) {
                (Some(x), Some(y)) => (*x, *y),
                _ => continue,
            };
            if (da >= 0.0) == (db >= 0.0) {
                continue;
            }
            let key = (a.min(b), a.max(b));
            points.entry(key).or_insert_with(|| {
                let (pa, pb) = (
                    positions.get(a as usize).copied().unwrap_or_default(),
                    positions.get(b as usize).copied().unwrap_or_default(),
                );
                let t = da / (da - db);
                let (wa, wb) = (
                    posed.get(a as usize).copied().unwrap_or(pa),
                    posed.get(b as usize).copied().unwrap_or(pb),
                );
                (pa.lerp(pb, t), wa.lerp(wb, t))
            });
            if found < 2 {
                hit[found] = Some(key);
            }
            found += 1;
        }
        if let [Some(a), Some(b)] = hit
            && found == 2
        {
            segments.push((a, b));
        }
    }
    let mut at: HashMap<Key, Vec<usize>> = HashMap::new();
    for (i, (a, b)) in segments.iter().enumerate() {
        at.entry(*a).or_default().push(i);
        at.entry(*b).or_default().push(i);
    }
    let mut used = vec![false; segments.len()];
    let mut loops = Vec::new();
    for start in 0..segments.len() {
        if used[start] {
            continue;
        }
        used[start] = true;
        let (first, mut cur) = segments[start];
        let mut keys = vec![first];
        let mut closed = false;
        loop {
            if cur == first {
                closed = true;
                break;
            }
            keys.push(cur);
            let next = at
                .get(&cur)
                .and_then(|v| v.iter().copied().find(|s| !used[*s]));
            let Some(s) = next else { break };
            used[s] = true;
            let (a, b) = segments[s];
            cur = if a == cur { b } else { a };
        }
        if closed && keys.len() >= 3 {
            let both: Vec<(DVec3, DVec3)> =
                keys.iter().filter_map(|k| points.get(k).copied()).collect();
            if both.len() >= 3 {
                let (pts, wts) = both.into_iter().unzip();
                loops.push(Loop::new(pts, wts, plane));
            }
        }
    }
    loops
}

/// The loop that contains `o`, the longest if several.
fn containing(loops: &[Loop], o: DVec2) -> Option<&Loop> {
    loops
        .iter()
        .filter(|l| l.contains(o))
        .max_by(|a, b| a.area().total_cmp(&b.area()))
}

// ---------------------------------------------------------------------
// Layout.

/// A strip of rings: `rings[r][j]` is a body point, ring `r` going up,
/// column `j` going right as the piece is seen from outside.
struct Strip {
    rings: Vec<Vec<DVec3>>,
    /// Unit direction up the region at each ring.
    up: Vec<DVec3>,
    /// The ring where the left or the right column's chain jumps (the
    /// crotch), and which of the two.
    link: Option<(usize, [bool; 2])>,
}

/// The flat grid of a strip (mm) and its reduction.
fn lay_out(strip: &Strip, rc: f64, rl: f64) -> Vec<Vec<DVec2>> {
    let rings = &strip.rings;
    let cols = rings.first().map_or(0, |r| r.len().saturating_sub(1));
    let width = |ring: &Vec<DVec3>| -> f64 {
        // Chord sum of the sampled arc: its true length to within the
        // sampling.
        ring.windows(2).map(|w| w[0].distance(w[1])).sum::<f64>()
    };
    let n = rings.len();
    let mut w: Vec<f64> = rings.iter().map(|r| width(r) * (1.0 - rc)).collect();
    // The length each edge must keep from ring to ring: the body chain's
    // own, shortened by the reductions (`None`: the step across the
    // crotch, which is no seam).
    let target = |r: usize, c: usize, col: usize| -> Option<f64> {
        let jump = strip
            .link
            .is_some_and(|(k, on)| k == r && on.get(c).copied().unwrap_or(false));
        if jump {
            return None;
        }
        let d = rings[r][col] - rings[r - 1][col];
        let dv = d.dot(strip.up[r]);
        let dh = (d.length_squared() - dv * dv).max(0.0).sqrt();
        Some(((dh * (1.0 - rc)).powi(2) + (dv * (1.0 - rl)).powi(2)).sqrt())
    };
    // A piece cannot widen faster than its edges lengthen: where the
    // body's arcs jitter (the cut point of a ring moving along it), keep
    // the change of width within what the shortest edge allows.
    let limit: Vec<f64> = (0..n)
        .map(|r| {
            if r == 0 {
                return f64::MAX;
            }
            [(0usize, 0usize), (1, cols)]
                .into_iter()
                .filter_map(|(c, col)| target(r, c, col))
                .fold(f64::MAX, f64::min)
                * 2.0
                * 0.85
        })
        .collect();
    for r in 1..n {
        w[r] = w[r].clamp(w[r - 1] - limit[r], w[r - 1] + limit[r]);
    }
    for r in (0..n.saturating_sub(1)).rev() {
        w[r] = w[r].clamp(w[r + 1] - limit[r + 1], w[r + 1] + limit[r + 1]);
    }
    // Chain heights of the left and right edges.
    let mut y = vec![[0.0f64; 2]; n];
    for r in 1..n {
        let dx = (w[r] - w[r - 1]).abs() / 2.0;
        for (c, col) in [0usize, cols].into_iter().enumerate() {
            let dy = match target(r, c, col) {
                None => {
                    let ring_gap = (rings[r][col] - rings[r - 1][col])
                        .dot(strip.up[r])
                        .abs()
                        .max(RING_STEP_M * 0.5);
                    ring_gap * (1.0 - rl)
                }
                Some(t) => (t * t - dx * dx).max((0.05 * t).powi(2)).sqrt(),
            };
            y[r][c] = y[r - 1][c] + dy;
        }
    }
    rings
        .iter()
        .enumerate()
        .map(|(r, _)| {
            let w = w[r];
            (0..=cols)
                .map(|j| {
                    let t = j as f64 / cols as f64;
                    DVec2::new(
                        (-w / 2.0 + w * t) * 1000.0,
                        (y[r][0] + (y[r][1] - y[r][0]) * t) * 1000.0,
                    )
                })
                .collect()
        })
        .collect()
}

fn percentile(sorted: &[f64], p: f64) -> f64 {
    if sorted.is_empty() {
        return 0.0;
    }
    let i = ((sorted.len() - 1) as f64 * p).round() as usize;
    sorted.get(i).copied().unwrap_or(0.0)
}

/// Singular values of the map from a body triangle to its flat image.
fn singular_values(
    a: DVec3,
    b: DVec3,
    c: DVec3,
    fa: DVec2,
    fb: DVec2,
    fc: DVec2,
) -> (f64, f64, f64) {
    let (e1, e2) = (b - a, c - a);
    let l1 = e1.length();
    let n = e1.cross(e2);
    let nl = n.length();
    if l1 < 1e-12 || nl < 1e-18 {
        return (1.0, 1.0, 1.0);
    }
    let x = e1 / l1;
    let yv = (n / nl).cross(x);
    // Triangle in its own plane (mm).
    let q1 = DVec2::new(l1, 0.0) * 1000.0;
    let q2 = DVec2::new(e2.dot(x), e2.dot(yv)) * 1000.0;
    let (f1, f2) = (fb - fa, fc - fa);
    let det_q = q1.perp_dot(q2);
    if det_q.abs() < 1e-12 {
        return (1.0, 1.0, 1.0);
    }
    // J = F Q^-1
    let inv = [[q2.y, -q2.x], [-q1.y, q1.x]];
    let k = 1.0 / det_q;
    let j00 = (f1.x * inv[0][0] + f2.x * inv[1][0]) * k;
    let j01 = (f1.x * inv[0][1] + f2.x * inv[1][1]) * k;
    let j10 = (f1.y * inv[0][0] + f2.y * inv[1][0]) * k;
    let j11 = (f1.y * inv[0][1] + f2.y * inv[1][1]) * k;
    let det = j00 * j11 - j01 * j10;
    let e = (j00 * j00 + j01 * j01 + j10 * j10 + j11 * j11) / 2.0;
    let root = (e * e - det * det).max(0.0).sqrt();
    let s1 = (e + root).max(0.0).sqrt();
    let s2 = (e - root).max(0.0).sqrt();
    (s1, s2, det)
}

/// Distortion of a laid-out strip, the reduction taken out.
fn measure(strip: &Strip, grid: &[Vec<DVec2>], rc: f64, rl: f64) -> Distortion {
    let unscale = |p: DVec2| DVec2::new(p.x / (1.0 - rc), p.y / (1.0 - rl));
    let mut areas = Vec::new();
    let mut stretches = Vec::new();
    let mut flipped = 0;
    let mut crotch_cells = 0;
    let mut worst = (0.0, 0usize);
    let cols = grid.first().map_or(0, |r| r.len().saturating_sub(1));
    for r in 0..strip.rings.len().saturating_sub(1) {
        let in_link = strip.link.is_some_and(|(k, _)| k == r + 1);
        for j in 0..cols {
            let at = |rr: usize, jj: usize| (strip.rings[rr][jj], unscale(grid[rr][jj]));
            let (pa, fa) = at(r, j);
            let (pb, fb) = at(r, j + 1);
            let (pc, fc) = at(r + 1, j);
            let (pd, fd) = at(r + 1, j + 1);
            for (p, f) in [([pa, pb, pc], [fa, fb, fc]), ([pb, pd, pc], [fb, fd, fc])] {
                if in_link {
                    crotch_cells += 1;
                    continue;
                }
                let (s1, s2, det) = singular_values(p[0], p[1], p[2], f[0], f[1], f[2]);
                if det <= 0.0 {
                    flipped += 1;
                }
                areas.push(s1 * s2);
                let stretch = s1.max(1.0 / s2.max(1e-9));
                if stretch > worst.0 {
                    worst = (stretch, r);
                }
                stretches.push(stretch);
            }
        }
    }
    areas.sort_by(f64::total_cmp);
    stretches.sort_by(f64::total_cmp);
    Distortion {
        triangles: areas.len() + crotch_cells,
        flipped,
        area_min: areas.first().copied().unwrap_or(0.0),
        area_max: areas.last().copied().unwrap_or(0.0),
        area_p95: percentile(&areas, 0.95),
        stretch_max: stretches.last().copied().unwrap_or(1.0),
        stretch_p95: percentile(&stretches, 0.95),
        stretch_mean: stretches.iter().sum::<f64>() / stretches.len().max(1) as f64,
        crotch_cells,
        worst_ring: worst.1,
    }
}

// ---------------------------------------------------------------------
// Outlines.

/// Douglas and Peucker's simplification (CACM 1973): the indices kept
/// of a polyline, its ends always.
fn simplify(line: &[DVec2], tol: f64) -> Vec<usize> {
    let n = line.len();
    if n < 3 {
        return (0..n).collect();
    }
    let mut keep = vec![false; n];
    keep[0] = true;
    keep[n - 1] = true;
    let mut stack = vec![(0usize, n - 1)];
    while let Some((a, b)) = stack.pop() {
        if b <= a + 1 {
            continue;
        }
        let (pa, pb) = (line[a], line[b]);
        let d = pb - pa;
        let len = d.length();
        let mut worst = (0.0, a);
        for (i, p) in line.iter().enumerate().take(b).skip(a + 1) {
            let dist = if len < 1e-12 {
                p.distance(pa)
            } else {
                d.perp_dot(*p - pa).abs() / len
            };
            if dist > worst.0 {
                worst = (dist, i);
            }
        }
        if worst.0 > tol {
            keep[worst.1] = true;
            stack.push((a, worst.1));
            stack.push((worst.1, b));
        }
    }
    keep.iter()
        .enumerate()
        .filter_map(|(i, k)| k.then_some(i))
        .collect()
}

/// A piece's outline from its grid, with the edges of each run named.
/// `left`/`right` give the edge of the left and right columns up to the
/// link ring, then after it.
fn outline_of(
    grid: &[Vec<DVec2>],
    link: Option<(usize, [bool; 2])>,
    left: [Edge; 2],
    right: [Edge; 2],
    tol: f64,
) -> (Vec<DVec2>, Vec<Run>) {
    let rows = grid.len();
    let cols = grid.first().map_or(0, |r| r.len().saturating_sub(1));
    let col = |j: usize, from: usize, to: usize| -> Vec<DVec2> {
        (from..=to).map(|r| grid[r][j]).collect()
    };
    let row = |r: usize| -> Vec<DVec2> { grid[r].clone() };
    // Segments in counter-clockwise order: hem, right column up, top
    // right to left, left column down.
    let mut segments: Vec<(Edge, Vec<DVec2>)> = vec![(Edge::Hem, row(0))];
    let split = |j: usize, edges: [Edge; 2]| -> Vec<(Edge, Vec<DVec2>)> {
        let on = usize::from(j > 0);
        match link {
            Some((k, ons)) if k > 0 && k < rows && ons[on] => {
                let mut v = vec![(edges[0], col(j, 0, k - 1))];
                v.push((Edge::Crotch, col(j, k - 1, k)));
                v.push((edges[1], col(j, k, rows - 1)));
                v
            }
            _ => vec![(edges[0], col(j, 0, rows - 1))],
        }
    };
    segments.extend(split(cols, right));
    let mut top = row(rows - 1);
    top.reverse();
    segments.push((Edge::Top, top));
    let mut down = split(0, left);
    down.reverse();
    for (_, line) in &mut down {
        line.reverse();
    }
    segments.extend(down);
    // A crotch step is not a seam: it keeps its two ends only.
    let mut outline: Vec<DVec2> = Vec::new();
    let mut runs = Vec::new();
    for (edge, line) in segments {
        let kept: Vec<DVec2> = if edge == Edge::Crotch {
            vec![line[0], line[line.len() - 1]]
        } else {
            simplify(&line, tol).into_iter().map(|i| line[i]).collect()
        };
        let first = outline.len().saturating_sub(1);
        if outline.is_empty() {
            outline.extend(kept.iter().copied());
            runs.push(Run {
                edge,
                first: 0,
                edges: kept.len() - 1,
            });
        } else {
            outline.extend(kept.iter().skip(1).copied());
            runs.push(Run {
                edge,
                first,
                edges: kept.len() - 1,
            });
        }
    }
    // The last point is the first again.
    outline.pop();
    (outline, runs)
}

// ---------------------------------------------------------------------
// Regions.

fn axis_at(leg: &[Vec3; 2], y: f64) -> DVec3 {
    let (a, b) = (leg[0].as_dvec3(), leg[1].as_dvec3());
    let d = (b - a).normalize_or(DVec3::NEG_Y);
    if d.y.abs() < 1e-6 {
        return a;
    }
    a + d * ((y - a.y) / d.y)
}

/// One horizontal section of the legs and the trunk.
struct Section {
    y: f64,
    loops: Vec<Loop>,
}

/// Stature of a body (m).
fn stature(mesh: &[DVec3]) -> f64 {
    mesh.iter().map(|p| p.y).fold(0.0, f64::max)
}

/// The front and back pieces of both sides of the legs and the trunk.
fn lower_body(
    pos: &[DVec3],
    posed: Option<&[DVec3]>,
    tris: &[[u32; 3]],
    lm: &Landmarks,
    o: &Options,
) -> Result<Vec<Piece>, SkintightError> {
    let height = stature(pos);
    let crotch = f64::from(lm.crotch);
    let legs = &lm.legs;
    // The hem: at the ankle, the narrowest section of the legs above the
    // foot; at the crotch without legs.
    let z0 = (legs[0][0].z + legs[1][0].z) as f64 / 2.0;
    let hem = if o.legs {
        let mut best = (f64::MAX, ANKLE_SEARCH.0 * height);
        let mut y = ANKLE_SEARCH.0 * height;
        while y <= ANKLE_SEARCH.1 * height {
            let plane = Plane::horizontal(y);
            let loops = slice(pos, tris, &plane);
            let girth: f64 = legs
                .iter()
                .map(|leg| {
                    let a = plane.to2(axis_at(leg, y));
                    containing(&loops, a).map_or(f64::MAX / 4.0, Loop::length)
                })
                .sum();
            if girth < best.0 {
                best = (girth, y);
            }
            y += 0.005;
        }
        if best.0 > 1e6 {
            return Err(SkintightError::NoSection {
                region: "legs",
                at_mm: ANKLE_SEARCH.0 * height * 1000.0,
            });
        }
        best.1
    } else {
        crotch
    };
    let top_wanted = o.top.map(f64::from).unwrap_or_else(|| {
        if o.torso {
            let shoulder = lm.arms.iter().map(|a| a[0].y).fold(f32::MAX, f32::min);
            f64::from(shoulder) - 0.09
        } else {
            f64::from(o.waist)
        }
    });
    let mut sections: Vec<Section> = Vec::new();
    let mut y = hem;
    while y <= top_wanted + 1e-9 {
        sections.push(Section {
            y,
            loops: slice_posed(pos, posed.unwrap_or(pos), tris, &Plane::horizontal(y)),
        });
        y += RING_STEP_M;
    }
    // Per ring: the loop holding the body, and whether it is one loop
    // for both legs (the pelvis).
    struct Ring<'a> {
        y: f64,
        lp: &'a Loop,
        /// Each leg's own loop (the same as `lp` in the pelvis).
        own: [&'a Loop; 2],
        pelvis: bool,
        legs: [DVec2; 2],
        /// Arc lengths at the median plane: front, back.
        median: Option<(f64, f64, f64)>,
    }
    let mut rings: Vec<Ring> = Vec::new();
    let mut zref = z0;
    let mut pelvis_from: Option<usize> = None;
    let mut last_len = 0.0;
    let mut stopped = false;
    for s in &sections {
        let plane = Plane::horizontal(s.y);
        let a = [0, 1].map(|i| plane.to2(axis_at(&legs[i], s.y)));
        let (lp, pelvis) = if pelvis_from.is_some() {
            (containing(&s.loops, DVec2::new(zref, 0.0)), true)
        } else {
            match containing(&s.loops, a[0]) {
                Some(l) if l.contains(a[1]) => (Some(l), true),
                other => (other, false),
            }
        };
        let Some(lp) = lp else {
            if o.torso && pelvis_from.is_some() && rings.len() > 3 {
                stopped = true;
                break;
            }
            return Err(SkintightError::NoSection {
                region: if pelvis_from.is_some() {
                    "trunk"
                } else {
                    "legs"
                },
                at_mm: s.y * 1000.0,
            });
        };
        // Another body part joined the trunk (an arm against it): stop.
        if pelvis && pelvis_from.is_some() && last_len > 0.0 && lp.length() > MERGE_RATIO * last_len
        {
            stopped = true;
            break;
        }
        if pelvis && pelvis_from.is_none() {
            pelvis_from = Some(rings.len());
        }
        let median = if pelvis {
            let hits = lp.hits(DVec2::ZERO, DVec2::new(1.0, 0.0));
            let front = hits.iter().max_by(|a, b| a.0.total_cmp(&b.0));
            let back = hits.iter().min_by(|a, b| a.0.total_cmp(&b.0));
            match (front, back) {
                (Some(f), Some(b)) if f.0 - b.0 > 0.02 => {
                    zref = (f.0 + b.0) / 2.0;
                    Some((f.1, b.1, zref))
                }
                _ => None,
            }
        } else {
            None
        };
        if pelvis && median.is_none() {
            if o.torso && rings.len() > 3 {
                stopped = true;
                break;
            }
            return Err(SkintightError::NoSection {
                region: "trunk",
                at_mm: s.y * 1000.0,
            });
        }
        last_len = lp.length();
        let own = if pelvis {
            [lp, lp]
        } else {
            let right = containing(&s.loops, a[1]).ok_or(SkintightError::NoSection {
                region: "legs",
                at_mm: s.y * 1000.0,
            })?;
            [lp, right]
        };
        rings.push(Ring {
            y: s.y,
            lp,
            own,
            pelvis,
            legs: a,
            median,
        });
    }
    // Stopped by another body part: end a little under it, where the
    // surface is already bending towards it.
    if stopped && rings.len() > STOP_MARGIN + 3 {
        rings.truncate(rings.len() - STOP_MARGIN);
    }
    if rings.len() < 3 {
        return Err(SkintightError::TooShort { region: "legs" });
    }
    // Smooth the median's middle line over 7 rings so the side seam does
    // not follow the mesh's noise.
    let mids: Vec<Option<f64>> = rings.iter().map(|r| r.median.map(|m| m.2)).collect();
    let smooth = |i: usize| -> Option<f64> {
        mids.get(i).copied().flatten()?;
        let (lo, hi) = (i.saturating_sub(3), (i + 3).min(mids.len() - 1));
        let vals: Vec<f64> = mids[lo..=hi].iter().flatten().copied().collect();
        Some(vals.iter().sum::<f64>() / vals.len() as f64)
    };
    let link = pelvis_from.filter(|k| *k > 0);
    let mut out = Vec::new();
    for (si, side) in [1i8, -1i8].into_iter().enumerate() {
        let sd = f64::from(side);
        // Per ring: front arc (inner/centre to side) and back arc (side
        // to inner/centre), as the body goes, left side first.
        let mut fronts: Vec<Vec<DVec3>> = Vec::new();
        let mut backs: Vec<Vec<DVec3>> = Vec::new();
        for (i, r) in rings.iter().enumerate() {
            let (s_in, s_side, s_back, forward);
            if r.pelvis {
                let Some((cf, cb, _)) = r.median else {
                    return Err(SkintightError::BadInput("a trunk ring without a median"));
                };
                let z = smooth(i).unwrap_or(0.0);
                let Some(side_s) = r.lp.exit(DVec2::new(z, 0.0), DVec2::new(0.0, sd)) else {
                    return Err(SkintightError::NoSection {
                        region: "trunk",
                        at_mm: r.y * 1000.0,
                    });
                };
                s_in = cf;
                s_side = side_s;
                s_back = cb;
                // The direction from the front to the side that does not
                // pass the back.
                forward = !r.lp.on_arc(cb, cf, side_s, true);
            } else {
                let o2 = r.legs[si];
                let lp = r.own[si];
                let (Some(inner), Some(outer)) = (
                    lp.exit(o2, DVec2::new(0.0, -sd)),
                    lp.exit(o2, DVec2::new(0.0, sd)),
                ) else {
                    return Err(SkintightError::NoSection {
                        region: "legs",
                        at_mm: r.y * 1000.0,
                    });
                };
                s_in = inner;
                s_side = outer;
                s_back = inner;
                // The way round from the inner side to the outer side
                // that goes through the front (larger z).
                let mid = |fwd: bool| lp.arc(inner, outer, fwd, 2)[1].z;
                forward = mid(true) > mid(false);
            }
            let lp = r.own[si];
            // The cuts are the rest body's; the lengths are the posed
            // body's (the same body at rest without a pose).
            fronts.push(lp.arc_w(s_in, s_side, forward, COLUMNS));
            backs.push(lp.arc_w(s_side, s_back, forward, COLUMNS));
        }
        // The way up the piece: straight up at rest, along the line of
        // the rings' middles on a posed body.
        let ups: Vec<DVec3> = if posed.is_some() {
            let mids: Vec<DVec3> = rings
                .iter()
                .map(|r| {
                    r.own[si].w.iter().copied().sum::<DVec3>() / r.own[si].w.len().max(1) as f64
                })
                .collect();
            (0..mids.len())
                .map(|i| {
                    let (a, b) = (i.saturating_sub(1), (i + 1).min(mids.len() - 1));
                    (mids[b] - mids[a]).normalize_or(DVec3::Y)
                })
                .collect()
        } else {
            vec![DVec3::Y; rings.len()]
        };
        for (kind, arcs) in [(Kind::Front, fronts), (Kind::Back, backs)] {
            // Seen from outside, a front piece runs along +x, a back
            // piece along -x. Left side: front is inner→side (+x),
            // back is side→inner (-x), as listed; the right side is
            // listed the other way round.
            let flat: Vec<Vec<DVec3>> = arcs
                .into_iter()
                .map(|mut a| {
                    if side < 0 {
                        a.reverse();
                    }
                    a
                })
                .collect();
            // Which columns are the inner chain.
            let inner_left = (kind == Kind::Front) == (side > 0);
            let on = if inner_left {
                [true, false]
            } else {
                [false, true]
            };
            let strip = Strip {
                rings: flat,
                up: ups.clone(),
                link: link.map(|k| (k, on)),
            };
            let grid = lay_out(&strip, o.reduction_circumference, o.reduction_length);
            let distortion = measure(&strip, &grid, o.reduction_circumference, o.reduction_length);
            let inner = if o.legs {
                [Edge::Inseam, Edge::Centre]
            } else {
                [Edge::Centre, Edge::Centre]
            };
            let (left, right) = if inner_left {
                (inner, [Edge::Side, Edge::Side])
            } else {
                ([Edge::Side, Edge::Side], inner)
            };
            let (outline, runs) =
                outline_of(&grid, link.map(|k| (k, on)), left, right, o.simplify_mm);
            let name = format!(
                "{} {}",
                if kind == Kind::Front { "Front" } else { "Back" },
                if side > 0 { "left" } else { "right" }
            );
            out.push(Piece {
                name,
                kind,
                side,
                outline,
                runs,
                distortion,
                top: rings.last().map_or(0.0, |r| r.y),
                bottom: rings.first().map_or(0.0, |r| r.y),
            });
        }
    }
    Ok(out)
}

/// A sleeve: a tube from the wrist up the arm, closed along its underarm.
///
/// The joints of the landmarks are only a guide (a hand's wrist is hard to
/// find on a surface): the arm is followed down from near its top, each
/// section re-centred on the outline found, to where its girth is least
/// in the forearm, the wrist.
fn sleeve(
    pos: &[DVec3],
    tris: &[[u32; 3]],
    lm: &Landmarks,
    o: &Options,
    side: i8,
) -> Result<Piece, SkintightError> {
    let i = if side > 0 { 0 } else { 1 };
    let [shoulder, elbow, _] = lm.arms[i].map(Vec3::as_dvec3);
    let sd = f64::from(side);
    let mut c = elbow.lerp(shoulder, ARMPIT_FRACTION);
    let mut down = (elbow - shoulder).normalize_or(DVec3::NEG_Y);
    // Sections from the armpit down: (centre, direction down, outline).
    let mut found: Vec<(DVec3, DVec3, Loop, Plane)> = Vec::new();
    for k in 0..MAX_ARM_RINGS {
        let plane = Plane::through(c, down);
        let loops = slice(pos, tris, &plane);
        // The guide is only a guide: the loop holding it, else the nearest.
        let nearest = || {
            loops
                .iter()
                .map(|l| {
                    let m = l.p.iter().copied().sum::<DVec3>() / l.p.len().max(1) as f64;
                    (m.distance(c), l)
                })
                .filter(|(d, _)| *d < ARM_REACH_M)
                .min_by(|a, b| a.0.total_cmp(&b.0))
                .map(|(_, l)| l)
        };
        let Some(lp) = containing(&loops, plane.to2(c)).or_else(nearest) else {
            if k == 0 {
                return Err(SkintightError::NoSection {
                    region: "arm",
                    at_mm: c.y * 1000.0,
                });
            }
            break;
        };
        // The hand's fingers joining the section: past the wrist.
        if let Some((_, _, last, _)) = found.last()
            && lp.length() > HAND_RATIO * last.length()
        {
            break;
        }
        let centre = lp.p.iter().copied().sum::<DVec3>() / lp.p.len().max(1) as f64;
        let centre = centre - down * (centre - c).dot(down);
        let lp = lp.clone();
        found.push((centre, down, lp, plane));
        // Next section: a step down, pulled halfway to the outline's
        // middle, the direction following the arm as it bends.
        let next = centre + down * RING_STEP_M;
        let pulled = next.lerp(c + down * RING_STEP_M, 0.5);
        let moved = (pulled - c).normalize_or(down);
        down = (down * 0.7 + moved * 0.3).normalize_or(down);
        c = pulled;
    }
    // The first sections cut the arm obliquely, close to the trunk.
    found.drain(..ARMPIT_TRIM.min(found.len().saturating_sub(4)));
    // The wrist: the least girth in the forearm (the lower half).
    let lens: Vec<f64> = found.iter().map(|(_, _, l, _)| l.length()).collect();
    let from = lens.len() / 2;
    let wrist = (from..lens.len())
        .min_by(|a, b| lens[*a].total_cmp(&lens[*b]))
        .unwrap_or(lens.len().saturating_sub(1));
    found.truncate(wrist + 1);
    found.reverse();
    if found.len() < 3 {
        return Err(SkintightError::TooShort { region: "arm" });
    }
    let mut rings: Vec<Vec<DVec3>> = Vec::new();
    let mut ups = Vec::new();
    let mut axis = Vec::new();
    for (c, down, lp, plane) in &found {
        let t = -*down;
        // The cut: from the axis toward the body, across the plane.
        let inward = DVec3::new(-sd, 0.0, 0.0);
        let toward = (inward - t * inward.dot(t)).normalize_or(DVec3::NEG_X * sd);
        let d2 = plane.to2(plane.origin + toward);
        let inside = if lp.contains(plane.to2(*c)) {
            *c
        } else {
            lp.p.iter().copied().sum::<DVec3>() / lp.p.len().max(1) as f64
        };
        let Some(cut) = lp.exit(plane.to2(inside), d2) else {
            return Err(SkintightError::NoSection {
                region: "arm",
                at_mm: c.y * 1000.0,
            });
        };
        let mut arc = lp.round(cut, COLUMNS);
        // Seen from outside: u × up points away from the axis.
        let mid = arc[COLUMNS / 2];
        let du = arc[COLUMNS / 2 + 1] - arc[COLUMNS / 2 - 1];
        if du.cross(t).dot(mid - inside) < 0.0 {
            arc.reverse();
        }
        rings.push(arc);
        ups.push(t);
        axis.push(*c);
    }
    let strip = Strip {
        rings,
        up: ups,
        link: None,
    };
    let grid = lay_out(&strip, o.reduction_circumference, o.reduction_length);
    let distortion = measure(&strip, &grid, o.reduction_circumference, o.reduction_length);
    let (outline, runs) = outline_of(
        &grid,
        None,
        [Edge::Underarm(0), Edge::Underarm(0)],
        [Edge::Underarm(1), Edge::Underarm(1)],
        o.simplify_mm,
    );
    Ok(Piece {
        name: format!("{} sleeve", if side > 0 { "Left" } else { "Right" }),
        kind: Kind::Sleeve,
        side,
        outline,
        runs,
        distortion,
        top: axis.last().map_or(0.0, |c| c.y),
        bottom: axis.first().map_or(0.0, |c| c.y),
    })
}

/// Cut the pieces of a skintight garment from a body at rest.
pub fn from_body(
    mesh: &BodyMesh<'_>,
    lm: &Landmarks,
    o: &Options,
) -> Result<Skintight, SkintightError> {
    if mesh.positions.len() < 8 || mesh.triangles.is_empty() {
        return Err(SkintightError::BadInput("the body has no surface"));
    }
    if !(0.0..=0.5).contains(&o.reduction_circumference)
        || !(0.0..=0.5).contains(&o.reduction_length)
    {
        return Err(SkintightError::BadInput("a reduction must be 0 to 0.5"));
    }
    if !(o.legs || o.torso || o.arms) {
        return Err(SkintightError::BadInput("nothing to cut"));
    }
    let pos: Vec<DVec3> = mesh.positions.iter().map(|p| p.as_dvec3()).collect();
    let posed: Option<Vec<DVec3>> = match mesh.posed {
        Some(w) if w.len() == pos.len() => Some(w.iter().map(|p| p.as_dvec3()).collect()),
        Some(_) => {
            return Err(SkintightError::BadInput(
                "the posed body differs from the body",
            ));
        }
        None => None,
    };
    let mut out = Skintight::default();
    if o.legs || o.torso {
        let parts = lower_body(&pos, posed.as_deref(), mesh.triangles, lm, o)?;
        let base = out.pieces.len();
        // Order: front left, back left, front right, back right.
        out.pieces.extend(parts);
        for s in 0..2 {
            let (f, b) = (base + 2 * s, base + 2 * s + 1);
            out.joins.push(Join {
                a: (f, Edge::Side),
                b: (b, Edge::Side),
            });
            if o.legs {
                out.joins.push(Join {
                    a: (f, Edge::Inseam),
                    b: (b, Edge::Inseam),
                });
            }
        }
        out.joins.push(Join {
            a: (base, Edge::Centre),
            b: (base + 2, Edge::Centre),
        });
        out.joins.push(Join {
            a: (base + 1, Edge::Centre),
            b: (base + 3, Edge::Centre),
        });
    }
    if o.arms {
        for side in [1i8, -1i8] {
            let piece = sleeve(&pos, mesh.triangles, lm, o, side)?;
            let k = out.pieces.len();
            out.pieces.push(piece);
            out.joins.push(Join {
                a: (k, Edge::Underarm(0)),
                b: (k, Edge::Underarm(1)),
            });
        }
    }
    // A seam needs both its sides (leggings ending under the crotch have
    // no centre line).
    let has = |(i, e): (usize, Edge)| {
        out.pieces
            .get(i)
            .is_some_and(|p| p.runs.iter().any(|r| r.edge == e))
    };
    let joins: Vec<Join> = out
        .joins
        .iter()
        .copied()
        .filter(|j| has(j.a) && has(j.b))
        .collect();
    out.joins = joins;
    // Pieces with a flat outline that cannot be walked are a bug.
    if out.pieces.iter().any(|p| p.outline.len() < 3) {
        return Err(SkintightError::BadInput("a piece has no outline"));
    }
    Ok(out)
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A closed cylinder around the y axis.
    fn cylinder(radius: f32, height: f32, sides: u32, rows: u32) -> (Vec<Vec3>, Vec<[u32; 3]>) {
        let mut p = Vec::new();
        for r in 0..=rows {
            for k in 0..sides {
                let a = std::f32::consts::TAU * k as f32 / sides as f32;
                p.push(Vec3::new(
                    radius * a.cos(),
                    height * r as f32 / rows as f32,
                    radius * a.sin(),
                ));
            }
        }
        let mut t = Vec::new();
        for r in 0..rows {
            for k in 0..sides {
                let (a, b) = (r * sides + k, r * sides + (k + 1) % sides);
                let (c, d) = (a + sides, b + sides);
                t.push([a, b, c]);
                t.push([b, d, c]);
            }
        }
        (p, t)
    }

    #[test]
    fn a_plane_cuts_a_cylinder_in_one_closed_loop() {
        let (p, t) = cylinder(0.1, 1.0, 64, 10);
        let pos: Vec<DVec3> = p.iter().map(|v| v.as_dvec3()).collect();
        let loops = slice(&pos, &t, &Plane::horizontal(0.37));
        assert_eq!(loops.len(), 1);
        let l = &loops[0];
        // The polygon of 64 sides inscribed in the circle.
        let expected = 64.0 * 2.0 * 0.1 * (std::f64::consts::PI / 64.0).sin();
        assert!((l.length() - expected).abs() < 1e-4, "{}", l.length());
        assert!(l.contains(DVec2::ZERO));
        assert!(!l.contains(DVec2::new(0.2, 0.0)));
        // A ray from the axis leaves at the wall, 0.1 m away.
        let s = l.exit(DVec2::ZERO, DVec2::new(1.0, 0.0)).unwrap();
        assert!((l.point(s).distance(DVec3::new(0.0, 0.37, 0.0)) - 0.1).abs() < 1e-3);
    }

    #[test]
    fn an_arc_is_sampled_at_equal_lengths() {
        let (p, t) = cylinder(0.1, 1.0, 64, 4);
        let pos: Vec<DVec3> = p.iter().map(|v| v.as_dvec3()).collect();
        let l = &slice(&pos, &t, &Plane::horizontal(0.5))[0];
        let arc = l.arc(0.0, l.length() / 2.0, true, 8);
        let steps: Vec<f64> = arc.windows(2).map(|w| w[0].distance(w[1])).collect();
        let mean = steps.iter().sum::<f64>() / steps.len() as f64;
        assert!(
            steps.iter().all(|s| (s - mean).abs() < 0.02 * mean),
            "{steps:?}"
        );
        assert!(l.on_arc(l.length() / 4.0, 0.0, l.length() / 2.0, true));
        assert!(!l.on_arc(3.0 * l.length() / 4.0, 0.0, l.length() / 2.0, true));
    }

    #[test]
    fn a_cylinder_flattens_without_distortion() {
        // Rings of a cylinder, every ring a full circle opened at a cut.
        let (p, t) = cylinder(0.05, 0.3, 96, 30);
        let pos: Vec<DVec3> = p.iter().map(|v| v.as_dvec3()).collect();
        let mut rings = Vec::new();
        for r in 0..=20 {
            let y = 0.0013 + 0.01 * r as f64;
            let l = &slice(&pos, &t, &Plane::horizontal(y))[0];
            let s0 = l.exit(DVec2::ZERO, DVec2::new(0.0, -1.0)).unwrap();
            rings.push(l.round(s0, COLUMNS));
        }
        let strip = Strip {
            up: vec![DVec3::Y; rings.len()],
            rings,
            link: None,
        };
        for (rc, rl) in [(0.0, 0.0), (0.1, 0.2)] {
            let grid = lay_out(&strip, rc, rl);
            let d = measure(&strip, &grid, rc, rl);
            assert_eq!(d.flipped, 0);
            assert!((d.stretch_max - 1.0).abs() < 0.02, "{d:?}");
            assert!((d.area_min - 1.0).abs() < 0.02 && (d.area_max - 1.0).abs() < 0.02);
            // The reduction scales the piece: width and height.
            let width = grid[0].last().unwrap().x - grid[0][0].x;
            let height = grid.last().unwrap()[0].y;
            let circ = 2.0 * std::f64::consts::PI * 50.0;
            assert!((width / (circ * (1.0 - rc)) - 1.0).abs() < 0.01, "{width}");
            assert!(
                (height / (200.0 * (1.0 - rl)) - 1.0).abs() < 0.01,
                "{height}"
            );
        }
    }

    #[test]
    fn simplification_keeps_the_ends_and_the_corners() {
        let line: Vec<DVec2> = (0..=20)
            .map(|i| DVec2::new(i as f64, if i > 10 { (i - 10) as f64 } else { 0.0 }))
            .collect();
        assert_eq!(simplify(&line, 0.01), vec![0, 10, 20]);
        assert_eq!(simplify(&line[..2], 0.01), vec![0, 1]);
    }

    #[test]
    fn a_stretched_triangle_has_the_stretch_of_its_map() {
        let (a, b, c) = (DVec3::ZERO, DVec3::X * 0.01, DVec3::Y * 0.01);
        let (s1, s2, det) = singular_values(
            a,
            b,
            c,
            DVec2::ZERO,
            DVec2::new(20.0, 0.0),
            DVec2::new(0.0, 5.0),
        );
        // 10 mm → 20 mm along x, 10 mm → 5 mm along y.
        assert!((s1 - 2.0).abs() < 1e-9 && (s2 - 0.5).abs() < 1e-9 && det > 0.0);
        let (_, _, flipped) = singular_values(
            a,
            b,
            c,
            DVec2::ZERO,
            DVec2::new(0.0, 10.0),
            DVec2::new(10.0, 0.0),
        );
        assert!(flipped < 0.0);
    }
}
