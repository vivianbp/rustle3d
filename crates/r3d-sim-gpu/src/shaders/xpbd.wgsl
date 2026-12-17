// XPBD with small steps on the GPU (Macklin et al. 2016, 2019): the same
// constraints as the CPU backend (r3d-sim's `cpu.rs`, docs/physics.md §3),
// one kernel per step of a substep. Constraints of a kind are split into
// colours (no two in a colour share a particle), so each colour is one
// parallel dispatch of a Gauss–Seidel sweep. Contacts with the body, edge
// contacts and self-collision are per particle and gather what they need,
// so no two invocations write the same particle.
//
// Prepended by the Rust side: SKIN, NEAR, BAND, BRICK, MAX_NEIGHBOURS,
// ITERATIONS, ON_SKIN, CLOSURE_COMPLIANCE, CLOSING_SPEED, BAND_COMPLIANCE,
// MAX_TOUCHES,
// LAYER_SKIN, OVERHANG, RECOVER, RECOVERY_SPEED, SETTLING_DAMPING,
// SETTLING_SPEED, OPEN_SEAM, BORDER,
// MARGIN, FIXED, LAYER_RELAXATION, TURNED.

struct Step {
    // xyz: gravity (m/s²), w: substep h (s).
    gravity_h: vec4f,
    // x: seam compliance / h², y: grab compliance / h², z: 1 / h², w: the
    // substep's index in the frame.
    params: vec4f,
    // xyz: where the grab pulls its particle.
    grab_target: vec4f,
    // x: how far the elastics have gathered (0–1), y: the stuffing's
    // pressure (Pa), z: how stiff the cloth still is for sewing (0–1), w:
    // 1 when cloth may yield (r3d-sim `yielding`).
    sewing: vec4f,
    // The rigid motion taken off the velocities (r3d-sim `Drift`, zero
    // but at a weightless frame's first substep): velocity, spin, centre.
    drift_velocity: vec4f,
    drift_spin: vec4f,
    drift_centre: vec4f,
}

struct Range {
    start: u32,
    count: u32,
    _pad0: u32,
    _pad1: u32,
}

struct Scene {
    // xyz: SDF origin (m), w: node spacing (m).
    sdf_origin: vec4f,
    // xyz: bricks along x, y, z; w: 1 if there is a body.
    sdf_dims: vec4u,
    // x: self-collision radius (m), y: candidate reach (m), also the
    // size of the particles' hash cells, z: 1 to collide with the ground.
    contact: vec4f,
    // x: particles, y: hash table size (power of two), z: grabbed
    // particles, w: probes of the triangles (r3d-sim `Probe`).
    counts: vec4u,
    // x: where the nodes' vertices start in `sdf_values`, y: bones of a
    // moving body (0: the body stands still), z: where the skin starts.
    body: vec4u,
    // x: how far the nearest probe of a triangle of another garment a
    // particle may touch can be (m), also the size of the triangles' hash
    // cells; y: the cloth's triangles (before the seams' bridges), z: all
    // of them (exact as floats).
    layers: vec4f,
}

// A triangle for contacts between garments: corners, then its garment
// (low 16 bits) and free edges (bits 16..24: bit k the edge opposite
// corner k, BORDER a corner on a free edge); for a seam's bridge, the
// cloth triangle it continues (NONE for the cloth's own).
struct LayerTri {
    v: vec4u,
    bridged: u32,
    // 1 if the stuffing pushes it (r3d-sim `Model::inflated`).
    inflated: u32,
    _pad1: u32,
    _pad2: u32,
}

struct Membrane {
    v: vec4u,
    // cu.xy, cv.xy
    coef: vec4f,
    // warp, weft, shear compliances (m/N); w: 1 along an elastic (buckles)
    alpha: vec4f,
    // x: strain hardening, y: yield strain, z: flow rate (1/s)
    plastic: vec4f,
}

struct Hinge {
    v: vec4u,
    // x: compliance, y: compliance while sewn, z: yield angle (rad),
    // w: flow rate (1/s) (r3d-sim `Hinge`).
    alpha: vec4f,
}

@group(0) @binding(0) var<uniform> step: Step;
@group(0) @binding(1) var<uniform> range: Range;
@group(0) @binding(2) var<uniform> scene: Scene;

@group(1) @binding(0) var<storage, read_write> x: array<vec4f>;
@group(1) @binding(1) var<storage, read_write> prev: array<vec4f>;
@group(1) @binding(2) var<storage, read_write> vel: array<vec4f>;
// Per particle: inverse mass, thickness, friction, damping.
@group(1) @binding(3) var<storage, read> pdata: array<vec4f>;
@group(1) @binding(4) var<storage, read> membranes: array<Membrane>;
@group(1) @binding(5) var<storage, read> hinges: array<Hinge>;
@group(1) @binding(6) var<storage, read> seams: array<vec2u>;
@group(1) @binding(7) var<storage, read_write> near: array<u32>;
// Per particle: xyz a correction; w a count or a mask (see the kernels).
@group(1) @binding(8) var<storage, read_write> delta: array<vec4f>;
// Compressed rows: row i is csr[csr[i]] .. csr[csr[i + 1]].
@group(1) @binding(9) var<storage, read> edge_csr: array<u32>;
@group(1) @binding(10) var<storage, read> sewn_csr: array<u32>;
@group(1) @binding(11) var<storage, read> excluded_csr: array<u32>;
@group(1) @binding(12) var<storage, read> sdf_slots: array<u32>;
// The field's values; then (from scene.body.x) per value the vertex nearest
// to the closest surface point (u32::MAX: none); then (from scene.body.z)
// per vertex its skin: four bone indices in one word, four weights (u32
// words as f32 bit patterns).
@group(1) @binding(13) var<storage, read> sdf_values: array<f32>;
// xyz: offset from the target, w: particle index (exact as a float).
@group(1) @binding(14) var<storage, read> grab: array<vec4f>;
// A spatial hash: the particles' for the hash_ kernels, the triangles' for
// the tri_ ones and `layer_find` (bound to buffers of its own).
@group(1) @binding(15) var<storage, read_write> cell_count: array<atomic<u32>>;
@group(1) @binding(16) var<storage, read_write> cell_start: array<u32>;
@group(1) @binding(17) var<storage, read_write> sorted: array<u32>;
@group(1) @binding(18) var<storage, read_write> neighbours: array<u32>;
@group(1) @binding(19) var<storage, read_write> neighbour_count: array<u32>;
// Per particle: how many candidates it overlaps this substep.
@group(1) @binding(20) var<storage, read_write> contacts: array<u32>;
// Per bone, the box (rest pose) of the nodes whose vertex it leads: low,
// high. Then per substep and bone, three rigid motions (rotation
// quaternion, then translation): the bone's at the substep's end, its
// inverse, and the bone's at the substep's start.
@group(1) @binding(21) var<storage, read> body: array<vec4f>;
@group(1) @binding(22) var<storage, read> closures: array<vec2u>;
// Per particle, its garment (numbered from the body out); NONE if it is
// in no triangle.
@group(1) @binding(23) var<storage, read> garment: array<u32>;
// Compressed rows: per particle, the triangles it is a corner of.
@group(1) @binding(24) var<storage, read> incident_csr: array<u32>;
@group(1) @binding(25) var<storage, read> triangles: array<LayerTri>;
// Per particle, a row of 1 + MAX_TOUCHES: how many triangles of other
// garments it may touch, then those triangles; after the rows, a flag
// (gather the candidates again), then per triangle how it lies (see
// `layer_lie`).
@group(1) @binding(26) var<storage, read_write> touches: array<u32>;
// Per particle, the sum of its pushes from contacts between garments
// (xyz, in units of FIXED m) and their count.
@group(1) @binding(27) var<storage, read_write> layer_delta: array<atomic<i32>>;
// Where each particle was when the candidates were gathered.
@group(1) @binding(28) var<storage, read_write> gathered: array<vec4f>;
// Elastic segments (r3d-sim `ElasticLink`).
struct Elastic {
    v: vec2u,
    // Length on the pattern, relaxed length (m), 1 / stiffness (1/N).
    full: f32,
    rest: f32,
    inv_stiffness: f32,
    _pad0: f32,
    _pad1: f32,
    _pad2: f32,
}
@group(1) @binding(29) var<storage, read> elastics: array<Elastic>;
// Per particle, read and cleared by `collide`: the elastics' pull on it
// this substep (N; r3d-sim `CpuSolver::press`) and what friction adds to
// its own motion to hold it as one with the particle it is sewn to
// (`share`; r3d-sim `CpuSolver::slide`).
struct Press {
    pull: vec4f,
    slide: vec4f,
}
@group(1) @binding(30) var<storage, read_write> press: array<Press>;
// Per particle: the particle it is sewn to, or UNSEWN (r3d-sim
// `Model::partner`).
@group(1) @binding(31) var<storage, read> partner: array<u32>;
// Untangling (r3d-sim's `untangle.rs`), written at each frame while the
// cloth is untangled, without rows otherwise. Compressed rows: per
// particle, the particles across a crossing it does not repel (sorted);
// and the triangles it goes back through, four words each: three corners
// and the side (+1 or -1, f32 bits).
@group(1) @binding(32) var<storage, read> loose: array<u32>;
@group(1) @binding(33) var<storage, read> fixes: array<u32>;
// Buttoned bands (r3d-sim `Stack`): v the particle then the triangle's
// corners, w the point's weights in it then the side (+1 outside).
struct Stack {
    v: vec4u,
    w: vec4f,
}
@group(1) @binding(34) var<storage, read> stacks: array<Stack>;
// A point a triangle is found by (r3d-sim `Probe`).
struct Probe {
    weights: vec3f,
    triangle: u32,
}
@group(1) @binding(36) var<storage, read> probes: array<Probe>;
// Welded groups (r3d-sim `weld`; Rust `weld_words`): per particle the
// inverse mass the cloth's constraints use (f32 bits), then compressed rows
// (offsets from scene.counts.x) of each group's other particles.
@group(1) @binding(35) var<storage, read> welds: array<u32>;
// Plasticity's state: per membrane the factors its warp and weft rest
// lengths have grown by (1: none); per hinge its rest angle (rad).
@group(1) @binding(40) var<storage, read_write> membrane_rest: array<vec2f>;
@group(1) @binding(41) var<storage, read_write> hinge_rest: array<f32>;

