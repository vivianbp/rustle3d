# 05 — Fabric materials

Provenance: maintainer's functional brief (2026-11-14); fabric model and parameters from `docs/physics.md` (Strain Based Dynamics, quadratic bending, Kawabata-style properties); general textile knowledge for fabric weights; latex and leather (2026-12-16, the maintainer's request): general materials knowledge for rubber sheet and garment leather, and the strain stiffening and plasticity laws of `docs/physics.md` ("Stretch fabrics and leather", Treloar, Gent, O'Brien et al., Bargteil et al.).

## User story
As a designer, I pick a fabric from a short list and see the garment behave
differently. If needed, I can fine-tune it with understandable sliders.

## Behavior
- Built-in presets: **Cotton, Denim, Jersey, Silk, Wool, Tulle,
  Organza, Latex, Leather** with our own
  documented parameters (density, thickness, warp/weft stretch, shear,
  stretch limit, warp/weft bending, friction, damping).
- A material is assigned per garment (spec 17: a project holds several,
  each in its own fabric). Later: a project material library (built-in
  presets copied in on first use, plus custom ones).
- Custom materials: duplicate a preset and edit it. Parameters are validated
  (positive, within physical ranges).
- Visual properties: base color, and a print over it (built-in or the
  user's image, M21, spec 25).
- Sheer fabrics (2026-12-14): tulle and organza are seen through in the
  3D view, in photos and in the 3D exports (`FabricLook::openness`, the
  share of light passing between the threads: 0.7 and 0.45;
  `docs/rendering.md` §2). Two layers hide more than one, and cloth seen
  at a slant more than face on.

- Latex and leather (2026-12-16). Latex: a thin glossy rubber sheet,
  very stretchy, stiffer as it stretches (parameter `hardening`), strong
  recovery, high friction; cut with a negative ease it hugs the body.
  Leather: thick (0.9 kg/m²), stiff in bending, nearly inextensible, and
  plastic: past an 8 % stretch, or a fold sharper than 0.3 rad, its rest
  shape drifts towards the current one (`yield_strain`, `yield_bend`,
  `flow_rate`, per second of simulated time), so a stretch and a crease
  stay. Both parameters default to 0 (off) for the other presets. A skirt
  hanging from the hips neither sags nor slides in either.

## UX
- The fabric picker shows swatch cards with a short description ("Soft knit,
  stretchy — T-shirts").
- The default view has three plain sliders (Weight, Stiffness, Stretch). They
  map to the physical parameters on log scales. "Advanced" shows every raw
  parameter with units.
- Changing a material while simulating updates the drape live.

## Acceptance criteria
- Each preset hung in the anisotropy scene (physics §8.5) gives distinct,
  plausible results (denim sags least, silk drapes most).
- Material edits are undoable commands, and presets themselves are read-only.
- Material parameters round-trip through the project JSON.
