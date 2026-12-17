//! The solver interface shared by the backends, and the constants of the
//! method (docs/physics.md §1, §4, §5).
//!
//! XPBD with small steps (Macklin et al. 2016, 2019): many substeps per
//! frame, one constraint iteration each. Per substep: predict, then solve
//! membranes, bending, seams, self-collision, the grab, and the contacts
//! with the body and the ground (with friction), then update velocities.
//! The CPU backend ([`crate::CpuSolver`]) is the reference; others must
//! pass the same reference scenes.

use glam::Vec3;

/// Substeps per frame.
pub const SUBSTEPS: u32 = 30;
/// Time over which seams pull together (s).
pub const SEWING_TIME: f32 = 0.6;
/// Time over which elastics gather to their relaxed length (s): half the
/// sewing, so an elastic waist grips before the garment's weight comes.
pub const GATHERING_TIME: f32 = 0.3;
pub const GRAVITY: Vec3 = Vec3::new(0.0, -9.81, 0.0);
/// Distance kept between the cloth and the body on top of the fabric
/// thickness (m). Cloth triangles (~25 mm) are flat chords of a curved
/// surface, and so are the avatar's: without this margin the body pokes
/// through between cloth vertices.
pub const SKIN: f32 = 0.0025;
/// Particles this much farther from the body than their contact distance
/// still count as near it, for the edges between them (m). Wider than an
/// edge's sag across the body (~1 mm for 25 mm edges over the bust), so an
/// edge that pushed its ends out keeps holding them there.
pub const NEAR: f32 = 0.005;
/// Particles within this distance of the grabbed one move with it (m).
pub const GRAB_RADIUS: f32 = 0.03;
/// Compliance of the grab (m/N): firm, but the cloth can still resist.
pub const GRAB_COMPLIANCE: f32 = 1e-4;

/// Compliance of a closure (m/N): as stiff as a closed seam.
pub const CLOSURE_COMPLIANCE: f32 = 1e-9;
/// Compliance holding a buttoned band on the other band, across it
/// (m/N): soft enough to let them shift, firm enough that the seams
/// closing in the first frames do not tear them apart between the
/// buttons (at 1e-5 a shirt's fronts still parted and closed again
/// folded; at 1e-8 a workwear shirt's front bunched up under its pockets).
pub const BAND_COMPLIANCE: f32 = 1e-6;
/// A closure brings its two points together at this speed (m/s): a
/// button fastened over a few centimetres of cloth closes in a tenth of
/// a second instead of snapping in one substep.
pub const CLOSING_SPEED: f32 = 0.5;

/// The distance a closure holds its two points at by the end of a
/// substep of `h`, when they were `before` apart at its start: the gap
/// shrinks at [`CLOSING_SPEED`] down to zero. Held both ways, so the
/// cloth's own momentum cannot close it faster either.
pub fn closure_target(before: f32, h: f32) -> f32 {
    (before - CLOSING_SPEED * h).max(0.0)
}

/// Woven cloth bends this many times stiffer while it is sewn: the seams
/// pull hard then, and cloth that is stiff in its plane but supple in
/// bending folds flat through itself instead of stretching (the corpus's
/// waistband corners, puffed sleeves, crotches; docs/physics.md, "Stiffer
/// while sewn"). Outcomes flip with it on chaotic scenes (a shirt tucked
/// into trousers on the GPU showed through at 8–10, not at 4–6 or
/// 11–16): this is the middle of a range where every test passes.
pub const SEWING_STIFFENING: f32 = 12.0;
/// Cloth at least this stiff in its plane, warp and weft (N/m), counts as
/// woven for [`SEWING_STIFFENING`]. Knits, far softer (a jersey's 150–300
/// N/m), take the seams' pull by stretching; stiffened they gathered less
/// at their elastics (joggers' cuffs on the floor).
pub const WOVEN_STRETCH: f32 = 2000.0;
/// Time over which the cloth's bending comes back from its sewing
/// stiffness to its own, after the sewing (s).
pub const RELAXING_TIME: f32 = 0.4;

/// How stiff the cloth still is for sewing at `time`: 1 while it is sewn,
/// down to 0 over [`RELAXING_TIME`] after; 0 without seams.
pub fn stiffening(time: f32, has_seams: bool) -> f32 {
    if !has_seams {
        return 0.0;
    }
    (1.0 - (time - SEWING_TIME) / RELAXING_TIME).clamp(0.0, 1.0)
}