fn joined_w(i: u32) -> f32 {
    return bitcast<f32>(welds[i]);
}
const UNSEWN: u32 = 0xffffffffu;

const WG: u32 = 64u;

fn finite(v: f32) -> bool {
    return v == v && abs(v) < 1e30;
}

// ---------------------------------------------------------------------------
// Prediction and velocities

@compute @workgroup_size(WG)
fn predict(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x {
        return;
    }
    let p = x[i];
    prev[i] = p;
    if pdata[i].x > 0.0 {
        let h = step.gravity_h.w;
        let rigid = step.drift_velocity.xyz + cross(step.drift_spin.xyz, p.xyz - step.drift_centre.xyz);
        let v = vel[i].xyz - rigid + step.gravity_h.xyz * h;
        vel[i] = vec4f(v, 0.0);
        x[i] = vec4f(p.xyz + v * h, 0.0);
    }
}

// The stuffing's push (r3d-sim `stuffing`): the pressure on each
// inflated triangle the particle is a corner of, along its area-weighted
// normal, a third to each corner; it changes the velocity before
// `predict`. Reads positions only, so particles do not race.
@compute @workgroup_size(WG)
fn inflate(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x || pdata[i].x <= 0.0 {
        return;
    }
    let cloth = u32(scene.layers.y);
    var push = vec3f(0.0);
    for (var k = incident_csr[i]; k < incident_csr[i + 1u]; k++) {
        let t = incident_csr[k];
        if t >= cloth || triangles[t].inflated == 0u {
            continue;
        }
        let v = triangles[t].v;
        let a = x[v.x].xyz;
        push += cross(x[v.y].xyz - a, x[v.z].xyz - a);
    }
    let h = step.gravity_h.w;
    let dv = push * (step.sewing.y / 6.0) * pdata[i].x * h;
    vel[i] = vec4f(vel[i].xyz + dv, 0.0);
}

@compute @workgroup_size(WG)
fn velocity(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x {
        return;
    }
    let h = step.gravity_h.w;
    let v = (x[i].xyz - prev[i].xyz) / h;
    // r3d-sim's `solver::damped`.
    let settling = SETTLING_DAMPING * max(1.0 - length(v) / SETTLING_SPEED, 0.0);
    vel[i] = vec4f(v * max(1.0 - (pdata[i].w + settling) * h, 0.0), 0.0);
}

// ---------------------------------------------------------------------------
// Welded groups (r3d-sim `Welds::fold` and `Welds::spread`): one invocation
// per group's particle writes the whole group, so none race

@compute @workgroup_size(WG)
fn weld_fold(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    let n = scene.counts.x;
    if i >= n {
        return;
    }
    let first = welds[n + i] + n;
    let end = welds[n + i + 1u] + n;
    if first >= end {
        return;
    }
    var mass = 1.0 / pdata[i].x;
    var sum = x[i].xyz * mass;
    for (var k = first; k < end; k++) {
        let o = welds[k];
        let m = 1.0 / pdata[o].x;
        sum += x[o].xyz * m;
        mass += m;
    }
    let centre = vec4f(sum / mass, 0.0);
    x[i] = centre;
    for (var k = first; k < end; k++) {
        x[welds[k]] = centre;
    }
}

@compute @workgroup_size(WG)
fn weld_spread(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    let n = scene.counts.x;
    if i >= n {
        return;
    }
    let p = x[i];
    for (var k = welds[n + i] + n; k < welds[n + i + 1u] + n; k++) {
        x[welds[k]] = p;
    }
}

// ---------------------------------------------------------------------------
// Membranes (Strain Based Dynamics, Müller et al. 2014)

// One XPBD update on three particles; returns the multiplier step (0 if
// the constraint is degenerate).
fn dlambda3(c: f32, g: array<vec3f, 3>, w: vec3f, alpha_tilde: f32) -> f32 {
    let denom = w.x * dot(g[0], g[0]) + w.y * dot(g[1], g[1]) + w.z * dot(g[2], g[2]) + alpha_tilde;
    if denom <= 1e-12 || !finite(c) {
        return 0.0;
    }
    return -c / denom;
}

@compute @workgroup_size(WG)
fn membrane(@builtin(global_invocation_id) id: vec3u) {
    if id.x >= range.count {
        return;
    }
    let slot = range.start + id.x;
    let m = membranes[slot];
    let w = vec3f(joined_w(m.v.x), joined_w(m.v.y), joined_w(m.v.z));
    var p0 = x[m.v.x].xyz;
    var p1 = x[m.v.y].xyz;
    var p2 = x[m.v.z].xyz;
    let cu = m.coef.xy;
    let cv = m.coef.zw;
    let h = step.gravity_h.w;
    let inv_h2 = step.params.z;
    var scale = membrane_rest[slot];
    let flows = step.sewing.w > 0.5 && m.plastic.z > 0.0;
    let plastic = m.plastic.z > 0.0;
    // Stretch along the warp, then the weft, against the rest lengths.
    // (Cloth that is neither plastic nor hardening takes the plain path:
    // the same operations as before these existed.)
    for (var k = 0u; k < 2u; k++) {
        var s = select(scale.x, scale.y, k == 1u);
        var coef = select(cu, cv, k == 1u);
        if plastic {
            coef = coef / s;
        }
        var alpha = select(m.alpha.x, m.alpha.y, k == 1u) * inv_h2;
        let f = (p1 - p0) * coef.x + (p2 - p0) * coef.y;
        let len = length(f);
        if m.plastic.x > 0.0 {
            let tension = max(len - 1.0, 0.0);
            alpha = alpha / (1.0 + m.plastic.x * tension * tension);
        }
        // Along an elastic the cloth resists stretching only (it gathers).
        let buckled = m.alpha.w > 0.5 && len < 1.0;
        if len > 1e-9 && !buckled {
            let n = f / len;
            let g1 = n * coef.x;
            let g2 = n * coef.y;
            let g = array<vec3f, 3>(-(g1 + g2), g1, g2);
            let dl = dlambda3(len - 1.0, g, w, alpha);
            p0 += g[0] * (dl * w.x);
            p1 += g[1] * (dl * w.y);
            p2 += g[2] * (dl * w.z);
        }
        if flows {
            // Plastic flow, from the strain left after the projection
            // (r3d-sim `stretch_flow`).
            let left = length((p1 - p0) * coef.x + (p2 - p0) * coef.y) - 1.0;
            s = s * (1.0 + m.plastic.z * h * max(left - m.plastic.y, 0.0));
            if k == 0u {
                scale.x = s;
            } else {
                scale.y = s;
            }
        }
    }
    if flows {
        membrane_rest[slot] = scale;
    }
    // Shear.
    let fu = (p1 - p0) * cu.x + (p2 - p0) * cu.y;
    let fv = (p1 - p0) * cv.x + (p2 - p0) * cv.y;
    let g1 = fv * cu.x + fu * cv.x;
    let g2 = fv * cu.y + fu * cv.y;
    let g = array<vec3f, 3>(-(g1 + g2), g1, g2);
    let dl = dlambda3(dot(fu, fv), g, w, m.alpha.z * inv_h2);
    p0 += g[0] * (dl * w.x);
    p1 += g[1] * (dl * w.y);
    p2 += g[2] * (dl * w.z);
    x[m.v.x] = vec4f(p0, 0.0);
    x[m.v.y] = vec4f(p1, 0.0);
    x[m.v.z] = vec4f(p2, 0.0);
}

// ---------------------------------------------------------------------------
// Bending: dihedral angle, gradients from Bridson et al. 2003

fn wrap_angle(a: f32) -> f32 {
    const PI = 3.14159265;
    if a > PI {
        return a - 2.0 * PI;
    }
    if a < -PI {
        return a + 2.0 * PI;
    }
    return a;
}

