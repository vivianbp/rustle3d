//! A fabric's relief (spec 40): the threads' bumps as a normal map and
//! how rough they are as a roughness map, along the grainline at the
//! fabric's real thread count. The built-in weaves are drawn by our own
//! code as height fields of round threads; images come from the project
//! folder (decoded elsewhere, `r3d-io`).

use std::f64::consts::PI;

use glam::DVec2;
use schemars::JsonSchema;
use serde::{Deserialize, Serialize};

use crate::model::Fabric;
use crate::print::Texture;

/// Smallest repeat of a relief, each way (mm): finer than any thread.
pub const MIN_REPEAT_MM: f64 = 0.1;
/// Largest repeat of a relief, each way (mm).
pub const MAX_REPEAT_MM: f64 = 5000.0;
/// Strongest relief (1: as drawn or as the image says).
pub const MAX_STRENGTH: f64 = 2.0;

/// A garment's relief: what draws it, how big one repeat is on the
/// fabric (along the grain) and how strong it is.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize, JsonSchema)]
#[serde(deny_unknown_fields)]
pub struct Relief {
    pub source: ReliefSource,
    /// Width of one repeat across the grain (mm).
    pub width_mm: f64,
    /// Height of one repeat along the grain (mm); none: the image's
    /// proportions, or the weave's own.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub height_mm: Option<f64>,
    /// How strong the bumps are: 0 smooth, 1 as drawn, up to 2.
    #[serde(default = "one", skip_serializing_if = "is_one")]
    pub strength: f64,
}

fn one() -> f64 {
    1.0
}

fn is_one(v: &f64) -> bool {
    *v == 1.0
}

/// Where a relief's maps come from.
#[derive(Clone, Debug, PartialEq, Eq, Hash, Serialize, Deserialize, JsonSchema)]
#[serde(rename_all = "snake_case")]
pub enum ReliefSource {
    /// A weave drawn by our code.
    Weave(Weave),
    /// The user's maps, files relative to the project folder.
    Images(ReliefImages),
}

/// A relief's own images: at least one of them.
#[derive(Clone, Debug, PartialEq, Eq, Hash, Serialize, Deserialize, JsonSchema)]
#[serde(deny_unknown_fields)]
pub struct ReliefImages {
    /// A tangent-space normal map in glTF's convention (red to the
    /// image's right, green to its top), PNG or JPEG.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub normal: Option<String>,
    /// A roughness map: its green channel is the roughness (a grey image,
    /// or a glTF metallic-roughness image), PNG or JPEG.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub roughness: Option<String>,
}

impl ReliefImages {
    /// Both paths, those given.
    pub fn paths(&self) -> impl Iterator<Item = &String> {
        self.normal.iter().chain(&self.roughness)
    }
}

/// The weaves drawn by [`weave`].
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash, Serialize, Deserialize, JsonSchema)]
#[serde(rename_all = "lowercase")]
pub enum Weave {
    /// Each thread over one, under one (poplin, canvas).
    Plain,
    /// The warp over three wefts and under one, a step further each row:
    /// diagonal ribs (denim, gabardine).
    Twill,
    /// The warp over four and under one, binding points spread: long
    /// smooth floats along the grain (satin).
    Satin,
    /// The face of a jersey: columns of V-shaped loops along the grain.
    Knit,
}

impl Weave {
    pub const ALL: [Weave; 4] = [Weave::Plain, Weave::Twill, Weave::Satin, Weave::Knit];

