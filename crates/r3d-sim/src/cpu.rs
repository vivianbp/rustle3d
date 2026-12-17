//! The CPU backend: XPBD constraints solved serially (Gauss–Seidel in a
//! fixed order), contacts in parallel per particle. Deterministic, for any
//! number of threads: the reference the other backends are checked against.
//!
//! Constraints (docs/physics.md §3):
//! - membrane, per triangle, in the fabric's material frame (warp u, weft v):
//!   stretch `|F·u| − 1`, `|F·v| − 1` and shear `F·u · F·v`, where `F` is the
//!   deformation gradient (Strain Based Dynamics, Müller et al. 2014);
//! - bending: dihedral angle on each interior edge (rest: flat), gradients
//!   from Bridson et al. 2003, stiffness from the bending rigidity as in
//!   discrete shells (Grinspun et al. 2003);
//! - seams: zero-length distances whose compliance ramps down while the
//!   garment closes; closed, a pair is welded into one particle
//!   ([`crate::weld`]);
//! - closures (buttons, zippers): stiff zero-length distances that close
//!   at a bounded speed, so they can be fastened at any time;
//! - contacts with the body and the ground, with friction; mesh edges
//!   between two particles near the body are kept out of it at their
//!   middle too (a straight edge cuts into a convex body such as the bust);
//! - self-collision between distant parts of the cloth (`selfcollide`);
//! - thin contacts between garments worn in layers (`layers`);
//! - grab: the user pulls a patch of cloth towards a moving target with a
//!   soft zero-length constraint per particle (offsets kept).

use glam::{Vec2, Vec3};
use rayon::prelude::*;

use crate::collide::BAND;
use crate::layers::RECOVERY_SPEED;
use crate::layers::{Cloth, Lie, Touch};
use crate::model::{ElasticLink, Hinge, Membrane, Model, UNSEWN};
use crate::motion::{Posed, touch};
use crate::scene::{SimScene, Stack};
use crate::solver::{
    BAND_COMPLIANCE, CLOSURE_COMPLIANCE, Drift, GRAB_COMPLIANCE, NEAR, SKIN, SUBSTEPS, Solver,
    StepError, StepStats, bend_flow, closure_target, damped, dihedral, elastic_target, grabbed,
    hardened, hinge_compliance, inflation, sewing, stiffening, stretch_flow, stuffing, wrapped,
    yielding,
};
use crate::untangle::{self, Tangles, Untangling};
use crate::weld::Welds;

/// A patch of cloth held by the user.
#[derive(Debug, Clone)]
struct Grab {
    /// Particles and their offsets from the target.
    particles: Vec<(usize, Vec3)>,
    target: Vec3,
}

/// The CPU cloth solver.
pub struct CpuSolver {
    model: Model,
    x: Vec<Vec3>,
    prev: Vec<Vec3>,
    v: Vec<Vec3>,
    /// Self-collision candidates, gathered once per frame.
    pairs: Vec<[u32; 2]>,
    /// Contacts between garments, gathered at least once per frame, and
    /// where the cloth was then.
    touches: Vec<Touch>,
    gathered: Vec<Vec3>,
    /// How each triangle lay at the last gathering.
    lies: Vec<Lie>,
    /// Particles near the body (within their contact distance + [`NEAR`])
    /// in the last contact pass.
    near: Vec<bool>,
    /// Per particle: the sum and count of its edges' pushes out of the
    /// body in a substep (reused buffer).
    edge_push: Vec<(Vec3, u32)>,
    /// Per particle: the pull of the elastics on it this substep (N), so
    /// friction knows how hard they press it on the body.
    press: Vec<Vec3>,
    /// Per particle: what friction adds to its own motion this substep to
    /// hold it as one with the particle it is sewn to (half the
    /// difference of their motions; zero when held alone; reused buffer).
    slide: Vec<Vec3>,
    /// Per particle: the stuffing's push on it this substep (N; reused
    /// buffer).
    stuffed: Vec<Vec3>,
    /// Where the particles were at the start of the last frame.
    start: Vec<Vec3>,
    grab: Option<Grab>,
    /// Untangling, and the tangles found at the start of the frame.
    untangling: Untangling,
    /// Sewn pairs welded so far; the model's constraints are on their
    /// groups' particles.
    welds: Welds,
    tangles: Tangles,
    time: f32,
    stats: StepStats,
}