@compute @workgroup_size(WG)
fn hinge(@builtin(global_invocation_id) id: vec3u) {
    if id.x >= range.count {
        return;
    }
    let slot = range.start + id.x;
    let hg = hinges[slot];
    let p0 = x[hg.v.x].xyz;
    let p1 = x[hg.v.y].xyz;
    let p2 = x[hg.v.z].xyz;
    let p3 = x[hg.v.w].xyz;
    let n1 = cross(p2 - p0, p3 - p0);
    let n2 = cross(p3 - p1, p2 - p1);
    let e = p3 - p2;
    let l1 = dot(n1, n1);
    let l2 = dot(n2, n2);
    let le = length(e);
    if l1 < 1e-20 || l2 < 1e-20 || le < 1e-10 {
        return;
    }
    let m1 = n1 / sqrt(l1);
    let m2 = n2 / sqrt(l2);
    let theta = atan2(dot(cross(m2, m1), e / le), dot(m1, m2));
    var diff = theta;
    if hg.alpha.w > 0.0 {
        var rest = hinge_rest[slot];
        diff = wrap_angle(theta - rest);
        if step.sewing.w > 0.5 {
            // Crease memory: the rest angle follows the cloth past the
            // yield (r3d-sim `bend_flow`).
            let excess = max(abs(diff) - hg.alpha.z, 0.0);
            rest = rest + hg.alpha.w * step.gravity_h.w * excess * sign(diff);
            hinge_rest[slot] = rest;
            diff = wrap_angle(theta - rest);
        }
    }
    let q1 = n1 / l1;
    let q2 = n2 / l2;
    let u0 = q1 * le;
    let u1 = q2 * le;
    let u2 = q1 * (dot(p0 - p3, e) / le) + q2 * (dot(p1 - p3, e) / le);
    let u3 = -q1 * (dot(p0 - p2, e) / le) - q2 * (dot(p1 - p2, e) / le);
    let w = vec4f(joined_w(hg.v.x), joined_w(hg.v.y), joined_w(hg.v.z), joined_w(hg.v.w));
    // Stiffness from the sewing one to the hinge's own (r3d-sim
    // `hinge_compliance`).
    let k = 1.0 / hg.alpha.x;
    let alpha = 1.0 / (k + (1.0 / hg.alpha.y - k) * step.sewing.z);
    let denom = w.x * dot(u0, u0) + w.y * dot(u1, u1) + w.z * dot(u2, u2) + w.w * dot(u3, u3)
        + alpha * step.params.z;
    if denom <= 1e-12 || !finite(theta) {
        return;
    }
    let dl = -diff / denom;
    x[hg.v.x] = vec4f(p0 + u0 * (dl * w.x), 0.0);
    x[hg.v.y] = vec4f(p1 + u1 * (dl * w.y), 0.0);
    x[hg.v.z] = vec4f(p2 + u2 * (dl * w.z), 0.0);
    x[hg.v.w] = vec4f(p3 + u3 * (dl * w.w), 0.0);
}

// ---------------------------------------------------------------------------
// Seams: zero-length distances

@compute @workgroup_size(WG)
fn seam(@builtin(global_invocation_id) id: vec3u) {
    if id.x >= range.count {
        return;
    }
    let s = seams[range.start + id.x];
    let pa = x[s.x].xyz;
    let pb = x[s.y].xyz;
    let d = pb - pa;
    let len = length(d);
    let wa = joined_w(s.x);
    let wb = joined_w(s.y);
    let denom = wa + wb + step.params.x;
    if len <= 1e-9 || denom <= 1e-12 {
        return;
    }
    let n = d / len;
    let dl = -len / denom;
    x[s.x] = vec4f(pa - n * (dl * wa), 0.0);
    x[s.y] = vec4f(pb + n * (dl * wb), 0.0);
}

// ---------------------------------------------------------------------------
// Closures (buttons, zippers): stiff distances whose target shrinks to
// zero at CLOSING_SPEED from the gap at the substep's start (r3d-sim
// `solver::closure_target`)

@compute @workgroup_size(WG)
fn closure(@builtin(global_invocation_id) id: vec3u) {
    if id.x >= range.count {
        return;
    }
    let s = closures[range.start + id.x];
    let pa = x[s.x].xyz;
    let pb = x[s.y].xyz;
    let d = pb - pa;
    let len = length(d);
    let wa = joined_w(s.x);
    let wb = joined_w(s.y);
    let denom = wa + wb + CLOSURE_COMPLIANCE * step.params.z;
    if len <= 1e-9 || denom <= 1e-12 {
        return;
    }
    let goal = max(distance(prev[s.x].xyz, prev[s.y].xyz) - CLOSING_SPEED * step.gravity_h.w, 0.0);
    let n = d / len;
    let dl = (len - goal) / denom;
    x[s.x] = vec4f(pa + n * (dl * wa), 0.0);
    x[s.y] = vec4f(pb - n * (dl * wb), 0.0);
}

// ---------------------------------------------------------------------------
// Buttoned bands (r3d-sim `cpu.rs` `stack`): a band's point held over its
// point on the other band (sliding across the cloth, BAND_COMPLIANCE),
// then kept on its side of it, back at RECOVERY_SPEED if it was already
// through at the substep's start

fn stack_foot(c: array<vec3f, 3>, w: vec4f) -> vec3f {
    return c[0] * w.x + c[1] * w.y + c[2] * w.z;
}

@compute @workgroup_size(WG)
fn stack(@builtin(global_invocation_id) id: vec3u) {
    if id.x >= range.count {
        return;
    }
    let s = stacks[range.start + id.x];
    let wt = s.w;
    let wp = joined_w(s.v.x);
    let wc = vec3f(joined_w(s.v.y), joined_w(s.v.z), joined_w(s.v.w));
    let wq = dot(wt.xyz * wt.xyz, wc);
    var c = array<vec3f, 3>(x[s.v.y].xyz, x[s.v.z].xyz, x[s.v.w].xyz);
    var p = x[s.v.x].xyz;
    let raw = cross(c[1] - c[0], c[2] - c[0]);
    if dot(raw, raw) < 1e-24 || wp + wq <= 1e-12 {
        return;
    }
    var n = normalize(raw);
    // Across the cloth.
    let d = p - stack_foot(c, wt);
    var push = -(d - n * dot(d, n)) / (wp + wq + BAND_COMPLIANCE * step.params.z);
    p += push * wp;
    c[0] -= push * (wt.x * wc.x);
    c[1] -= push * (wt.y * wc.y);
    c[2] -= push * (wt.z * wc.z);
    // On its side.
    let moved = cross(c[1] - c[0], c[2] - c[0]);
    if dot(moved, moved) >= 1e-24 {
        n = normalize(moved);
        let sheet = (pdata[s.v.y].y + pdata[s.v.z].y + pdata[s.v.w].y) / 3.0;
        let gap = (pdata[s.v.x].y + sheet) / 2.0;
        var depth = gap - wt.w * dot(p - stack_foot(c, wt), n);
        if depth > 0.0 {
            let c0 = array<vec3f, 3>(prev[s.v.y].xyz, prev[s.v.z].xyz, prev[s.v.w].xyz);
            let n0 = cross(c0[1] - c0[0], c0[2] - c0[0]);
            if wt.w * dot(prev[s.v.x].xyz - stack_foot(c0, wt), n0) < 0.0 {
                depth = min(depth, RECOVERY_SPEED * step.gravity_h.w);
            }
            push = n * (wt.w * depth / (wp + wq));
            p += push * wp;
            c[0] -= push * (wt.x * wc.x);
            c[1] -= push * (wt.y * wc.y);
            c[2] -= push * (wt.z * wc.z);
        }
    }
    x[s.v.x] = vec4f(p, 0.0);
    x[s.v.y] = vec4f(c[0], 0.0);
    x[s.v.z] = vec4f(c[1], 0.0);
    x[s.v.w] = vec4f(c[2], 0.0);
}

// ---------------------------------------------------------------------------
// Elastics: distances that only pull, their target going from the length
// on the pattern to the relaxed length while they gather (r3d-sim
// `solver::elastic_target`), with the compliance goal / stiffness

@compute @workgroup_size(WG)
fn elastic(@builtin(global_invocation_id) id: vec3u) {
    if id.x >= range.count {
        return;
    }
    let e = elastics[range.start + id.x];
    let pa = x[e.v.x].xyz;
    let pb = x[e.v.y].xyz;
    let d = pb - pa;
    let len = length(d);
    let goal = e.full + (e.rest - e.full) * step.sewing.x;
    if len <= goal || len <= 1e-9 {
        return;
    }
    let wa = joined_w(e.v.x);
    let wb = joined_w(e.v.y);
    let denom = wa + wb + goal * e.inv_stiffness * step.params.z;
    if denom <= 1e-12 {
        return;
    }
    let n = d / len;
    let dl = (len - goal) / denom;
    x[e.v.x] = vec4f(pa + n * (dl * wa), 0.0);
    x[e.v.y] = vec4f(pb - n * (dl * wb), 0.0);
    // Coloured: no other segment of this dispatch touches either end.
    let tension = n * ((len - goal) / (goal * e.inv_stiffness));
    press[e.v.x].pull = vec4f(press[e.v.x].pull.xyz + tension, 0.0);
    press[e.v.y].pull = vec4f(press[e.v.y].pull.xyz - tension, 0.0);
}

// Where an elastic pulls on a seam's end, friction holds the two ends by
// their common motion: half the difference of their motions is added to
// each one's own (r3d-sim `CpuSolver::share_sliding`).
@compute @workgroup_size(WG)
fn share(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x {
        return;
    }
    let j = partner[i];
    var slide = vec3f(0.0);
    if j != UNSEWN && j < scene.counts.x
        && (any(press[i].pull.xyz != vec3f(0.0)) || any(press[j].pull.xyz != vec3f(0.0))) {
        slide = ((x[j].xyz - prev[j].xyz) - (x[i].xyz - prev[i].xyz)) * 0.5;
    }
    press[i].slide = vec4f(slide, 0.0);
}