    /// Its stable name (as in the JSON).
    pub fn name(self) -> &'static str {
        match self {
            Weave::Plain => "plain",
            Weave::Twill => "twill",
            Weave::Satin => "satin",
            Weave::Knit => "knit",
        }
    }

    /// Threads each way in one repeat (one stitch for a knit).
    fn threads(self) -> u32 {
        match self {
            Weave::Plain => 2,
            Weave::Twill => 4,
            Weave::Satin => 5,
            Weave::Knit => 1,
        }
    }

    /// Pixels of one repeat each way, as drawn.
    fn pixels(self) -> u32 {
        match self {
            Weave::Knit => 48,
            w => w.threads() * PIXELS_PER_THREAD,
        }
    }

    /// How high its threads stand, as a share of round ones: a satin's
    /// floats are flat filaments lying side by side.
    fn depth(self) -> f64 {
        match self {
            Weave::Satin => 0.35,
            _ => 1.0,
        }
    }

    /// One repeat at the usual thread count (mm, across × along the
    /// grain).
    pub fn default_repeat_mm(self) -> DVec2 {
        match self {
            Weave::Plain => DVec2::splat(0.7),
            Weave::Twill => DVec2::splat(1.8),
            Weave::Satin => DVec2::splat(0.75),
            Weave::Knit => DVec2::new(0.7, 0.55),
        }
    }

    /// Does the warp (along the grain) pass over the weft at thread `i`
    /// across and row `j`?
    fn warp_over(self, i: i64, j: i64) -> bool {
        let n = i64::from(self.threads());
        let (i, j) = (i.rem_euclid(n), j.rem_euclid(n));
        match self {
            Weave::Plain => (i + j) % 2 == 0,
            Weave::Twill => (i + j) % 4 != 0,
            Weave::Satin => (i - 2 * j).rem_euclid(5) != 0,
            Weave::Knit => true,
        }
    }
}

impl Fabric {
    /// The fabric's own relief: its usual weave at its usual thread count
    /// (spec 40).
    pub fn relief(self) -> Relief {
        let (weave, width_mm) = match self {
            Fabric::Cotton => (Weave::Plain, 0.7),
            Fabric::Denim => (Weave::Twill, 1.8),
            Fabric::Jersey => (Weave::Knit, 0.7),
            Fabric::Silk => (Weave::Satin, 0.75),
            Fabric::Wool => (Weave::Twill, 2.4),
            Fabric::Tulle => (Weave::Plain, 1.6),
            Fabric::Organza => (Weave::Plain, 0.4),
            // No threads: latex is smooth, leather has a faint grain
            // (no hide texture here, a fine plain weave stands for it).
            Fabric::Latex => (Weave::Plain, 0.4),
            Fabric::Leather => (Weave::Plain, 0.8),
        };
        let strength = match self {
            Fabric::Latex => 0.0,
            Fabric::Leather => 0.25,
            _ => 1.0,
        };
        Relief {
            source: ReliefSource::Weave(weave),
            width_mm,
            height_mm: None,
            strength,
        }
    }
}

impl Relief {
    /// One repeat's width and height (mm); `aspect` is the normal map's
    /// height over its width, used when no height is given (a weave's
    /// own proportions for a weave).
    pub fn repeat_mm(&self, aspect: f64) -> DVec2 {
        let aspect = match &self.source {
            ReliefSource::Weave(w) => {
                let r = w.default_repeat_mm();
                r.y / r.x
            }
            ReliefSource::Images(_) if aspect.is_finite() && aspect > 0.0 => aspect,
            ReliefSource::Images(_) => 1.0,
        };
        DVec2::new(
            self.width_mm,
            self.height_mm.unwrap_or(self.width_mm * aspect),
        )
    }

    /// Are its values within their ranges and its paths inside the
    /// project?
    pub fn is_valid(&self) -> bool {
        let repeat = |v: f64| (MIN_REPEAT_MM..=MAX_REPEAT_MM).contains(&v);
        repeat(self.width_mm)
            && self.height_mm.is_none_or(repeat)
            && (0.0..=MAX_STRENGTH).contains(&self.strength)
            && match &self.source {
                ReliefSource::Weave(_) => true,
                ReliefSource::Images(images) => {
                    images.paths().next().is_some()
                        && images.paths().all(|p| crate::print::image_path_ok(p))
                }
            }
    }
}