impl std::fmt::Debug for CpuSolver {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.debug_struct("CpuSolver")
            .field("particles", &self.x.len())
            .field("membranes", &self.model.membranes.len())
            .field("hinges", &self.model.hinges.len())
            .field("seams", &self.model.seams.len())
            .field("time", &self.time)
            .finish()
    }
}

impl CpuSolver {
    pub fn new(scene: SimScene) -> Self {
        Self::from_model(Model::new(scene))
    }

    pub fn from_model(model: Model) -> Self {
        let n = model.positions.len();
        Self {
            x: model.positions.clone(),
            prev: model.positions.clone(),
            v: vec![Vec3::ZERO; n],
            pairs: Vec::new(),
            touches: Vec::new(),
            gathered: Vec::new(),
            lies: Vec::new(),
            near: vec![false; n],
            edge_push: vec![(Vec3::ZERO, 0); n],
            press: vec![Vec3::ZERO; n],
            slide: vec![Vec3::ZERO; n],
            stuffed: vec![Vec3::ZERO; n],
            start: model.positions.clone(),
            grab: None,
            untangling: Untangling::new(&model),
            welds: Welds::new(&model.inv_mass),
            tangles: Tangles::default(),
            time: 0.0,
            stats: StepStats::default(),
            model,
        }
    }

    fn substep(&mut self, h: f32) {
        let (gravity, seam_alpha) = sewing(self.time, !self.model.seams.is_empty());
        let gravity = if self.model.weightless {
            Vec3::ZERO
        } else {
            gravity
        };
        let pressure = self.model.pressure * inflation(self.time);
        self.stuffed.fill(Vec3::ZERO);
        if pressure > 0.0 {
            let cloth = self.model.inflated.len();
            stuffing(
                &self.x,
                self.model.layers.triangles.get(..cloth).unwrap_or_default(),
                &self.model.inflated,
                pressure,
                &mut self.stuffed,
            );
        }
        // Where the body's parts are at the start and the end of the
        // substep.
        let posed = self
            .model
            .motion
            .as_ref()
            .map(|m| Posed::new(m.at(self.time), m.at(self.time + h)));
        let w = &self.model.inv_mass;
        for i in 0..self.x.len() {
            self.prev[i] = self.x[i];
            if w[i] > 0.0 {
                self.v[i] += (gravity + self.stuffed[i] * w[i]) * h;
                self.x[i] += self.v[i] * h;
            }
        }
        // The cloth's constraints act on each welded group's particle,
        // with the group's mass; contacts on every particle.
        self.welds.fold(&mut self.x);
        let joined = self.welds.inv_mass();
        let h2 = h * h;
        let yields = yielding(self.time, !self.model.seams.is_empty());
        for m in &mut self.model.membranes {
            membrane(&mut self.x, joined, m, h, yields);
        }
        let stiff = stiffening(self.time, !self.model.seams.is_empty());
        for hinge in &mut self.model.hinges {
            let alpha = hinge_compliance(hinge, stiff);
            bend(&mut self.x, joined, hinge, alpha, h, yields);
        }
        self.press.fill(Vec3::ZERO);
        for link in &self.model.elastics {
            stretch(
                &mut self.x,
                joined,
                &mut self.press,
                link,
                elastic_target(link, self.time),
                h2,
            );
        }
        // The seams after the elastics: an elastic ends at a seam, and
        // solved after it pulled the seam open again every substep
        // (docs/physics.md §5, "Friction on a seam").
        for [a, b] in &self.model.seams {
            let (a, b) = (*a as usize, *b as usize);
            let d = self.x[b] - self.x[a];
            let len = d.length();
            if len > 1e-9 {
                let n = d / len;
                project(&mut self.x, joined, &[a, b], &[-n, n], len, seam_alpha / h2);
            }
        }
        for [a, b] in &self.model.closures {
            close(
                &mut self.x,
                &self.prev,
                joined,
                [*a as usize, *b as usize],
                h,
            );
        }
        for s in &self.model.stacks {
            stack(&mut self.x, &self.prev, joined, &self.model.thickness, s, h);
        }
        self.welds.spread(&mut self.x);
        self.model.self_contact.solve(&self.pairs, &mut self.x, w);
        untangle::solve(
            &self.tangles.fixes,
            self.untangling.triangles(),
            &self.model.self_contact,
            &mut self.x,
            &self.prev,
            w,
            h,
        );
        let m = &self.model;
        m.layers.solve(
            &self.touches,
            &mut self.x,
            &self.prev,
            Cloth {
                w,
                thickness: &m.thickness,
                friction: &m.friction,
                on_body: &self.near,
            },
            h,
        );
        if let Some(g) = &self.grab {
            let alpha = GRAB_COMPLIANCE / h2;
            for (i, offset) in &g.particles {
                let wi = w[*i];
                // XPBD on |x − goal| = 0 with a single moving particle.
                let pull = (g.target + *offset - self.x[*i]) * (wi / (wi + alpha));
                self.x[*i] += pull;
            }
        }
        self.share_sliding();
        self.collide(posed.as_ref(), h);
        self.welds.fold(&mut self.x);
        for i in 0..self.x.len() {
            self.v[i] = damped((self.x[i] - self.prev[i]) / h, self.model.damping[i], h);
        }
    }

