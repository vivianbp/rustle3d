// The "Pose" panel (spec 63): preset poses and one slider per joint angle of
// the avatar. While a slider is dragged the 3D view shows the pose (a
// preview that changes no document); releasing it sets the pose with one
// `avatar.set_pose` command, so each release is one undo step.

import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'design/tokens.dart';
import 'i18n.dart';
import 'rust/api/engine.dart';

/// One joint of the pose: what the slider is called and, for a pair, the
/// angle names of the left and the right body side.
class _Joint {
  const _Joint(this.label, this.angle, this.lo, this.hi);
  final String Function(L) label;

  /// The angle's name in `avatar.set_pose`.
  final String angle;

  /// Its range in radians, as `r3d_core::PoseAngle::range` (the command
  /// refuses an angle outside it).
  final double lo, hi;
}

class _Group {
  const _Group(this.title, this.joints);
  final String Function(L) title;
  final List<_Joint> joints;
}

List<_Joint> _leg(String s) => [
  _Joint((l) => l.poseHipFlex, 'hip_flex_$s', -0.5, 2.2),
  _Joint((l) => l.poseHipAbduct, 'hip_abduct_$s', -0.5, 0.8),
  _Joint((l) => l.poseHipRotate, 'hip_rotate_$s', -0.7, 0.7),
  _Joint((l) => l.poseKnee, 'knee_flex_$s', 0, 2.4),
  _Joint((l) => l.poseAnkle, 'ankle_flex_$s', -0.8, 0.4),
];

List<_Joint> _arm(String s) => [
  _Joint((l) => l.poseShoulderRaise, 'shoulder_raise_$s', -0.5, 2.4),
  _Joint((l) => l.poseShoulderForward, 'shoulder_forward_$s', -1, 2.4),
  _Joint((l) => l.poseElbow, 'elbow_flex_$s', 0, 2.5),
];

final _groups = [
  _Group((l) => l.poseGroupLeftLeg, _leg('l')),
  _Group((l) => l.poseGroupRightLeg, _leg('r')),
  _Group((l) => l.poseGroupSpine, [
    _Joint((l) => l.poseSpineBend, 'spine_bend', -0.4, 1.2),
    _Joint((l) => l.poseSpineSide, 'spine_side', -0.5, 0.5),
    _Joint((l) => l.poseSpineTwist, 'spine_twist', -0.5, 0.5),
  ]),
  _Group((l) => l.poseGroupLeftArm, _arm('l')),
  _Group((l) => l.poseGroupRightArm, _arm('r')),
  _Group((l) => l.poseGroupNeck, [
    _Joint((l) => l.poseNeckFlex, 'neck_flex', -0.6, 0.7),
  ]),
];

/// The preset names of `avatar.set_pose`, with their labels.
List<(String, String)> _presets(L l) => [
  ('standing', l.poseStanding),
  ('arms_down', l.poseArmsDown),
  ('knee_bent_left', l.poseKneeLeft),
  ('knee_bent_right', l.poseKneeRight),
  ('sitting', l.poseSitting),
];

/// The angle on the other body side (`knee_flex_l` and `knee_flex_r`), or
/// null for the trunk's and the neck's.
String? _other(String angle) {
  if (angle.endsWith('_l')) return '${angle.substring(0, angle.length - 2)}_r';
  if (angle.endsWith('_r')) return '${angle.substring(0, angle.length - 2)}_l';
  return null;
}

/// The pose's sliders and presets. [pose] is the document's pose (angle
/// names to radians, zero left out). The callbacks do the work: [onPreview]
/// shows an unsaved pose, [onSet] saves angles (one command) and [onPreset]
/// and [onReset] replace the pose; the last two give the new pose.
class PoseSection extends StatefulWidget {
  const PoseSection({
    super.key,
    required this.pose,
    required this.onPreview,
    required this.onSet,
    required this.onPreset,
    required this.onReset,
  });

  final Map<String, double> pose;
  final void Function(Map<String, double> pose) onPreview;
  final Future<void> Function(Map<String, double> angles) onSet;
  final Future<Map<String, double>> Function(String preset) onPreset;
  final Future<Map<String, double>> Function() onReset;

  @override
  State<PoseSection> createState() => _PoseSectionState();
}

class _PoseSectionState extends State<PoseSection> {
  late Map<String, double> _pose = {...widget.pose};
  bool _mirror = false;

  /// The angles a slider moves: its own, and the other side's when
  /// mirroring.
  Map<String, double> _moved(String angle, double v) {
    final other = _other(angle);
    return {angle: v, if (_mirror && other != null) other: v};
  }

  void _drag(String angle, double v) {
    setState(() => _pose = {..._pose, ..._moved(angle, v)});
    widget.onPreview(_pose);
  }