/// Pixels per thread of a drawn weave.
const PIXELS_PER_THREAD: u32 = 16;
/// Samples per pixel side, averaged.
const SUPERSAMPLE: u32 = 4;
/// A thread's radius, in thread pitches (round threads touching).
const RADIUS: f64 = 0.5;
/// How far a thread rises over, or dives under, the crossing one (in
/// thread pitches).
const LIFT: f64 = 0.2;
/// Roughness on a thread's crown, as a share of the fabric's (1 in the
/// gaps between threads).
const CROWN_ROUGHNESS: f64 = 0.75;

/// A round thread's height across it, `t` from −1 to 1 edge to edge.
fn profile(t: f64) -> f64 {
    if t.abs() >= 1.0 {
        0.0
    } else {
        (0.5 * PI * t).cos()
    }
}

/// From `a` at 0 to `b` at 1, eased (a thread turning over another).
fn ease(a: f64, b: f64, t: f64) -> f64 {
    let w = 0.5 - 0.5 * (PI * t).cos();
    a + (b - a) * w
}

/// Height (thread pitches) and crown (0 in a gap, 1 on top of a thread)
/// of a woven `weave` at (`x` across, `y` along the grain, in threads;
/// `y` grows down the image).
fn woven(weave: Weave, x: f64, y: f64) -> (f64, f64) {
    // The level a thread lies at along its length, smoothly between the
    // crossings' centres.
    let level = |along: f64, over: &dyn Fn(i64) -> bool| {
        let s = along - 0.5;
        let k = s.floor();
        let lift = |k: i64| if over(k) { LIFT } else { -LIFT };
        ease(lift(k as i64), lift(k as i64 + 1), s - k)
    };
    let i = x.floor() as i64;
    let j = y.floor() as i64;
    let across_warp = profile(2.0 * (x - x.floor()) - 1.0);
    let across_weft = profile(2.0 * (y - y.floor()) - 1.0);
    let warp = level(y, &|j| weave.warp_over(i, j)) + RADIUS * across_warp;
    let weft = level(x, &|i| !weave.warp_over(i, j)) + RADIUS * across_weft;
    if warp >= weft {
        (warp, across_warp)
    } else {
        (weft, across_weft)
    }
}

/// Height (in stitch widths) and crown of a jersey's face at (`x`, `y`)
/// in stitches; `aspect` is a stitch's height over its width. Each
/// stitch is two legs leaning into a V, reaching into the next course
/// where the loops interlock.
fn knitted(x: f64, y: f64, aspect: f64) -> (f64, f64) {
    let radius = 0.24;
    let mut best = (0.0, 0.0);
    for dx in -1..=1 {
        for dy in -1..=1 {
            let (cx, cy) = (x.floor() + f64::from(dx), y.floor() + f64::from(dy));
            // Legs from the V's point (bottom centre) to the top corners,
            // in stitch widths.
            let bottom = DVec2::new(cx + 0.5, (cy + 0.9) * aspect);
            for top_x in [cx + 0.08, cx + 0.92] {
                let top = DVec2::new(top_x, (cy - 0.2) * aspect);
                let p = DVec2::new(x, y * aspect);
                let leg = top - bottom;
                let t = ((p - bottom).dot(leg) / leg.length_squared()).clamp(0.0, 1.0);
                let d = (p - (bottom + leg * t)).length();
                let across = profile(d / radius);
                // A leg is highest in its middle, where it lies on top.
                let h = radius * across * (0.75 + 0.25 * (PI * t).sin());
                if h > best.0 {
                    best = (h, across);
                }
            }
        }
    }
    best
}