// ---------------------------------------------------------------------------
// Grab: a soft zero-length pull of each held particle to the target

@compute @workgroup_size(WG)
fn pull(@builtin(global_invocation_id) id: vec3u) {
    if id.x >= scene.counts.z {
        return;
    }
    let g = grab[id.x];
    let i = u32(g.w);
    let w = pdata[i].x;
    let p = x[i].xyz;
    x[i] = vec4f(p + (step.grab_target.xyz + g.xyz - p) * (w / (w + step.params.y)), 0.0);
}

// ---------------------------------------------------------------------------
// The body's signed distance field (r3d-sim `collide::StaticMesh`)

fn sdf_node(c: vec3u) -> f32 {
    let b = c / BRICK;
    let dims = scene.sdf_dims.xyz;
    if any(b >= dims) {
        return BAND;
    }
    let slot = sdf_slots[(b.z * dims.y + b.y) * dims.x + b.x];
    if slot == 0xffffffffu {
        return BAND;
    }
    let l = c % BRICK;
    return sdf_values[slot * BRICK * BRICK * BRICK + (l.z * BRICK + l.y) * BRICK + l.x];
}

// xyz: outward normal, w: signed distance; w = BAND when out of the band.
fn sdf_sample(p: vec3f) -> vec4f {
    let none = vec4f(0.0, 0.0, 0.0, BAND);
    if scene.sdf_dims.w == 0u {
        return none;
    }
    let q = (p - scene.sdf_origin.xyz) / scene.sdf_origin.w;
    if min(q.x, min(q.y, q.z)) < 0.0 || max(q.x, max(q.y, q.z)) > 1e7 {
        return none;
    }
    let c = vec3u(q);
    let f = q - vec3f(c);
    let c000 = sdf_node(c);
    let c100 = sdf_node(c + vec3u(1u, 0u, 0u));
    let c010 = sdf_node(c + vec3u(0u, 1u, 0u));
    let c110 = sdf_node(c + vec3u(1u, 1u, 0u));
    let c001 = sdf_node(c + vec3u(0u, 0u, 1u));
    let c101 = sdf_node(c + vec3u(1u, 0u, 1u));
    let c011 = sdf_node(c + vec3u(0u, 1u, 1u));
    let c111 = sdf_node(c + vec3u(1u, 1u, 1u));
    if min(min(min(c000, c100), min(c010, c110)), min(min(c001, c101), min(c011, c111))) >= BAND {
        return none;
    }
    let x00 = mix(c000, c100, f.x);
    let x10 = mix(c010, c110, f.x);
    let x01 = mix(c001, c101, f.x);
    let x11 = mix(c011, c111, f.x);
    let y0 = mix(x00, x10, f.y);
    let y1 = mix(x01, x11, f.y);
    let distance = mix(y0, y1, f.z);
    let dx = mix(mix(c100 - c000, c110 - c010, f.y), mix(c101 - c001, c111 - c011, f.y), f.z);
    let dy = mix(x10 - x00, x11 - x01, f.z);
    let dz = y1 - y0;
    let g = vec3f(dx, dy, dz);
    let l = length(g);
    if !(l > 1e-12) {
        return none;
    }
    return vec4f(g / l, distance);
}

// The skin weights of the vertex recorded at the node nearest `p`
// (r3d-sim `StaticMesh::skin_at`): four bone indices, eight bits each,
// and their weights.
struct SkinAt {
    found: bool,
    bones: u32,
    w: vec4f,
}

fn skin_at(p: vec3f) -> SkinAt {
    let none = SkinAt(false, 0u, vec4f(0.0));
    let q = round((p - scene.sdf_origin.xyz) / scene.sdf_origin.w);
    if min(q.x, min(q.y, q.z)) < 0.0 || max(q.x, max(q.y, q.z)) > 1e7 {
        return none;
    }
    let c = vec3u(q);
    let b = c / BRICK;
    let dims = scene.sdf_dims.xyz;
    if any(b >= dims) {
        return none;
    }
    let slot = sdf_slots[(b.z * dims.y + b.y) * dims.x + b.x];
    if slot == 0xffffffffu {
        return none;
    }
    let l = c % BRICK;
    let k = slot * BRICK * BRICK * BRICK + (l.z * BRICK + l.y) * BRICK + l.x;
    let v = bitcast<u32>(sdf_values[scene.body.x + k]);
    if v == 0xffffffffu {
        return none;
    }
    let s = scene.body.z + 5u * v;
    let w = vec4f(sdf_values[s + 1u], sdf_values[s + 2u], sdf_values[s + 3u], sdf_values[s + 4u]);
    return SkinAt(true, bitcast<u32>(sdf_values[s]), w);
}

// The bones that lead a vertex (r3d-sim `Skin::leading`), one bit each.
fn leading(s: SkinAt) -> u32 {
    let heaviest = max(max(s.w.x, s.w.y), max(s.w.z, s.w.w));
    var mask = 0u;
    for (var i = 0u; i < 4u; i++) {
        let bone = (s.bones >> (8u * i)) & 0xffu;
        if s.w[i] > 0.0 && s.w[i] >= 0.5 * heaviest && bone < 32u {
            mask |= 1u << bone;
        }
    }
    return mask;
}

fn rotate(q: vec4f, v: vec3f) -> vec3f {
    return v + 2.0 * cross(q.xyz, cross(q.xyz, v) + q.w * v);
}

// Rigid motion `k` of the body buffer applied to `p`.
fn rigid(k: u32, p: vec3f) -> vec3f {
    return rotate(body[k], p) + body[k + 1u].xyz;
}

// A vertex's motion: the dual quaternion blend of its bones' (r3d-geom
// `Rigid::blend`, Kavan et al. 2008), a rotation `r` and a translation
// `t`; `ok` is false when a bone is missing.
struct Blend {
    r: vec4f,
    t: vec3f,
    ok: bool,
}

fn quat_mul(a: vec4f, b: vec4f) -> vec4f {
    return vec4f(a.w * b.xyz + b.w * a.xyz + cross(a.xyz, b.xyz), a.w * b.w - dot(a.xyz, b.xyz));
}

// `which`: 0 for the bones' motions at the substep's end, 4 at its start.
fn blend(s: SkinAt, base: u32, which: u32) -> Blend {
    let none = Blend(vec4f(0.0, 0.0, 0.0, 1.0), vec3f(0.0), false);
    // The heaviest bone's rotation sets the hemisphere.
    var pivot = vec4f(0.0);
    var heaviest = 0.0;
    for (var i = 0u; i < 4u; i++) {
        let bone = (s.bones >> (8u * i)) & 0xffu;
        if s.w[i] > heaviest {
            if bone >= scene.body.y {
                return none;
            }
            heaviest = s.w[i];
            pivot = body[base + bone * 6u + which];
        }
    }
    var real = vec4f(0.0);
    var dual = vec4f(0.0);
    for (var i = 0u; i < 4u; i++) {
        var w = s.w[i];
        if w > 0.0 {
            let bone = (s.bones >> (8u * i)) & 0xffu;
            if bone >= scene.body.y {
                return none;
            }
            let k = base + bone * 6u + which;
            let q = body[k];
            if dot(q, pivot) < 0.0 {
                w = -w;
            }
            real += q * w;
            dual += quat_mul(vec4f(body[k + 1u].xyz, 0.0), q) * (0.5 * w);
        }
    }
    let n = length(real);
    if !(n > 1e-6) {
        return none;
    }
    let r = real / n;
    let d = dual / n;
    let t = 2.0 * (r.w * d.xyz - d.w * r.xyz + cross(r.xyz, d.xyz));
    return Blend(r, t, true);
}

fn apply_blend(m: Blend, q: vec3f) -> vec3f {
    return rotate(m.r, q) + m.t;
}

// The rest point the blend moves to `y`.
fn unblend(m: Blend, y: vec3f) -> vec3f {
    return rotate(vec4f(-m.r.xyz, m.r.w), y - m.t);
}

// The body seen from `p` (r3d-sim `motion::touch`).
struct Touch {
    // xyz: outward normal, w: signed distance; w = BAND when out of the band.
    c: vec4f,
    // How far the body's surface there moved this substep.
    moved: vec3f,
}

fn touch(p: vec3f) -> Touch {
    let parts = scene.body.y;
    if parts == 0u {
        return Touch(sdf_sample(p), vec3f(0.0));
    }
    var best = Touch(vec4f(0.0, 0.0, 0.0, BAND), vec3f(0.0));
    let base = 2u * parts + u32(step.params.w) * parts * 6u;
    for (var part = 0u; part < parts; part++) {
        var q = rigid(base + part * 6u + 2u, p);
        if any(q < body[2u * part].xyz) || any(q > body[2u * part + 1u].xyz) {
            continue;
        }
        let start = skin_at(q);
        if !start.found || (leading(start) & (1u << part)) == 0u {
            continue;
        }
        var solved = true;
        for (var i = 0u; i < ITERATIONS; i++) {
            let s = skin_at(q);
            let m = blend(s, base, 0u);
            if !s.found || !m.ok {
                solved = false;
                break;
            }
            q = unblend(m, p);
        }
        let s = skin_at(q);
        if !solved || !s.found {
            continue;
        }
        let m = blend(s, base, 0u);
        let mb = blend(s, base, 4u);
        if !m.ok || !mb.ok || distance(apply_blend(m, q), p) > ON_SKIN {
            continue;
        }
        let c = sdf_sample(q);
        if c.w >= BAND {
            continue;
        }
        if c.w >= best.c.w {
            continue;
        }
        best = Touch(vec4f(rotate(m.r, c.xyz), c.w), p - apply_blend(mb, q));
    }
    return best;
}

