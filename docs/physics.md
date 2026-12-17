# Cloth physics

Status: living document (2026-11-19, M19); the solver choice is revisable (see
the alternatives below). All algorithms come from the
published papers listed in §9. Code that implements a method cites the paper
in its doc comment.

## 1. Choice for the MVP: XPBD with small steps, on the CPU

**Extended Position-Based Dynamics** [2] with the **"small steps"** scheme
[3]: many substeps per frame and a single constraint iteration per substep.

Why:

- **Robust**: it is unconditionally stable in practice and never explodes on
  bad input. That matters for a never-crash app where users drag points
  anywhere.
- **Stiffness does not depend on iteration count or time step** (it is set by
  the compliance), unlike classic PBD [1]. Fabric parameters therefore keep
  their meaning when we change substeps for performance.
- **Simple and well documented**: easy to test, to make deterministic and to
  parallelize with graph coloring.
- **Interactive**: mouse grab, pins and parameter edits are just constraints.

Alternatives considered:

| Method | Why not now |
|---|---|
| Implicit Euler / Baraff–Witkin [10] | Needs a linear solve every step. Damping artifacts. Harder to make robust with contact. |
| Projective Dynamics [11] | Fast with a prefactorized system, but refactorization is needed whenever the topology or pins change (frequent while editing). |
| Vertex Block Descent [12] | Very promising (stable with large steps, GPU-friendly). Not needed for M17: on the GPU, XPBD's cost is per dispatch, not per particle (§7), so VBD would pay off only by cutting substeps. The lead when later milestones need more. |
| IPC / C-IPC [13, 14] | Guaranteed intersection-free, but far from interactive at 10k vertices on a CPU. A possible offline "final quality" mode later. |
| GPU XPBD (wgpu compute) | Done (M17, `r3d-sim-gpu`, §6): the app's backend. The CPU stays the reference, deterministic for any thread count. |

### Solver trait

```rust
pub trait Solver: Send + Debug {
    fn backend(&self) -> &'static str;               // "cpu" or "gpu"
    fn step(&mut self, frame_dt: f32) -> Result<(), StepError>;
    fn positions(&self) -> &[Vec3];
    fn time(&self) -> f32;
    fn stats(&self) -> StepStats;
    fn continue_at(&mut self, t: f32);               // after a rebuild
    fn grab(&mut self, index: usize);
    fn move_grab(&mut self, target: Vec3);
    fn release(&mut self);
}
```

`SimScene` is plain data built by the sim bridge in `r3d-commands`:
particles (rest positions in 2D and 3D, mass), triangles, per-triangle
material frame (warp/weft directions from the grainline), seam pairs,
colliders (avatar SDF, ground plane) and material parameter sets.
`Model::new` compiles it once into what every backend runs: per-particle
data, flat constraint arrays with their compliances, the self-contact
topology. A scene edit rebuilds the solver (pins and materials are part
of the scene); the cloth carries over (`drape::carry_over`). A step
returns an error only when a GPU loses its device.

## 2. Discretization

- Each panel is triangulated in 2D (constrained Delaunay, `r3d-geom`) with a
  target **particle spacing** (default 10 mm, so ~10k particles for a
  T-shirt). Spacing can be set per panel.
- The refinement may add as many points as the panel's area needs
  (`mesh_in_frame`): the library stops at ten times the points of the
  outline, and left a circle skirt, large for its outline, edges of
  17 cm that neither folded nor touched the cloth under it well.
- The triangulation is made in the piece's own frame (its bounding box's
  corner at the origin, positions rounded to 1e-6 mm), then put back:
  moving a piece on the board gives the same triangles and particles, so
  the same drape. Before 2026-12-01 the board position changed the mesh
  (a jeans moved on the board: 3014 → 3008 particles, its drape 6 cm lower).
- Seam edges are resampled so that both sides of a seam get the **same
  number of vertices**, distributed proportionally to arc length. This makes
  seam pairing exact.
- The 2D rest shape gives the rest metric for every constraint, so the cloth
  "wants" to become its pattern shape, which is what makes patterns behave
  like real panels.
- Particle mass = fabric density × the area of the Voronoi region (one third
  of the adjacent triangle areas).

## 3. Constraints and fabric model

All constraints are XPBD constraints with compliance `α = 1/k`, scaled by the
element's rest area or length as each method prescribes.

| Effect | Constraint | Reference | Notes |
|---|---|---|---|
| Stretch warp/weft, shear | Triangle **strain-based** constraint in the material frame (warp = u, weft = v) | Strain Based Dynamics [4] | Gives three independent stiffnesses: warp, weft, shear. Essential for woven vs knit behavior. |
| Stretch limit (wovens) | Unilateral strain limit (inequality constraint) | [4], [15] | Woven fabrics are nearly inextensible past a small strain. Keeps the main stiffness low enough for good wrinkles. |
| Bending | **Dihedral angle** on interior edges (4-point stencil), stiffness `6B|e|²/A` of discrete shells | Bridson et al. gradients, Grinspun et al. [47] | Isotropic: one rigidity per fabric (the grain is not weighed). Isometric quadratic bending [5] was the plan; the M73 study found the code dihedral, about 40 % of the CPU frame. Woven cloth bends ×12 stiffer while sewn: see "Stiffer while sewn". |
| Seams | Zero-rest-length distance constraints between paired seam vertices, compliance ramped from soft to stiff during "sewing" | [2] | Once closed (within 1 mm, after the first frame), the pair is **welded** into one particle: see "Welded seams" below. |
| Pins / grab | Attachment constraint to a world target, with its own compliance | [2] | The mouse grab uses a soft compliance, so cloth follows the cursor without exploding. |
| Closures (buttons, zippers) | Stiff distance constraint whose rest length shrinks to zero at a bounded speed | [2] | See "Closures" below: fastened at any time without snapping. |
| Elastic | Tension-only distance constraints along a side, rest length shortened by the elastic's ratio | [2] | See "Elastic" below; the cloth along it buckles instead of resisting compression [25]. |
| Topstitching, interfacing, quilting | The triangles under them take a composite fabric; hinges on quilting lines keep the shell's bending | [4], [5] | See "Composite cloth" below. |
| Avatar contact | Unilateral SDF constraint `φ(x) ≥ h` | [6], [7] | Thickness `h` from the fabric. |
| Self-contact | Particle–particle unilateral distance `≥ h`, excluding rest neighbors | [7], [8] | Basic self-collision for the MVP; see §5. |
| Friction | Position-based Coulomb friction (static/kinetic) on contacts | [7] | Separate cloth–body and cloth–cloth coefficients. |
| Damping | Light global velocity damping, stronger as the cloth comes to rest | [2] | See "Coming to rest" in §4. Air drag later. |
| Stuffing (objects) | Pressure force along each closed triangle's area-weighted normal | [1], [27] | Weightless scenes only; see "Objects" in §5. |

### Welded seams (M58)

A seam solved as a stiff zero-length distance after the membranes undid
their work every substep. The membrane shortens each panel's stretched
edge, which opens the seam at its corners a little; the seam, nearly
rigid, then closes it in one projection by moving its two points alone,
which stretches the triangles at the corners again. Measured on a
straight skirt 19 cm too wide at the waist (local probes, 2026-12-09):
the waist's ring of edges was 3 % longer than on the pattern after the
membranes and 12 % after the seams (46 % next to them), enough to pass
the hips (+11 %); it slid to the knees. A woven waist does not stretch
that much: the hold was lost to the order of the constraints, not to
friction. Solving the membranes and the seams twice in turn held the
skirt (+31 % time); two membrane passes before the seams did not.

Now a sewn pair closed to within `WELD_GAP` (1 mm) is welded at the
start of a frame (`r3d_sim::weld`): the two particles become one for
the cloth's constraints (membranes, bending, elastics, seams, closures,
buttoned bands), which act on the group's lowest particle with the
group's summed mass. Contacts (the body, the ground, self-collision,
garments in layers, untangling, the grab) still see every particle with
its own mass. Per substep: predict every particle, bring each group to
its centre of mass, solve the constraints on the groups, put the others
of each group where it is, solve the contacts, bring each group to its
centre of mass again, update velocities. The membrane then pulls on
both panels at once at a seam, as on one piece of cloth, and the seam
constraint has nothing left to fight. It costs nothing measurable: a
few cheap passes over the particles, fewer seam constraints (the
corpus in 1 409 s against 1 410 s).

- Not in the start pose: pairs closed at time 0 are welded after the
  first frame, with the others. The start pose is stretched (§4);
  welded at once, the seams that start closed kept its stretch and the
  joggers hung 6.6 cm lower, the hems on the floor. Welding later than
  that loses most of the gain: from 0.15 s or 0.3 s the corpus's
  trousers slid while their seams were still distances.
- Which pairs may be welded is decided once per scene, in the seams'
  order: not a pair that would make two corners of a triangle, a hinge,
  an elastic segment, a closure or a buttoned band one particle (the
  triangle would collapse), nor one with a pinned particle. Welds at
  run time only make groups among these, so the GPU colours its
  constraints once on the groups every allowed weld would make, and a
  colour still shares no particle whatever has been welded.
- Seams not closed yet stay distances, with the sewing ramp, the
  elastics solved before them and the shared friction at their ends
  (§5, "Friction on a seam"). A welded pair no longer needs the shared
  friction: it is one particle.
- A welded seam never opens again, as a sewn one; the step's widest
  seam gap measures the pairs not welded.
- On the GPU the constraints' buffers are rewritten when a frame
  welds new pairs (a few times while the garment closes); one buffer
  holds per particle the inverse mass the constraints use and each
  group's other particles, read by two kernels (`weld_fold`,
  `weld_spread`), one invocation per group.

Checked by a straight skirt 19 cm too wide at the waist on both
backends (`a_skirt_loose_at_the_waist_stays_on_the_hips`, top at
0.91 m, hips at 0.81 m; 0.58 m before). On the GarmentCode corpus
(spec 43, 100 patterns, 300 frames, CPU): 39 clean against 38, 12
sliding against 16, 23 seams open over 10 mm against 29, median widest
seam gap 4.6 mm against 6.7; the median crossings per garment rose from
26 to 38.

**Still open: a waist ring under load.** Welded, some trousers still
slide (one of the corpus's: a waist ring 10 % longer than on the
pattern on the hips, from 0.15 s to the end). One Gauss–Seidel pass of
the membranes per substep does not bring a ring of a hundred triangles
pulled by the body and the garment's weight back to its length. Tried
(2026-12-09, corpus and reference scenes):

| Change, on top of the welds | Clean | Sliding | Open seams | Median crossings | Why not kept |
|---|---|---|---|---|---|
| A second membrane pass (welded from 0 s) | 43 | 12 | 27 | 60 | crossings ×2, +22 % time |
| A second pass, in tension only | 38 | 9 | 31 | 62 | a weightless cushion creased 97°, an elastic gathered 8 % short, a hanging sheet on the GPU never at rest |
| That pass only past 3 % strain, rigid (the stretch limit of §3, never written) | 31 | 12 | 32 | 54 | crossings ×2, fewer clean |
| Gravity ramped over 1.2 s | 36 | 9 | 34 | 42 | the trousers still slid |
| Bending ×10 while sewing (0.3 s) | 31–42 | 6–9 | 24–32 | 29 | a shirt cut 1.8 cm into the body, joggers on the floor |
| Collision thickness 2 mm (1 mm) | 43 | 7 | 28 | 61 | crossings |

Every change that holds the ring stiffens the cloth in its plane, and
the cloth then folds through itself while it is sewn: holding the ring
and the crossings are one problem (ROADMAP, M65).

Measured again on 2026-12-11 (spec 57), the trousers still sliding are
mostly right to: a 92.8 cm waist on the corpus body's 84.3 cm waist and
103.5 cm hips drops 11–12 cm, to where the body is as wide. What M65
took up is the crossings, below.

### Stiffer while sewn (M65)

The welds raised the corpus's median crossings per garment from 26 to
39. Drawn on the drape, they lie in a few tight folds of cloth in excess
folded flat on itself (a high waistband's corners turned down, puffed
sleeves, a crotch), formed in the first 0.3 s while the seams pull the
garment shut; untangling (below) then no longer undid them. Woven cloth
is stiff in its plane and supple in bending: pulled hard, it folds
sharply rather than stretching, and the folds pass through each other
between the particles' spheres.

So while the garment is sewn (`SEWING_TIME`), woven cloth bends
`SEWING_STIFFENING` (12) times stiffer, back to its own bending over
`RELAXING_TIME` (0.4 s) after; each hinge keeps both compliances and the
solver interpolates the stiffness (`solver::hinge_compliance`; on the
GPU the step uniform carries how far, `sewing.z`). The drape at rest is
the fabric's: only how the garment closes changes.

- Woven means at least `WOVEN_STRETCH` (2 000 N/m) warp and weft. A
  knit takes the seams' pull by stretching: stiffened, joggers gathered
  less at their elastics and hung 2 cm lower, cuffs on the floor, and a
  hoodie's crossings did not drop.
- Cloth gathered by an elastic (the buckling band, "Elastic") keeps its
  bending: stiffened it could not gather.
- Not in scenes without seams.
- Chaotic scenes flip with the factor: a shirt tucked into trousers
  showed two points through them on the GPU at 8–10 and none at 4–6 or
  11–16; 12 is the middle of a range where every test passes.
- M58 had tried bending ×10 for 0.3 s on every fabric (table above):
  joggers on the floor, which the knits' exclusion answers, and a shirt
  cut 1.8 cm into the body, which did not come back here (the template
  and fit tests pass, triangles within 1 mm of the body); with the
  stiffness held through the whole sewing and eased back over 0.4 s
  rather than dropped at 0.3 s. Why it cut in then was not traced.

On the corpus (spec 43, 100 patterns, 300 frames, CPU), against main the
same day: median crossings per garment 39 → 15 (8 at ×10), garments with
any 80 → 62, the total 9 797 → 7 424; clean 39 (39), seams open 23 (23),
same cost. Sliding 17 (12): the stiffened garments close sooner, so the
report takes their start at the first frame, a few centimetres higher;
of the rows newly flagged, the drape ends at the same height or higher
but for two already tangled ones (−2 and −10 cm). Tried and dropped (spec 57): free edges
held at their length, hinges across welded seams, the stiffening only
after the sewing while untangling (half the gain), every fabric
stiffened, rest lengths shortened 1–3 % to pull the cloth taut.

### Holding stiff cloth: the M73 spike (2026-12-15)

The question was whether a converged solve holds a woven band at the
waist (ROADMAP, M73). The scene: the built-in circle skirt at 104 cm
on the 168 cm women's body (bust 100, waist 74, hips 100), 9 851
particles; the band's top ring measured against its pattern length
after 3 s (CPU unless said). Probes and prototype are on the local
branch `m73-spike`.

| Solve per substep | Band strain | Band drop | CPU ms/frame |
|---|---|---|---|
| Today: 30 substeps, 1 pass | +13.9 % | 10.0 cm | 141 |
| 60 substeps, 1 pass | +4.1 % | 3.4 cm | 274 |
| 120 substeps, 1 pass | blew up | | 597 |
| Membranes 2 passes | +6.2 % | 5.2 cm | 194 |
| Membranes 4 passes | +3.2 % | 2.8 cm | 283 |
| Membranes, bending, elastics and seams 4 times | +3.6 % | 3.0 cm | 483 |
| Membranes 4 passes after 1 s only | +8.9 % | 6.8 cm | 238 |