/// One repeat of `weave` as a relief map: RGB the normal in glTF's
/// encoding (`(n + 1) / 2`, green toward the image's top), alpha the
/// roughness as a share of the fabric's. Columns across the grain, rows
/// down it; [`PIXELS_PER_THREAD`] per woven thread. The bytes are data,
/// not sRGB colours.
pub fn weave(weave: Weave) -> Texture {
    let threads = weave.threads();
    let (w, h) = (weave.pixels(), weave.pixels());
    let repeat = weave.default_repeat_mm();
    // A pixel's size in pitches (heights are in pitches too, so the
    // slopes are those of the real threads).
    let aspect = repeat.y / repeat.x;
    let height = |x: f64, y: f64| -> (f64, f64) {
        let (h, crown) = match weave {
            Weave::Knit => knitted(x, y, aspect),
            _ => woven(weave, x, y),
        };
        (h * weave.depth(), crown)
    };
    // Slopes (per pitch across, per pitch along) at (x, y) in threads.
    let eps = 0.25 * f64::from(threads) / f64::from(w * SUPERSAMPLE);
    let slope = |x: f64, y: f64| {
        let dx = (height(x + eps, y).0 - height(x - eps, y).0) / (2.0 * eps);
        let dy = (height(x, y + eps).0 - height(x, y - eps).0) / (2.0 * eps * aspect);
        (dx, dy)
    };
    let mut rgba = Vec::with_capacity((w * h * 4) as usize);
    let n = f64::from(threads);
    for py in 0..h {
        for px in 0..w {
            let mut normal = glam::DVec3::ZERO;
            let mut crown = 0.0;
            for sy in 0..SUPERSAMPLE {
                for sx in 0..SUPERSAMPLE {
                    let at = |p: u32, s: u32, size: u32| {
                        (f64::from(p) + (f64::from(s) + 0.5) / f64::from(SUPERSAMPLE))
                            / f64::from(size)
                            * n
                    };
                    let (x, y) = (at(px, sx, w), at(py, sy, h));
                    let (dx, dy) = slope(x, y);
                    // Rows grow down: the image's up is −y.
                    normal += glam::DVec3::new(-dx, dy, 1.0).normalize();
                    crown += height(x, y).1;
                }
            }
            let k = f64::from(SUPERSAMPLE * SUPERSAMPLE);
            // The average of unit normals: shorter where they spread.
            let normal = normal / k;
            let roughness = 1.0 - (1.0 - CROWN_ROUGHNESS) * crown / k;
            let byte = |v: f64| ((v * 0.5 + 0.5).clamp(0.0, 1.0) * 255.0).round() as u8;
            rgba.extend([
                byte(normal.x),
                byte(normal.y),
                byte(normal.z),
                (roughness.clamp(0.0, 1.0) * 255.0).round() as u8,
            ]);
        }
    }
    Texture {
        width: w,
        height: h,
        rgba,
    }
}

/// A flat relief map (the normal straight out, the fabric's roughness),
/// 1 × 1: what a garment shows where its maps are missing.
pub fn flat() -> Texture {
    Texture {
        width: 1,
        height: 1,
        rgba: vec![128, 128, 255, 255],
    }
}