// ---------------------------------------------------------------------------
// Contacts with the body and the ground, with Coulomb friction in
// positions (Macklin et al. 2014, §6.1)

@compute @workgroup_size(WG)
fn collide(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x {
        return;
    }
    near[i] = 0u;
    let pressing = press[i].pull.xyz;
    let slide = press[i].slide.xyz;
    press[i] = Press(vec4f(0.0), vec4f(0.0));
    let d = pdata[i];
    if d.x == 0.0 {
        return;
    }
    var p = x[i].xyz;
    var normal = vec3f(0.0);
    var depth = 0.0;
    var touching = false;
    // How far the surface touched moved this substep: friction acts on
    // the sliding relative to it.
    var carried = vec3f(0.0);
    let distance = d.y + SKIN;
    let t = touch(p);
    let c = t.c;
    if c.w < BAND && c.w < distance + NEAR {
        near[i] = 1u;
        if c.w < distance {
            depth = distance - c.w;
            p += c.xyz * depth;
            normal = c.xyz;
            carried = t.moved;
            touching = true;
            // Pre-stabilisation, as on the CPU: no more speed along the
            // normal than the surface touched has (a moving body only).
            let gained = dot(p - prev[i].xyz, normal);
            let allowed = max(dot(carried, normal), 0.0);
            if scene.body.y > 0u && gained > allowed {
                prev[i] = vec4f(prev[i].xyz + normal * (gained - allowed), 0.0);
            }
        }
    }
    if scene.contact.z > 0.5 && p.y < d.y {
        depth = d.y - p.y;
        p.y = d.y;
        // Pre-stabilisation, as on the CPU: cloth under the floor when the
        // substep began comes up without the speed of the push.
        if p.y > prev[i].y {
            prev[i] = vec4f(prev[i].x, p.y, prev[i].z, 0.0);
        }
        normal = vec3f(0.0, 1.0, 0.0);
        carried = vec3f(0.0);
        touching = true;
    }
    if touching {
        // An elastic's pull into the surface counts as the displacement it
        // would give in a substep (as on the CPU).
        let h = step.gravity_h.w;
        let pressed = max(-dot(pressing, normal), 0.0) * d.x * h * h;
        let moved = p - prev[i].xyz + slide - carried;
        let tangential = moved - normal * dot(moved, normal);
        let sliding = length(tangential);
        if sliding > 0.0 {
            p -= tangential * min(d.z * (depth + pressed) / sliding, 1.0);
        }
    }
    x[i] = vec4f(p, 0.0);
}

// Edges between two particles near the body keep their middle out of it,
// pushing both ends by their inverse masses; a particle's pushes from its
// edges are averaged (constraint averaging, Macklin et al. 2014 §4.2).
@compute @workgroup_size(WG)
fn edges(@builtin(global_invocation_id) id: vec3u) {
    let a = id.x;
    if a >= scene.counts.x {
        return;
    }
    var sum = vec3f(0.0);
    var count = 0u;
    let wa = pdata[a].x;
    if near[a] != 0u && wa > 0.0 {
        let xa = x[a].xyz;
        for (var k = edge_csr[a]; k < edge_csr[a + 1u]; k++) {
            let b = edge_csr[k];
            if near[b] == 0u {
                continue;
            }
            let wb = pdata[b].x;
            let middle = (xa + x[b].xyz) * 0.5;
            let distance = (pdata[a].y + pdata[b].y) * 0.5 + SKIN;
            let c = touch(middle).c;
            if c.w < BAND && c.w < distance {
                sum += c.xyz * (2.0 * (distance - c.w) / (wa + wb) * wa);
                count += 1u;
            }
        }
    }
    delta[a] = vec4f(sum / f32(max(count, 1u)), 0.0);
}

@compute @workgroup_size(WG)
fn apply(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x {
        return;
    }
    x[i] = vec4f(x[i].xyz + delta[i].xyz, 0.0);
}

// ---------------------------------------------------------------------------
// Self-collision (Müller et al. 2014): particle spheres, candidates from a
// spatial hash (Teschner et al. 2003) gathered once per frame.

fn cell_of(p: vec3f, size: f32) -> vec3i {
    return vec3i(floor(p / size));
}

fn hash(c: vec3i) -> u32 {
    let u = bitcast<vec3u>(c);
    return ((u.x * 73856093u) ^ (u.y * 19349663u) ^ (u.z * 83492791u)) & (scene.counts.y - 1u);
}

@compute @workgroup_size(WG)
fn hash_clear(@builtin(global_invocation_id) id: vec3u) {
    if id.x < scene.counts.y {
        atomicStore(&cell_count[id.x], 0u);
    }
}

@compute @workgroup_size(WG)
fn hash_count(@builtin(global_invocation_id) id: vec3u) {
    if id.x < scene.counts.x {
        atomicAdd(&cell_count[hash(cell_of(x[id.x].xyz, scene.contact.y))], 1u);
    }
}

const SCAN: u32 = 256u;
var<workgroup> partial: array<u32, SCAN>;
var<workgroup> scan_wanted: u32;

@compute @workgroup_size(SCAN)
fn hash_scan(@builtin(local_invocation_id) lid: vec3u) {
    scan(lid.x);
}

// Exclusive prefix sum of the cell counts into `cell_start` (one
// workgroup; each thread `t` scans a chunk); the counts become write
// cursors.
fn scan(t: u32) {
    let size = scene.counts.y;
    let chunk = size / SCAN;
    var sum = 0u;
    for (var k = 0u; k < chunk; k++) {
        sum += atomicLoad(&cell_count[t * chunk + k]);
    }
    partial[t] = sum;
    workgroupBarrier();
    // Hillis–Steele inclusive scan of the chunk sums.
    for (var offset = 1u; offset < SCAN; offset *= 2u) {
        var v = partial[t];
        if t >= offset {
            v += partial[t - offset];
        }
        workgroupBarrier();
        partial[t] = v;
        workgroupBarrier();
    }
    var running = partial[t] - sum;
    for (var k = 0u; k < chunk; k++) {
        let c = t * chunk + k;
        let n = atomicLoad(&cell_count[c]);
        cell_start[c] = running;
        atomicStore(&cell_count[c], running);
        running += n;
    }
    if t == SCAN - 1u {
        cell_start[size] = running;
    }
}

@compute @workgroup_size(WG)
fn hash_scatter(@builtin(global_invocation_id) id: vec3u) {
    if id.x < scene.counts.x {
        let slot = atomicAdd(&cell_count[hash(cell_of(x[id.x].xyz, scene.contact.y))], 1u);
        sorted[slot] = id.x;
    }
}

fn is_excluded(i: u32, j: u32) -> bool {
    var lo = excluded_csr[i];
    var hi = excluded_csr[i + 1u];
    while lo < hi {
        let mid = (lo + hi) / 2u;
        let v = excluded_csr[mid];
        if v == j {
            return true;
        }
        if v < j {
            lo = mid + 1u;
        } else {
            hi = mid;
        }
    }
    return false;
}

// The candidates of each particle, sorted by index (deterministic, and
// a cell seen twice through a hash collision adds nothing); past
// MAX_NEIGHBOURS the highest indices are dropped.
@compute @workgroup_size(WG)
fn find_neighbours(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x {
        return;
    }
    let p = x[i].xyz;
    let wi = pdata[i].x;
    let reach2 = scene.contact.y * scene.contact.y;
    let c = cell_of(p, scene.contact.y);
    var list: array<u32, MAX_NEIGHBOURS>;
    var n = 0u;
    for (var dz = -1; dz <= 1; dz++) {
        for (var dy = -1; dy <= 1; dy++) {
            for (var dx = -1; dx <= 1; dx++) {
                let h = hash(c + vec3i(dx, dy, dz));
                for (var k = cell_start[h]; k < cell_start[h + 1u]; k++) {
                    let j = sorted[k];
                    if j == i || wi + pdata[j].x == 0.0 || garment[j] != garment[i] {
                        continue;
                    }
                    let d = x[j].xyz - p;
                    if dot(d, d) > reach2 || is_excluded(i, j) {
                        continue;
                    }
                    // Insert j in order.
                    var at = n;
                    for (var s = 0u; s < n; s++) {
                        if list[s] >= j {
                            at = s;
                            break;
                        }
                    }
                    if (at < n && list[at] == j) || at >= MAX_NEIGHBOURS {
                        continue;
                    }
                    var s = min(n, MAX_NEIGHBOURS - 1u);
                    while s > at {
                        list[s] = list[s - 1u];
                        s--;
                    }
                    list[at] = j;
                    n = min(n + 1u, MAX_NEIGHBOURS);
                }
            }
        }
    }
    for (var s = 0u; s < n; s++) {
        neighbours[i * MAX_NEIGHBOURS + s] = list[s];
    }
    neighbour_count[i] = n;
}

