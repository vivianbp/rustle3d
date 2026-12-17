# 03 — Arrangement

Provenance: maintainer's functional brief (2026-11-14); general garment-making knowledge (where garment pieces sit on the body); the fork owner's functional description of a free move and turn gizmo for a piece (2026-12-16).

## User story
As a designer, I place panels around the avatar in a couple of clicks before
simulating, so that seams can close without tangling.

## Status (2026-11-15)

Implemented, simpler than below: each panel has a placement (angle around
the body's vertical axis, top height, offset; `panel.place`) and
`garment.arrange` ("Arrange around the body" in the inspector) places
every panel evenly in the order the seams join them, at the avatar's
waist. Panels start wrapped at the larger of the body's and the garment's
own radius. Since 2026-11-16 a placement can wrap a panel around the left
or right upper arm instead (sleeves; `panel.place` `around`), its top on
the arm's axis at the given height; since 2026-11-17 the axis turns at
the elbow to follow the forearm, so long sleeves start around it; since
2026-11-26 a child's arm axis runs through its skeleton's shoulder, elbow
and wrist (found as an adult's, a baby's pointed forwards out of the
shoulder and its arm went through the sleeve); `garment.arrange` keeps such
placements; or lay it flat, facing outward at a distance from the body's
axis (`flat`: a bag hanging from pins). The inspector sets a piece's
placement, and ⌘-drag in 3D moves a piece around the body. Schema v8
(M12): a placement may name the pattern abscissa that goes to its angle
(`centre_x_mm`, default the panel's horizontal centre); the pieces of a
cut panel keep the whole's, so they start where it was. Since
2026-11-19 (M31, spec 27) an imported body has arrangement points
(chest, waist, hips, crotch, each arm's shoulder, elbow and wrist, each
leg's thigh and shin) guessed from its sections, shown and moved in 3D
and checked before draping: sleeves and trouser legs wrap around the
axes they give. Since 2026-12-16 (schema v40) a placement may carry a
free pose (`panel.transform`, absolute; `panel.nudge`, relative, for
several pieces at once): the piece starts where its placement puts it,
turned about its own centre (the mean of its start vertices) by a
quaternion, then shifted in mm along the world's x (the body's left), y
(up) and z (front); at most 5 m per axis, 3600 degrees per command. The
drape builds its start positions from it. In 3D, with the drape not
running, the selected piece shows a gizmo at its centre: three arrows
(drag one to slide along that axis, the mouse ray projected on the axis
line) or, after **W**, three rings (drag one to turn about that axis);
each drag is one undo step, merged by the command's key, with the cloth
laid out again live. The inspector types the shift. `panel.place` keeps
the pose; `garment.arrange`, `panel.cut` and `panel.mirror` clear it (a
turn about a whole piece's centre does not fit its halves or its
reflection). Not yet: dragging a piece onto a point; a gizmo on several
selected pieces at once (the command layer has it); a gizmo in the pattern
board's 2D view; typing the turn in the inspector.

## Behavior
- The avatar has **arrangement points**: front torso, back torso, left/right
  side, left/right arm (front/back), left/right leg (front/back), waist
  front/back. Each point has a position, an outward normal and a "wrap"
  surface: a cylinder fitted around the body part.
- Placing a panel on a point positions it in 3D, facing outward, at a
  configurable offset from the body, **wrapped** around the cylinder so that
  it is not flat in front of the body.
- **Automatic pre-positioning**: panels created from a template carry their
  arrangement point. For other panels, a heuristic proposes one from the
  panel's name and symmetry, and the user confirms.
- Manual adjustments: move along the surface, rotate around the normal,
  change the offset, flip the panel (inside/outside).
- Arrangement points come with the default avatars. For an imported avatar
  they are estimated from its bounding box and proportions, and can be edited.

## UX
- In 3D, arrangement points appear as discreet dots while the arrangement tool
  is active. Dragging a panel from the board onto a dot places it.
- A "Arrange all" button applies the suggested placement to every panel.

## Acceptance criteria
- With the skirt template, "Arrange all" places the front and back panels
  around the waist with no panel intersecting the avatar.
- Moving a panel along its cylinder keeps the offset from the body constant.
- Arrangement edits are undoable commands.
