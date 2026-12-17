# 63 — A static pose for the avatar

Provenance: maintainer's functional description (2026-12-16: the avatar
can stand in a pose, its joint angles stored in the document and set like
sliders, with a fully bent knee as the example; the garment drapes on the
posed body; a first draft is enough); general knowledge of human anatomy
for the joint ranges (the usual active ranges of motion of a healthy
adult, rounded and a little generous); the moving body of spec 22 (our
own skeleton, dual quaternion skinning after Kavan, Collins, Žára and
O'Sullivan, ACM TOG 27(4), 2008) and our own wording.

## Status (2026-12-16)

Implemented: the pose in the document (schema v40), `avatar.set_pose`
and `avatar.reset_pose`, five presets, the drape and the views on the
posed body, on the built-in body and on imported ones. The app's Pose panel (below). Not done: a chair for
`sitting`, a timeline, dragging a limb in the 3D view.

## User story

A designer wants to see how leggings sit on a bent knee, or a skirt on
someone seated: they ask an agent to pose the avatar, drape, and look at
the result in 3D or in a photo.

## Behaviour

- **The pose** is a map from angle names to radians kept in the avatar
  (`Avatar::pose`; empty = rest). Names: `hip_flex_l/r` (thigh forward,
  -0.5 to 2.2), `hip_abduct_l/r` (-0.5 to 0.8), `hip_rotate_l/r` (toes
  out, -0.7 to 0.7), `knee_flex_l/r` (0 to 2.4, fully bent), `ankle_flex_l/r`
  (toes up, -0.8 to 0.4), `spine_bend` (forward, -0.4 to 1.2),
  `spine_side` and `spine_twist` (to the left, -0.5 to 0.5),
  `shoulder_raise_l/r` (out to the side from the rest A pose, -0.5 to
  2.4), `shoulder_forward_l/r` (-1 to 2.4), `elbow_flex_l/r` (0 to 2.5,
  more than at rest) and `neck_flex` (forward, -0.6 to 0.7). The trunk's
  angles are shared by the five spine bones, the neck's by the neck and
  the head. Zero angles are not stored. A document whose angle is out of
  range or not a number is refused by the integrity check.
- **Presets**: `standing`, `arms_down`, `knee_bent_left`,
  `knee_bent_right`, `sitting` (hips and knees at 1.5 rad; no chair).
- **`avatar.set_pose`**: `preset` replaces the pose, `angles` are set
  over it (or over the current pose without a preset); an angle out of
  its range is refused (`invalid.range` with the range), as are an empty
  command, an unknown angle name, and a project without an avatar. One
  undo step. **`avatar.reset_pose`** clears it. `avatar.set` keeps the
  pose; sizes of a range are posed too.
- **The drape**: the pieces are placed, meshed and wrapped on the rest
  body (arrangement points, placement and starting shapes do not see the
  pose). The solver then plays a motion `pose`: the body rests for 1.5 s
  (the cloth closes), goes from rest to the pose over 2 s through the
  moving-body path of spec 22 (the same skinned signed distance field),
  and holds it. A motion given to `simulate` replaces it (it plays from
  the rest pose). `simulate` reports `"motion": "pose"`.
- **Views and exports**: the cached drape remembers nothing of the pose
  (it is in the document, whose fingerprint keys the cache); renders,
  photos and exports show the body posed, also before any simulation.
- **Imported bodies** move with the skeleton placed on them (spec 27),
  so they pose the same way; the skin follows that skeleton's weights.
- The body is put back on the floor by its lowest sole, as in motions:
  a bent leg lifts its foot, the other stays down.

## Acceptance criteria

- The pose round-trips in the project file; a v39 file loads with no
  pose (golden files v39 and v40).
- Every command is refused outside its ranges and undoes and redoes.
- The skinned body at knee 2.4 rad is finite, the shin folds back on the
  thigh and the other foot stays on the floor; every angle at both ends
  of its range gives a finite body.
- Leggings on a left knee bent to 1.2 rad: no NaN, no particle more than
  5 mm inside the posed body, seams within 1.5 cm, no cloth through
  itself, cloth behind the bent leg. At 2.4 rad the drape stays finite,
  outside the body and sewn.

## Known limits

- A knee bent to 2.4 rad under tight jersey leggings: the cloth over
  the front of the knee cannot stretch enough, the shin's cloth bunches
  up toward the ankle and some cloth goes through itself (checked on
  the CLI render and `simulate`'s `crossings`). A slower approach did
  not help; a cloth-aware start (a partly bent knee first, or leggings
  cut for the bend) is the way to look.
- `sitting` has no chair; the seat's cloth falls through the air.
- A chosen motion plays from the rest pose, replacing the pose; the app
  never combines the two.

## The app's Pose panel

Opened from the Body panel (**Pose**) or the motion menu (**Pose…**), on
the right so the 3D view stays visible. Preset chips, a mirror toggle, a
reset button and one slider per angle in degrees (ranges as above),
grouped as legs, spine, arms, neck. Dragging calls `Engine.preview_pose`
(the body in the 3D view is drawn posed; no document change); releasing
sends one `avatar.set_pose` (one undo step) and then `Engine.apply_pose`:
the preview ends, a motion in play is replaced by the pose (the app
shows pose or motion, never both), the drape starts again from the rest
body and runs, and the body eases into the pose. With no garment loaded
the 3D view shows the posed body at once. `avatar.get` reports `pose`.