    /// Put the cloth's constraints on the welded groups' particles.
    fn join(&mut self) {
        let welds = &self.welds;
        let rep = |i: u32| welds.rep(i);
        let m = &mut self.model;
        for c in &mut m.membranes {
            c.v = c.v.map(rep);
        }
        for c in &mut m.hinges {
            c.v = c.v.map(rep);
        }
        for c in &mut m.elastics {
            c.v = c.v.map(rep);
        }
        for c in m.seams.iter_mut().chain(&mut m.closures) {
            *c = c.map(rep);
        }
        for s in &mut m.stacks {
            s.particle = rep(s.particle);
            s.triangle = s.triangle.map(rep);
        }
        m.partner = welds.partners(&m.partner);
    }

    /// What friction adds to each particle's own motion this substep.
    /// Where an elastic pulls on a seam's end, it holds the two ends' common
    /// motion: the elastic's pressure made friction hold each end where
    /// it was, cancelling the seam's closing (docs/physics.md §5,
    /// "Friction on a seam"). Elsewhere each end's own: shared on every
    /// seam, a waist's side seams shifted against each other and trousers
    /// slid down.
    fn share_sliding(&mut self) {
        let (x, prev, press) = (&self.x, &self.prev, &self.press);
        let moved = |i: usize| match (x.get(i), prev.get(i)) {
            (Some(a), Some(b)) => *a - *b,
            _ => Vec3::ZERO,
        };
        let pulled = |i: usize| press.get(i).is_some_and(|p| *p != Vec3::ZERO);
        for (i, (slide, partner)) in self.slide.iter_mut().zip(&self.model.partner).enumerate() {
            let j = *partner as usize;
            *slide = if *partner != UNSEWN && (pulled(i) || pulled(j)) {
                (moved(j) - moved(i)) / 2.0
            } else {
                Vec3::ZERO
            };
        }
    }