// Inverse mass of i with the particles sewn to it that are within a radius
// (the seam has closed, they move as one); 0 if any is pinned.
fn welded_w(i: u32, r2: f32) -> f32 {
    let wi = pdata[i].x;
    if wi == 0.0 {
        return 0.0;
    }
    var mass = 1.0 / wi;
    let p = x[i].xyz;
    for (var k = sewn_csr[i]; k < sewn_csr[i + 1u]; k++) {
        let j = sewn_csr[k];
        let d = x[j].xyz - p;
        if dot(d, d) <= r2 {
            let wj = pdata[j].x;
            if wj == 0.0 {
                return 0.0;
            }
            mass += 1.0 / wj;
        }
    }
    return 1.0 / mass;
}

// Whether j is in i's row of `loose` (on the other side of a crossing
// being undone).
fn is_loose(i: u32, j: u32) -> bool {
    var lo = loose[i];
    var hi = loose[i + 1u];
    while lo < hi {
        let mid = (lo + hi) / 2u;
        let v = loose[mid];
        if v == j {
            return true;
        }
        if v < j {
            lo = mid + 1u;
        } else {
            hi = mid;
        }
    }
    return false;
}

// Whether i and j overlap and can be pushed apart.
fn overlaps(i: u32, j: u32) -> bool {
    let d = x[i].xyz - x[j].xyz;
    let len = length(d);
    return len < 2.0 * scene.contact.x && len >= 1e-9 && pdata[i].x + pdata[j].x > 0.0
        && !is_loose(i, j);
}

@compute @workgroup_size(WG)
fn self_count(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x {
        return;
    }
    var count = 0u;
    for (var s = 0u; s < neighbour_count[i]; s++) {
        if overlaps(i, neighbours[i * MAX_NEIGHBOURS + s]) {
            count += 1u;
        }
    }
    contacts[i] = count;
}

// Each particle's share of the pushes out of its overlapping candidates.
// A pair is scaled by 1 / the larger contact count of its two particles,
// the same on both sides: averaging each particle by its own count moved
// the two sides of a pair by unequal impulses, and tangled cloth (a sheet
// hanging from a held corner) propelled itself.
// w: the mask of its welded seam partners (bit k: row entry k; up to 24,
// exact as a float).
@compute @workgroup_size(WG)
fn self_gather(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x {
        return;
    }
    let r = scene.contact.x;
    let r2 = r * r;
    let min_d = 2.0 * r;
    let p = x[i].xyz;
    var mask = 0u;
    let first = sewn_csr[i];
    for (var k = first; k < sewn_csr[i + 1u] && k - first < 24u; k++) {
        let d = x[sewn_csr[k]].xyz - p;
        if dot(d, d) <= r2 {
            mask |= 1u << (k - first);
        }
    }
    var sum = vec3f(0.0);
    let ci = contacts[i];
    if ci > 0u {
        let wi = welded_w(i, r2);
        for (var s = 0u; s < neighbour_count[i]; s++) {
            let j = neighbours[i * MAX_NEIGHBOURS + s];
            if !overlaps(i, j) {
                continue;
            }
            let wj = welded_w(j, r2);
            if wi + wj == 0.0 {
                continue;
            }
            let d = p - x[j].xyz;
            let len = length(d);
            sum += d / len * ((min_d - len) * wi / (wi + wj) / f32(max(ci, contacts[j])));
        }
    }
    delta[i] = vec4f(sum, f32(mask));
}

// A particle moves by its own push and those of its welded partners.
@compute @workgroup_size(WG)
fn self_apply(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x {
        return;
    }
    var total = delta[i].xyz;
    let mask = u32(delta[i].w);
    let first = sewn_csr[i];
    for (var k = first; k < sewn_csr[i + 1u] && k - first < 24u; k++) {
        if (mask & (1u << (k - first))) != 0u {
            total += delta[sewn_csr[k]].xyz;
        }
    }
    x[i] = vec4f(x[i].xyz + total, 0.0);
}

// Untangling: each particle's push back through the triangles it crossed
// (its row of `fixes`), to UNTANGLE_GAP on its side, at most
// RECOVERY_SPEED × h per substep; the mean of its pushes, applied with its
// welded seam partners by `self_apply`.
@compute @workgroup_size(WG)
fn untangle(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x {
        return;
    }
    let r = scene.contact.x;
    let r2 = r * r;
    let p = x[i].xyz;
    var mask = 0u;
    let first = sewn_csr[i];
    for (var k = first; k < sewn_csr[i + 1u] && k - first < 24u; k++) {
        let d = x[sewn_csr[k]].xyz - p;
        if dot(d, d) <= r2 {
            mask |= 1u << (k - first);
        }
    }
    var sum = vec3f(0.0);
    var count = 0u;
    if pdata[i].x > 0.0 {
        for (var k = fixes[i]; k + 3u < fixes[i + 1u]; k += 4u) {
            let a = x[fixes[k]].xyz;
            let b = x[fixes[k + 1u]].xyz;
            let c = x[fixes[k + 2u]].xyz;
            let side = bitcast<f32>(fixes[k + 3u]);
            let normal = cross(b - a, c - a);
            let area = length(normal);
            count += 1u;
            if area < 1e-12 {
                continue;
            }
            let nrm = normal / area;
            let pa = prev[fixes[k]].xyz;
            let was = cross(prev[fixes[k + 1u]].xyz - pa, prev[fixes[k + 2u]].xyz - pa);
            let before = side * dot(prev[i].xyz - pa, was) / max(length(was), 1e-12);
            let depth = recovery(UNTANGLE_GAP, before, side * dot(p - a, nrm));
            if depth > 0.0 {
                sum += nrm * (side * depth);
            }
        }
    }
    if count > 0u {
        sum /= f32(count);
    }
    delta[i] = vec4f(sum, f32(mask));
}

// ---------------------------------------------------------------------------
// Contacts between garments (r3d-sim's `layers.rs`; Bridson et al. 2002):
// a particle stays on its side of the triangles of other garments (the
// outer garment on the face an inner one's triangles show), a few
// millimetres away. Candidates are gathered from a spatial hash of the
// triangles when the cloth has moved MARGIN / 2 since they last were
// (checked at the start of a frame and every few substeps; the flag after
// the rows of `touches`). The pushes are scattered to the triangles' corners as
// integers (sums independent of their order) and averaged per particle.

// +1 if particle i (of garment g) belongs on the side triangle t faces.
fn layer_side(g: u32, t: LayerTri) -> f32 {
    return select(-1.0, 1.0, g > (t.v.w & 0xffffu));
}

// The push on cloth coming back through other cloth (r3d-sim's
// `layers::recovery`): to `gap` past it, at most RECOVERY_SPEED × h
// farther than `before`, where it was at the substep's start, from `at`.
fn recovery(gap: f32, before: f32, at: f32) -> f32 {
    return min(gap, before + RECOVERY_SPEED * step.gravity_h.w) - at;
}

fn layer_gap(i: u32, t: LayerTri) -> f32 {
    let sheet = (pdata[t.v.x].y + pdata[t.v.y].y + pdata[t.v.z].y) / 3.0;
    return pdata[i].y + sheet + LAYER_SKIN;
}

fn free_bits(t: LayerTri) -> u32 {
    return (t.v.w >> 16u) & 0xffu;
}

const NONE: u32 = 0xffffffffu;

struct Over {
    ok: bool,
    n: vec3f,
    bary: vec3f,
    d: f32,
}

// Where p lies over triangle (a, b, c): its unit normal, the barycentric
// weights of p's foot (clamped to the triangle) and p's signed distance;
// not ok for a degenerate triangle, or p farther past an edge than
// OVERHANG, or past a free one (bit k of `free`: the edge opposite
// corner k).
fn over(p: vec3f, a: vec3f, b: vec3f, c: vec3f, free: u32) -> Over {
    var out: Over;
    out.ok = false;
    let e1 = b - a;
    let e2 = c - a;
    let nn = cross(e1, e2);
    let area2 = dot(nn, nn);
    if area2 < 1e-16 {
        return out;
    }
    let rel = p - a;
    let d00 = dot(e1, e1);
    let d01 = dot(e1, e2);
    let d11 = dot(e2, e2);
    let d20 = dot(rel, e1);
    let d21 = dot(rel, e2);
    let det = d00 * d11 - d01 * d01;
    if abs(det) < 1e-20 {
        return out;
    }
    let v = (d11 * d20 - d01 * d21) / det;
    let w = (d00 * d21 - d01 * d20) / det;
    let u = 1.0 - v - w;
    let lim = vec3f(
        select(-OVERHANG, 0.0, (free & 1u) != 0u),
        select(-OVERHANG, 0.0, (free & 2u) != 0u),
        select(-OVERHANG, 0.0, (free & 4u) != 0u),
    );
    if u < lim.x || v < lim.y || w < lim.z {
        return out;
    }
    let b3 = max(vec3f(u, v, w), vec3f(0.0));
    let n = nn / sqrt(area2);
    out.ok = true;
    out.n = n;
    out.bary = b3 / (b3.x + b3.y + b3.z);
    out.d = dot(rel, n);
    return out;
}