/// Whether cloth may yield at `time`: not while it is sewn and its
/// bending is stiffened ([`SEWING_STIFFENING`]), when the seams pull it
/// hard and its rest shape would set in the pull; always without seams.
pub fn yielding(time: f32, has_seams: bool) -> bool {
    !has_seams || time >= SEWING_TIME + RELAXING_TIME
}

/// A stretch constraint's compliance (m/N or 1/(N·m)) at tensile
/// `strain`, with the fabric's strain `hardening`: its stiffness is
/// `k (1 + hardening ε²)` in tension, `k` in compression (docs/physics.md,
/// "Stretch fabrics and leather").
pub fn hardened(alpha: f32, hardening: f32, strain: f32) -> f32 {
    let tension = strain.max(0.0);
    alpha / (1.0 + hardening * tension * tension)
}

/// The factor a rest length takes in a substep of `h` at tensile
/// `strain` over `yield_strain`, flowing at `rate` per second: the rest
/// length drifts towards the current one in proportion to the excess
/// (docs/physics.md, "Plasticity"). 1 below the yield, and with no rate.
pub fn stretch_flow(strain: f32, yield_strain: f32, rate: f32, h: f32) -> f32 {
    1.0 + rate * h * (strain - yield_strain).max(0.0)
}

/// The angle (rad) a hinge's rest angle moves by in a substep of `h`
/// when its angle is `diff` from it, with `yield_bend` and `rate`.
pub fn bend_flow(diff: f32, yield_bend: f32, rate: f32, h: f32) -> f32 {
    rate * h * (diff.abs() - yield_bend).max(0.0) * diff.signum()
}

/// `angle` brought into (−π, π].
pub fn wrapped(angle: f32) -> f32 {
    use std::f32::consts::{PI, TAU};
    if angle > PI {
        angle - TAU
    } else if angle < -PI {
        angle + TAU
    } else {
        angle
    }
}

/// A hinge's compliance at `stiffening` (from [`stiffening`]): its
/// stiffness goes linearly from its sewing one to its own.
pub fn hinge_compliance(hinge: &crate::model::Hinge, stiffening: f32) -> f32 {
    let (k, k_sewing) = (1.0 / hinge.alpha, 1.0 / hinge.alpha_sewing);
    1.0 / (k + (k_sewing - k) * stiffening)
}

/// Velocity damping added to the fabric's as a particle comes to rest (per
/// second), in full at rest and none from [`SETTLING_SPEED`] on: the
/// friction between its yarns that stops real cloth. With the fabric's
/// alone (1/s), the rounding of positions and the contacts' chatter kept
/// a hanging T-shirt swinging by a tenth of a millimetre without end,
/// more on GPUs that round more (docs/physics.md §4).
pub const SETTLING_DAMPING: f32 = 10.0;
/// The speed under which [`SETTLING_DAMPING`] acts (m/s).
pub const SETTLING_SPEED: f32 = 0.05;

/// Velocity `v` after a substep of `h`, with the fabric's `damping`.
pub fn damped(v: Vec3, damping: f32, h: f32) -> Vec3 {
    let settling = SETTLING_DAMPING * (1.0 - v.length() / SETTLING_SPEED).max(0.0);
    v * (1.0 - (damping + settling) * h).max(0.0)
}

/// How far the sewing phase has gone at `time` (0 → 1).
pub fn sewing_ramp(time: f32) -> f32 {
    (time / SEWING_TIME).clamp(0.0, 1.0)
}

/// How far the elastics have gathered at `time` (0 → 1).
pub fn gathering(time: f32) -> f32 {
    (time / GATHERING_TIME).clamp(0.0, 1.0)
}

/// An elastic segment's target length at `time`: from its length on the
/// pattern to its relaxed length over [`GATHERING_TIME`], so the gathers
/// form while the garment is sewn, and a waist holds before its weight
/// grows (docs/physics.md, "Elastic").
pub fn elastic_target(link: &crate::model::ElasticLink, time: f32) -> f32 {
    link.full + (link.rest - link.full) * gathering(time)
}

/// Seams start soft and tighten while the garment closes; meanwhile
/// gravity grows from zero, so pieces do not fall before they are sewn
/// (a skirt would close below the waist and slide off). Gravity and seam
/// compliance (m/N) at `time`.
pub fn sewing(time: f32, has_seams: bool) -> (Vec3, f32) {
    let ramp = sewing_ramp(time);
    let gravity = if has_seams { GRAVITY * ramp } else { GRAVITY };
    (gravity, 10f32.powf(-3.0 - 6.0 * ramp))
}