- **The diagnosis holds**: more sweeps hold the band, at the strain
  the skin margin and the band's thickness give it (about 3 %), without
  any change to the fabric. Most of what is left of the drop happens
  in the first four frames, gravity still off: the start pose springs
  back (the band's top ring starts 9.9 % long).
- **Converged only after the sewing is too late**: the band, already
  down, climbs back only slowly against friction.
- **On the GPU** (RTX 2080): 4 membrane passes take the skirt from
  11.4 to 15.1 ms a frame (+32 %, the colours' extra dispatches), band
  +3.8 % and 3.3 cm down instead of +16.2 % and 12.1 cm. Affordable.
- **On the corpus** (spec 43, 100 patterns, 300 frames, CPU), against
  the same binary without the change:

| | Clean | Slid | Open seams | Not settled | Garments with crossings | Crossings in all | Time |
|---|---|---|---|---|---|---|---|
| Today | 42 | 17 | 26 | 34 | 50 | 3 453 | 1 355 s |
| Membranes 4 passes | 37 | 11 | 38 | 44 | 77 | 4 594 | 2 492 s |
| Everything 4 times | 37 | 7 | 27 | 54 | 68 | 6 627 | 4 107 s |

  Garments slide less, but they cross themselves twice as much, as M58
  found with two passes: cloth held stiff in its plane while the seams
  pull it shut folds through itself. Iterating the seams with the
  membranes keeps them closed; membranes alone leave more open.
- **Vertex Block Descent** [12], prototyped for the membranes and the
  bending (each vertex one Newton step on its incremental potential,
  the energies `C²/2α` of our constraints, Gauss–Newton Hessians,
  Chebyshev acceleration), seams and contacts left as they are: stable
  on a hanging sheet only from about 10 iterations a substep (1 to 3
  blow up even with a local line search), and unstable on the skirt in
  every setting tried (30 substeps × 1–4 iterations, 10 × 10, 15 × 6,
  with and without Chebyshev): the cloth flies off. With fewer substeps
  the contacts, seams and friction, still projected once a substep, act
  too seldom; a fair trial needs them as energies too (the paper's
  penalty contacts and IPC-like friction), which is a new solver, not
  a spike. The paper itself notes that its convergence slows with
  stiffness and that information travels one colour per iteration: the
  same bottleneck as the Gauss–Seidel sweep here.

**Gate not passed** (band about 3 %, no more crossings or open seams,
affordable): a converged solve holds the band on both backends at a
cost the GPU can carry, but doubles the crossings. Holding the ring and
the crossings are still one problem, and the crossings come from how
the garment closes, not from the solve at rest.

### The engine's faults: the M73 study (2026-12-16)

M73 step 2 studied why the cloth crosses itself, whips at the start and
does not behave as its fabric, before choosing a fix (ROADMAP, M73). No
fix was kept: the probes and the switches below are on the local branch
`m73-study` (`r3d-sim/src/study.rs`, the hooks in `cpu.rs`, the bench in
`r3d-sim-gpu/tests/m73_study.rs`).

**The bench.** 18 scenes: 15 templates on the women's M body, the
circle skirt at 104 cm on the 168/100/74/100 body (`skirt104`), the
jogging suit, the ball gown of M69 (leggings, a silk dress, two tulle
skirts, an organza one; 29 194 particles) and the 2026-12-15 test
report's gown (DemoProm2, 17 533 particles); plus 14 corpus patterns
(spec 43) picked to stand for the 100: the 5 with the most crossings, 3
that slide, 3 with a seam open, 3 clean. 300 frames each. Every frame:
crossings within a garment (edges through a triangle of their own
garment, as `untangle::crossings` counts them) and between garments
(the same test across garments), kinetic energy, the membranes' strain
and stored energy, the seams' gap. A second, identical run (the CPU is
deterministic) calls a probe after every phase of every substep: the
kinetic energy each phase adds, the time it takes, and for every
crossing that appears, the phase in which its edge went through its
triangle, how far it moved in that substep against the spheres' size,
and whether self-collision had a pair for it. Every compensation can be
turned off on its own (`M73_OFF`).

Baseline (CPU; GPU in brackets where it differs):

| Scene | Crossings at frame 1 | At 5 s | Between garments at 5 s | Peak kinetic energy (J, frame 1) |
|---|---|---|---|---|
| T-shirt | 785 | 0 | | 0.91 |
| Hoodie | 801 | 5 (0) | | 3.10 |
| Sweatshirt | 704 | 2 (0) | | 2.84 |
| Bodysuit | 469 | 0 | | 0.90 |
| Jeans | 93 | 3 (0) | | 1.99 |
| Circle skirt | 0 | 11 (0) | | 0.66 |
| Skirt 104 cm | 0 | 8 (0) | | 3.85 |
| Jogging suit | 8 | 0 | 8 (5) | 2.11 |
| Gown (M69) | 12 | 183 (53) | 72 (155) | 5.11 |
| Gown (DemoProm2) | 405 | 384 (11 639) | 676 (8 124) | 4.43 |
| 14 corpus patterns | 9 618 | 1 086 | | up to 1 138 |

The other templates end with no crossing. Counts at rest are chaotic:
the same corpus pattern draped from its saved project or from its
import ends with 315 or 1 223 crossings; judge on several scenes, not
one.

#### 1. Crossings

Four mechanisms, measured:

- **Stale self-contact pairs while the cloth moves fast.** Every garment
  goes through itself in the first frame (785 crossings on the T-shirt,
  801 on the hoodie) and mostly comes back out. The pairs are gathered
  once per frame with 1 cm of margin; the seams snap shut at up to
  20–35 m/s, tens of centimetres in a frame. 792 of the T-shirt's 893
  births had no pair between the edge's ends and the triangle's
  corners. No birth moved more than a sphere's diameter relative to its
  triangle within a substep: the spheres would have caught them, had
  they had the pairs. Pairs gathered every substep: the T-shirt's first
  frame 785 → 29, the hoodie 801 → 165, the M69 gown at rest
  183 → 2, DemoProm2 384 → 110, the full corpus 3 453 → 1 557 crossings
  (42 → 48 clean, worst 1 223 → 254, no more sliding or open seams).
- **The start's whip** (2 below) drives that motion; with it removed as
  well, no template crosses itself at rest (below, "Together").
- **The repulsion pushes cloth through.** A third of the lasting
  crossings were last born in the self-collision phase (corpus
  patterns 113 of 315, 100 of 213, 50 of 130; DemoProm2 90 of 384, and
  120 in the layer contacts), most of the rest by inertia (the
  prediction) right after a push: two spheres pushed apart along the line between
  their centres send one layer through the other when the layers lie
  slanted or are folded. Turning the repulsion off is far worse
  (hoodie 460, skirt 104 cm 1 476 at rest): it holds layers apart
  but knows no side.
- **Tangled from the start.** The corpus's bad patterns start crossed:
  1 040 to 25 110 crossings in the start pose (the templates: 0 to 63).
  Their lasting crossings lie within 10 cm of a seam (all of them on 9
  of the 10 worst), in regions born in the start pose or while sewing.
  Untangling (M50) earns its place there (14 patterns: 1 086 crossings
  at rest, 4 413 without it), but it stops 10 frames after the sewing
  if the garment is clean then (about 0.77 s), and the crossings born
  later at rest (circle skirt, both gowns) are never undone.
- **Between garments** (the gowns, the pyjama, the jogging suit): the
  layer contacts are a separate mechanism; on DemoProm2 the layer phase
  gave the most lasting births (120 of 384). Fresh self-contact pairs
  barely change them (M69 gown 72 → 86 with the start below).
- **The GPU parts ways.** On DemoProm2 the GPU ends with 11 639
  crossings within garments one run and 1.86 million the next (the
  straps sewn across the head, test report 2026-12-15), against 384 on
  the CPU; on the M69 gown 53 against 183. The GPU's averaged (Jacobi)
  contacts and the order of its colours make violent starts diverge.

#### 2. The whip

The kinetic energy peaks at the first frame on every scene. Per phase,
during the sewing, the seams add it (T-shirt +89 J summed over the
substeps, bodysuit +94 J, DemoProm2 +64 J) and the membranes take most
of it back (−79 J, −63 J): the seam snaps two points together in a
substep or two, the cloth around them follows at the speed the
position change gives it. The start pose stores energy too: the shirt's
membranes 1.1 kJ, the trousers' 2.4 kJ, the worst corpus pattern's
548 kJ (its peak 1 138 J; it fell 1.5 m).

A start that keeps no speed while sewing (velocities set to zero every
substep for the first 0.6 s, positions solved as usual: a quasi-static
sewing) takes the peak from 0.91 to 0.006 J on the T-shirt, 3.10 to
0.014 J on the hoodie, 5.11 to 0.32 J on the M69 gown, and the first
frame's crossings to 0 on every template; the hoodie's hood falls 11 cm
instead of 32, the corpus patterns slide half as far (583 → 332 cm in
all). Alone it leaves some knots that the whip used to shake loose
(circle skirt 11 → 44, the corpus subset 1 086 → 1 415). Keeping the
predicted velocity instead (corrections give no speed, gravity does)
is far worse: the cloth gathers the gravity it never meets and falls
at the end of the sewing (corpus 42 → 18 clean).

Gravity's ramp, the seams' softness and the elastics' gathering time
change little (gravity at full from the start: within the spread).

#### 3. The fabric

- **Woven cloth stretches as the solver lets it, not as its fabric.**
  A strip 0.2 × 1 m hung from its top (25 mm spacing, 30 substeps,
  6 s): cotton, silk and denim all lengthen 2.41 mm (theory, ρgL²/2k:
  0.07 to 0.10 mm), 9.7 mm at 2 m (0.29 to 0.39). The elongation does
  not depend on the stiffness nor the weight: it is the single sweep's
  residual. At 120 substeps 0.24 mm. A woven at 30 substeps holds about
  as well as a jersey (4.6 mm, theory 2.9). This is the band of the
  circle skirt (M73 step 1): 4 membrane passes or 60 substeps hold it
  (10 cm down → 2.8–3.3 cm).
- **Bending is too stiff, and the mesh decides it.** Peirce's
  cantilever [29] (5 cm wide, overhang 2.5 bending lengths, 4 s):
  at 25 mm spacing cotton's bending length is 4.2 cm for 2.9 in theory,
  organza 5.9 for 4.0, wool 2.7 for 2.0 (rigidity 2.5–3.3 times the
  fabric's); silk and jersey (1.2–1.3 cm) fold over a single edge and
  cannot be measured; at 5 mm spacing 1.1–1.5 times. Woven cloth also
  bends 12 times stiffer while sewn (M65). The table in §3 said isometric quadratic
  bending [5] with hinges weighted by their angle to the grain; the code
  uses the dihedral angle (Bridson et al. gradients, discrete-shells
  stiffness `6B|e|²/A` [47]) without the grain (the table now says so).
- **At rest the membranes and the body fight.** Summed over the last
  4 s, the membranes add kinetic energy every substep and the body's
  contacts take it out (bodysuit +163 J / −65 J, M69 gown +388 /
  −68 and the layers −139): the stretch pulls the cloth into the body,
  the body pushes it back. The settling damping (§4) hides it: off, the
  drapes move 2–5 times faster at the end, and nothing else changes.
- **The edges kept out of the body make garments slide.** Turned off,
  garments settle lower in speed and slide less (hoodie 31.5 → 11.4 cm,
  joggers 11.2 → 6.1, leggings 10.8 → 2.5); their purpose, no chord
  through the bust, is not measured by the bench (to add).

#### 4. The compensations

Each turned off on the bench (templates and gowns) and the 14 corpus
patterns:

| Off | Templates | Corpus subset (crossings at rest) | Keep? |
|---|---|---|---|
| Untangling (M50) | hoodie 5 → 42, jeans 3 → 47, skirt 104 cm 8 → 77 | 1 086 → 4 413 | yes, while knots are born |
| Stiffer while sewn (M65) | trousers 0 → 2, jeans 3 → 4, skirt 104 cm 8 → 36 | 1 086 → 1 946 | yes, while the seams whip |
| Welded seams (M58) | skirt 104 cm 8 → 20, gown 183 → 107 within but 72 → 106 between | 1 086 → 938 | to retest after a calm start |
| Friction on seams | jogging suit between 8 → 25, else equal | | yes |
| Settling damping | same drapes, 2–5× the speed at rest | | yes, it hides the fight above |
| Edges out of the body | less sliding, slower | | measure the bust first |
| Gravity ramp | within the spread | | to retest |
| Self-collision | crossings ×10–100 | | yes |

#### 5. Together

The causes add up: the whip moves the cloth faster than the pairs are
refreshed, so it crosses; holding woven cloth stiff (the step 1 spike)
made the whip harder and doubled the crossings. With the three
together (a quasi-static sewing, pairs refreshed every substep, 4
membrane passes):

| Scene | Crossings at rest today → together | Top's drop (cm) today → together |
|---|---|---|
| Skirt 104 cm | 8 → 0 | 10.1 → 2.9 |
| Circle skirt | 11 → 0 | 5.2 → 2.1 |
| Trousers / jeans | 0 / 3 → 0 / 0 | 3.8 / 2.4 → 0.7 / −0.3 |
| Hoodie | 5 → 6 (0 at 60 substeps) | 31.5 → 10.4 |
| Joggers | 0 → 0 | 11.2 → 16.4 (6.2 at 60 substeps) |
| Bodysuit | 0 → 13 | 3.7 → 3.7 |
| Other templates | 0 → 0 | about the same |
| M69 gown (no membrane passes) | 183 → 0, between 72 → 86 | 3.3 → 3.3 |
| DemoProm2 (pairs gathered on 5 mm, no membrane passes) | 384 → 61, between 676 → 318; still moving at 0.25 m/s | 17.9 → 16.9 |
| 14 corpus patterns | 1 086 → 104 (140 with the 4 passes) | 583 → 257 in all |

The step 1 dilemma came from the whip and the stale pairs, not from
the convergence.

#### 6. Cost

CPU, per frame (16 threads, other runs on the machine: an upper
bound): bending 40 % (the dihedral's trigonometry: 13 ms of 33 on the
T-shirt), membranes 25 %, the body's contacts 10–20 %, the edges out
of the body 10 %, self-collision under 1 %, the seams and the rest
nothing. Pairs gathered every substep cost the CPU 3–4 times the
frame (a hash map rebuilt 30 times); 4 membrane passes about twice.
GPU (RTX 2080, nothing else running), pairs gathered every substep:
T-shirt 6.1 → 10.3 ms, hoodie 7.2 → 18.7, jeans 7.0 → 13.6, skirt
104 cm 9.1 → 17.4, jogging suit 12.4 → 29.3, M69 gown 40.7 → 56.8:
far over a +15 % budget. Gathered again only when a particle has moved
more than half the margin (5 mm) since the last gathering, with the
calm start: the same drapes as every substep on all the templates
(identical counts), 104 → 110 on the corpus subset, M69 gown 0 within
at rest, for 0.1 to 2 extra gatherings a frame on the templates, 3.3
on the gown and 1 to 25 on the corpus patterns; the CPU frame is
today's (T-shirt 32 → 34 ms, gown 1 026 → 932). On the GPU, at about
0.5 ms a gathering on the gown, that is a few per cent; the GPU cannot
skip a dispatch on its own, so the test is a flag its hash kernels
read, as the layer contacts already do (§6).

#### 7. What the papers offer

Read for the end state (published papers only):

- Contacts that never cross: proximity plus continuous collision checks
  and impact zones [6], [31]; on the GPU, I-Cloth [32] (continuous
  checks, impact zones, interactive on 100k triangles); bounds on each
  vertex's step so no step can cross [33], [34] (M45 tried [34] and
  stopped: they need a start free of crossings); barrier energies
  ([13], [14]; on the GPU [35], [36], [37]), guaranteed but costly on
  stiff cloth.
- Untangling any knot, the start pose included: [38] (ours), [39]
  (shrinking the intersection contour), [40] (resolving edge–face
  intersections in stencils, with collisions).
- Stiff solves at a GPU price: Chebyshev acceleration [41], hierarchical
  PBD [42], multigrid [43], strain limiting [15], [44], [45], the
  augmented VBD [46], made for high stiffness ratios.

#### 8. Plans

Two plans, each with its steps and gates (to choose with the
maintainer):

**Plan A, mend the XPBD engine** (the measured causes, in order, each
step gated on the bench and the full corpus, CPU and GPU):

1. A calm start: the sewing quasi-static (no speed kept while the seams
   close), then the cloth let go; a drape continued after an edit
   keeps its speed. Gate: peak kinetic energy ≤ 5 % of
   today's, no scene worse at rest.
2. Fresh contacts: self-contact pairs gathered again whenever a
   particle has moved more than half the margin since the last
   gathering, on both backends (on the GPU through a flag, as the layer
   contacts); then the layer contacts' own gathering checked the same
   way. Gate: no crossing within a garment at rest on the
   templates and the gowns, corpus ≥ 48 clean, GPU frame ≤ +15 %.
3. Untangling as long as knots appear (not only up to 0.77 s), and the
   start pose untangled before sewing (an intersection-contour pass
   [39] on the corpus's crossed starts). Gate: corpus crossings at
   rest ÷ 10.
4. A converged membrane: more passes, or Chebyshev [41] / hierarchical
   [42] sweeps if cheaper. Gate: the hanging strip within 2× of theory,
   the skirt's band ≈ 3 % and 3 cm, GPU ≤ +15 % in all.
5. The compensations made useless removed (stiffer while sewn, welds,
   the settling damping, the edges' pushes), each on the bench; the
   bending model calibrated against the cantilever (and the doc made
   true: dihedral or Bergou [5], the grain).
6. Between garments and the GPU's divergence on violent starts.

**Plan B, contacts that cannot cross** (OGC [34] or barriers [36]),
after Plan A's steps 1–3, which give it the start free of crossings it
needs. Larger, and only if Plan A leaves crossings that matter.

The study's advice: Plan A, steps 1 and 2 first: they are cheap, they
remove most crossings and the whip on everything measured, and they
are the precondition of everything else.

### Closures (M20)

A buttoned button holds two points of the garment together (the button
and the buttonhole's end, both made mesh vertices when they are clear of
the outline, else the nearest vertex); a closed zipper holds its two
sides point for point like a seam, from its bottom stop up to the slider
(the stop always holds). Seams close on the sewing ramp (§4), which is
over after 0.6 s: a button fastened later at full stiffness would pull
two points a few centimetres apart together in one substep (≈ 50 m/s).
A closure is therefore an XPBD distance constraint [2] with the
compliance of a closed seam (10⁻⁹ m/N) whose target is
`max(0, d₀ − v·h)`, `d₀` the pair's distance at the substep's start and
`v` = 0.5 m/s: the gap shrinks at that speed, held both ways so the
cloth's own momentum cannot close it faster (limiting only the
correction let the momentum build: a 3 cm gap shut in one frame at
2.8 m/s). Once closed it is a stiff zero-length tie.

- Opening or closing a trim is a document edit: the app rebuilds the
  scene and carries the cloth over (§7.8 of the architecture), so the
  drape goes on; the closures are the only constraints that change.
- Buttoned bands are stacked point for point (2026-12-07). Two pieces
  buttoned by two buttons or more lie on each other where their
  patterns overlap once each buttonhole is on its button: the rigid
  motion of the pattern taking the holes onto their buttons (least
  squares, Kabsch; holes more than 2 mm off it: no stack) maps each
  particle of the buttonhole piece to a point of the button piece's
  cloth, and back. Every particle in the overlap, from the collar down
  to the hem, gets a `Stack`: its fixed point on the other band
  (triangle and barycentric weights) and its side, the buttonhole
  band over the button band. Each substep, after the closures, XPBD
  [2] holds it over that point across the cloth with
  `BAND_COMPLIANCE` = 10⁻⁶ m/N, then keeps it on its side, half the
  two thicknesses away, as a one-sided point–triangle constraint with
  the normal held constant [6] (as between garments, §5); a point
  already through at the substep's start comes back at
  `RECOVERY_SPEED`. Self-collision ignores the cloth within 3 cm of
  each stacked point and of its point on the other band (a band would
  otherwise stay 2 cm off the other). A lone button (a cuff) keeps the
  older rule: cloth within 8 cm of the button and of its buttonhole
  never repels. Closures join the cloth graph for self-collision as
  seams do (neighbours excluded, closed pairs pushed as one).
- Why (fixed defect, reported since 26.12.1): the fronts start
  lapped, but in the first frame the seams snap shut (§4) and tear them
  several centimetres apart between the buttons, side by side; inside
  the 8 cm no-repulsion patches they closed again in either order, and
  the hem's corners, below the last button, often ended through the
  other front. On the default shirt, 93 of 131 overlapping points were
  more than 2 cm from their place after frame 1 and 33 ended through
  (up to 5 cm deep at the hem). The order alone was not enough: torn
  apart side by side, a point is not over its triangle and pushing it
  along that normal folded a boxy shirt's lower front; held across the
  cloth as well, the bands no longer tear (at 10⁻⁵ m/N they still did,
  at 10⁻⁸ a workwear shirt's front bunched up). Unlike the contacts
  between garments tried before (found by proximity, so cloth already
  through at a free edge was never brought back), the pairs come from
  the pattern and hold wherever the cloth is. Six garments buttoned
  down the front (the default shirt and five of the night collection)
  drape with their fronts in order on the CPU and on DX12, where before
  five of them showed a front through the other or gaping; the workwear
  shirt keeps a fold at the hip (39 crossings, 71 before). Also tried and dropped
  before: patches of 4.5 cm, excluding pairs farther than 12 cm through
  the button, the upper front started 55 mm out.
- On the GPU, closures are coloured like seams, one dispatch per colour
  after the seams; stacks (four particles each) likewise after the
  closures.
- Checked on both backends (`stacked_bands_come_back_in_order`): a band
  buttoned over another by three buttons, its lower half started 2.5 cm
  behind the other, comes back over the whole overlap with its points
  stacked and lies within 1 cm of the other band; buttoned without
  stacks it stays behind. The default shirt drapes with no stacked
  point through the other front (`r3d-commands` `tests/closures.rs`).
- Checked on both backends (`buttons_hold_two_bands_together`): two
  bands 3 cm apart held by three buttons close at the bounded speed
  (gap still > 2 cm after one frame, speed < 2 m/s), are closed within
  2 mm after 1.5 s and hang together; unbuttoned they hang apart. A
  skirt with a centre-back zipper (`r3d-commands` `tests/closures.rs`)
  drapes zipped, opens (only the stop holds), and closes again within
  2 mm in a second, each time carried over without starting again.

### Elastic (M34)

An elastic along a side (spec 31) is a chain of XPBD distance
constraints [2] between the side's consecutive particles. Segment `i`,
`lᵢ` long on the pattern, has the rest length `rᵢ = lᵢ · ratio`; the
elastic's stiffness `K` (N per unit strain, ≈ 0.8 N per mm of width, an
estimate to calibrate) gives it the compliance `αᵢ = rᵢ / K` (a spring
`K / rᵢ` N/m). The constraint only pulls (`|xᵢ − xᵢ₊₁| > rᵢ`): an elastic
does not push when slack. Its rest length goes from `lᵢ` to `rᵢ` over
`GATHERING_TIME` (0.3 s, the first half of the sewing ramp, §4), so the
gathers form while the garment is sewn, without a jolt, and a waist
grips before the garment's weight comes (over the whole ramp, joggers'
waist reached the body's only at 0.47 s, gravity at 80 %, and slid 1 to
4 cm; spec 48 step 2); a scene rebuilt later starts at `rᵢ`.

Real cloth sewn to a stretched elastic gathers in folds a few
millimetres wide, far below the mesh. A membrane that resists
compression as much as stretch holds the elastic open, and cloth
buckles under very little compressive force [25], so the triangles
within 4 cm of an elastic on the pattern **buckle**: their warp and
weft resist stretching only (shear is unchanged). A compliance 1 000
times larger in compression was tried first and did nothing: with one
iteration per substep a constraint whose `α̃` is small against
`w |∇C|²` still corrects almost all of its error every substep, so
the elastic and the membrane split the difference whatever their
stiffnesses (a 10× stiffer elastic left a sheet's edge at the same
88 %). A band only one row of triangles wide was too narrow: the cloth
just beyond took the whole gathering in a few coarse folds and held a
sleeve's hem 25 % open; at 4 cm the hem closes within 2 %. The
gathered cloth lies in folds on itself: within 8 cm along the cloth
around each point of an elastic it does not repel itself (as around a
button), which closed the last 5 %.

**Holding up a garment.** Friction in positions takes the normal force
from how far the contact pushed the particle out in the substep (§6).
For a stiff constraint the body keeps from closing, that push is no
measure of its force: with one iteration a substep, an elastic
corrects about its whole error each substep whatever its stiffness,
and along a ring most of that correction runs along the ring; only
its error times the curvature goes into the body, about 0.2 mm a
substep, a pressure some 300 times below its tension's (16 N around a
waist: 0.8 N on each particle). Jersey joggers with an elastic waist
slid to the knees at any ratio or stiffness. The elastics' tension
is known, though: each segment adds `K (|xᵢ − xᵢ₊₁| − rᵢ) / rᵢ` along
itself to both ends' pull, and a particle in contact counts the part
of its pull into the surface as `w h²` times that force, the
displacement it would give in a substep, on top of the push in the
friction's bound. Checked on both backends by a jersey tube around a
cylinder (`an_elastic_holds_the_cloth_up_on_the_body`): it slides
more than 10 cm without an elastic and less than 1 cm with one (from
the end of the sewing ramp; it slides a few centimetres while the
elastic tightens). The joggers stay at the waist (top at 1.01 m,
against 0.62 m). The same for the cloth itself was tried and dropped
(2026-12-05, spec 48): the stretched membrane's pull counted in the
friction held trousers higher, but held the two sides of the seams
apart too, since the seams' own pull stretches the cloth around them
(corpus 44 clean patterns to 4).

