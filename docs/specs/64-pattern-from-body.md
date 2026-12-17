# 64 — A pattern cut from the body

Provenance: the maintainer's brief for a skintight pattern from the
avatar's surface (leggings, a catsuit, latex sleeves; 2026-12-16); the
maintainer's earlier prototype of a limb wrap (rings and meridians cut
from a body's surface, kept as his own code); public papers, cited, no
code taken: Lévy, Petitjean, Ray, Maillot, "Least squares conformal maps
for automatic texture atlas generation", ACM TOG 21(3), 2002 (LSCM);
Liu, Zhang, Yin, Xu, "A local/global approach to mesh parameterization",
Computer Graphics Forum 27(5), 2008 (ARAP): both are the methods this
spec did *not* use, and why is written below; Hormann, Lévy, Sheffer,
"Mesh parameterization: theory and practice", SIGGRAPH 2007 course
notes (the distortion measures: singular values of the map); Douglas and
Peucker, "Algorithms for the reduction of the number of points required
to represent a digitized line", Cartographica 10(2), 1973; general
garment-making knowledge (a skintight block is cut from the body with a
negative ease; leggings are a front and a back per leg).

## Status

Implemented 2026-12-16 (`r3d_geom::skintight`, `pattern.from_body`,
`pattern.from_body_preview`). Not done: the armhole and the shoulders
(sleeves are not sewn to the trunk), the neck, the feet and hands, a
gusset at the crotch (its step is open), a pattern from a posed body
(see Posed limbs).

## User story

As a maker of leggings, catsuits and latex sleeves, I want a pattern that
fits *this* body, not a block drafted from five measurements: I give a
reduction for my fabric and get pieces, sewn and placed on the avatar,
ready to drape.

## Behavior

`pattern.from_body { regions, reduction_circumference_pct,
reduction_length_pct, top_cm, seam_allowance_mm, fabric }`, one undo
step; `pattern.from_body_preview` takes the same and reports without
adding.

- **Regions.** `legs` (from the ankle, up to the waist), `torso` (up to
  the armpits; with `legs` in the same pieces, from the crotch without),
  `arms` (a sleeve each, from the wrist to the armpit). Default: all.
  The legs and the trunk are four pieces, a front and a back for each
  side, sewn at the side seams, the inseams (each its whole length) and
  the centre front and back; a sleeve is one piece closed along its
  underarm. Each piece has a vertical grainline, the seam allowance, and
  is placed around the body like the leggings of spec 11 (a leg or an arm
  for `around`) so `simulate` works right away.
- **Cutting.** The body at rest is cut by horizontal planes 1 cm apart
  (perpendicular to the arm's axis for a sleeve). In each plane the
  section's outline is cut at the seam points (the inseam and the side
  seam on a leg; the centre front, the centre back and the side seam
  above the crotch; the underarm on an arm) and the arc between two cuts
  is sampled at 32 equal steps. The ring where the two legs become one
  section is the crotch.
- **Flattening.** Each ring is laid at its true arc length, centred; the
  height of a ring along the two edges is chosen so that each edge has
  exactly the length of its chain on the body, and the rings between
  are straight lines between the two. Two pieces on either side of a seam
  are cut along one chain, so their edges are equal (to the width the
  outline is simplified to). This is *not* LSCM or ARAP: those cannot
  keep a seam's length, and a leg's two halves would not close; in
  exchange the interior is not conformal, and its shear is the distortion
  below. The outline is simplified (Douglas–Peucker, 0.6 mm), to some 70
  points a piece.
- **Reduction.** Percent, 0 to 30, default 10 for both: the circumference
  direction and the length direction shrink by that, inside the layout, so
  seams stay equal. Applied to the cut pattern only; it does not change
  the body.
- **Distortion**, reported per piece (the reduction taken out): the area
  ratio (flat over body) and the stretch factor (the largest length
  change in any direction, at least 1), minimum, maximum and 95th
  percentile, triangles turned over, the ring of the worst triangle. The
  cells across the crotch's step are left out and counted.

Measured on the default Women M at 10 % / 10 %: legs and trunk, stretch
mean 1.14, p95 1.30 to 1.43, worst 2.8 to 4.7 (the top ring, where the
waist edge is cut on a slant); area ratio p95 1.03 to 1.04; sleeves,
stretch p95 1.96, area ratio 0.64 to 3.4; no triangle turned over; every
seam's two lengths within 0.02 mm. The sleeves reach from the wrist to
somewhat below the elbow-to-shoulder midpoint region, not to the armpit.
The drape of the bodysuit in jersey for 5 s leaves some cloth through
itself and some seams open (18 mm at worst): see the notes below.

## Known limits

No armhole, shoulder or neck; the crotch step is an open edge; no feet or
hands; the interior is not conformal (the side seam is longer than the
inseam, so the stretch is about 1.4 at p95). The method is a constrained
strip, not LSCM or ARAP.

## Posed limbs

By default the pattern is cut from the body at rest (straight leg), as
real leggings are, and `simulate` drapes it on whatever pose the document
has (spec 63). Nothing in the cut reads a pose.

`from_pose: true` flattens the body as the document's pose holds it
(`Form::posed` at the end of the pose's ease). The cuts (rings, side seam,
inseam, centre lines) are still chosen on the body at rest, and each cut
point is carried to the posed body through the same triangle edge (the
same material point); lengths, ring widths, seam chains and distortion
are then measured on the posed body. So the front of a bent knee comes
out longer and the back shorter, like pre-curved leather trousers.
Sleeves are always cut at rest.

Measured with the left knee at 2.4 rad (Women M, 10 %): the left pieces
are about 55 mm taller than at rest, the right leg's are unchanged, no
triangle is turned over and the seams match. The back of the bent knee,
where the thigh and calf surfaces meet, is crumpled in the skinned body:
the back piece's worst stretch there is about 31 and its p95 stretch 2.1
(front: p95 1.7). No dart or cut-out is made there yet.

**Not solved:** the drape still starts from the cloth wrapped round the
body at rest, and follows the pose by collisions only. At 2.4 rad the
thigh cloth stays above the knee and the shin cloth bunches at the ankle,
for a pattern cut from the posed body (76 self-crossings, seam gap 4.5 mm,
max speed 2.8 m/s) as for one cut at rest (18 crossings, gap 5.9 mm). The
next step is to start the cloth on the posed body: each flat vertex is a
known point of the posed surface (the map of the flattening), which would
have to be kept with the panel (a schema change) or recomputed when the
drape starts.

## Acceptance criteria

See `crates/r3d-commands/tests/skintight.rs`: no flipped triangles,
distortion bounded, seams within 1 mm, reduction scales lengths as
asked, apply → undo → redo, a jersey drape of the leggings and the
bodysuit without NaN, bounded energy, no particle inside the body, seams
closed.