/// A weightless scene's cloth moves as if this many times heavier: it
/// carries its stuffing's inertia. Without weight its shape at rest does
/// not depend on its mass, but light cloth under a stuffing's pressure
/// accelerates at over a hundred g, and its stretched triangles,
/// corrected that hard every substep, flutter and spin
/// (docs/physics.md, "Objects").
pub const WEIGHTLESS_INERTIA: f32 = 30.0;
/// The least velocity damping of a weightless scene (per second): an
/// object is shown at rest, nothing rubs on a body to stop it.
pub const WEIGHTLESS_DAMPING: f32 = 5.0;

/// A rigid motion of the whole cloth (velocities, m/s): what a free
/// weightless scene must not have. Without any outside force it should
/// keep none, but rounding gains some: corrections smaller than a
/// position's last bit round unevenly and add up to a slow drift, and
/// the cloth turns (docs/physics.md, "Objects").
#[derive(Debug, Clone, Copy, Default, PartialEq)]
pub struct Drift {
    /// The mass-weighted mean velocity.
    pub velocity: Vec3,
    /// The angular velocity about `centre`.
    pub spin: Vec3,
    /// The centre of mass.
    pub centre: Vec3,
}

impl Drift {
    /// The rigid motion of the free particles at `x` moving at `v`, with
    /// inverse masses `inv_mass` (pinned ones, 0, left out: a weightless
    /// bag hung from pins should not swing about them either); `None`
    /// without free particles.
    pub fn of(x: &[Vec3], v: &[Vec3], inv_mass: &[f32]) -> Option<Self> {
        let free = || {
            x.iter()
                .zip(v)
                .zip(inv_mass)
                .filter(|(_, w)| **w > 0.0)
                .map(|((p, v), w)| (p.as_dvec3(), v.as_dvec3(), 1.0 / f64::from(*w)))
        };
        let mut mass = 0.0f64;
        let (mut centre, mut momentum) = (glam::DVec3::ZERO, glam::DVec3::ZERO);
        for (p, v, m) in free() {
            mass += m;
            centre += p * m;
            momentum += v * m;
        }
        if mass <= 0.0 {
            return None;
        }
        centre /= mass;
        let velocity = momentum / mass;
        let (mut spin_momentum, mut inertia) = (glam::DVec3::ZERO, glam::DMat3::ZERO);
        for (p, v, m) in free() {
            let r = p - centre;
            spin_momentum += r.cross(v - velocity) * m;
            inertia += (glam::DMat3::from_diagonal(glam::DVec3::splat(r.length_squared()))
                - glam::DMat3::from_cols(r * r.x, r * r.y, r * r.z))
                * m;
        }
        // A cloth lying along a line has no inertia about it: no spin to
        // remove there.
        let spin = if inertia.determinant().abs() > 1e-18 {
            inertia.inverse() * spin_momentum
        } else {
            glam::DVec3::ZERO
        };
        Some(Self {
            velocity: velocity.as_vec3(),
            spin: spin.as_vec3(),
            centre: centre.as_vec3(),
        })
    }

    /// The rigid motion's velocity at `p`.
    pub fn at(&self, p: Vec3) -> Vec3 {
        self.velocity + self.spin.cross(p - self.centre)
    }
}

/// How much of the stuffing's pressure pushes at `time` (0 → 1): none
/// while the seams close (the cloth is not closed yet, so pressure would
/// push it off), then growing over as long again.
pub fn inflation(time: f32) -> f32 {
    ((time - SEWING_TIME) / SEWING_TIME).clamp(0.0, 1.0)
}

/// The stuffing's push on each particle of `x` (N): `pressure` (Pa) on
/// every `inflated` triangle of `triangles`, along its area-weighted
/// normal `(b − a) × (c − a) / 2` (its right side), a third to each
/// corner. Added to `out`.
pub fn stuffing(
    x: &[Vec3],
    triangles: &[[u32; 3]],
    inflated: &[bool],
    pressure: f32,
    out: &mut [Vec3],
) {
    for (t, on) in triangles.iter().zip(inflated) {
        if !on {
            continue;
        }
        let at = |i: u32| x.get(i as usize).copied().unwrap_or_default();
        let (a, b, c) = (at(t[0]), at(t[1]), at(t[2]));
        let push = (b - a).cross(c - a) * (pressure / 6.0);
        for v in t {
            if let Some(o) = out.get_mut(*v as usize) {
                *o += push;
            }
        }
    }
}

