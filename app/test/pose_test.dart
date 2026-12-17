// The Pose section (spec 63): presets, sliders showing degrees, one saving
// call per slider release, the preview while dragging, mirroring.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rustle3d/src/i18n.dart';
import 'package:rustle3d/src/pose_panel.dart';

class PoseCalls {
  final previews = <Map<String, double>>[];
  final sets = <Map<String, double>>[];
  final presets = <String>[];
  var resets = 0;
}

Future<PoseCalls> open(WidgetTester tester, {Map<String, double>? pose}) async {
  final calls = PoseCalls();
  await tester.binding.setSurfaceSize(const Size(500, 3000));
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        L.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: L.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: PoseSection(
            pose: pose ?? const {},
            onPreview: calls.previews.add,
            onSet: (a) async => calls.sets.add(a),
            onPreset: (name) async {
              calls.presets.add(name);
              return name == 'knee_bent_left' ? {'knee_flex_l': 2.4} : {};
            },
            onReset: () async {
              calls.resets++;
              return {};
            },
          ),
        ),
      ),
    ),
  );
  return calls;
}

void main() {
  testWidgets('a preset sets the sliders to its angles', (tester) async {
    final calls = await open(tester);
    expect(find.text('0°'), findsWidgets);
    await tester.tap(find.byKey(const Key('posePreset_knee_bent_left')));
    await tester.pump();
    expect(calls.presets, ['knee_bent_left']);
    final slider = tester.widget<Slider>(
      find.byKey(const Key('pose_knee_flex_l')),
    );
    expect(slider.value, 2.4);
    expect(find.text('138°'), findsOneWidget);
  });

  testWidgets('reset puts every slider back to rest', (tester) async {
    final calls = await open(tester, pose: {'knee_flex_r': 1.0});
    expect(find.text('57°'), findsOneWidget);
    await tester.tap(find.byKey(const Key('poseReset')));
    await tester.pump();
    expect(calls.resets, 1);
    expect(find.text('57°'), findsNothing);
  });

  testWidgets('dragging previews, releasing sends one command', (tester) async {
    final calls = await open(tester);
    await tester.drag(
      find.byKey(const Key('pose_knee_flex_l')),
      const Offset(100, 0),
    );
    await tester.pump();
    expect(calls.previews, isNotEmpty);
    expect(calls.previews.last.keys, contains('knee_flex_l'));
    expect(calls.sets, hasLength(1));
    expect(calls.sets.single.keys, ['knee_flex_l']);
    expect(calls.sets.single['knee_flex_l'], greaterThan(0));
  });

  testWidgets('mirroring moves both sides in one command', (tester) async {
    final calls = await open(tester);
    await tester.tap(find.byKey(const Key('poseMirror')));
    await tester.pump();
    await tester.drag(
      find.byKey(const Key('pose_knee_flex_l')),
      const Offset(100, 0),
    );
    await tester.pump();
    expect(calls.sets, hasLength(1));
    expect(calls.sets.single.keys.toSet(), {'knee_flex_l', 'knee_flex_r'});
    expect(calls.sets.single['knee_flex_l'], calls.sets.single['knee_flex_r']);
  });
}