    /// Contacts with the body and the ground. Independent per particle:
    /// solved in parallel, with the same result for any number of threads.
    /// `posed`: where a moving body's parts are this substep; `h`: the
    /// substep.
    fn collide(&mut self, posed: Option<&Posed>, h: f32) {
        let m = &self.model;
        let (w, thickness, friction) = (&m.inv_mass, &m.thickness, &m.friction);
        let (collider, ground) = (m.collider.as_ref(), m.ground);
        self.x
            .par_iter_mut()
            .zip(self.prev.par_iter_mut())
            .zip(self.near.par_iter_mut())
            .zip(self.press.par_iter())
            .zip(self.slide.par_iter())
            .enumerate()
            .with_min_len(64)
            .for_each(|(i, ((((x, prev), near), press), slide))| {
                *near = false;
                let (Some(w), Some(thickness), Some(friction)) =
                    (w.get(i), thickness.get(i), friction.get(i))
                else {
                    return;
                };
                if *w == 0.0 {
                    return;
                }
                // The contact's normal, how far the particle was pushed
                // out along it (the normal force, in position terms) and
                // how far the surface it touches moved this substep.
                let mut contact: Option<(Vec3, f32, Vec3)> = None;
                // The body's distance field sees penetrations up to its band
                // (2 cm) deep, far more than a particle moves in a substep.
                let distance = thickness + SKIN;
                if let Some(body) = collider
                    && let Some((c, carried)) = touch(body, posed, *x)
                    && c.distance < distance + NEAR
                {
                    *near = true;
                    if c.distance < distance {
                        let depth = distance - c.distance;
                        *x += c.normal * depth;
                        // Pre-stabilisation (Macklin et al. 2014):
                        // the push gives the cloth no more speed along the
                        // normal than the surface touched has; the rest of
                        // it, a penetration the cloth already had (cloth
                        // caught where a moving skin folds), is undone
                        // without throwing the cloth out. Only for a
                        // body that moves: a still one drapes as before.
                        let gained = (*x - *prev).dot(c.normal);
                        let allowed = carried.dot(c.normal).max(0.0);
                        if posed.is_some() && gained > allowed {
                            *prev += c.normal * (gained - allowed);
                        }
                        contact = Some((c.normal, depth, carried));
                    }
                }
                if ground && x.y < *thickness {
                    let depth = *thickness - x.y;
                    x.y = *thickness;
                    // Pre-stabilisation, as for the body: cloth that was
                    // under the floor when the substep began (a long piece
                    // laid out below it) comes up without the speed of
                    // the push; pushed up 0.5 m in a substep, a dress
                    // flew off at 170 m/s. Falling onto the floor is
                    // unchanged.
                    if x.y > prev.y {
                        prev.y = x.y;
                    }
                    contact = Some((Vec3::Y, depth, Vec3::ZERO));
                }
                if let Some((n, depth, carried)) = contact {
                    // Coulomb friction in positions (Macklin et al. 2014,
                    // §6.1): the sliding this substep, relative to the
                    // surface touched, is cancelled up to `friction` × the
                    // push out of it, so the cloth holds where it presses
                    // (and goes along with a moving body) and slides where
                    // it only rests. An elastic presses harder than its
                    // push shows (docs/physics.md, "Elastic"): its pull
                    // into the surface counts, as the displacement it
                    // would give in a substep.
                    let pressed = (-press.dot(n)).max(0.0) * w * h * h;
                    let moved = *x - *prev + *slide - carried;
                    let tangential = moved - n * moved.dot(n);
                    let sliding = tangential.length();
                    if sliding > 0.0 {
                        *x -= tangential * (friction * (depth + pressed) / sliding).min(1.0);
                    }
                }
            });
        self.collide_edges(posed);
    }

    /// Edges whose two particles are near the body: keep their middle out
    /// of it too, pushing both ends outward (by their inverse masses).
    /// Cloth edges (~25 mm) are chords: across a convex part of the body
    /// their middle sinks in while their ends rest on the skin. Only edges
    /// near the body are sampled, so the cost follows the contact area.
    ///
    /// The edges stay active while their ends are near ([`NEAR`]), not only
    /// touching: gated on touching, an edge pushed its ends off the skin,
    /// let go of them, they fell back and were pushed again, every
    /// substep, and the garment never came to rest. A particle ends about
    /// six edges: their pushes are averaged (constraint averaging, Macklin
    /// et al. 2014 §4.2), not summed.
    fn collide_edges(&mut self, posed: Option<&Posed>) {
        let m = &self.model;
        let Some(body) = m.collider.as_ref() else {
            return;
        };
        self.edge_push.fill((Vec3::ZERO, 0));
        for [a, b] in &m.edges {
            let (a, b) = (*a as usize, *b as usize);
            if !(self.near[a] && self.near[b]) {
                continue;
            }
            let (wa, wb) = (m.inv_mass[a], m.inv_mass[b]);
            if wa + wb == 0.0 {
                continue;
            }
            let middle = (self.x[a] + self.x[b]) / 2.0;
            let distance = (m.thickness[a] + m.thickness[b]) / 2.0 + SKIN;
            if let Some((c, _)) = touch(body, posed, middle)
                && c.distance < distance
            {
                // Moving a by 2δ·wa/(wa+wb) and b by 2δ·wb/(wa+wb) moves
                // the middle by δ.
                let push = c.normal * (2.0 * (distance - c.distance) / (wa + wb));
                for (i, wi) in [(a, wa), (b, wb)] {
                    if let Some((sum, count)) = self.edge_push.get_mut(i) {
                        *sum += push * wi;
                        *count += 1;
                    }
                }
            }
        }
        for (x, (sum, count)) in self.x.iter_mut().zip(&self.edge_push) {
            if *count > 0 {
                *x += *sum / *count as f32;
            }
        }
    }
}