// Whether triangle t holds cloth off now: always for the cloth's own; a
// seam's bridge while the seam is open wider than OPEN_SEAM and it faces
// as the cloth triangle it continues.
fn holds(t: LayerTri) -> bool {
    if t.bridged == NONE {
        return true;
    }
    let a = x[t.v.x].xyz;
    let b = x[t.v.y].xyz;
    let c = x[t.v.z].xyz;
    let r = triangles[t.bridged].v;
    let ra = x[r.x].xyz;
    let facing = cross(x[r.y].xyz - ra, x[r.z].xyz - ra);
    let fl = length(facing);
    if fl < 1e-12 {
        return false;
    }
    let longest = max(max(length(b - a), length(c - b)), length(a - c));
    return dot(cross(b - a, c - a), facing / fl) > OPEN_SEAM * longest;
}

fn flag_at() -> u32 {
    return scene.counts.x * (MAX_TOUCHES + 1u);
}

fn moved() -> bool {
    return touches[flag_at()] != 0u;
}

@compute @workgroup_size(1)
fn layer_reset() {
    touches[flag_at()] = 0u;
}

// The triangles' hash, rebuilt when the cloth has moved. Bridges over
// closed seams are left out: the dozen probes of each, all at one point,
// were most of what `layer_find` looked at.
fn probed(k: u32) -> bool {
    return holds(triangles[probes[k].triangle]);
}

fn probe_cell(k: u32) -> u32 {
    let probe = probes[k];
    let v = triangles[probe.triangle].v;
    let w = probe.weights;
    return hash(cell_of(x[v.x].xyz * w.x + x[v.y].xyz * w.y + x[v.z].xyz * w.z, scene.layers.x));
}

@compute @workgroup_size(WG)
fn tri_clear(@builtin(global_invocation_id) id: vec3u) {
    if id.x < scene.counts.y && moved() {
        atomicStore(&cell_count[id.x], 0u);
    }
}

@compute @workgroup_size(WG)
fn tri_count(@builtin(global_invocation_id) id: vec3u) {
    if id.x < scene.counts.w && moved() && probed(id.x) {
        atomicAdd(&cell_count[probe_cell(id.x)], 1u);
    }
}

@compute @workgroup_size(SCAN)
fn tri_scan(@builtin(local_invocation_id) lid: vec3u) {
    if lid.x == 0u {
        scan_wanted = select(0u, 1u, moved());
    }
    if workgroupUniformLoad(&scan_wanted) == 0u {
        return;
    }
    scan(lid.x);
}

@compute @workgroup_size(WG)
fn tri_scatter(@builtin(global_invocation_id) id: vec3u) {
    if id.x < scene.counts.w && moved() && probed(id.x) {
        sorted[atomicAdd(&cell_count[probe_cell(id.x)], 1u)] = probes[id.x].triangle;
    }
}

// How each triangle lies to the body (r3d-sim's `layers::Lie`): on it;
// near it but turned over, its normal pointing into it (cosine below
// TURNED), so which side of it another garment belongs on is not known and
// it takes no part; farther out, the body right under it, where cloth is
// pulled back through it only if seen to be through (`layer_through`); or
// hanging free, where that is done only while it is sewn.
const ON_BODY: u32 = 0u;
const TURNED_OVER: u32 = 1u;
const OVER_BODY: u32 = 2u;
const FREE: u32 = 3u;

// While the seams close (r3d-sim `solver::stiffening` is 1).
fn being_sewn() -> bool {
    return step.sewing.z >= 1.0;
}

// In a row of `touches`: the particle is on the wrong side of a triangle
// not on the body (after `layer_through`: hanging free); the bits of the
// triangle's index.
const DOUBT: u32 = 0x40000000u;
const TRIANGLE: u32 = 0x3fffffffu;

@compute @workgroup_size(WG)
fn layer_lie(@builtin(global_invocation_id) id: vec3u) {
    let k = id.x;
    if f32(k) >= scene.layers.z || !moved() {
        return;
    }
    let t = triangles[k].v;
    let a = x[t.x].xyz;
    let b = x[t.y].xyz;
    let c = x[t.z].xyz;
    let nn = cross(b - a, c - a);
    let l = length(nn);
    let centre = (a + b + c) / 3.0;
    let g = touch(centre).c;
    var lie = ON_BODY;
    if g.w >= BAND {
        let n = nn / max(l, 1e-12);
        let under = touch(centre - n * BAND).c;
        lie = select(FREE, OVER_BODY, under.w < BAND && dot(n, under.xyz) >= -TURNED);
    } else if f32(k) < scene.layers.y && l > 1e-12 && dot(nn / l, g.xyz) < TURNED {
        lie = TURNED_OVER;
    }
    touches[flag_at() + 1u + k] = lie;
}

// Raise the flag if a particle moved MARGIN / 2 since the candidates were
// gathered (every particle that does writes the same 1). It starts
// raised, so the first frame gathers.
@compute @workgroup_size(WG)
fn layer_moved(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x {
        return;
    }
    let d = x[i].xyz - gathered[i].xyz;
    if dot(d, d) > 0.25 * MARGIN * MARGIN {
        touches[flag_at()] = 1u;
    }
}

// Each particle's candidate triangles of other garments, sorted: those
// it may touch on its side, and those it lies on the wrong side of (from
// up to RECOVER deep, not at a free edge; marked DOUBT through cloth
// not on the body, for `layer_through`) unless some of that garment's
// triangles have it on their right side (then it is over a fold of that
// garment turned over).
@compute @workgroup_size(WG)
fn layer_find(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x || !moved() {
        return;
    }
    let row = i * (MAX_TOUCHES + 1u);
    let p = x[i].xyz;
    gathered[i] = vec4f(p, 0.0);
    let own = garment[i];
    if own == NONE {
        touches[row] = 0u;
        return;
    }
    let wi = pdata[i].x;
    // Triangle index; bit 31: the particle is on its right side.
    var list: array<u32, MAX_TOUCHES>;
    var n = 0u;
    let c = cell_of(p, scene.layers.x);
    for (var dz = -1; dz <= 1; dz++) {
        for (var dy = -1; dy <= 1; dy++) {
            for (var dx = -1; dx <= 1; dx++) {
                let h = hash(c + vec3i(dx, dy, dz));
                for (var k = cell_start[h]; k < cell_start[h + 1u]; k++) {
                    let tk = sorted[k];
                    let t = triangles[tk];
                    if (t.v.w & 0xffffu) == own {
                        continue;
                    }
                    let free = free_bits(t);
                    let o = over(p, x[t.v.x].xyz, x[t.v.y].xyz, x[t.v.z].xyz, free);
                    if !o.ok {
                        continue;
                    }
                    let d = o.d * layer_side(own, t);
                    if d >= layer_gap(i, t) + MARGIN || d < -RECOVER {
                        continue;
                    }
                    let lie = touches[flag_at() + 1u + tk];
                    if d < 0.0 && ((lie == FREE && !being_sewn()) || (free & BORDER) != 0u) {
                        continue;
                    }
                    if wi + pdata[t.v.x].x + pdata[t.v.y].x + pdata[t.v.z].x == 0.0 || lie == TURNED_OVER || !holds(t) {
                        continue;
                    }
                    var at = n;
                    var seen = false;
                    for (var s = 0u; s < n; s++) {
                        let e = list[s] & 0x7fffffffu;
                        if e == tk {
                            seen = true;
                            break;
                        }
                        if e > tk {
                            at = s;
                            break;
                        }
                    }
                    if seen || at >= MAX_TOUCHES {
                        continue;
                    }
                    var s = min(n, MAX_TOUCHES - 1u);
                    while s > at {
                        list[s] = list[s - 1u];
                        s--;
                    }
                    list[at] = tk | select(0u, 0x80000000u, d >= 0.0);
                    n = min(n + 1u, MAX_TOUCHES);
                }
            }
        }
    }
    var kept = 0u;
    for (var s = 0u; s < n; s++) {
        let e = list[s];
        var keep = (e & 0x80000000u) != 0u;
        if !keep {
            let g = triangles[e & 0x7fffffffu].v.w & 0xffffu;
            keep = true;
            for (var q = 0u; q < n; q++) {
                let f = list[q];
                if (f & 0x80000000u) != 0u && (triangles[f & 0x7fffffffu].v.w & 0xffffu) == g {
                    keep = false;
                    break;
                }
            }
        }
        if keep {
            // Bit 31 now: the particle belongs on the side the triangle
            // faces (`layer_solve` needs no garments then).
            let tk = e & 0x7fffffffu;
            let above = layer_side(own, triangles[tk]) > 0.0;
            let doubt = (e & 0x80000000u) == 0u && touches[flag_at() + 1u + tk] >= OVER_BODY;
            touches[row + 1u + kept] = tk | select(0u, 0x80000000u, above) | select(0u, DOUBT, doubt);
            kept += 1u;
        }
    }
    touches[row] = kept;
}