/// Statistics of the last step.
#[derive(Debug, Clone, Copy, Default, PartialEq)]
pub struct StepStats {
    /// Largest distance between two sewn vertices (m).
    pub max_seam_gap: f32,
    /// Largest distance between two points held by a closure (m).
    pub max_closure_gap: f32,
    /// Largest particle speed over the frame (m/s): how far a particle
    /// moved in it, not its speed at the last substep, which a cloth at
    /// rest can keep (an elastic and a seam pulling a particle back and
    /// forth a tenth of a millimetre each substep).
    pub max_speed: f32,
}

impl StepStats {
    /// Measured on positions `x`, after a frame of `dt` that started at
    /// `start`; `seams` and `closures` index them.
    pub fn measure(
        x: &[Vec3],
        start: &[Vec3],
        dt: f32,
        seams: &[[u32; 2]],
        closures: &[[u32; 2]],
    ) -> Self {
        let at = |i: u32| x.get(i as usize).copied().unwrap_or_default();
        let gap = |pairs: &[[u32; 2]]| {
            pairs
                .iter()
                .map(|[a, b]| at(*a).distance(at(*b)))
                .fold(0.0, f32::max)
        };
        Self {
            max_seam_gap: gap(seams),
            max_closure_gap: gap(closures),
            max_speed: x
                .iter()
                .zip(start)
                .map(|(a, b)| a.distance(*b) / dt)
                .fold(0.0, f32::max),
        }
    }
}

/// Why a step failed: a GPU backend can lose its device, and any backend
/// can blow up (a position no longer finite).
#[derive(Debug, Clone, PartialEq, thiserror::Error)]
pub enum StepError {
    #[error("the simulation device failed: {0}")]
    Device(String),
    #[error("the simulation diverged")]
    Diverged,
}

/// A cloth solver backend.
pub trait Solver: Send + std::fmt::Debug {
    /// Where it runs: `"cpu"` or `"gpu"`.
    fn backend(&self) -> &'static str;

    /// Advance by `frame_dt` seconds. On error the positions stay those
    /// of the last good step.
    fn step(&mut self, frame_dt: f32) -> Result<(), StepError>;

    /// Particle positions after the last step (m).
    fn positions(&self) -> &[Vec3];

    /// Simulated time (s).
    fn time(&self) -> f32;

    fn stats(&self) -> StepStats;

    /// Carry on a simulation that was rebuilt (after a pattern edit) at
    /// time `t`: past the sewing ramp, seams are already stiff.
    fn continue_at(&mut self, t: f32);

    /// Hold the cloth around particle `index` (and its neighbours within
    /// [`GRAB_RADIUS`]) where it is now; [`Solver::move_grab`] then pulls
    /// it. Pinned particles are not held.
    fn grab(&mut self, index: usize);

    /// Move the held patch's target (its grabbed particle) to `target`.
    fn move_grab(&mut self, target: Vec3);

    fn release(&mut self);

    /// Untangle the cloth again for up to [`crate::untangle::UNTANGLE_TIME`]
    /// (it is untangled that long after it starts, too).
    fn untangle(&mut self);

    /// Edge–triangle crossings within a garment found at the start of the
    /// last frame, while untangling (0 otherwise).
    fn crossings(&self) -> usize;

    /// Whether the cloth is being untangled.
    fn untangling(&self) -> bool;
}

/// The particles held by a grab of particle `index`: those free to move
/// within [`GRAB_RADIUS`] of it, with their offsets from it.
pub fn grabbed(x: &[Vec3], inv_mass: &[f32], index: usize) -> Option<(Vec3, Vec<(usize, Vec3)>)> {
    let center = *x.get(index)?;
    let particles = x
        .iter()
        .zip(inv_mass)
        .enumerate()
        .filter(|(_, (p, w))| **w > 0.0 && p.distance(center) < GRAB_RADIUS)
        .map(|(i, (p, _))| (i, *p - center))
        .collect();
    Some((center, particles))
}