impl Solver for CpuSolver {
    fn backend(&self) -> &'static str {
        "cpu"
    }

    fn step(&mut self, frame_dt: f32) -> Result<(), StepError> {
        let h = frame_dt / SUBSTEPS as f32;
        // A free weightless cloth keeps no rigid motion.
        if self.model.weightless
            && let Some(drift) = Drift::of(&self.x, &self.v, &self.model.inv_mass)
        {
            for ((v, x), w) in self.v.iter_mut().zip(&self.x).zip(&self.model.inv_mass) {
                if *w > 0.0 {
                    *v -= drift.at(*x);
                }
            }
        }
        self.start.clone_from(&self.x);
        if self
            .welds
            .update(&self.model.seams, &self.model.weldable, &self.x, self.time)
        {
            self.join();
        }
        self.tangles = self
            .untangling
            .frame(&self.x, self.time)
            .unwrap_or_default();
        self.model.self_contact.candidates(
            &self.x,
            &self.model.inv_mass,
            &self.tangles.loose,
            &mut self.pairs,
        );
        for s in 0..SUBSTEPS {
            if s == 0 || self.model.layers.moved_on(&self.x, &self.gathered) {
                let m = &self.model;
                // Only layers between garments read how triangles lie.
                if let Some(body) = m.collider.as_ref().filter(|_| m.layers.reach > 0.0) {
                    let posed = m.motion.as_ref().map(|mo| {
                        let now = mo.at(self.time);
                        Posed::new(now.clone(), now)
                    });
                    m.layers.lies(
                        &self.x,
                        |p| {
                            touch(body, posed.as_ref(), p)
                                .filter(|(c, _)| c.distance < BAND)
                                .map(|(c, _)| c.normal)
                        },
                        &mut self.lies,
                    );
                }
                m.layers.candidates(
                    &self.x,
                    &m.inv_mass,
                    &m.thickness,
                    &self.lies,
                    stiffening(self.time, !m.seams.is_empty()) >= 1.0,
                    &mut self.touches,
                );
                self.gathered.clone_from(&self.x);
            }
            self.substep(h);
            self.time += h;
        }
        if !self.x.iter().all(|p| p.is_finite()) {
            self.x.clone_from(&self.start);
            return Err(StepError::Diverged);
        }
        self.stats = StepStats::measure(
            &self.x,
            &self.start,
            frame_dt,
            &self.model.seams,
            &self.model.closures,
        );
        Ok(())
    }

    fn positions(&self) -> &[Vec3] {
        &self.x
    }

    fn time(&self) -> f32 {
        self.time
    }

    fn stats(&self) -> StepStats {
        self.stats
    }

    fn continue_at(&mut self, t: f32) {
        self.time = t.max(0.0);
        self.untangling.restart(self.time);
    }

    fn untangle(&mut self) {
        self.untangling.restart(self.time);
    }

    fn crossings(&self) -> usize {
        self.untangling.crossings()
    }

    fn untangling(&self) -> bool {
        self.untangling.active(self.time)
    }

    fn grab(&mut self, index: usize) {
        if let Some((target, particles)) = grabbed(&self.x, &self.model.inv_mass, index) {
            self.grab = Some(Grab { particles, target });
        }
    }

    fn move_grab(&mut self, target: Vec3) {
        if let Some(g) = &mut self.grab {
            g.target = target;
        }
    }

    fn release(&mut self) {
        self.grab = None;
    }
}