  Future<void> _release(String angle, double v) async {
    final angles = _moved(angle, v);
    setState(() => _pose = {..._pose, ...angles});
    await widget.onSet(angles);
  }

  Future<void> _replace(Future<Map<String, double>> Function() call) async {
    final next = await call();
    if (mounted) setState(() => _pose = {...next});
  }

  @override
  Widget build(BuildContext context) {
    final p = Tokens.of(context);
    final l = context.l;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.posePresets,
          style: ts(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: Space.s),
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          children: [
            for (final (name, label) in _presets(l))
              ActionChip(
                key: Key('posePreset_$name'),
                label: Text(label),
                onPressed: () => _replace(() => widget.onPreset(name)),
              ),
          ],
        ),
        const SizedBox(height: Space.m),
        Row(
          children: [
            Expanded(
              child: FilterChip(
                key: const Key('poseMirror'),
                label: Text(l.poseMirror),
                selected: _mirror,
                onSelected: (v) => setState(() => _mirror = v),
              ),
            ),
            TextButton.icon(
              key: const Key('poseReset'),
              onPressed: () => _replace(widget.onReset),
              icon: const Icon(Icons.restart_alt_rounded, size: 18),
              label: Text(l.poseReset),
            ),
          ],
        ),
        for (final g in _groups) ...[
          const SizedBox(height: Space.m),
          Text(
            g.title(l),
            style: ts(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: p.textMuted,
            ),
          ),
          for (final j in g.joints) _slider(context, j),
        ],
      ],
    );
  }

  Widget _slider(BuildContext context, _Joint j) {
    final l = context.l;
    final value = (_pose[j.angle] ?? 0).clamp(j.lo, j.hi).toDouble();
    return Row(
      children: [
        SizedBox(width: 130, child: Text(j.label(l), style: ts(fontSize: 13))),
        Expanded(
          child: Slider(
            key: Key('pose_${j.angle}'),
            value: value,
            min: j.lo,
            max: j.hi,
            onChanged: (v) => _drag(j.angle, v),
            onChangeEnd: (v) => _release(j.angle, v),
          ),
        ),
        SizedBox(
          width: 44,
          child: Text(
            '${(value * 180 / math.pi).round()}°',
            textAlign: TextAlign.end,
            style: ts(fontSize: 13),
          ),
        ),
      ],
    );
  }
}

Map<String, double> _angles(Object? json) => {
  if (json is Map)
    for (final e in json.entries)
      if (e.value is num) e.key as String: (e.value as num).toDouble(),
};

/// The document's pose, from `avatar.get`.
Map<String, double> currentPose(Engine engine) {
  final got = jsonDecode(engine.run(stepJson: '{"type":"avatar.get"}'));
  return _angles(got is Map ? got['pose'] : null);
}

/// Open the Pose panel on the right, leaving the 3D view visible.
/// [onApplied] runs after the document's pose changed: the drape starts
/// again and eases into it.
Future<void> showPosePanel(
  BuildContext context,
  Engine engine,
  VoidCallback onApplied,
) {
  final p = Tokens.of(context);
  Map<String, double> run(Map<String, Object?> step) {
    try {
      engine.run(stepJson: jsonEncode(step));
      onApplied();
    } on ApiError {
      // Refused (out of range): the document is as it was.
      engine.previewPose();
    }
    return currentPose(engine);
  }

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l.poseTitle,
    barrierColor: const Color(0x00000000),
    pageBuilder: (dialog, _, _) => Align(
      alignment: Alignment.centerRight,
      child: Material(
        color: p.surface,
        elevation: 8,
        borderRadius: BorderRadius.circular(kRadius * 1.4),
        child: SizedBox(
          width: 430,
          height: double.infinity,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.accessibility_new_rounded, color: p.accent),
                    const SizedBox(width: Space.s),
                    Text(
                      dialog.l.poseTitle,
                      style: ts(fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(dialog),
                      icon: Icon(Icons.close_rounded, color: p.textMuted),
                    ),
                  ],
                ),
                Text(
                  dialog.l.poseSubtitle,
                  style: ts(fontSize: 13, color: p.textMuted, height: 1.4),
                ),
                const SizedBox(height: Space.s),
                Text(
                  dialog.l.poseNote,
                  style: ts(fontSize: 12.5, color: p.textMuted, height: 1.4),
                ),
                const SizedBox(height: Space.l),
                PoseSection(
                  pose: currentPose(engine),
                  onPreview: (pose) =>
                      engine.previewPose(angles: jsonEncode(pose)),
                  onSet: (angles) async {
                    run({'type': 'avatar.set_pose', 'angles': angles});
                  },
                  onPreset: (name) async =>
                      run({'type': 'avatar.set_pose', 'preset': name}),
                  onReset: () async => run({'type': 'avatar.reset_pose'}),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