An elastic and the seams at its ends still pull a particle back and
forth by about a tenth of a millimetre each substep: its speed at the
last substep stayed at 0.25 m/s on joggers at rest (0.01 m/s over the
frame). So the step's `max_speed`, which says whether a drape has
settled, is how far a particle moved over the whole frame divided by
the frame's time, on both backends (the GPU no longer reads the
velocities back).

To make the folds beyond the band smaller than the default 25 mm, the
cloth along an elastic is meshed finer: points of a triangular lattice
at 8 mm (at most the piece's spacing), three rows on each side of the
line, are added before the refinement (`r3d_geom::mesh_panel`'s fine
zones), which grades the triangles back to the piece's spacing around
them; the elastic's side is sampled at 8 mm, and a seam on it gets as
many points on its other side.

On the GPU the elastic segments are coloured like seams and solved in
their own dispatches after the closures; whether a membrane buckles is
the fourth of its compliances, and the sewing ramp a field of the
substep's uniforms.

Checked on both backends (`an_elastic_gathers_the_edge_it_is_sewn_on`):
a 40 cm sheet hung by its top, an elastic of ratio 0.6 on its bottom
edge, closes to 24 cm ± 8 % (gravity opens it a little) with gathers
beside it. In `r3d-commands` `tests/elastic.rs`, a T-shirt sleeve's hem
(327 mm, ratio 0.6) past the hand closes to the elastic's 196 mm within
5 %; on the forearm, thicker than the elastic, it stays stretched on
it, touching it.

### Composite cloth: topstitching, interfacing, quilting (M34)

Where a detail covers the cloth, its triangles take a fabric of their
own, the garment's combined with the detail; hinges between two
fabrics average their bending (as between garments' fabrics). The
area's boundary is a mesh line, so the change follows it.

- **Topstitching**: the triangles with a corner in the band from the
  side to the last row (plus 2 mm) bend 1.5 times harder (the thread and
  the seam allowance under it; `FabricParams::topstitched`). The band is
  thinner than a triangle, so no mesh line marks it: the triangles along
  the edge take it.
- **Interfacing** (fused): weights and thicknesses add, stretch and
  shear stiffnesses add, and bending is `3 × (B_cloth + B_interfacing)`.
  Bonded layers bend about a shared neutral axis, so their rigidity
  grows faster than their sum (for two equal layers, a plate's `t³` law
  gives 4 times the sum); 3 is our estimate, to calibrate. The
  interfacing's own values (estimates from general textile knowledge):

  | Weight | g/m² | mm | Stretch N/m (woven, non-woven) | Shear N/m (woven, non-woven) | Bending µN·m |
  |---|---|---|---|---|---|
  | Light | 25 | 0.15 | 3 000 | 20, 100 | 10 |
  | Medium | 45 | 0.25 | 5 000 | 40, 200 | 40 |
  | Heavy | 80 | 0.40 | 8 000 | 80, 400 | 150 |

  A knit interfacing has the woven's warp stiffness, a twentieth of it
  across, and a quarter of the woven's shear (`r3d_sim::fabric::
  interfacing`, `FabricParams::fused`). The triangles whose centroid is
  inside the interfacing take the fused fabric; its edge inside the
  piece is a mesh line (lines that cross are joined at their crossing
  by `mesh_panel`).

  Checked on both backends (`an_interfaced_band_stands_where_a_bare_one_falls`):
  a 30 × 8 cm cotton band clamped at its foot (two rows held: one row
  would be a free hinge, an edge of a single triangle bends nothing)
  and leaning 5° bends over to 52 % of its height; with heavy non-woven
  interfacing it stands at 95 % on the CPU, 86 % on the GPU (its sweep
  in colour order converges stiff hinges a little less). Bending across
  a seam is not modelled: a collar sewn to a neckline turns freely at
  the seam, so the shirt's collar, a ring, stands by its shape.
- **Quilting**: one layer stands for the shell, the padding and a
  lining like the shell: density `2 ρ + padding`, thickness `h + loft`,
  stretch and shear twice the shell's, bending `2 B + 15 µN·m × loft²`
  (loft in mm: an 8 mm padding on cotton gives ≈ 1 000 µN·m, a bending
  length of about 7 cm). The hinges on the stitched lines keep `2 B`
  (the layers only), so the panel folds along its stitches. The puffs
  are not simulated: the views move each point out along the cloth's
  normal by `loft · sin(π d / s)`, `d` its distance on the pattern to
  the nearest stitched line and `s` the spacing (clamped at the
  middle), both families of lines for diamonds. A quilted piece is
  meshed at a quarter of the spacing at most. The puff is nothing at the
  quilted area's edge too (sewn flat there), and stitches, buttons and
  lines drawn on the cloth sit on the puffed surface. The two families
  of lines of diamonds share their crossing points exactly (computed
  once): computed twice, they differed by 10⁻¹³ mm and the mesher could
  not join two lines through two vertices that close. Creases are
  `SimScene::creases` (two particles, a bending rigidity), read when the
  hinges are made: the GPU sees ordinary hinges.

  Measured on the shirt with its fronts quilted in 5 cm diamonds and its
  back in 6 cm channels (10 mm padding): 5 264 particles against about
  1 800 unquilted, 89 ms per frame on the CPU.

  The stitched lines end on the outline's curves, a hair off its
  chords, and cross next to their own points. Inserted as given into
  the refined mesh, they made triangles of a fraction of a degree (68
  under 1° on a T-shirt quilted all over): one particle between two
  slivers jumped 2 cm each substep, and the cloth never settled (42 m/s,
  0.24 unquilted). `mesh_panel` now snaps a line's point to a given
  point within a fifth of the spacing, moves one that close to the
  outline or a hole that far inside it, and with lines triangulates the
  piece again: outline, holes, lines, then only the refinement's points
  at least 0.3 spacing from a line. The smallest angle went from 0.07°
  to 6.8° and the T-shirt rests (0.00 m/s after 5 s, 4 605 particles
  instead of 5 366). The lines' own vertices do not puff.

### Fabric parameters (our own documented model)

| Parameter | Symbol | Unit | Meaning |
|---|---|---|---|
| Density | ρ | g/m² | Mass per area |
| Thickness | h | mm | Collision thickness, both sides |
| Stretch, warp | k_u | N/m | In-plane stiffness along the grainline |
| Stretch, weft | k_v | N/m | In-plane stiffness across the grainline |
| Shear | k_s | N/m | In-plane shear stiffness |
| Stretch limit | ε_max | % | Strain where the fabric locks up (optional, wovens) |
| Bending, warp | B_u | µN·m | Bending rigidity for folds across the warp |
| Bending, weft | B_v | µN·m | Bending rigidity for folds across the weft |
| Friction (body) | μ_b | – | Cloth–avatar Coulomb coefficient |
| Friction (self) | μ_c | – | Cloth–cloth coefficient |
| Damping | d | 0–1 | Normalized internal damping |

The UI shows these in plain words ("Stretch", "Stiffness", "Weight") with
sliders that map to the physical values on a log scale. The raw values are
in the "Advanced" fold.

### Presets (initial estimates, to be calibrated)

Values are order-of-magnitude starting points from general textile knowledge
(fabric weights, typical bending rigidity ranges from the textile-testing
literature [16]). They will be tuned on reference scenes, and later with the
measurement-based calibration on the roadmap.

| Preset | ρ g/m² | h mm | k_u / k_v N/m | k_s N/m | ε_max | B_u / B_v µN·m | μ_b |
|---|---|---|---|---|---|---|---|
| Cotton (poplin) | 120 | 0.30 | 8000 / 6000 | 40 | 3 % | 30 / 21 | 0.40 |
| Denim | 400 | 0.80 | 20000 / 15000 | 150 | 2 % | 60 / 40 | 0.50 |
| Jersey (knit) | 180 | 0.60 | 300 / 150 | 10 | – | 4 / 3 | 0.50 |
| Silk (charmeuse) | 80 | 0.15 | 5000 / 4000 | 15 | 3 % | 1.5 / 1.2 | 0.25 |
| Wool (suiting) | 260 | 0.60 | 10000 / 8000 | 60 | 3 % | 20 / 15 | 0.45 |
| Tulle | 25 | 0.25 | 3000 / 2500 | 20 | – | 10 | 0.30 |
| Organza | 40 | 0.15 | 5000 / 4000 | 25 | – | 25 | 0.30 |
| Latex | 470 | 0.50 | 400 / 400 | 130 | – | 17 | 0.80 |
| Leather | 900 | 1.00 | 30000 / 25000 | 300 | – | 1100 | 0.60 |

Latex also has a strain hardening of 8; leather a yield strain of 8 %, a
yield bend of 0.3 rad and a flow rate of 1 per second ("Stretch fabrics
and leather" below). The "stretch limit" column of §3's table is a design
note: the solver has no strain limit constraint (the "never written" in
"Welded seams"); woven cloth is held by its high stiffness, and leather,
"nearly inextensible", the same way (30 000 N/m, with its yield on top).

Shear k_s is an order of magnitude below tension, as measured on wovens
(Kawabata shear rigidity ≈ 0.5–2 gf/cm/° ≈ 30–110 N/m for shirtings and
suitings [16]). The first presets had it at 1/20–1/7 of tension: the
linear triangles, kept from shearing, could not bend smoothly between
vertices and the back of a dress set in crumples a few triangles wide
(mean dihedral angle 8.7° against 4.5° now). Cotton's bending was raised
from 10 to 30 µN·m (a firm cotton): at 25 mm spacing the mesh cannot
show folds finer than a few centimetres anyway. Measured on the dress
after 4 s; the skirt still holds at the waist.

### Stretch fabrics and leather (latex, leather)

Two behaviours the cloth model lacked, both off (parameter 0) in every
preset but these two, so every earlier preset is bit-identical. Both are
simple laws in the constraints' own terms, not a finite-element material;
their parameters are order-of-magnitude estimates to calibrate.

**Strain stiffening** (`hardening`, `h`). Rubber is nearly linear to a few
tens of per cent, then stiffens steeply as its chains straighten
(Treloar [48]; Gent's one-parameter law [49] has the stiffness diverge at
a limiting stretch). The membrane's warp and weft stretch constraints
(`C = |F u| − 1`, energy ½ k A C²) take the secant stiffness
`k (1 + h ε²)` in tension (`ε = C > 0`; in compression it stays `k`, so
folds stay soft): the compliance used in the XPBD update is
`α / (1 + h ε²)`, evaluated at the strain of the current iterate
(`solver::hardened`). That is a Duffing-type hardening spring, the first
term of the upturn, not Gent's law. Latex takes `h = 8`: its stiffness
triples at 50 % strain and is nine times larger at 100 %. Real latex
sheet is almost linear up to 100 % and stiffens beyond about 200 %; the
upturn is brought to the garment's range because the solver has no
strain limit for stretch fabrics and a worn latex garment is rarely taken
past 100 %. Checked by a strip hung under a load that pulls a soft
strip 90 % long: its hem drops 0.135 m without hardening and 0.075 m with
(`strain_stiffening_limits_the_stretch`, CPU and GPU).

**Plasticity** (`yield_strain`, `yield_bend`, `flow_rate`). A hide taken
past its yield keeps part of the deformation; a fold stays folded. The
rest shape drifts towards the current shape, as the plastic flow of a
solid does in the graphics literature (O'Brien, Bargteil and Hodgins
[50] for the yield and the flow of the strain past it; Bargteil, Wojtan,
Hodgins and Turk [51] for the plastic strain's update by a rate times
the excess over the yield). Ours is a 1-D simplification of those, per
constraint rather than a plastic strain tensor per element:

- Stretch: each triangle keeps, for its warp and its weft, a factor `s`
  by which the rest length has grown (1 on the pattern; the stretch
  constraint's coefficients are divided by it). In a substep `h`, right
  after the constraint's own projection, when the tensile strain left
  `ε = |F u| / s − 1` exceeds `yield_strain`,
  `s ← s (1 + flow_rate · h · (ε − yield_strain))`
  (`solver::stretch_flow`). Only tension flows: cloth squeezed beyond
  its yield buckles into folds instead (bending takes it).
- Bending: each hinge keeps a rest angle `θ₀` (flat at first, the
  dihedral constraint's target). When `|θ − θ₀|` exceeds `yield_bend`,
  `θ₀ ← θ₀ + flow_rate · h · (|θ − θ₀| − yield_bend) · sign(θ − θ₀)`
  (`solver::bend_flow`): the crease memory. Two fabrics sharing a hinge
  use the slower rate and the larger yield.
- The strain is read after the projection, not before it. Read before,
  a leather skirt crept: its waist ring, too tight for an inextensible
  hide, carried 1 % of its triangles at 8–34 % strain in steady state (the
  body's contacts against the stiff cloth, one iteration a substep), the
  yield relaxed them, and an A-line and a circle skirt sank 1–2.6 cm in
  8 s (at a rate of 1 and of 0.2 per second alike); read after, they
  keep the place the elastic cloth has (top and hem identical to 1 cm
  over 5 s, and equal to the same skirt with the flow off). The price is that
  the yield is on the residual strain the solver could not resolve, which
  falls with the cloth's stiffness against the load: an effective yield
  above the nominal 8 % for a grab-stretched strip (a simplification;
  to calibrate).
- The rate is per second of simulated time, multiplied by the substep
  `h` in each update, so it does not depend on the substep count (a
  previous attempt with a per-substep rate crept with the number of
  substeps and let garments slide). A unit test holds a stretch for 3 s
  at three substep lengths and gets the same drifted rest length
  (`the_rest_length_drifts_past_the_yield`): the strain decays towards the
  yield with time constant `1 / flow_rate`, so after 3 s a 20 % stretch
  of a held, unprojected triangle has set to 1.2 / 1.08 = 1.11 times the
  pattern's rest length.
- Nothing yields while the garment is sewn and its bending stiffened
  (the first `SEWING_TIME + RELAXING_TIME` = 1 s, `solver::yielding`):
  the seams pull the cloth hard then, and what it set into would be the
  start's stress rather than the drape's.
- Leather: yield 8 % membrane strain; yield bend 0.3 rad (17°) between
  two triangles of the mesh, so the mild curvature of a skirt on hips
  (about 0.15 rad per 25 mm edge) is below it while a sharp fold is
  kept; flow rate 1 per second. The yield bend depends on the mesh
  spacing (the angle between neighbouring triangles). Latex does not
  flow: it recovers.

Hanging from the waist stretches the cloth well below its yield, so a
leather skirt neither creeps nor sags (`latex_and_leather_skirts_stay_on_the_hips`:
the straight, A-line and circle skirts at 3 s and at 8 s, top and hem within
1 cm; and the loose-waist skirt of "Welded seams" in leather).

On the GPU the factors are a buffer of two floats per membrane and the
rest angles one of a float per hinge, written by the `membrane` and `hinge`
kernels (a constraint is alone in its colour for its own state, so no two
invocations touch the same entry); the weld rewrite of the constraint
buffers does not touch them. `step.sewing.w` says whether cloth may yield.
Checked by `plastic_cloth_keeps_a_stretch` on both backends (a strip
held 20 % too long for 4 s and let go: the leather keeps 1.6 cm of its
30 cm; the same cloth without flow 0.3 mm; a cotton, none) and by
`latex_and_leather_drape_on_the_gpu_as_on_the_cpu`.

Parameters (our estimates from general materials knowledge): latex, a
0.5 mm sheet of natural rubber at about 0.95 g/cm³ (470 g/m²); a secant
modulus near 1 MPa and so about 400 N/m (E t) in the plane, a third of
it in shear (an incompressible sheet: G = E / 3); bending E t³ / 12
(1 − ν²) ≈ 17 µN·m; high friction against skin. Leather, a 1 mm garment
leather at 0.9 g/cm³ (900 g/m²); tensile modulus tens of MPa, taken as
30 000 N/m, and a bending length near 5 cm, 1 100 µN·m (a flexural
modulus much below its tensile one, as for hides: soft garment leather
folds easily). Use latex with a negative ease (`elastic shortens by a
ratio`, M34) so that it hugs the body: cut smaller, it holds by
stretching, as the leggings template does.

### Measured fabrics (spec 49)

A garment's fabric can take what the user measured on a sample
(`r3d-commands::fabric_fit`): what is not measured stays the preset's.

- **Stretch**: each load on a strip gives a tension per width
  f = m g / w and a strain ε; the stiffness is the least-squares line
  through zero, k = Σ f ε / Σ ε² [30].
- **Shear from the bias**: the membrane's constraints are the warp's and
  the weft's stretch, |F u| − 1 and |F v| − 1, and their angle, F u · F v
  (`cpu.rs`, `membrane`), with energies ½ k A C². A strip pulled at 45°
  with its sides free stretches by ¼ (1/k_u + 1/k_v + 1/k_s) per unit
  tension, so k_s = 1 / (4/k₄₅ − 1/k_u − 1/k_v). A test hangs a heavy
  bias strip under its own weight in the solver: it stretches as the
  formula says, within 10 %.
- **Bending, fitted in the solver**: Peirce's cantilever [29] run on a
  strip meshed like the drape (25 mm), clamped on a table, its overhang
  hanging under gravity in the CPU solver for 4 s (damping raised to
  10/s: the rest shape does not depend on it); a bisection on the
  bending's logarithm matches the tip's drop. Measured, the mesh is
  coarse for soft fabrics: on 15 cm of overhang, every rigidity below
  about 4 µN·m hangs as a limp strip (141 mm of drop, 133 mm at 30
  µN·m), so a jersey's (bending length 1.3 cm) is told apart only on a
  short overhang (4 cm: 30 mm of drop at 4 µN·m, 17 mm at 11), and a
  strip that drops more than a limp one is refused. On a 4 cm overhang
  the mesh droops more than beam theory says (Peirce's formula gives
  11 µN·m for a 30 mm drop where the solver needs 4): the fit takes the
  solver's value, so the drape bends like the sample. The warp's and
  the weft's are combined as their geometric mean (one bending in the
  solver). The fit is made at the adult drape's spacing; a child's finer
  mesh bends a little more freely with it.

## 4. Time integration

- Fixed frame `dt = 1/60 s`, **N substeps** (30) with 1 iteration each [3].
  Fewer substeps leave the membrane unconverged on garment-sized meshes: at
  15, a skirt fitted at the waist slowly creeps down to the hips.
- Per substep: predict positions (gravity, external forces) → solve
  constraints in fixed color order → update velocities → apply friction and
  damping.
- Sewing phase: seam compliance ramps from soft to stiff over 0.6 s of
  simulated time, and in a scene with seams gravity ramps from zero to
  full over the same time, so that panels do not fall before they are
  sewn (a skirt that closed below the waist would slide down the hips).
  Seams close in the first frame: even their softest compliance
  (10⁻³ m/N) is stiff for particles of tens of milligrams, so a seam's
  two points meet within a substep or two (up to 35 cm in 16 ms, a
  hoodie's, seen at 16 m/s). Starting from 10⁻¹ m/N with elastics
  gathered in 0.3 s (2026-12-06, spec 48 step 2) won the GarmentCode
  corpus (51 clean patterns of 100, 41) but not the templates' renders;
  not kept yet. Tried and dropped (2026-12-03): closing at
  most at `SEWING_SPEED` (1 m/s) while sewing, against a hoodie's hood
  and hem that start crumpled. The visible gain was small and the
  GarmentCode corpus (spec 43) fell from 35 clean patterns of 100 to
  19: pieces placed with the body or other cloth between their seam's
  points close slowly into it and stay caught (a skirt 13 cm open at
  0.3 s with its seam's target already zero, then off the hips; sleeves
  and cuffs left open). Faster caps did not save it (3 m/s: 6 clean of
  the 52 patterns it changed, 10 m/s: 9, unbounded: 16), nor did holding
  gravity until the seams closed, nor a target shrinking on a fixed
  schedule from the start gap instead of a step from the substep's
  start. Snapped shut in a substep, the seam crosses the obstacle before
  contacts push back. Also dropped: capping the cloth's speed (1 m/s,
  3 m/s) while sewing, against the start pose's stretch (a hood wrapped
  around the head and neck starts up to four times its length where the
  body's radius changes fast, and springs back at 15 m/s): a shirt's
  interfaced cuff then caught halfway up the forearm, flared; a stiffer
  jersey (8–12 µN·m instead of 4: its bending length, 1.3 cm, is half
  an edge, so its folds are single sharp creases): the hood fell
  smoother, but elastics gathered less against it, a sleeve's hem stood
  off the forearm and joggers slid 5 cm down. A cantilever strip showed
  the bending model is not too soft (at 25 mm spacing it droops less
  than beam theory says).
  Also tried and dropped (2026-12-03): a start pose closer to isometric.
  `wrap_body` takes the body's reach per 10° bin (`ANGLE_BINS`, piecewise
  constant around) and each row's own radius independently, so where
  either jumps, edges start stretched: on the hoodie, hood p90 +93 %,
  max ×3.1; back max ×4.2 under the buttocks; sleeves ×2.5 at the elbow
  (`wrap_arm`, untouched). The prototype smoothed both: around, the reach
  became the max over bins of `r_j − k·r_j·(angular distance − bin/2)`
  (k = 0.5 per radian); downwards, a row's reach and its own radius
  became the max over the rows below it within the panel of their value
  minus 0.3 per metre of drop (only for a single garment, not over
  several). Hood p90 fell to +5 %, back max to ×0.9, the crossings at the
  first frame from 712 to 378 (CPU). But the drapes at 300 frames looked
  no better (back views, three backends, five other garments), and every
  start pose changes, which flips the bit-sensitive drape tests. Worth
  reopening if garments start tangled at the first frame.
- **Coming to rest** (2026-12-14): under 5 cm/s (`SETTLING_SPEED`) a
  particle's velocity is damped more, up to 10/s at rest
  (`SETTLING_DAMPING`) on top of the fabric's 1/s, as the friction
  between its yarns stops real cloth (`solver::damped`). Before, a T-shirt
  hung without end at 0.002 to 0.008 m/s on average, on the CPU and on an
  RTX 2080 alike, depending on micrometres at its start: mapped over the
  cloth, a swing of a tenth of a millimetre, mostly at 1–2 Hz, with no
  net motion. Rounding a position near 1 m (10⁻⁷ m) every substep feeds
  about that much to so little damping; on an Intel Iris Xe it was 0.007
  to 0.011 m/s. It is now 0.0006 to 0.0009 (DX12, Vulkan and the CPU).
  Not checked on the Intel GPU: with 3 µm of noise added to each substep,
  which gives the CPU the Intel's figures (0.007 to 0.009), it falls to
  0.005. Dropped: freezing the particles slower than 3 mm/s (particle
  sleeping, [7] §4.5), which stops all motion but holds cloth pulled by
  less than half its weight where it is, since the velocity restarts from
  zero each substep.
- Simulated time is decoupled from wall time. If a frame is late, we drop
  simulated time rather than take larger steps.

## 5. Collisions

### Avatar

- When the avatar is fitted, build a **narrow-band signed distance field**
  (`collide::StaticMesh`): nodes 5 mm apart, computed only within 2 cm of
  the surface and stored in 8×8×8 bricks (a few MB). The sign comes from
  angle-weighted pseudo-normals [17], exact for closed
  manifold meshes; the MakeHuman body is closed (checked: no boundary or
  non-manifold edge). Built in parallel per brick in ~0.16 s, so it is not
  cached on disk.
- **Imported bodies** (M31, spec 27) may be open (a scan without soles,
  a neck cut) or non-manifold. Where a node's closest point lies on an
  open or non-manifold edge (or a vertex of one), the pseudo-normal
  means nothing, and the node takes the sign of the generalized winding
  number instead [21]: the sum of the triangles' solid angles [22] over
  4π, inside above ½. It is evaluated through a bounding-volume
  hierarchy [9]: a cluster farther than 3 of its radii counts as one
  dipole (its area-weighted normal at its centre), nearer ones are
  summed exactly; within 2 % of the exact sum, plenty to tell ½ apart
  (`r3d_geom::winding`). Closed bodies build exactly as before. Before
  that, the import turns triangles so that neighbours agree and each
  piece faces outward (`r3d_geom::trimesh::orient`). The CPU and GPU
  solvers read the same field. Checked: an open box is signed right
  above its hole, where the rim's pseudo-normal says "inside"
  (`an_open_box_is_signed_by_winding_numbers_at_its_hole`), and a
  T-shirt drapes on the built-in body with its soles cut open, on both
  backends (`r3d-commands` `tests/imported.rs`, `r3d-sim-gpu`
  `a_t_shirt_drapes_on_an_imported_body_on_the_gpu`). Imported bodies
  move with our skeleton placed on them (spec 27): their collider skins
  its vertices by each bone's motion from the stance they stand in, so
  the solvers see them as the built-in moving body
  (`a_dress_walks_on_an_imported_body_on_the_gpu`).
- Particle vs SDF at every substep: trilinear distance and gradient,
  constant time. Penetrations up to the band (2 cm) are pushed back out,
  far more than a particle moves in a substep.
- A moving avatar (M23) keeps this field, built once in its rest pose;
  see "Moving body" below.
- The cloth is kept at its thickness **plus a 2.5 mm skin margin** from the
  body: cloth triangles (~25 mm) and the avatar's are flat chords of curved
  surfaces, and without the margin the body shows through between cloth
  vertices.
- The margin alone did not hold across the bust: particles rested 3.4 mm
  out, but the middles of edges and triangles between them sank up to
  2 mm into the body, which showed through a tight dress or T-shirt. Mesh
  edges whose two particles touch the body are now sampled at their middle
  too, and both ends are pushed out (by inverse mass) so the middle keeps
  the same distance. Only edges whose ends are near the body (within
  their contact distance + 5 mm) are sampled, serially after the
  parallel particle pass (≈ 6 % more per step on the dress); the template
  tests check triangle middles as well as particles.
- Those edges first required both ends *touching* the body. Pushing the
  ends out took them off the skin, so the edge let go, they fell back
  and were pushed again: every substep, a push turned into velocity and
  the garment never came to rest (a T-shirt fluttered as if in a draught,
  12 cm/s on average for ever). The 5 mm band keeps an edge holding the
  ends it pushed out, and a particle's pushes from its ~6 edges are
  averaged (constraint averaging [7] §4.2), not summed. Settled cloth now
  moves ≈ 1 mm/s; a template test checks the T-shirt comes to rest.
- **The floor** (`y = 0`) keeps particles their thickness above it.
  Cloth under it when a substep begins comes up onto it without the
  speed of the push (pre-stabilisation [7], as for a moving body below):
  a flounce laid out 0.5 m under the floor was put back in one substep,
  about 1000 m/s, and threw its dress up at 170 m/s, seams closed, 70 to
  167 m in 4 s (M56). Falling onto the floor is unchanged. CPU and GPU
  (`cloth_under_the_floor_comes_up_without_flying`).
- **Friction** against the body is Coulomb friction in positions [7]: the
  sliding of a contact in a substep is cancelled up to μ_b × the depth the
  particle was pushed out (its normal force), so cloth holds where it
  presses and slides where it only rests. It used to cancel a fixed
  fraction μ_b of the sliding every substep: over 30 substeps that is
  0.7³⁰ ≈ 2·10⁻⁵ of it left per frame, so cloth touching the body was
  glued there and folds made while the garment closed never slid out (the
  back of the dress stayed crumpled; seen from the back only).
- **Friction on a seam.** An elastic ending at a seam (a waistband
  sewn in two halves, a cuff) pulls the seam's two ends apart along
  the body, and its pressure (§3, "Elastic") makes friction hold each
  end where it is: friction cancelled the seam's closing every substep
  and the seam stayed open, 36 mm on a jersey tube held on a cylinder
  by its elastic, about 8 mm at a jogger's side seams. Two changes,
  on both backends: the elastics are solved before the seams (solved
  after, they pulled the seam open again within the substep), and
  where an elastic pulls on either end of a seam friction holds the
  two ends by their common motion: half the difference of their
  motions before the contacts is added to each one's own, so their
  relative motion, the seam closing, is left alone (a particle is
  paired with the other end of its first seam). The seam now closes
  within 2 mm (`an_elastic_holds_the_cloth_up_on_the_body`). Not on
  every seam: shared there, the side seams of a waist shifted against
  each other and the men's trousers slid 1.3 cm further down. On the
  GPU the pair's share is a kernel of its own (`share`) before the
  contacts, kept with the elastics' pull in one buffer, so no kernel
  binds more than eight storage buffers.
- Without self-collision (below) a wide hem can fold through itself; this
  is visible on the A-line skirt and is the next physics item (M7).

### Moving body (M23)

The avatar moves by its skeleton (24 bones); its skin follows by dual
quaternion skinning [26], each vertex by up to four bones: the vertex's
bones' motions, written as unit dual quaternions, are summed by weight
(each in the hemisphere of the heaviest one's rotation) and normalised,
which gives a rigid motion per vertex. Linear blend skinning [19]
(averaging the moved points) was used until M36: it shrinks a joint bent
far (the armpit folded onto itself with the arms raised above about 40°,
the elbow and the knee lost volume). Rebuilding the
distance field of the posed body every frame (0.16 s on the CPU) is too
slow, and a BVH over the moving mesh with continuous tests [6] would
replace the constant-time query the solver is built on. Instead the
rest pose's field is queried through the skinning (our own scheme,
`r3d_sim::motion`):

- The field also stores, per node, the body vertex nearest to its
  closest surface point, and so its skin weights; and, per bone, the box
  of the nodes whose vertex it leads (weighs at least half the vertex's
  heaviest bone).
- **Inverse skinning.** To see the body from a particle `p`, find the
  rest point `q` whose skinned position `G(q)` is `p`, `G` the blend of
  the bones' motions with the weights at `q`. With the weights held
  constant near `q`, `G` is rigid and `q = G⁻¹(p)`, repeated three
  times with the weights found at the new `q`. Each bone whose rest box
  holds `Gᵦ⁻¹(p)` and leads the skin there gives a starting point, so
  every limb near `p` is tried; a start is kept only if the skin it
  finds passes within 2 mm of `p`. The distance read at `q` is the
  distance to the posed skin and the normal turns with `G` (a rigid
  motion keeps both); of the points found the deepest wins. The cloth
  thus collides with the very skin the views draw. (With linear blend
  skinning `G` was a general linear map `p ↦ M p + T`: one linear solve,
  and the distance mapped to first order by `M⁻ᵀ`.)
- A first version took the body as the union of its bones' rigid pieces
  (each bone's inverse motion only). Raising an arm swept the rigid copy
  of the shoulder and the chest beside the armpit up through the shirt,
  where the blended skin does not go: deep false contacts that threw the
  cloth at 15 m/s. Following the blended skin removed them.
- **Pre-stabilisation** (as in [7]): a contact gives the cloth no more speed
  along the normal than the surface touched has; the rest of the push (a
  penetration the cloth already had) moves the particle's previous
  position too, so it is undone without throwing the cloth out. Only
  for a moving body: a still one drapes exactly as before (trousers held
  at the hips by friction slid down with it). Where
  linear blend skinning folded the skin onto itself (an arm raised high
  folded the armpit), cloth caught in the fold was squeezed out at
  10–20 m/s, and the arms were kept to about 40° above the horizontal;
  dual quaternion skinning keeps the armpit open (M36).
- **Friction** cancels the sliding relative to the touched surface,
  which moved by `p − G_before(q)` during the substep: the
  cloth is carried along with the body.
- **Arms kept clear of the body** (`r3d_commands::drape::clearance`, our
  own scheme). A captured motion is played by a body of other
  proportions: a slow walk of the CMU database, whose arms hang close to
  the person's hips, put the avatar's hands 2–3 cm into its hips. Cloth
  caught there was squeezed out at 20–37 m/s and dragged by the hands:
  trousers slid 7–10 cm down the pelvis and back up with every swing
  (measured relative to the pelvis, CPU and GPU alike). Each pose is now
  checked: forearm and hand skin points (64 per arm) are seen against
  the rest of the body only (`r3d_sim::motion::touch_parts`, the inverse
  skinning restricted to the bones that are not arms), and where one
  comes closer than 15 mm the upper arm is turned out about the forward
  axis by the smallest angle that clears it (7 bisections up to 0.5 rad).
  Trousers then stay within about 1.5 cm of where they settled, and the
  fastest cloth drops to 6–8 m/s (substep jitter, not seen in frames).
  The rest pose is clear already, so nothing jumps when a motion starts;
  sampling a motion for the solver takes ≈ 30–50 ms instead of 2 ms.
  Checked: `r3d-commands` `tests/motion.rs`
  `hands_are_kept_clear_of_the_hips`.
- The motion is sampled 60 times a second and interpolated per substep
  (rotations by slerp); the GPU gets it once per frame (per substep and
  bone: the motion at its end, its inverse and the motion at its start).
  Cost: about 24 inverse transforms and box tests per particle and
  substep, then a few inverse-skinning solves; the dress walks at
  ≈ 80 ms per frame on the CPU (debug-optimised build), and well within
  the frame on the GPU.
- Checked on both backends: a sheet lying on a box that moves 20 cm
  sideways and 5 cm up in a second goes along within 3 cm and never goes
  inside it (`a_moving_body_carries_the_cloth`); a dress walking, a
  skirt turning and a T-shirt raising its arms stay out of the moving
  skin by less than 3 mm with their seams closed (`r3d-commands`
  `tests/motion.rs`, `r3d-sim-gpu` `a_dress_walks_on_the_gpu`).

### Starting positions

Placed panels start wrapped around the body's vertical axis
(`r3d_commands::drape`): the panel's centre at its placement angle, its top
at the placement height, horizontal pattern distances kept as arc lengths.
At each height the radius is the larger of
- how far out the body reaches at that angle, anywhere between the panel's
  top and that height (a garment starts outside everything above it), plus
  the placement offset. The reach is tabulated per 1 cm of height and 10°
  of angle from the body's vertices (arms, farther than 0.3 m from the
  axis, left out), gaps filled over ±2 cm / ±30° and smoothed; an earlier
  girth / 2π circle let the hips show through at the sides;
- the garment's own circumference there (the widths of all placed panels
  side by side) / 2π, so the panels start just touching.

Arc lengths along the pattern are kept at the chosen radius (the angle and
the radius are settled by two fixed-point steps), so the start pose is not
stretched: an inconsistent first version stretched the panels at the hips
and the hem bunched up 7 cm when they relaxed.

Below the crotch, alone (2026-11-27). A dress down to the ankles started
with its side seams 13 cm open at the hem and 21–29 cm at the knees and
hips; closing in the first frame at 13 m/s across the gap between the
legs, they threw the front and the back through each other and the back
stayed caught between the legs (`tests/templates.rs`
`a_long_dress_hangs_in_front_of_and_behind_the_legs`). Two causes: the
"everything above" reach took in the arms' shoulder caps (above 0.78 of
stature the arm's points count as body), the deltoids 25 cm from the
axis at the armpits against 18–20 cm for the shoulders and hips, which
set every section below them 28 cm out at the sides; and pushed out
without taking any length back, the circle was then 1.62 m around for
1.47 m of hem. Above the crotch the torso is in the way and seams closing
across a gap pull the cloth over it; below it nothing lies between the
legs. There, for a garment alone, the start surface goes over (within
8 cm below the crotch) to a section, sampled every 5°:

- outside, by the placement gap, the torso above it without the arms'
  shoulder caps (points above 0.78 of stature, farther out than the
  shoulder joint and within the arm's radius of its axis carried on up),
  and the whole body within 3 cm of its own height;
- a circle of the garment's own radius pushed out where the body reaches
  farther, the circle taken in (at the front and the back, where the
  body leaves room) until the section is as long as the garment; only
  where the body's outline plus the gap is longer do the seams start
  open (the long dress 11 cm at most, below 0.5 m);
- arc lengths kept along the section, not along a circle at the radius
  reached (the fixed-point steps above are exact only on a circle).

The gap is kept: narrowed down to 5 mm where the cloth was short, the
jeans' waistband, placed 38 mm out to start outside the rest of the
jeans, started inside them and its button stayed 2 cm open. Applied above
the crotch as well, these changes moved every fitted top's start: a
T-shirt was still moving at 2 cm/s after 4 s on the GPU, a sleeve's
elastic hem stayed 4 % long, and a shirt tucked into trousers showed
through them.

An earlier fixed flare (radius growing 0.35 m per metre) started an A-line
hem at 2.5 m around for 1.56 m of cloth: the seams pulled it in and the hem
buckled inward. With the garment's own width it hangs as an A-line.

Where a seam must close a gap at the start, it pulls the cloth straight
across the gap, inside the circle. The skirts placed their two backs by
their middles at 120° and 240°, as if the three pieces were equal: the
front is half the hem, so a 30° gap opened at the centre back, and the
seam closed it between the legs, where the back caught in a fold. The
fold went unnoticed while the cloth kept fluttering (§5): the flutter
shook it partly loose.

- The skirt templates now place their backs by their centre-back edges,
  side by side at 180° (`centre_x_mm`): the seam over the gap between the
  legs starts closed, and the gaps the flare leaves at the waist close
  at the side seams, over the hips. The back hangs free.
- `garment.arrange` places pieces side by side, each taking a share of
  the turn in proportion to its width (backs at 135° and 225°: centre
  backs meeting at the hem). Higher up the body's reach sets a larger
  radius, so they overlap a little there rather than gap; the waist
  starts looser than the templates' and a slight inward dip remains at
  the centre-back hem. Placing each piece by its seamed edges in general
  is left for later.

Flared pieces (M56, spec 45). A circle skirt's sector and a circular
flounce are cones laid flat. On the cylinder above, a ring sector hung
its arc's ends as far below its middle as the arc sags (57 cm on a
GarmentCode flounce 3 m long, under the floor) and its width across the
arc's hollow went around the body (a ring 2.4 m in radius, seams 4 m
apart); a half circle skirt, whose sides are horizontal, started its
waist as a smile, side seams 15 cm open. Now a piece around the body
whose edge is an arc bulging down (its samples within 1 % of the circle
fitted to them [28]), the whole piece outside the circle, the edges on
it covering 90 % of the piece's angle about its centre (`FLARE_COVER`),
that angle's middle within 15° of straight down (`FLARE_TILT`) and
spanning at least 45° (`FLARE_MIN_SWEEP`; no template comes near),
starts on its cone. Without the last two, the half bodices of 70 of the
corpus's 100 patterns passed: a round neckline is such an arc, the
bodice outside it from straight down to the shoulder across, a quarter
of a cape, but it hangs from its shoulders: it stays on the cylinder.
There the arc is at the placement height, a point at
distance `ρ` from the centre `(ρ − R)·cos α` lower and `ρ·sin α` out,
its angle about the centre kept as arc length `ρ·φ`. The flared pieces
of a garment whose tops are within 5 cm share a turn: `sin α` is their
summed sweep over 2π, at most 1. Laid flat (`sin α = 1`, two half
circles) at the waist the ring cut through the hands of the standing
body and its hem caught on one; the cone opens 30° at most
(`FLARE_MAX_SIN` = 0.5) and past it each row is a section of 8 waves
(`FLUTES`) about the 30° cone, as deep as its length needs, pushed out
where the body is wider (`fluted_section`): the skirt starts in the
folds it falls into, lengths along the pattern kept. A fluted skirt worn
over another starts in its folds (`Flutes`), 8 mm out across the cloth
(`NEST_GAP_M`): started outside the whole reach of the other, its
crests, it was a smooth ring too wide for its cloth, its side seams 45 cm
open (54 cm on a third skirt), and they snapped shut through the others
in the first frame. Flared pieces leave
the garment's circumference to the others and do not go over to the
section around the legs. On the corpus (M51, 100 patterns, 5 s each),
22 patterns have flared pieces (flared skirts, flounces, a curved
waistband, flat collars); against the same code without M56, no dress
is thrown up any more (2 before), 21 patterns are clean (19), 41 slide
(42), 41 are not settled (46), 50 keep a seam open over 10 mm (50); 65
of the 78 others drape bit for bit as before, the rest (mostly garments
that slid to the floor) change by the floor's pre-stabilisation.

Sleeves and trouser legs (M18). Around an arm a panel starts as a closed
tube at its own width / 2π, and the collisions push it out where the arm
is thicker. Starting outside the arm's reach (plus the placement offset,
or even 5 mm) opened a 23 cm cuff into a 145° part of a tube, and a
men's sleeve 15 cm wide at the elbow; the seams closed them across the
arm in a few frames and caught a fold on one arm. The reach (the
farthest arm point from an axis not quite centred) overstates the arm.
The forearm's axis now aims from the elbow at the middle of the wrist,
the thinnest part of the forearm: the principal axis of the short band
below the elbow was off by tens of degrees.

Sleeves of several pieces (M57, spec 46). Our templates cut a sleeve in
one piece; GarmentCode cuts it in a front and a back, and as a tube of
its own width each half was a whole turn of half the radius, partly
inside the arm, its seams with the other half across the arm: snapped
shut in the first frame they threw the sleeve out as a flap beside it.
An arm's pieces now form tiers from the shoulder down (`stacked`: a
piece joins the tier above when it overlaps it along the arm by more
than half the shorter of the two). At each height the tier's pieces
that reach it lie side by side in the order of their placement angles,
the radius their widths together / 2π, the whole turned so their
middles sit, on average, at their angles (`shared_turn`); a single
piece is its own tube as before. A tier more than 1 cm (`ARM_GAP_M`)
below the end of the one above moves up to it, with the tiers below:
GarmentCode lays cuffs out up to 15 cm down the arm from their sleeve,
and the seam pulled them up across the gap. Tiers matter: a cuff moved
onto the hem and sharing the turn there with the sleeve put its corners
15 cm from the hem's. A row at a piece's end meets the other pieces of
its tier within 0.5 mm (`ROW_SLACK_MM`): rounding dropped a partner
there and that corner started on a tube of its own. On the corpus (100
patterns, against main the same day): 47 clean (39), widest seam open on
a sleeve or a cuff on 13 (21), 28 with a seam open (37); 48 patterns
unchanged bit for bit. Tried and dropped: a sleeve piece's top measured
on the arm's axis level with its corner nearest the shoulder (GarmentCode
corners lie around the slanted arm, so a front and a back came 8 mm
apart in height): it started sleeves about 6 cm farther down the arm,
away from the armhole, and the corpus fell to 34 clean; levelled from
the arm's highest corner instead, it changed nothing (46). The shoulder
tip, where four corners meet, stays 10–23 mm open on 3 patterns.

A start without crossings (M61 step 1, spec 48). A one-piece sleeve
closes into a tube only along its rows whose two ends lie on its sides
sewn to each other (within 2 mm, `CLOSING_MM`): below the top of the
underarm seam. Its cap above stays open, at the tube's radius at the
nearest closed row, as worn: wrapped as a whole turn of its own width,
the cap closed into a cone whose halves met through each other under the
arm (T-shirt 66 crossings at the start, shirt 84). The arm's axis turns
at the elbow along a quadratic Bézier from 6 cm before it to 6 cm after
it (`ELBOW_ROUND_M`, at most a quarter of the upper arm): turned at a
corner, a long sleeve's rows inside the elbow started through each
other (4 to 8). Around the body, a piece's start goes 6 mm
(`PIECE_GAP_M`) outside where the pieces of its garment it hangs over
start: those whose top is more than 1 cm lower, unless the two are
sewn along a side running down one of them (a front and a back at the
side seam). The pieces are wrapped lowest top first. A hood started at
the back's offset, but the back rises to the neck, and the hood's halves
went through its shoulders (about 620 crossings); farther out (42 mm
instead of 30) it still did. Leaving out the side-sewn pairs matters: a
front pushed outside its back opened the side seams 11 mm. On the corpus
(100 patterns, against main the same day): 44 clean (47, mostly flips at
the 10 mm seam and settling thresholds, both ways), crossings at the end
9 238 (9 825), mean widest seam 9.8 mm (9.8). Tried and dropped: a
GarmentCode two-piece sleeve's cap left open too (the same rule on each
piece; 41 clean, seams 11.2 mm on average).

The hoodie's crossings (about 50 at rest since M50, open after M65) were
not its knit's: drawn on the drape, all lay in the hood (2026-12-14).
Started with its top just over the head, the hood had its neck edge 10 cm
below the neckline, wrapped around the shoulders, its edges stretched up
to three times their length; in the first frame it sprang back into a
flat heap at the nape, its halves through each other and through the
back. It now starts with its neck edge at the neckline, standing around
the head. Crossings after 1.5 s, mean of 16 starts moved by 10 µm: 65 to
3 on the CPU, 83 to 3 on the GPU; with joggers under it (6 starts) 93 to
39 and 83 to 51, some of them the joggers'. The other knit templates have
0 to 3, the joggers alone 22 on the CPU (a waist folded over at the back,
on some starts) and 2 on the GPU.

Around the legs (spec 48, "Step 1, trousers"): a leg's elastics (a
waist, an ankle) start gathered, the cloth at their ratio of its width
on them and its own width 4 cm away (`ELASTIC_BAND_MM`); a piece placed
at another offset than the leg's largest piece (a pocket facing, a
back pocket) starts on that piece's rows at its angle, its offset
farther out, and is left out of the leg's circumference; a piece's
share of the half turn round the hips is read below the top of its
side seam (a back's waist slopes up to the centre back), and from its
inner edge's top (a back under a yoke). The joggers' fronts and backs
started through each other (67 crossings) and ended so (73), which
held them up: started clear, they slid until their hems lay on the
floor, until their waist elastic was cut shorter than the waist (90 %,
spec 11).

Around a leg (`left_leg`, `right_leg`) a trouser piece
starts:
- below the crotch, as a sleeve around the leg's axis: the line through
  the middles of the thigh (0.34 of stature) and the shin (0.10), slices'
  bounding boxes. A principal axis of a thigh band tilted the legs: a
  male body's genitals reach down to 0.40 of stature, and a shorter band
  was too squat to have one. The reach is the body's on that side near
  the piece's own height (±3 cm), not everything above it as for a skirt;
  the hips then started the legs twice as wide as they are cut;
- above the crotch (the lowest body point on the median plane), around
  the body: the piece's centre front or back edge at 0° or 180°, the
  front and back of a leg sharing the half turn in proportion to their
  widths so the side seams meet. Wrapping the whole piece around its
  leg's axis there covered half a ring: the side seams started 10–40 cm
  apart and pulled the waist down to the hips on a male body;
- blended over 8 cm above the crotch; cloth that would cross the median
  plane is pressed flat 6 mm from it, in front of (or behind) the body.
- A piece's share of the half turn is measured against the leg's
  circumference no higher than the lowest top of the leg's pieces
  (2026-11-19). Above the front's top, a trouser back (which rises
  higher) is the whole circumference of its leg, narrowing to nothing at
  its top, so its share exploded there: the back's waist started in
  front of the body (edges stretched 10–15 times) and was dragged back
  round it, through a shirt tucked in. That drag also cinched the waist:
  placed right, the trousers settle where the body is as wide as their
  waist (drafted at the body's, without ease), lower than before; at the
  template's former length (0.565 of the stature) the men's L hem lay on
  the floor. The template's length is now the waist's height less 4 cm:
  at rest the hem is about 2 cm above the floor on the men's L and the
  women's M (`tests/templates.rs`), and on the floor on a women's 52,
  whose trousers settle under the belly (the waist's hold is open).
Trousers hold at the waist by friction alone (no ease there): the CPU and
GPU contact solvers settle them about 3 cm apart, both at rest.

### Several garments (M19)

Each garment has its fabric (one `FabricParams` per garment, triangles
indexed by their piece's garment). Garments start in layer order, each
`LAYER_GAP_M` (25 mm) further out per garment under it, and at least
`LAYER_GAP_M` outside where the garments under it start (a profile of
their start positions around the body's axis, as the body's). Loose
trousers start wider than the body plus 25 mm at the front and back of
the hips: a T-shirt over them started only 6 mm outside there, within
the 20 mm particles keep apart, and was pushed through them on the
first frame (`tests/garments.rs`
`a_t_shirt_starts_outside_the_trousers_all_around`). A T-shirt about
as wide as the trousers at the hips then starts stretched around them
and still shows through them in places once draped. With several
garments, pieces around the body start just outside it (5 mm) near their
own height, not at their placement offset outside everything above them:
both open the side seams (12–22 cm on the shirt), and a seam closing
across a gap cuts straight through the garment underneath.

Close layers (2026-11-19, `r3d_sim::layers`). Particle repulsion kept
two garments two radii apart (0.4 of the spacing each, 20 mm at 25 mm):
fitted trousers could not leave 2 cm for a shirt under their waist, a
shirt tucked in was pushed out within a frame, and two garments worn one
over the other showed through each other where they touched. Between
garments, repulsion gave way to point–triangle contacts [6]: a particle
is kept on its side of the triangles of the other garments, its
thickness plus theirs plus 2 mm (`LAYER_SKIN`) away, by an XPBD
inequality constraint on the particle and the triangle's corners (normal
held constant), with Coulomb friction in positions as for the body.
Within a garment, particles still repel each other. Each point below
fixed a way the shirt ended outside the trousers, found by tracing the
particles that did, substep by substep:

- **Sides from the layer order.** Garments are numbered from the body
  out and every triangle faces out of its garment (the pattern is seen
  from its right side on the body, the arms and the legs, mirror copies
  included: checked on every template). A particle of an outer garment
  belongs on the side an inner garment's triangles face, and the other
  way round. Remembering the side a particle started the frame on locked
  in every crossing of the first frames, when the seams close at up to
  20 m/s.
- **Gathered again when the cloth moves.** Candidates come from a spatial
  hash [8] at the start of a frame, and again whenever a particle has
  moved half the 1 cm margin since: half the cloth moves more than 1 cm
  in the first frame, up to 19 cm. The hash holds the triangles, by one
  point each, its centre (`layers::Probe`; several for a triangle over
  1.5 times as wide as the median one, or a seam's bridge). Found by
  their corners, they were met three times, in cells as wide as the
  longest edge anywhere in the cloth: one edge of 17 cm made a frame of
  a ball gown take seconds.
- **Crossings stopped, old ones undone slowly.** A particle that crossed
  a triangle's plane during the substep is stopped at once, as by any
  contact. One already on the wrong side when the substep began (up to
  2 cm deep, `RECOVER`) comes back at 0.5 m/s (`RECOVERY_SPEED`): pulled
  back at once, it left at 36 m/s and tore the seams; moved back without
  the speed of the move (pre-stabilisation [7]), it dragged its
  neighbours through and six times more cloth ended on the wrong side.
  The speed counts from where the particle was at the substep's start
  (`layers::recovery`, 2026-12-14), as for a closure: a push of at most
  0.28 mm on top of what the membranes had just done lost to them where
  the shirt was gathered into a bulge (they pushed it out by 0.5 to 0.75
  mm a substep), and a point stayed 6 to 11 mm outside the trousers for
  good (on the GPU 3 drapes of 32, up to 4 points; the CPU could not
  bring them back either). The particle coming back moves alone: shared
  with the triangle's corners, its push was diluted by the GPU's
  averages (1 point left in 2 drapes of 32).
  It is not pulled back over a fold of that garment turned over (some of
  its triangles near it have the particle on their right side), nor
  through a triangle at a free edge of the cloth (a waistline, a hem):
  a garment passes from outside another to inside it around its free
  edges, and pulled back there a shirt bloused over the waistband fought
  the trousers without end. Past a free edge a particle lies over no
  triangle (elsewhere up to 20 % of the triangle past an edge counts, for
  creases).
- **Cloth hanging free is left alone once sewn** (M69, 2026-12-15).
  Coming back is safe where the body is behind the cloth. In the folds of
  skirts worn over each other it feeds on itself: a point pulled back
  through one wall of a fold comes out through the next and drags others,
  and the outfit flies up in a knot (two circle skirts: from no crossing
  to 100 000 in a second; a T-shirt, joggers and a hoodie: 3 400
  crossings on average over 16 starts moved by 10 µm, 111 since). So what
  comes back depends on how the triangle lies (`layers::Lie`):

  | The triangle | What comes back through it |
  |---|---|
  | within 2 cm of the body | any particle, as above |
  | up to 2 cm farther, the body right under it | one seen to be through |
  | farther, hanging free | one seen to be through, while the seams close |

  New crossings are stopped everywhere, and free cloth needs no more (two
  circle skirts stay at none). A particle is seen to be through when, the
  first time one of its edges goes through that garment, it leaves from
  the wrong side (`goes_through`; an edge cutting across a fold has both
  ends on the right one). Each row was needed: without the third, what
  got through before the cloth reached the body was closed over, and a
  tucked shirt showed through the trousers in 5 starts of 16 (none of 64
  with it, as before); without the second, crossings between a shirt and
  trousers built up as the body walked (345 after 5 s, 141 before M69,
  about 120 with it; the same at 4, 6 or 8 cm). Tried in free cloth and
  dropped, each still blowing up: coming back when seen to be through, at
  any time; the push shared with the triangle; a tenth of the speed; only
  after the sewing; any particle while sewn.
- **Seams bridged while open.** A seam still closing leaves a gap no
  triangle covers: the shirt slipped through the trousers' centre back
  and the seam closed over it. Two contact-only triangles span each
  stretch between consecutive sewn pairs, while the seam is open wider
  than 5 mm and they face as the cloth they continue: over a closed seam
  they are slivers facing either way, and one facing in pushed the shirt
  out.
- **Turned-over cloth takes no part.** Near the body, a triangle whose
  normal points into it (cosine below −0.5 with the body's outward
  normal) is the inner sheet of a fold: which side of it another
  garment belongs on is not known. Taken by the layer order, the turned
  sheet of a shirt's fold at the centre back was pushed out through the
  trousers, a few millimetres a substep.
- **Seams and fastenings pushed as one.** A pushed particle moves with
  the particles sewn or fastened to it that have closed to within 5 mm,
  as one particle of their summed mass (as in self-collision): pushed
  alone, the top of a fly zipper over a tucked shirt opened by 8 mm.
  On the GPU the push is computed with the group's mass too, and the
  averaged pushes go through `self_apply`, which adds a particle's
  welded partners' pushes to its own.
- **Shock propagation.** The inner cloth of a contact that rests on the
  body does not move; the outer one takes the whole push (Guendelman et
  al. [23]). Pushed by its share, a light shirt went into the body, the
  body (solved last) pushed it back out, and the trousers' waist crept
  through it by a millimetre per substep.

A shirt under trousers drapes tucked into them and a T-shirt over them
hides them, on both solvers (`tests/garments.rs`: no shirt seen through
the trousers from the front or the back, from the hips to under the
waistband; the same on the GPU, on 32 starts moved by 10 µm). Garments still start `LAYER_GAP_M`
(25 mm) apart: at 10 mm, more than twice as much of a tucked shirt
started outside the trousers. Not done: edge–edge contacts (two edges
crossing where no vertex is over the other cloth); contacts within a
garment (its folds stay a particle diameter apart).

Below the crotch, cloth pressed against the median plane stays where it
is (nothing lies between the legs): pushed in front of or behind the body
as above the crotch, the back crotch point started 18 cm behind the front
one and the inseam swept through the gap.

### Self-collision

- **Current** (`selfcollide`): particle–particle repulsion [7]. Each
  particle is a sphere of radius 0.4 × the median rest edge length (≈ 10 mm
  at 25 mm spacing), so one layer cannot slip between another's particles.
  Pairs closer than 4 radii *along the cloth* (bounded Dijkstra over mesh
  edges and seams, at build time) never collide: they touch because the
  cloth folds, and repelling them would stiffen ordinary folds. Candidate
  pairs come from a spatial hash [8] once per frame (with a 1 cm margin
  for motion) and are resolved every substep, sorted for determinism.
  Particles sewn together (seam groups, by union–find) that have closed to
  within a radius move as one particle of their summed mass when pushed:
  contacts are solved after the seams, and pushing one side alone held a
  seam open by ≈ 2 mm where a fold of the cloth lay on it.
- Consequences: layers stay apart by up to one particle diameter (less
  where particles nest in each other's gaps, ≈ 8 mm on a regular grid), so
  folds look slightly puffy; it costs ≈ 1 ms per frame on the skirt.
- **Later**: point–triangle contacts within a garment too (they hold
  layers of different garments since M19, see Several garments), and
  edge–edge contacts [6]. Tried with Offset Geometric Contact (Chen et
  al. 2025) and per-vertex displacement bounds (Wu et al. 2020) in M45;
  stopped at its gate (spec 39, Status, with the numbers and lessons).
- **Crossings after sewing** (found 2026-11-30, M45): the drape places
  pieces overlapping where they will be sewn (an A-line skirt starts
  with 418 edge–triangle crossings within a garment, all within 8 cm of
  a seam along the cloth). Some are not undone by the sewing, and the
  drape makes more (a fold slipping between particles): the repulsion
  knows no side and holds them. Undone since M50, below.

### Untangling (M50)

Cloth caught through itself looked crumpled and stuck, and had to be
torn loose with the grab (spec 42). Counted on a 26-garment test
collection (edges crossing a triangle of their own garment, away from
seams and from the pairs the repulsion leaves out), after 3 s: 20
garments with crossings, up to 270 (a hoodie), their number fixed from
the end of the sewing on. `r3d_sim::untangle` undoes them, after
Baraff, Witkin and Kass, "Untangling Cloth" (SIGGRAPH 2003):

- **When**: from the drape's start for up to 3 s (`UNTANGLE_TIME`), and
  again for as long on `Solver::untangle` (the app's Untangle button)
  and on a drape continued after an edit. Once the sewing is done
  (0.6 s) it stops when no crossing was found for 10 frames, or when 30
  frames went by without fewer crossings than ever before
  (`STALL_FRAMES`): pushing on what does not come undone held a jeans'
  seam open and kept a sleeve's elastic hem from gathering.
- **Finding the crossings**: at the start of each frame, every mesh edge
  against the triangles of its own garment near it (a grid of cells
  twice the median edge, sorted cell hashes, in parallel). Not counted:
  an edge and a triangle sharing a particle or a seam group, or near
  each other on the cloth or lying on each other on purpose (the
  repulsion's excluded pairs: a buttoned band, a zipper's tapes).
- **Only crossings that last**: an edge is untangled once found crossing
  3 frames in a row (`MIN_AGE`). While the seams close (up to 20 m/s)
  pieces pass through each other and mostly come out by themselves
  within a few frames; pushed at once, joggers went down another way
  (their waist 3 cm lower, the cuffs on the feet).
- **Which end went through**: the crossing edges are cut out of the
  cloth's graph (mesh edges and seams). Where they cut a part of the
  cloth off (a closed line, or one from a free edge to a free edge of
  the same cloth), the end in the smaller part went through. Where the
  line ends at the other cloth's free edge nothing is cut off; the end
  with less cloth within four rings of mesh edges around it went
  through, if it has less than 70 % of the other's; otherwise neither
  moves.
- **Going back**: that end is pushed back through the triangle it
  crosses, to 2 mm past it on the side of the edge's other end
  (`UNTANGLE_GAP`), at most `RECOVERY_SPEED` (0.5 m/s) per substep, the
  mean of at most two pushes per particle, after self-collision. It
  moves alone with its welded seam partners, as on the GPU, where a
  push is gathered per particle. At the next frame the cut line has
  moved a ring in. The gap is not the cloth's thickness: a quilting's
  loft counts in it, and pushed 4–8 cm a puffer's cloth went through
  the next channel.
  The speed counts from the substep's start too (2026-12-14): capped
  from where the membranes had left the particle, the push lost to them
  in gathered cloth, and knots stayed. Crossings after 2.5 s, mean of 8
  starts, with the same change between garments: on the CPU joggers 21 to
  0, a shirt under trousers 10 to 0, a T-shirt over jeans 88 to 65; on
  the GPU a hoodie over joggers 50 to 28 (39 with the damping of §4,
  within the spread between starts), a shirt under trousers 38 to
  24, a T-shirt over jeans 150 to 112. The GPU now untangles before the
  contacts between garments, as the CPU: after them, it pushed the shirt
  through the trousers. Corpus (100 patterns, one run each, with the
  damping of §4): crossings 7424 to 3471, median 14 to 0; 42 patterns
  clean (39), 34 not settled (47), 17 sliding (17), 26 with an open seam
  (23; 21 without the damping: spread between runs or a small cost of
  it, not told apart).
- **Repulsion off across a crossing**: an edge's two ends and the
  corners of the triangle it crosses do not repel each other while it
  is undone (Baraff et al.): the spheres would hold them crossed.
- **GPU**: analysed on the CPU from the positions read back at the end
  of each frame; per particle, rows of the pairs not repelled (12 at
  most) and of the pushes (two, with the triangle's corners) are
  uploaded with the frame; `overlaps` skips the pairs, and the kernel
  `untangle` then `self_apply` push, after self-collision.
- **Measured** (the 25 draped garments of the collection, each three
  times with its start moved by 10 µm, crossings after 3 s): 3 741
  without, 653 with. Two hoodies 205–262 → 2–29 and 158–240 → 1–9,
  trousers with pleats 125–167 → 4–20; a T-shirt, cargo trousers, wide
  trousers, a long dress → 0. Left: quilted and heavy cloth (a puffer
  27–57 → 43–49, a work overshirt 21–41 → 8–92 once in three). The
  drape is chaotic: 10 µm at the start moves these counts by tens.
  Tried and dropped: no `MIN_AGE` (889, and a smocked dress once at
  103 against 6–9 without untangling), 6 frames (790); untangling only
  after the sewing (1 649: the knots made while sewing set), or only
  the crossings that cut a part off while sewing (1 151–1 341); pushing
  a particle and the triangle together; letting no particle be pushed
  and crossed at once (1 484).
- **Cost**: only while untangling. The analysis takes about 5 ms per
  frame on a hoodie (3 900 particles) and 20–30 ms on a smocked top
  (16 000), on the CPU, while the GPU waits (measured with other drapes
  running on the same machine: an upper bound).
- **Counted at the end** (M59): `untangle::crossings` counts the same
  crossings on any positions, however long they have lasted; the
  `simulate` step reports it as `crossings` and the corpus report sums
  it (spec 43).

### Objects: weightless, stuffed (M46)

An object project (spec 36) has no body. Its scene is **weightless**
(`SimScene::weightless`: no gravity, no ground), so the cloth keeps the
shape its seams give it instead of hanging in folds.

- **Stuffing** is a pressure `p` (`SimScene::pressure`, up to 400 Pa)
  on the cloth closed all around: each such triangle is pushed along its
  area-weighted normal `(b − a) × (c − a) / 2`, towards its right side,
  a third to each corner [1, 27] (`solver::stuffing`; the GPU kernel
  `inflate` gathers it per particle over its triangles, before
  `predict`). On a closed surface these forces sum to no force and no
  torque. A triangle is stuffed when its piece of cloth, joined by seams
  and closures (union–find), has no free edge (`Model::inflated`); an
  open part pushed on every face but its mouth would fly off, so a bag
  is never stuffed. The pressure grows from the end of the sewing ramp
  over as long again (`solver::inflation`): pushing cloth not yet closed
  would push it apart.
- **Inertia and damping.** Without weight the shape at rest does not
  depend on mass, but its dynamics do: 400 Pa on 120 g/m² cotton is an
  acceleration of over 300 g, and the cloth, corrected that hard every
  substep while stretched, fluttered and spun (a position correction
  conserves angular momentum only to first order: on stretched cloth
  that turns, `λ Σ gᵢ × vᵢ` feeds the turn). A weightless scene's cloth
  moves as if 30 times heavier (`WEIGHTLESS_INERTIA`) and is damped at
  least 5/s (`WEIGHTLESS_DAMPING`): it settles in about a second.
- **No drift, no spin.** Nothing outside acts on a free object, yet it
  drifted a few centimetres a minute: corrections smaller than a
  position's last bit (positions near 1 m, `f32`) round unevenly and
  add up to momentum. At each frame the rigid motion of the free
  particles (mass-weighted mean velocity, and the spin `I⁻¹ L` about
  their centre of mass, `solver::Drift`) is taken off their velocities:
  exactly on the CPU, from the last frame's motion on the GPU (read
  back anyway), at the first substep's `predict`. Pinned particles are
  left out: a bag hung from pins does not swing about them either.
- Checked by `a_stuffed_cushion_swells_smooth_and_stays_put` and
  `an_open_bag_is_not_stuffed` (§8) on both backends, and
  `a_stuffed_cushion_is_round_and_smooth` on the cushion template.

### Known issues


- **Real time with little headroom on the CPU.** The three-piece skirt
  (1 700 particles, 30 substeps) steps in about 14 ms per 16.7 ms frame
  on an Apple M-series laptop, most of it the serial constraint solve.
  The app now drapes on the GPU (§6, §7). Next
  speed-up: fewer substeps once convergence improves. With damping set to
  0, kinetic + gravitational energy decreases steadily: the solver is
  stable; a sheet hung by two corners needs about ten seconds to come to
  rest.
- **Fabric presets are first estimates** (§3). Cotton's bending length
  (≈ 2 cm) is plausible; calibrate all presets against simple physical
  tests (cantilever bending length, drape coefficient) when comparing
  garments with real ones.

## 6. Parallelism and determinism

- **Contacts** are independent per particle and run in parallel with
  rayon: one dispatch per substep, identical results for any thread count
  (tested). (Before the SDF they were a closest-triangle search and 60 % of
  a step.)
- **Constraints** are solved serially (Gauss–Seidel, fixed order). Splitting
  them into independent sets by graph colouring and solving each colour in
  parallel was measured on the skirt (1 700 particles, 11 membrane + 20
  hinge colours, 30 substeps): ≈ 1 000 parallel dispatches per frame of a
  few tens of µs each made it twice slower than serial (45 vs 22 ms/frame).
  It becomes worth revisiting for much larger meshes, or with one dispatch
  per substep over a whole colour set (e.g. on the GPU).
- **Deterministic**: fixed substeps and constraint order, no reductions
  whose order depends on thread scheduling.
- Memory layout: struct-of-arrays (`Vec<Vec3>` for positions, previous
  positions, velocities, inverse masses), constraints in flat arrays per
  type.

### On the GPU (`r3d-sim-gpu`, M17)

The same model and substep on wgpu compute, one WGSL module with a
kernel per stage:

- **Constraints in colours.** Membranes, hinges and seams are each split
  by greedy graph colouring into sets that share no particle (≈ 7, 15
  and 3 colours on a garment); a colour is one dispatch, so the sweep is
  still Gauss–Seidel, in colour order instead of index order. The ≈ 1 000
  dispatches per frame that made per-colour parallelism twice slower on
  the CPU (above) cost ≈ 4 µs each on a GPU.
- **Contacts gather.** Body contacts, the edges kept out of the body and
  self-collision are computed per particle from what it reads (Jacobi),
  then applied, so no two invocations write one particle; no atomics on
  positions.
- **Self-collision.** Candidates come from a spatial hash rebuilt on the
  GPU once per frame [8] (count, prefix sum, scatter), each particle's
  list kept sorted by index (32 at most), so a run is deterministic on a
  given GPU; they are the CPU's pairs exactly (checked). The pushes are
  gathered and a pair is scaled by 1 / the larger contact count of its
  two particles, the same on both sides. Averaging each particle by its
  own count (constraint averaging [7] §4.2) moved the two sides of a pair
  by unequal impulses: tangled cloth propelled itself (a sheet hung from
  a held corner whipped at 10 m/s, against 2 m/s on the CPU). Particles
  sewn together and closed move as one, as on the CPU: each adds the
  pushes of its welded partners.
- **Contacts between garments** (§5, Several garments): a particle's
  candidate triangles (24 at most, sorted) come from a hash of the
  triangles, its own.
  Whether the cloth has moved enough to gather them again is a flag its
  kernels read: the GPU cannot leave out a dispatch on its own, so
  a check costs its dispatches even when nothing moved. A contact pushes
  a triangle's three corners, which other invocations push too: the
  pushes are summed with integer atomics (units of 0.1 µm, a sum that
  does not depend on its order) and averaged per particle (Jacobi),
  over-relaxed by 1.5 [7] §4.2: averaged alone, a tucked shirt pressed
  between the trousers and the body slipped out through them over a few
  substeps at their centre back, where the CPU's sweep held it.
- **Per frame**: one command buffer (the substeps' uniforms in 256-byte
  slots, dynamic offsets), then positions and velocities read back for
  the views and the statistics. Device or validation errors become a
  `StepError`; the app then carries on from the last positions on the
  CPU.
- **Rebuilds** (every 100 ms while a pattern edit is dragged during a
  drape): the kernels are compiled once per device (`GpuContext`, about
  0.3 s the first time, 25 ms once the driver has cached them) and the
  body's distance field (~7 MB) is uploaded once while it is the same;
  a new solver then costs ≈ 5 ms on top of the model's 5 ms.
- **Where it runs**: the app on its one shared device; headless
  `simulate` (CLI, MCP) on the CPU, so a cached drape is reproducible.

## 7. Performance targets

Reference machine: 8+ core desktop or laptop CPU (Apple M-series, recent x86).

| Scene | Particles | Target | Measured (2026-11-15, M-series, 30 substeps) |
|---|---|---|---|
| Skirt on avatar | ~4k | ≥ 60 fps, 15 substeps | 31 ms/frame (sheet on a sphere, `cargo bench -p r3d-sim`); the 1.7k-particle skirt: 14 ms |
| T-shirt on avatar | ~10k | ≥ 30 fps, 15 substeps (stretch: 60 fps) | 70 ms/frame |
| Dress | ~20k | ≥ 15 fps interactive; GPU backend later for 60 fps | — |

The CPU was about 2× off: 30 substeps are needed for the membrane to
converge (§4), and the constraint solve is serial (§6).

M17 targets the starter garments at the default 25 mm spacing:
T-shirt ≥ 60 fps, dress ≥ 30 fps. `cargo bench -p r3d-sim-gpu`
(2026-11-17, RTX 2080 + 16-thread x86 CPU, 30 substeps, after 1 s of
draping):

| Garment | Particles | CPU | GPU |
|---|---|---|---|
| T-shirt | 1 776 | 29.7 ms/frame | 5.4 ms/frame |
| Dress | 2 264 | 36.7 ms/frame | 5.3 ms/frame |

In the app, sharing the GPU with the views, the T-shirt steps in 7.8 ms
and the views keep 60 fps. The GPU cost is per dispatch (≈ 42 per
substep), not per particle: the dress meshed at 2.3k, 4.4k and 6.5k
particles steps in 5.4, 5.7 and 6.2 ms. Fewer substeps (VBD [12]) or
fewer colours (one kernel over all constraint kinds) are the next levers.

Contacts between garments (M19) cost three dispatches per substep (the
pushes, their average, their application with seam partners), and the
check whether to gather their candidates again six more; checked every
substep it made a shirt and trousers (5 052 particles) 6 ms slower, so
the GPU checks every substep only while sewing (0.6 s) and every fifth
after. The shirt and trousers stepped in 13.9 ms on the GPU (RTX 2080; 6.2 ms
with the contacts between garments off), and in about 120 ms on the CPU.
One hash for self-collision and these contacts, its cells as wide as the
longest reach, was most of it, and grew with the cube of the longest
edge: the triangles now have their own (M69, §5).

M69 measures a ball gown: leggings, a silk dress, two tulle circle
skirts and an organza one (RTX 2080, Ryzen 3700X, 2026-12-15, median per
frame of the solver alone; the skirts' mesh was too coarse before, §2):

| | Before | After |
|---|---|---|
| Particles | 20 023 | 29 194 |
| GPU, while sewing (0.6 s) | 1.8–4.1 s, flying up | 78–150 ms |
| GPU, sewn | never in place | 32 ms |
| CPU, over 5 s | not measured | 1.1 s |

Half of the 32 ms looks for the contacts between garments. Shirt and
trousers over 2.5 s, averaged over 8 to 16 starts: 54 to 16 ms on the
GPU, 259 to 105 ms on the CPU.

Not measured yet: Apple M-series (Metal), Linux (Vulkan).

Budget per 30 fps frame: ≤ 20 ms solver, ≤ 3 ms rebuild of the spatial hash,
with the rest left for rendering and UI. Rebuilding the scene after a pattern
edit takes ≤ 50 ms for a T-shirt, so editing stays fluid. `criterion`
benchmarks track these numbers per release.

## 8. Validation scenes (regression tests)

1. Hanging square pinned at two corners. Checks: sag within range of the
   material, no NaN, energy decays.
2. Cloth dropped on a sphere. Checks: no penetration beyond `h/2`, rest state
   reached.
3. Two panels sewn into a tube. Checks: seam gap < 1 mm after the sewing phase.
4. Skirt on the default avatar. Checks: no penetration, hem height stable,
   frame time within budget (benchmark).
5. Anisotropy check: the same panel hung by its warp vs its weft gives
   different elongation, in the right order.

The scenes and their checks live in `r3d-sim/tests/reference` and run on
both backends (the GPU's tests include the module), with stacked sheets
and a grabbed corner. `r3d-sim-gpu/tests/garments.rs` drapes every
starter garment on both and checks the template criteria (nothing inside
the body, triangles not cut into it, seams closed, the T-shirt at rest)
and that the GPU drape ends within 2 cm of the CPU's (it is within a few
mm).

### Reading the fit (M24)

`r3d_commands::fit` (spec 24) measures a drape after the fact, from the
positions alone, so the CPU and GPU results read alike:
- **Strain** of a triangle: the largest principal stretch of its
  deformation gradient `F` (rest shape from the pattern, `FᵀF`'s larger
  eigenvalue, square root) minus one [20], as Strain Based Dynamics
  writes the same `F` [4]. Not the solver's constraint error: a jersey
  T-shirt after 5 s reads 1–6 % on average per piece and up to 40 %
  under the arms, where the arms in their A pose pull the sleeves; a
  woven stays near its stretch limit (≈ 3 %).
- **Gap**: each vertex's distance to the body's triangles (closest
  point on a triangle [18], triangles bucketed in a 4 cm grid). Cloth
  that touches reads 3–5 mm (thickness and the skin margin, §5).
- **Tape**: a cut through the cloth's triangles by a plane, joined
  across seams (the seam pairs name one vertex for both sides) and
  across gaps under 2 cm; the body's cut is measured by its convex hull
  in that plane, as a tape around the body reads it
  (`r3d_avatar::measure`). At a height the plane is level; round a
  clicked point it holds the cloth's normal and leans with the way the
  cloth runs there (the smallest eigenvector of its normals' scatter in
  the tangent plane, over 5 cm: a tube's axis), the shortest closed loop
  within 20° of square to it, kept level where the level loop is at
  most 3 % longer (spec 24).
- **Length between two points**: the cut by the plane through both
  holding their mean normal; along the cloth, and pulled taut as the
  upper hull of the way in path order [24].

## 9. References

1. M. Müller, B. Heidelberger, M. Hennix, J. Ratcliff. *Position Based Dynamics.* VRIPHYS 2006 / JVCIR 2007.
2. M. Macklin, M. Müller, N. Chentanez. *XPBD: Position-Based Simulation of Compliant Constrained Dynamics.* MIG 2016.
3. M. Macklin, K. Storey, M. Lu, P. Terdiman, N. Chentanez, S. Jeschke, M. Müller. *Small Steps in Physics Simulation.* SCA 2019.
4. M. Müller, N. Chentanez, T.-Y. Kim, M. Macklin. *Strain Based Dynamics.* SCA 2014.
5. M. Bergou, M. Wardetzky, D. Harmon, D. Zorin, E. Grinspun. *A Quadratic Bending Model for Inextensible Surfaces.* SGP 2006.
6. R. Bridson, R. Fedkiw, J. Anderson. *Robust Treatment of Collisions, Contact and Friction for Cloth Animation.* SIGGRAPH 2002.
7. M. Macklin, M. Müller, N. Chentanez, T.-Y. Kim. *Unified Particle Physics for Real-Time Applications.* SIGGRAPH 2014.
8. M. Teschner, B. Heidelberger, M. Müller, D. Pomeranets, M. Gross. *Optimized Spatial Hashing for Collision Detection of Deformable Objects.* VMV 2003.
9. G. Barill, N. Dickson, R. Schmidt, D. Levin, A. Jacobson. *Fast Winding Numbers for Soups and Clouds.* SIGGRAPH 2018.
10. D. Baraff, A. Witkin. *Large Steps in Cloth Simulation.* SIGGRAPH 1998.
11. S. Bouaziz, S. Martin, T. Liu, L. Kavan, M. Pauly. *Projective Dynamics: Fusing Constraint Projections for Fast Simulation.* SIGGRAPH 2014.
12. A. H. Chen, Z. Liu, Y. Yang, C. Yuksel. *Vertex Block Descent.* SIGGRAPH 2024.
13. M. Li, Z. Ferguson, T. Schneider, T. Langlois, D. Zorin, D. Panozzo, C. Jiang, D. Kaufman. *Incremental Potential Contact.* SIGGRAPH 2020.
14. M. Li, D. Kaufman, C. Jiang. *Codimensional Incremental Potential Contact.* SIGGRAPH 2021.
15. X. Provot. *Deformation Constraints in a Mass-Spring Model to Describe Rigid Cloth Behavior.* Graphics Interface 1995.
16. S. Kawabata. *The Standardization and Analysis of Hand Evaluation.* Textile Machinery Society of Japan, 1980.
17. J. A. Bærentzen, H. Aanæs. *Signed Distance Computation Using the Angle Weighted Pseudonormal.* IEEE TVCG 11(3), 2005.
18. C. Ericson. *Real-Time Collision Detection*, §5.1.5 (closest point on a triangle). Morgan Kaufmann, 2004.
19. N. Magnenat-Thalmann, R. Laperrière, D. Thalmann. *Joint-Dependent Local Deformations for Hand Animation and Object Grasping.* Graphics Interface 1988.
20. J. Bonet, R. D. Wood. *Nonlinear Continuum Mechanics for Finite Element Analysis.* Cambridge University Press, 1997 (§3: deformation gradient, principal stretches).
21. A. Jacobson, L. Kavan, O. Sorkine-Hornung. *Robust Inside-Outside Segmentation using Generalized Winding Numbers.* SIGGRAPH 2013.
22. A. Van Oosterom, J. Strackee. *The Solid Angle of a Plane Triangle.* IEEE Transactions on Biomedical Engineering 30(2), 1983.
23. E. Guendelman, R. Bridson, R. Fedkiw. *Nonconvex Rigid Bodies with Stacking.* SIGGRAPH 2003 (shock propagation).
24. A. M. Andrew. *Another efficient algorithm for convex hulls in two dimensions.* Information Processing Letters 9(5), 1979.
25. K.-J. Choi, H.-S. Ko. *Stable but Responsive Cloth.* SIGGRAPH 2002 (post-buckling response: cloth under compression buckles at a small force).
26. L. Kavan, S. Collins, J. Žára, C. O'Sullivan. *Geometric Skinning with Approximate Dual Quaternion Blending.* ACM Transactions on Graphics 27(4), 2008.
27. Y. Mori, T. Igarashi. *Plushie: An Interactive Design System for Plush Toys.* SIGGRAPH 2007 (a sewn cloth surface inflated by an inner pressure).
28. I. Kåsa. *A Circle Fitting Procedure and its Error Analysis.* IEEE Transactions on Instrumentation and Measurement 25(1), 1976.
29. F. T. Peirce. *The "Handle" of Cloth as a Measurable Quantity.* Journal of the Textile Institute 21, 1930 (the cantilever bending test).
30. CSIRO. *FAST: Fabric Assurance by Simple Testing* (extensibility of warp, weft and bias strips at a few loads).
31. D. Harmon, E. Vouga, R. Tamstorf, E. Grinspun. *Robust Treatment of Simultaneous Collisions.* SIGGRAPH 2008.
32. M. Tang, T. Wang, Z. Liu, R. Tong, D. Manocha. *I-Cloth: Incremental Collision Handling for GPU-Based Interactive Cloth Simulation.* SIGGRAPH Asia 2018.
33. L. Wu, B. Wu, Y. Yang, H. Wang. *A Safe and Fast Repulsion Method for GPU-based Cloth Self Collisions.* ACM TOG 40(1), 2020.
34. A. H. Chen, J. Hsu, Z. Liu, M. Macklin, Y. Yang, C. Yuksel. *Offset Geometric Contact.* SIGGRAPH 2025.
35. L. Lan, G. Ma, Y. Yang, C. Zheng, M. Li, C. Jiang. *Penetration-free Projective Dynamics on the GPU.* SIGGRAPH 2022.
36. L. Lan et al. *Efficient GPU Cloth Simulation with Non-distance Barriers and Subspace Reuse.* ACM TOG, December 2024.
37. K. Huang, F. M. Chitalu, H. Lin, T. Komura. *GIPC: Fast and Stable Gauss-Newton Optimization of IPC Barrier Energy.* ACM TOG 2024.
38. D. Baraff, A. Witkin, M. Kass. *Untangling Cloth.* SIGGRAPH 2003.
39. P. Volino, N. Magnenat-Thalmann. *Resolving Surface Collisions through Intersection Contour Minimization.* SIGGRAPH 2006.
40. J. Ye, G. Ma, L. Jiang, L. Chen, J. Li, G. Xiong, X. Zhang, M. Tang. *A Unified Cloth Untangling Framework Through Discrete Collision Detection.* Computer Graphics Forum 36(7), 2017.
41. H. Wang. *A Chebyshev Semi-Iterative Approach for Accelerating Projective and Position-based Dynamics.* SIGGRAPH Asia 2015.
42. M. Müller. *Hierarchical Position Based Dynamics.* VRIPHYS 2008.
43. R. Tamstorf, T. Jones, S. F. McCormick. *Smoothed Aggregation Multigrid for Cloth Simulation.* SIGGRAPH Asia 2015.
44. R. Goldenthal, D. Harmon, R. Fattal, M. Bercovier, E. Grinspun. *Efficient Simulation of Inextensible Cloth.* SIGGRAPH 2007.
45. H. Wang, J. O'Brien, R. Ramamoorthi. *Multi-Resolution Isotropic Strain Limiting.* SIGGRAPH Asia 2010.
46. C. Giles, E. Diaz, C. Yuksel. *Augmented Vertex Block Descent.* ACM TOG 44 (SIGGRAPH 2025).
47. E. Grinspun, A. N. Hirani, M. Desbrun, P. Schröder. *Discrete Shells.* SCA 2003.
48. L. R. G. Treloar. *The Physics of Rubber Elasticity*, 3rd ed. Oxford University Press, 1975 (the stress–stretch curve of vulcanised natural rubber: nearly linear at moderate stretch, a steep upturn at large stretch).
49. A. N. Gent. *A New Constitutive Relation for Rubber.* Rubber Chemistry and Technology 69(1), 1996 (strain stiffening towards a limiting stretch).
50. J. F. O'Brien, A. W. Bargteil, J. K. Hodgins. *Graphical Modeling and Animation of Ductile Fracture.* SIGGRAPH 2002 (a plastic strain that flows once the elastic strain exceeds a yield).
51. A. W. Bargteil, C. Wojtan, J. K. Hodgins, G. Turk. *A Finite Element Method for Animating Large Viscoplastic Flow.* SIGGRAPH 2007 (plastic strain updated from the excess over the yield).

Reading order for contributors: [1] → [2] → [3] → [4] → [5] → [7] → [8] → [6].