/// One XPBD update of a scalar constraint `c` with gradients `grads` on
/// particles `idx`; `alpha_tilde` = compliance / h².
fn project(x: &mut [Vec3], w: &[f32], idx: &[usize], grads: &[Vec3], c: f32, alpha_tilde: f32) {
    let denom: f32 = idx
        .iter()
        .zip(grads)
        .map(|(i, g)| w[*i] * g.length_squared())
        .sum::<f32>()
        + alpha_tilde;
    if denom <= 1e-12 || !c.is_finite() {
        return;
    }
    let dl = -c / denom;
    for (i, g) in idx.iter().zip(grads) {
        x[*i] += *g * (dl * w[*i]);
    }
}

/// A closure between particles `a` and `b`: XPBD on the distance
/// `|x_b − x_a| = target` (Macklin et al. 2016), the target shrinking to
/// zero at the closing speed from where the pair was at the substep's
/// start (`prev`).
fn close(x: &mut [Vec3], prev: &[Vec3], w: &[f32], [a, b]: [usize; 2], h: f32) {
    let (wa, wb) = (w[a], w[b]);
    let target = closure_target(prev[b].distance(prev[a]), h);
    let d = x[b] - x[a];
    let len = d.length();
    let denom = wa + wb + CLOSURE_COMPLIANCE / (h * h);
    if len <= 1e-9 || denom <= 1e-12 {
        return;
    }
    let n = d / len;
    let dl = (len - target) / denom;
    x[a] += n * (dl * wa);
    x[b] -= n * (dl * wb);
}

/// A buttoned band's point held on the other band (docs/physics.md,
/// "Closures"), `q` its point there and `n` that cloth's normal: XPBD
/// on the sliding `(p − q)` across `n`, with [`BAND_COMPLIANCE`] (the
/// bands do not tear apart between the buttons while the seams close),
/// then on `side·(p − q)·n ≥ gap` without compliance (they stay in
/// order), the normal held constant as between garments
/// ([`crate::layers`]). A point already on the wrong side at the
/// substep's start comes back at most at [`RECOVERY_SPEED`].
fn stack(x: &mut [Vec3], prev: &[Vec3], w: &[f32], thickness: &[f32], s: &Stack, h: f32) {
    let p = s.particle as usize;
    let t = s.triangle.map(|v| v as usize);
    let foot = |x: &[Vec3]| -> (Vec3, Vec3) {
        let [a, b, c] = t.map(|v| x[v]);
        let n = (b - a).cross(c - a).normalize_or_zero();
        (a * s.bary[0] + b * s.bary[1] + c * s.bary[2], n)
    };
    let (q, n) = foot(x);
    let wq = t
        .iter()
        .zip(s.bary)
        .map(|(v, b)| b * b * w[*v])
        .sum::<f32>();
    if n == Vec3::ZERO || w[p] + wq <= 1e-12 {
        return;
    }
    let apply = |x: &mut [Vec3], push: Vec3| {
        x[p] += push * w[p];
        for (v, b) in t.iter().zip(s.bary) {
            x[*v] -= push * (b * w[*v]);
        }
    };
    let d = x[p] - q;
    let sliding = d - n * d.dot(n);
    apply(x, -sliding / (w[p] + wq + BAND_COMPLIANCE / (h * h)));

    let (q, n) = foot(x);
    let side = if s.outside { 1.0 } else { -1.0 };
    let sheet = t.iter().map(|v| thickness[*v]).sum::<f32>() / 3.0;
    let gap = (thickness[p] + sheet) / 2.0;
    let mut depth = gap - side * (x[p] - q).dot(n);
    if depth <= 0.0 {
        return;
    }
    let (q0, n0) = foot(prev);
    if side * (prev[p] - q0).dot(n0) < 0.0 {
        depth = depth.min(RECOVERY_SPEED * h);
    }
    apply(x, n * (side * depth / (w[p] + wq)));
}