/// A relief map from the user's images (decoded): the normal map's
/// pixels with the roughness map's green channel, resampled to its size,
/// in alpha. Without a normal map, a flat one the roughness map's size;
/// without a roughness map, alpha 255 (the fabric's roughness).
pub fn combine(normal: Option<&Texture>, roughness: Option<&Texture>) -> Texture {
    let mut out = match (normal, roughness) {
        (Some(n), _) => n.clone(),
        (None, Some(r)) => Texture {
            width: r.width,
            height: r.height,
            rgba: [128, 128, 255, 255].repeat((r.width * r.height) as usize),
        },
        (None, None) => flat(),
    };
    let (w, h) = (out.width.max(1), out.height.max(1));
    for (k, px) in out.rgba.as_chunks_mut::<4>().0.iter_mut().enumerate() {
        px[3] = match roughness {
            Some(r) => {
                let (x, y) = (k as u32 % w, k as u32 / w);
                let sx = (u64::from(x) * u64::from(r.width) / u64::from(w)) as i64;
                let sy = (u64::from(y) * u64::from(r.height) / u64::from(h)) as i64;
                r.pixel(sx, sy)[1]
            }
            None => 255,
        };
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    fn decode(t: &Texture, x: i64, y: i64) -> glam::DVec3 {
        let p = t.pixel(x, y);
        glam::DVec3::new(
            f64::from(p[0]) / 127.5 - 1.0,
            f64::from(p[1]) / 127.5 - 1.0,
            f64::from(p[2]) / 127.5 - 1.0,
        )
    }

    #[test]
    fn weaves_tile_without_a_seam() {
        for w in Weave::ALL {
            let t = weave(w);
            let n = w.pixels();
            assert_eq!((t.width, t.height), (n, n), "{w:?}");
            let n = i64::from(n);
            let step = |a: (i64, i64), b: (i64, i64)| {
                (decode(&t, a.0, a.1) - decode(&t, b.0, b.1)).length()
            };
            // The largest step between neighbours inside the tile.
            let mut inside: f64 = 0.0;
            for y in 0..n {
                for x in 0..n - 1 {
                    inside = inside.max(step((x, y), (x + 1, y)));
                    inside = inside.max(step((y, x), (y, x + 1)));
                }
            }
            // Across the tile's edges, no larger.
            for k in 0..n {
                let seam = step((n - 1, k), (0, k)).max(step((k, n - 1), (k, 0)));
                assert!(seam <= inside + 1e-9, "{w:?} at {k}: {seam} vs {inside}");
            }
        }
    }

    #[test]
    fn normals_face_out_and_are_at_most_unit() {
        for w in Weave::ALL {
            let t = weave(w);
            for y in 0..i64::from(t.height) {
                for x in 0..i64::from(t.width) {
                    let n = decode(&t, x, y);
                    assert!(n.z > 0.3 && n.length() < 1.02, "{w:?} {x},{y}: {n}");
                }
            }
        }
    }

    #[test]
    fn the_twill_ribs_run_diagonally() {
        // A warp floating over three wefts steps one thread each row: the
        // relief repeats one thread across and one along.
        let t = weave(Weave::Twill);
        let step = i64::from(PIXELS_PER_THREAD);
        let mut same = 0.0;
        let mut straight = 0.0;
        for y in 0..i64::from(t.height) {
            for x in 0..i64::from(t.width) {
                let here = decode(&t, x, y);
                same += (here - decode(&t, x - step, y + step)).length();
                straight += (here - decode(&t, x, y + step)).length();
            }
        }
        assert!(same < 0.2 * straight, "{same} {straight}");
    }

    #[test]
    fn crowns_are_smoother_than_gaps() {
        let t = weave(Weave::Plain);
        let alphas: Vec<u8> = t.rgba.as_chunks::<4>().0.iter().map(|p| p[3]).collect();
        let lo = alphas.iter().copied().min().unwrap_or(0);
        let hi = alphas.iter().copied().max().unwrap_or(0);
        assert!(lo < 200 && hi > 240, "{lo} {hi}");
    }

    #[test]
    fn the_fabrics_reliefs_are_valid_and_follow_the_weave() {
        for f in Fabric::ALL {
            assert!(f.relief().is_valid(), "{f:?}");
        }
        let jersey = Fabric::Jersey.relief().repeat_mm(9.0);
        assert!((jersey.y - 0.55).abs() < 1e-9);
        let bad = Relief {
            source: ReliefSource::Images(ReliefImages {
                normal: None,
                roughness: None,
            }),
            width_mm: 10.0,
            height_mm: None,
            strength: 1.0,
        };
        assert!(!bad.is_valid());
    }

    #[test]
    fn combined_images_take_the_roughness_in_alpha() {
        let normal = Texture {
            width: 2,
            height: 1,
            rgba: vec![10, 20, 250, 255, 30, 40, 250, 255],
        };
        let rough = Texture {
            width: 1,
            height: 1,
            rgba: vec![0, 77, 0, 255],
        };
        let c = combine(Some(&normal), Some(&rough));
        assert_eq!(c.pixel(1, 0), [30, 40, 250, 77]);
        let r = combine(None, Some(&rough));
        assert_eq!(r.pixel(0, 0), [128, 128, 255, 77]);
        assert_eq!(combine(Some(&normal), None).pixel(0, 0)[3], 255);
    }
}