/// Dihedral angle and its gradient for `[p0, p1, p2, p3]` (see
/// [`crate::model::Hinge`]): gradients from Bridson et al. 2003.
pub fn dihedral(p: [Vec3; 4]) -> Option<(f32, [Vec3; 4])> {
    let [p0, p1, p2, p3] = p;
    let n1 = (p2 - p0).cross(p3 - p0);
    let n2 = (p3 - p1).cross(p2 - p1);
    let e = p3 - p2;
    let (l1, l2, le) = (n1.length_squared(), n2.length_squared(), e.length());
    if l1 < 1e-20 || l2 < 1e-20 || le < 1e-10 {
        return None;
    }
    let (m1, m2) = (n1 / l1.sqrt(), n2 / l2.sqrt());
    // Sign convention matching the gradients below (Bridson et al. 2003).
    let theta = m2.cross(m1).dot(e / le).atan2(m1.dot(m2));
    let (q1, q2) = (n1 / l1, n2 / l2);
    let u0 = q1 * le;
    let u1 = q2 * le;
    let u2 = q1 * ((p0 - p3).dot(e) / le) + q2 * ((p1 - p3).dot(e) / le);
    let u3 = -q1 * ((p0 - p2).dot(e) / le) - q2 * ((p1 - p2).dot(e) / le);
    Some((theta, [u0, u1, u2, u3]))
}

#[cfg(test)]
mod tests {
    #![allow(clippy::unwrap_used)]
    use super::*;

    #[test]
    fn dihedral_gradient_matches_finite_differences() {
        let p = [
            Vec3::new(0.1, 0.9, 0.2),
            Vec3::new(0.2, -0.8, 0.5),
            Vec3::new(-0.6, 0.05, 0.0),
            Vec3::new(0.7, -0.1, 0.1),
        ];
        let (theta, grads) = dihedral(p).unwrap();
        let h = 1e-3;
        for i in 0..4 {
            for axis in [Vec3::X, Vec3::Y, Vec3::Z] {
                let mut q = p;
                q[i] += axis * h;
                let (t2, _) = dihedral(q).unwrap();
                let numeric = (t2 - theta) / h;
                let analytic = grads[i].dot(axis);
                assert!(
                    (numeric - analytic).abs() < 2e-2 * (1.0 + analytic.abs()),
                    "vertex {i} axis {axis}: numeric {numeric} analytic {analytic}"
                );
            }
        }
    }

    #[test]
    fn woven_cloth_is_stiffer_while_sewn_then_its_own() {
        let hinge = crate::model::Hinge {
            v: [0, 1, 2, 3],
            alpha: 1.0,
            alpha_sewing: 1.0 / SEWING_STIFFENING,
            yield_bend: 0.0,
            flow_rate: 0.0,
            rest_angle: 0.0,
        };
        let at = |t: f32| hinge_compliance(&hinge, stiffening(t, true));
        assert!((at(0.0) - 1.0 / SEWING_STIFFENING).abs() < 1e-6);
        assert!((at(SEWING_TIME) - 1.0 / SEWING_STIFFENING).abs() < 1e-6);
        let half = at(SEWING_TIME + RELAXING_TIME / 2.0);
        assert!(half > 1.0 / SEWING_STIFFENING && half < 1.0);
        assert!((at(SEWING_TIME + RELAXING_TIME) - 1.0).abs() < 1e-6);
        // Nothing is sewn without seams.
        assert_eq!(stiffening(0.0, false), 0.0);
    }

    #[test]
    fn slow_cloth_is_damped_to_rest_and_fast_cloth_is_not() {
        let (damping, h) = (1.0, 1.0 / 1800.0);
        // Fast: the fabric's own damping only.
        let fast = Vec3::X * 2.0 * SETTLING_SPEED;
        assert_eq!(damped(fast, damping, h), fast * (1.0 - damping * h));
        // At rest, a tenth of a second divides what is left by e.
        let mut v = Vec3::X * 1e-3;
        for _ in 0..180 {
            v = damped(v, damping, h);
        }
        assert!(v.x < 1e-3 * 0.4 && v.x > 0.0, "{v}");
    }

    #[test]
    fn flat_hinge_has_zero_angle() {
        let p = [
            Vec3::new(0.0, 1.0, 0.0),
            Vec3::new(0.0, -1.0, 0.0),
            Vec3::new(-1.0, 0.0, 0.0),
            Vec3::new(1.0, 0.0, 0.0),
        ];
        assert!(dihedral(p).unwrap().0.abs() < 1e-6);
    }
}