/// An elastic segment: XPBD on `|x_b − x_a| ≤ target` (it only pulls),
/// with the compliance of a spring of `stiffness / target` N/m.
/// An elastic segment: pulls its ends to `target` apart if they are
/// further, and adds its tension (N) to their `press`.
fn stretch(
    x: &mut [Vec3],
    w: &[f32],
    press: &mut [Vec3],
    link: &ElasticLink,
    target: f32,
    h2: f32,
) {
    let [a, b] = link.v.map(|i| i as usize);
    let d = x[b] - x[a];
    let len = d.length();
    if len <= target || len <= 1e-9 {
        return;
    }
    let n = d / len;
    let tension = n * (link.stiffness * (len - target) / target);
    press[a] += tension;
    press[b] -= tension;
    project(
        x,
        w,
        &[a, b],
        &[-n, n],
        len - target,
        target / link.stiffness / h2,
    );
}

/// A triangle's stretch and shear constraints. Past its yield the rest
/// lengths of a plastic fabric drift towards the current ones first
/// (`yields`: not while the garment is sewn).
fn membrane(x: &mut [Vec3], w: &[f32], m: &mut Membrane, h: f32, yields: bool) {
    let h2 = h * h;
    let [i0, i1, i2] = m.v.map(|i| i as usize);
    let idx = [i0, i1, i2];
    let deform = |x: &[Vec3], c: Vec2| (x[i1] - x[i0]) * c.x + (x[i2] - x[i0]) * c.y;
    for (k, (coef, alpha)) in [(m.cu, m.alpha_u), (m.cv, m.alpha_v)]
        .into_iter()
        .enumerate()
    {
        // The coefficients give the stretch against the rest length.
        let scale = |m: &Membrane| {
            if k == 0 {
                m.rest_scale.x
            } else {
                m.rest_scale.y
            }
        };
        let coef = coef / scale(m);
        let f = deform(x, coef);
        let len = f.length();
        if len > 1e-9 && !(len < 1.0 && m.buckles) {
            let n = f / len;
            let (g1, g2) = (n * coef.x, n * coef.y);
            let alpha = hardened(alpha, m.hardening, len - 1.0);
            project(x, w, &idx, &[-(g1 + g2), g1, g2], len - 1.0, alpha / h2);
        }
        if yields && m.flow_rate > 0.0 {
            // Plastic flow, from the strain left after the projection: what
            // contacts force on the cloth against its stiffness is not a
            // load it yields to.
            let strain = deform(x, coef).length() - 1.0;
            let grown = scale(m) * stretch_flow(strain, m.yield_strain, m.flow_rate, h);
            if k == 0 {
                m.rest_scale.x = grown;
            } else {
                m.rest_scale.y = grown;
            }
        }
    }
    let (fu, fv) = (deform(x, m.cu), deform(x, m.cv));
    let g1 = fv * m.cu.x + fu * m.cv.x;
    let g2 = fv * m.cu.y + fu * m.cv.y;
    project(
        x,
        w,
        &idx,
        &[-(g1 + g2), g1, g2],
        fu.dot(fv),
        m.alpha_s / h2,
    );
}

/// A hinge's dihedral constraint towards its rest angle, which follows
/// the cloth past `yield_bend` (crease memory).
fn bend(x: &mut [Vec3], w: &[f32], hinge: &mut Hinge, alpha: f32, h: f32, yields: bool) {
    let idx = hinge.v.map(|i| i as usize);
    let Some((theta, grads)) = dihedral(idx.map(|i| x[i])) else {
        return;
    };
    let mut diff = wrapped(theta - hinge.rest_angle);
    if yields && hinge.flow_rate > 0.0 {
        hinge.rest_angle += bend_flow(diff, hinge.yield_bend, hinge.flow_rate, h);
        diff = wrapped(theta - hinge.rest_angle);
    }
    project(x, w, &idx, &grads, diff, alpha / (h * h));
}

#[cfg(test)]
mod tests {
    #![allow(clippy::unwrap_used)]
    use super::*;

    /// A right triangle of rest legs 1 m along the warp and the weft, its
    /// weft leg stretched by `stretch`.
    fn stretched(stretch: f32, flow_rate: f32) -> (Vec<Vec3>, Membrane) {
        let x = vec![Vec3::ZERO, Vec3::X, Vec3::new(0.0, 1.0 + stretch, 0.0)];
        let m = Membrane {
            v: [0, 1, 2],
            cu: Vec2::new(1.0, 0.0),
            cv: Vec2::new(0.0, 1.0),
            alpha_u: 1e-3,
            alpha_v: 1e-3,
            alpha_s: 1e-3,
            buckles: false,
            hardening: 0.0,
            yield_strain: 0.08,
            flow_rate,
            rest_scale: Vec2::ONE,
        };
        (x, m)
    }