// Where along p–q (0 to 1) it goes through triangle (a, b, c), positive
// if p is on the side it faces, negative behind it; 2: it does not.
fn crossing(p: vec3f, q: vec3f, a: vec3f, b: vec3f, c: vec3f) -> f32 {
    let n = cross(b - a, c - a);
    let dp = dot(p - a, n);
    let dq = dot(q - a, n);
    if dp * dq >= 0.0 {
        return 2.0;
    }
    let t = dp / (dp - dq);
    let y = p + (q - p) * t;
    let s1 = dot(cross(b - a, y - a), n);
    let s2 = dot(cross(c - b, y - b), n);
    let s3 = dot(cross(a - c, y - c), n);
    if (s1 >= 0.0 && s2 >= 0.0 && s3 >= 0.0) || (s1 <= 0.0 && s2 <= 0.0 && s3 <= 0.0) {
        return select(-t, t, dp > 0.0);
    }
    return 2.0;
}

// The most edges looked at around a particle.
const MOST_EDGES: u32 = 16u;

// Whether particle i is through the cloth of garment g: the first time one
// of its edges goes through it, it leaves from the side i does not belong
// on (r3d-sim `LayerContact::goes_through`).
fn goes_through(i: u32, g: u32) -> bool {
    let p = x[i].xyz;
    let side = select(-1.0, 1.0, garment[i] > g);
    var first: array<f32, MOST_EDGES>;
    let start = edge_csr[i];
    let count = min(edge_csr[i + 1u] - start, MOST_EDGES);
    for (var e = 0u; e < count; e++) {
        first[e] = 2.0;
    }
    let c = cell_of(p, scene.layers.x);
    for (var dz = -1; dz <= 1; dz++) {
        for (var dy = -1; dy <= 1; dy++) {
            for (var dx = -1; dx <= 1; dx++) {
                let h = hash(c + vec3i(dx, dy, dz));
                for (var k = cell_start[h]; k < cell_start[h + 1u]; k++) {
                    let t = triangles[sorted[k]];
                    if (t.v.w & 0xffffu) != g || !holds(t) {
                        continue;
                    }
                    for (var e = 0u; e < count; e++) {
                        let at = crossing(p, x[edge_csr[start + e]].xyz, x[t.v.x].xyz, x[t.v.y].xyz, x[t.v.z].xyz);
                        if abs(at) < abs(first[e]) {
                            first[e] = at;
                        }
                    }
                }
            }
        }
    }
    for (var e = 0u; e < count; e++) {
        if first[e] < 2.0 && first[e] * side < 0.0 {
            return true;
        }
    }
    return false;
}

// Drop the candidates in DOUBT that particle i is not through; those kept
// over the body are in doubt no more.
@compute @workgroup_size(WG)
fn layer_through(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x || !moved() {
        return;
    }
    let row = i * (MAX_TOUCHES + 1u);
    let n = touches[row];
    var kept = 0u;
    var asked = NONE;
    var through = false;
    for (var s = 0u; s < n; s++) {
        var e = touches[row + 1u + s];
        if (e & DOUBT) != 0u {
            let g = triangles[e & TRIANGLE].v.w & 0xffffu;
            if g != asked {
                asked = g;
                through = goes_through(i, g);
            }
            if !through {
                continue;
            }
            if touches[flag_at() + 1u + (e & TRIANGLE)] == OVER_BODY {
                e &= ~DOUBT;
            }
        }
        touches[row + 1u + kept] = e;
        kept += 1u;
    }
    touches[row] = kept;
}

// Add a push to particle i's sums; one that does not move it (a share of
// 0: pinned, or the inner side resting on the body) is not counted, or it
// would dilute the average of the pushes that do.
fn scatter(i: u32, v: vec3f, w: f32) {
    if w == 0.0 {
        return;
    }
    let q = vec3i(round(v / FIXED));
    atomicAdd(&layer_delta[4u * i], q.x);
    atomicAdd(&layer_delta[4u * i + 1u], q.y);
    atomicAdd(&layer_delta[4u * i + 2u], q.z);
    atomicAdd(&layer_delta[4u * i + 3u], 1);
}

// Inverse mass of i in a contact: 0 if it is the inner side and rests on
// the body (shock propagation, Guendelman et al. 2003).
// With the particles sewn to it that are closed to within OPEN_SEAM, as
// one particle of their summed mass (they move together, see
// `layer_average`).
fn held_w(i: u32, inner: bool) -> f32 {
    return select(welded_w(i, OPEN_SEAM * OPEN_SEAM), 0.0, inner && near[i] != 0u);
}

// Each candidate that came too close: XPBD on side·(p − q)·n ≥ gap (q the
// foot, n held constant), cloth already through coming back at
// RECOVERY_SPEED; then positional friction against the triangle's motion
// this substep. Pushes on the particle and the triangle's corners.
@compute @workgroup_size(WG)
fn layer_solve(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x {
        return;
    }
    let row = i * (MAX_TOUCHES + 1u);
    let p = x[i].xyz;
    let h = step.gravity_h.w;
    for (var s = 0u; s < touches[row]; s++) {
        let e = touches[row + 1u + s];
        let t = triangles[e & TRIANGLE];
        if !holds(t) {
            continue;
        }
        let a = x[t.v.x].xyz;
        let b = x[t.v.y].xyz;
        let c = x[t.v.z].xyz;
        let free = free_bits(t);
        let o = over(p, a, b, c, free);
        if !o.ok {
            continue;
        }
        let side = select(-1.0, 1.0, (e & 0x80000000u) != 0u);
        var depth = layer_gap(i, t) - side * o.d;
        if depth <= 0.0 {
            continue;
        }
        var back = false;
        if side * o.d < 0.0 {
            // On which side of the triangle's plane it was at the
            // substep's start.
            let pa = prev[t.v.x].xyz;
            let normal = cross(prev[t.v.y].xyz - pa, prev[t.v.z].xyz - pa);
            let before = side * dot(prev[i].xyz - pa, normal) / max(length(normal), 1e-12);
            if before < 0.0 {
                // Found while it was sewn, the row may be older than that.
                if (free & BORDER) != 0u || ((e & DOUBT) != 0u && !being_sewn()) {
                    continue;
                }
                depth = recovery(layer_gap(i, t), before, side * o.d);
                if depth <= 0.0 {
                    continue;
                }
                back = true;
            }
        }
        // Cloth coming back moves alone: shared, its push was diluted by
        // the averages of the triangle's corners and lost to the cloth's
        // own constraints.
        let wp = held_w(i, side < 0.0 && !back);
        let w3 = select(1.0, 0.0, back) * vec3f(held_w(t.v.x, side > 0.0), held_w(t.v.y, side > 0.0), held_w(t.v.z, side > 0.0));
        let denom = wp + dot(o.bary * o.bary, w3);
        if denom <= 1e-12 {
            continue;
        }
        let push = o.n * (side * depth / denom);
        // Friction: the sliding over the triangle this substep (the push,
        // along the normal, does not change it), cancelled up to μ × the
        // push.
        let foot = a * o.bary.x + b * o.bary.y + c * o.bary.z;
        let before = prev[t.v.x].xyz * o.bary.x + prev[t.v.y].xyz * o.bary.y + prev[t.v.z].xyz * o.bary.z;
        let moved = (p - prev[i].xyz) - (foot - before);
        let tangential = moved - o.n * dot(moved, o.n);
        let sliding = length(tangential);
        var k = push;
        if sliding > 0.0 {
            let mu = (pdata[i].z + (pdata[t.v.x].z + pdata[t.v.y].z + pdata[t.v.z].z) / 3.0) * 0.5;
            k -= tangential * (min(mu * depth / sliding, 1.0) / denom);
        }
        scatter(i, k * wp, wp);
        scatter(t.v.x, -k * (o.bary.x * w3.x), o.bary.x * w3.x);
        scatter(t.v.y, -k * (o.bary.y * w3.y), o.bary.y * w3.y);
        scatter(t.v.z, -k * (o.bary.z * w3.z), o.bary.z * w3.z);
    }
}

// Each particle's push from contacts between garments: the average of
// its pushes, over-relaxed by LAYER_RELAXATION (constraint averaging with
// successive over-relaxation, Macklin et al. 2014 §4.2: averaged alone, a
// tucked shirt pressed between the trousers and the body slipped out
// through them over a few substeps, where the CPU's sweep held it), into
// `delta` with the mask of the seam partners closed to within OPEN_SEAM
// (as `self_gather`); `self_apply` then moves each particle with them, so
// a push does not open a seam or a fastened zipper. The sums are cleared.
@compute @workgroup_size(WG)
fn layer_average(@builtin(global_invocation_id) id: vec3u) {
    let i = id.x;
    if i >= scene.counts.x {
        return;
    }
    let count = atomicExchange(&layer_delta[4u * i + 3u], 0);
    let q = vec3i(
        atomicExchange(&layer_delta[4u * i], 0),
        atomicExchange(&layer_delta[4u * i + 1u], 0),
        atomicExchange(&layer_delta[4u * i + 2u], 0),
    );
    let p = x[i].xyz;
    var mask = 0u;
    let first = sewn_csr[i];
    for (var k = first; k < sewn_csr[i + 1u] && k - first < 24u; k++) {
        let d = x[sewn_csr[k]].xyz - p;
        if dot(d, d) <= OPEN_SEAM * OPEN_SEAM {
            mask |= 1u << (k - first);
        }
    }
    var push = vec3f(0.0);
    if count > 0 {
        push = vec3f(q) * (FIXED * LAYER_RELAXATION / f32(count));
    }
    delta[i] = vec4f(push, f32(mask));
}