    /// Held at a stretch past its yield, the rest length of a plastic
    /// cloth drifts to where the strain is the yield, per second whatever
    /// the substeps; an elastic cloth keeps its rest length.
    #[test]
    fn the_rest_length_drifts_past_the_yield() {
        for substep in [1.0 / 600.0, 1.0 / 1800.0, 1.0 / 5400.0] {
            let (x, mut m) = stretched(0.2, 1.0);
            // Held in place: no mass, only the drift.
            let held = vec![0.0; 3];
            let mut x = x;
            for _ in 0..(3.0 / substep) as usize {
                membrane(&mut x, &held, &mut m, substep, true);
            }
            assert!(
                (m.rest_scale.y - 1.2 / 1.08).abs() < 0.01,
                "h = {substep}: {}",
                m.rest_scale
            );
            // The warp was not stretched.
            assert_eq!(m.rest_scale.x, 1.0);
        }
        let (mut x, mut m) = stretched(0.2, 0.0);
        for _ in 0..1800 {
            membrane(&mut x, &[0.0; 3], &mut m, 1.0 / 600.0, true);
        }
        assert_eq!(m.rest_scale, Vec2::ONE);
        // Nor while the garment is sewn.
        let (mut x, mut m) = stretched(0.2, 1.0);
        membrane(&mut x, &[0.0; 3], &mut m, 1.0 / 600.0, false);
        assert_eq!(m.rest_scale, Vec2::ONE);
    }

    /// Below its yield nothing flows: the cloth hanging under its own
    /// weight does not creep.
    #[test]
    fn nothing_drifts_below_the_yield() {
        let (mut x, mut m) = stretched(0.05, 1.0);
        for _ in 0..1800 {
            membrane(&mut x, &[0.0; 3], &mut m, 1.0 / 600.0, true);
        }
        assert_eq!(m.rest_scale, Vec2::ONE);
    }

    /// The rest angle of a hinge folded past its yield follows the cloth
    /// to the yield from it (crease memory).
    #[test]
    fn a_fold_sets_past_its_yield() {
        let fold = |angle: f32, rate: f32| {
            // Two triangles hinged on the x axis, folded by `angle`.
            let mut x = vec![
                Vec3::new(0.0, 1.0, 0.0),
                Vec3::new(0.0, -angle.cos(), angle.sin()),
                Vec3::new(-1.0, 0.0, 0.0),
                Vec3::new(1.0, 0.0, 0.0),
            ];
            let mut hinge = Hinge {
                v: [0, 1, 2, 3],
                alpha: 1.0,
                alpha_sewing: 1.0,
                yield_bend: 0.3,
                flow_rate: rate,
                rest_angle: 0.0,
            };
            let theta = dihedral([x[0], x[1], x[2], x[3]]).unwrap().0;
            for _ in 0..10800 {
                bend(&mut x, &[0.0; 4], &mut hinge, 1.0, 1.0 / 1800.0, true);
            }
            (theta, hinge.rest_angle)
        };
        let (theta, rest) = fold(1.0, 1.0);
        assert!(theta.abs() > 0.5, "folded by {theta}");
        assert!(
            (rest - (theta - 0.3 * theta.signum())).abs() < 0.02,
            "rest angle {rest} for a fold of {theta}"
        );
        assert_eq!(fold(1.0, 0.0).1, 0.0);
        // A gentle bend under the yield is not remembered.
        assert_eq!(fold(0.2, 1.0).1, 0.0);
    }

    #[test]
    fn hardening_stiffens_tension_only() {
        assert_eq!(hardened(2.0, 0.0, 0.7), 2.0);
        assert_eq!(hardened(2.0, 8.0, -0.5), 2.0);
        assert!((hardened(2.0, 8.0, 0.5) - 2.0 / 3.0).abs() < 1e-6);
    }
}
