// The "Body" panel: choose a preset, enter measurements, fit the avatar,
// and manage the user's own presets; its appearance (skin, hair,
// underwear) on a side that opens on the right (spec 61).

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'body_picker.dart' show nearestSizeText;
import 'busy.dart';
import 'design/tokens.dart';
import 'i18n.dart';
import 'measurements.dart';
import 'pose_panel.dart';
import 'region.dart';
import 'rust/api/engine.dart';
import 'rust/api/library.dart';

/// Ranges accepted by the `avatar.set` command (cm).
const _ranges = {
  'height_cm': (50.0, 220.0),
  'bust_cm': (35.0, 170.0),
  'waist_cm': (33.0, 170.0),
  'hips_cm': (35.0, 180.0),
};

/// A child's age accepted by `avatar.set` (years).
const _ages = (0.0, 18.0);

/// Cups by the bust's excess over the underbust (cm) at their middle, 2 cm
/// apart (EN 13402 letters).
const _cups = {
  'AA': 11.0,
  'A': 13.0,
  'B': 15.0,
  'C': 17.0,
  'D': 19.0,
  'E': 21.0,
  'F': 23.0,
  'G': 25.0,
};

/// The avatar's looks, as `avatar.set_skin` names them, with their colour
/// (the skin tones as `r3d_core::Skin::rgb`; the dress form's as the light
/// 3D view draws it).
const _skins = {
  'mannequin': Color(0xFFD9DCE3),
  'light': Color(0xFFE1B899),
  'medium': Color(0xFFC69472),
  'tan': Color(0xFFA87B5C),
  'brown': Color(0xFF7A4E35),
  'dark': Color(0xFF4A2E21),
};

String _skinName(L l, String skin) => switch (skin) {
  'light' => l.skinLight,
  'medium' => l.skinMedium,
  'tan' => l.skinTan,
  'brown' => l.skinBrown,
  'dark' => l.skinDark,
  _ => l.skinMannequin,
};

/// The hairstyles, as `avatar.set_hair` names them, by group
/// (`r3d_core::HairGroup`), in `Hairstyle::ALL`'s order.
const _hairGroups = <(String, List<String>)>[
  (
    'short',
    [
      'short1',
      'short2',
      'short3',
      'short4',
      'afro',
      'messy',
      'crew',
      'layered',
      'side_part',
    ],
  ),
  (
    'bob',
    [
      'bob1',
      'bob2',
      'bob_cut',
      'blunt_bob',
      'blunt_bob_fringe',
      'curled_bob',
      'curled_bob_fringe',
      'inverted_bob',
      'inverted_bob_fringe',
      'asymmetric_bob',
      'short_bob',
      'shoulder_bob',
    ],
  ),
  (
    'long',
    [
      'long',
      'long_straight',
      'long_loose',
      'long_side_part',
      'long_fringe',
      'shaggy',
      'tousled',
      'long_flower',
      'feathered',
    ],
  ),
  (
    'tied',
    [
      'ponytail',
      'braid',
      'double_braid',
      'french_braid',
      'braided_bun',
      'loose_braid',
      'bun',
      'headband',
      'updo',
      'half_up',
      'half_up_loose',
      'bun_braids',
    ],
  ),
];

String _hairGroupName(L l, String group) => switch (group) {
  'short' => l.hairGroupShort,
  'bob' => l.hairGroupBob,
  'long' => l.hairGroupLong,
  _ => l.hairGroupTied,
};

/// A hairstyle's name: its group and its rank there.
String _hairstyleName(L l, String style) {
  for (final (group, styles) in _hairGroups) {
    final n = styles.indexOf(style) + 1;
    if (n > 0) {
      return switch (group) {
        'short' => l.hairShort(n),
        'bob' => l.hairBob(n),
        'long' => l.hairLong(n),
        _ => l.hairTied(n),
      };
    }
  }
  return l.hairNone;
}

/// The hair colours, as `avatar.set_hair` names them, with their colour
/// (`r3d_core::HairColour::rgb`).
const _hairColours = {
  'black': Color(0xFF231C18),
  'dark_brown': Color(0xFF3E2A1E),
  'brown': Color(0xFF6B4A33),
  'auburn': Color(0xFF8A4527),
  'blonde': Color(0xFFC8A46E),
  'grey': Color(0xFFA8A39C),
};

String _hairColourName(L l, String colour) => switch (colour) {
  'black' => l.hairBlack,
  'brown' => l.hairBrown,
  'auburn' => l.hairAuburn,
  'blonde' => l.hairBlonde,
  'grey' => l.hairGrey,
  _ => l.hairDarkBrown,
};

/// The underwear's tops and bottoms, as `avatar.set_underwear` names
/// them.
const _underwearTops = ['auto', 'none', 'bra'];
const _underwearBottoms = ['auto', 'none', 'briefs', 'boxers'];

String _underwearName(L l, String piece) => switch (piece) {
  'none' => l.underwearNone,
  'bra' => l.underwearBra,
  'briefs' => l.underwearBriefs,
  'boxers' => l.underwearBoxers,
  _ => l.underwearAuto,
};

/// The underwear's colours, as `avatar.set_underwear` names them, with
/// their colour (`r3d_core::UnderwearColour::rgb`).
const _underwearColours = {
  'charcoal': Color(0xFF3A3D42),
  'black': Color(0xFF1C1C1E),
  'white': Color(0xFFEDEBE6),
  'beige': Color(0xFFCDB49A),
  'navy': Color(0xFF22304A),
  'rose': Color(0xFFC98C93),
};

String _underwearColourName(L l, String colour) => switch (colour) {
  'black' => l.underwearBlack,
  'white' => l.underwearWhite,
  'beige' => l.underwearBeige,
  'navy' => l.underwearNavy,
  'rose' => l.underwearRose,
  _ => l.underwearCharcoal,
};

/// The cup nearest the bust's excess over the underbust `cm`.
String _cupOf(double cm) => _cups.entries
    .reduce((a, b) => (a.value - cm).abs() <= (b.value - cm).abs() ? a : b)
    .key;

String _label(L l, String key) => switch (key) {
  'height_cm' => l.measHeight,
  'bust_cm' => l.measBust,
  'waist_cm' => l.sizeWaist,
  'hips_cm' => l.sizeHips,
  _ => key,
};

Future<void> showBodyPanel(
  BuildContext context,
  Engine engine,
  String libraryDir,
  VoidCallback onChanged,
  VoidCallback onPose,
) {
  return showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kRadius * 1.4),
      ),
      child: _BodyPanel(
        engine: engine,
        libraryDir: libraryDir,
        onChanged: onChanged,
        onPose: onPose,
      ),
    ),
  );
}

class _BodyPanel extends StatefulWidget {
  const _BodyPanel({
    required this.engine,
    required this.libraryDir,
    required this.onChanged,
    required this.onPose,
  });

  final Engine engine;
  final String libraryDir;
  final VoidCallback onChanged;

  /// Open the Pose panel (this one closes).
  final VoidCallback onPose;

  @override
  State<_BodyPanel> createState() => _BodyPanelState();
}

class _BodyPanelState extends State<_BodyPanel> {
  List<Map<String, dynamic>> _presets = const [];
  String? _preset;
  double _masculinity = 0;
  final _fields = {for (final k in _ranges.keys) k: TextEditingController()};

  /// A child's body (`age_years` set), and its age.
  bool _child = false;
  final _age = TextEditingController();
  Map<String, dynamic>? _achieved;
  List<Map<String, dynamic>> _measures = const [];

  /// The cup chosen, applied with the measurements; null: as it is.
  String? _cup;

  /// How the body looks (`avatar.get`'s `skin`).
  String _skin = 'mannequin';

  /// Its hair (`avatar.get`'s `hair`): style and colour.
  String _hairStyle = 'none';
  String _hairColour = 'dark_brown';

  /// Its underwear (`avatar.get`'s `underwear`).
  Map<String, dynamic> _underwear = const {};

  /// Its face (`avatar.get`'s `face`), and the faces offered its body:
  /// none for a child.
  int _face = 1;
  List<int> _faces = const [];

  /// A picture of the body's head with each face, by face.
  Map<int, Uint8List> _facePreviews = const {};

  /// The appearance side is open on the right.
  bool _lookOpen = false;

  /// A picture of the body's head in each hairstyle, by style; drawn
  /// again when the skin, the hair colour or the body changes.
  Map<String, Uint8List> _previews = const {};

  /// The last pictures asked for: older answers are dropped.
  int _previewsAsked = 0;
  String? _error;
  bool _naming = false;
  final _name = TextEditingController();

  /// The region the fields are written in, once known.
  Region? _region;

  /// The fields' exact values (cm) until they are typed in: inches show
  /// rounded.
  final _exact = <String, double>{};

  @override
  void initState() {
    super.initState();
    _loadPresets();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final region = context.region;
    final was = _region;
    _region = region;
    if (was != null) {
      convertCmFields(_fields.values, was, region);
      return;
    }
    final current = jsonDecode(
      widget.engine.run(stepJson: '{"type":"avatar.get"}'),
    );
    if (current is Map<String, dynamic>) {
      _setBody(current['body'] as Map<String, dynamic>);
      _preset = current['preset'] as String?;
      _show(current);
    }
  }

  /// What `avatar.get` says the body reaches, and the other measurements.
  void _show(Map<String, dynamic> got) {
    _achieved = got['achieved'] as Map<String, dynamic>?;
    _skin = got['skin'] as String? ?? 'mannequin';
    final hair = got['hair'] as Map<String, dynamic>?;
    _hairStyle = hair?['style'] as String? ?? 'none';
    _hairColour = hair?['colour'] as String? ?? 'dark_brown';
    _underwear = (got['underwear'] as Map<String, dynamic>?) ?? const {};
    _face = (got['face'] as num?)?.toInt() ?? 1;
    final body = got['body'] as Map<String, dynamic>?;
    final masculine = ((body?['masculinity'] as num?) ?? 0) >= 0.5;
    // Twelve faces each: face 6 for men only, 13 for women only.
    _faces = body == null || body['age_years'] != null
        ? const []
        : [
            for (var n = 1; n <= 13; n++)
              if (n != (masculine ? 13 : 6)) n,
          ];
    _measures = ((got['measures'] as List?) ?? const [])
        .cast<Map<String, dynamic>>();
  }

  /// Type one of the other measurements (cm), or with null bring its
  /// estimate back; the body is fitted again (seconds, off the UI
  /// thread).
  Future<void> _setMeasure(String name, double? cm) async {
    final engine = widget.engine;
    try {
      final got = await runBusy(
        context,
        engine,
        context.l.busyBodyTitle,
        () async {
          await engine.runLong(
            stepJson: jsonEncode({
              'type': 'avatar.set_measures',
              'measures': {name: cm},
            }),
          );
          return jsonDecode(
            await engine.runLong(stepJson: '{"type":"avatar.get"}'),
          );
        },
      );
      if (!mounted) return;
      setState(() {
        _error = null;
        _show(got as Map<String, dynamic>);
      });
      widget.onChanged();
    } on ApiError catch (e) {
      if (mounted) setState(() => _error = context.error(e));
    }
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    _name.dispose();
    _age.dispose();
    super.dispose();
  }

  void _loadPresets() {
    _presets = (jsonDecode(bodyPresets(libraryDir: widget.libraryDir)) as List)
        .cast<Map<String, dynamic>>();
  }

  void _setBody(Map<String, dynamic> body) {
    _masculinity = (body['masculinity'] as num).toDouble();
    for (final e in _fields.entries) {
      final cm = (body[e.key] as num).toDouble();
      e.value.text = cmText(_region ?? const Region(), cm);
      _exact[e.key] = cm;
    }
    final age = body['age_years'] as num?;
    _child = age != null;
    if (age != null) {
      _age.text = age % 1 == 0 ? age.toStringAsFixed(0) : '$age';
    }
  }

  Map<String, Object>? _readBody() {
    final body = <String, Object>{'masculinity': _masculinity};
    final region = context.region;
    for (final e in _fields.entries) {
      final v = _exact[e.key] ?? cmOf(region, e.value.text);
      final (min, max) = _ranges[e.key]!;
      // A field that rounds to a bound is within it.
      if (v == null || v < min - 0.05 || v > max + 0.05) {
        setState(
          () => _error = context.l.measBetween(
            _label(context.l, e.key),
            cmText(region, min),
            cmText(region, max),
            region.cmUnit(context.l),
          ),
        );
        return null;
      }
      body[e.key] = v.clamp(min, max);
    }
    if (_child) {
      final v = double.tryParse(_age.text.replaceAll(',', '.'));
      final (min, max) = _ages;
      if (v == null || v < min || v > max) {
        setState(
          () => _error = context.l.measBetween(
            context.l.bodyAge,
            '${min.round()}',
            '${max.round()}',
            context.l.bodyAgeYears,
          ),
        );
        return null;
      }
      body['age_years'] = v;
    }
    return body;
  }

  /// The bust in its field (cm), null while it is not a number.
  double? get _bust =>
      _exact['bust_cm'] ?? cmOf(context.region, _fields['bust_cm']!.text);

  /// A cup for an adult feminine body only.
  bool get _hasCup => !_child && _masculinity < 0.5;

  /// The bust's excess over the underbust (cm): the chosen cup's, else
  /// the body's.
  double? _cupExcess() {
    if (_cups[_cup] case final excess?) return excess;
    final under = _measures.where((m) => m['name'] == 'underbust').firstOrNull;
    final bust = _bust;
    if (under == null || bust == null) return null;
    return bust - (under['cm'] as num).toDouble();
  }

  /// Fitting the body to new measurements takes seconds: off the UI
  /// thread, with a card saying so. A chosen cup types the underbust
  /// under the bust, in the same undo step. With [close], the panel
  /// closes once the body is fitted.
  Future<void> _apply({bool close = false}) async {
    final body = _readBody();
    if (body == null) return;
    final engine = widget.engine;
    final set = {'type': 'avatar.set', 'body': body, 'preset': ?_preset};
    final cup = _hasCup ? _cups[_cup] : null;
    final step = cup == null
        ? set
        : {
            'type': 'batch',
            'label': 'avatar.set',
            'commands': [
              set,
              {
                'type': 'avatar.set_measures',
                'measures': {
                  'underbust': (body['bust_cm']! as num).toDouble() - cup,
                },
              },
            ],
          };
    try {
      final got = await runBusy(
        context,
        engine,
        context.l.busyBodyTitle,
        () async {
          await engine.runLong(stepJson: jsonEncode(step));
          return jsonDecode(
            await engine.runLong(stepJson: '{"type":"avatar.get"}'),
          );
        },
      );
      if (!mounted) return;
      setState(() {
        _error = null;
        _cup = null;
        _show(got as Map<String, dynamic>);
      });
      widget.onChanged();
      if (close && mounted) {
        Navigator.pop(context);
      } else {
        _drawPreviews();
      }
    } on ApiError catch (e) {
      if (mounted) setState(() => _error = context.error(e));
    }
  }

  void _choosePreset(String? name) {
    final preset = _presets.where((p) => p['name'] == name).firstOrNull;
    if (preset == null) return;
    setState(() {
      _preset = name;
      _cup = null;
      _setBody(preset['body'] as Map<String, dynamic>);
    });
    _apply();
  }

  void _savePreset() {
    final body = _readBody();
    final name = _name.text.trim();
    if (body == null || name.isEmpty) return;
    try {
      saveBodyPreset(
        libraryDir: widget.libraryDir,
        name: name,
        bodyJson: jsonEncode(body),
      );
      setState(() {
        _naming = false;
        _preset = name;
        _loadPresets();
      });
      _apply();
    } on ApiError catch (e) {
      setState(() => _error = context.error(e));
    }
  }

  void _deletePreset() {
    final name = _preset;
    if (name == null) return;
    deleteBodyPreset(libraryDir: widget.libraryDir, name: name);
    setState(() {
      _preset = null;
      _loadPresets();
    });
  }

  /// The size the fields make on their chart ("40 (Woman)"), none while
  /// one is not a number.
  String? _nearestText(L l) {
    final body = <String, Object>{'masculinity': _masculinity};
    for (final e in _fields.entries) {
      final v = _exact[e.key] ?? cmOf(context.region, e.value.text);
      if (v == null) return null;
      body[e.key] = v;
    }
    if (_child) {
      final age = double.tryParse(_age.text.replaceAll(',', '.'));
      if (age == null) return null;
      body['age_years'] = age;
    }
    return nearestSizeText(context, body);
  }

  /// The cup, by its letter; under it, the bust's excess over the
  /// underbust it makes.
  Widget _cupField(L l) {
    final excess = _cupExcess();
    final shown = _cup ?? (excess == null ? null : _cupOf(excess));
    final region = context.region;
    return SizedBox(
      width: 224,
      child: DropdownButtonFormField<String>(
        // A new field when the cup shown changes (fitted, another preset).
        key: Key('bodyCup_$shown'),
        initialValue: shown,
        decoration: InputDecoration(
          labelText: l.bodyCup,
          helperText: excess == null
              ? null
              : l.bodyCupHint('${cmText(region, excess)} ${region.cmUnit(l)}'),
          border: const OutlineInputBorder(),
        ),
        items: [
          for (final c in _cups.keys)
            DropdownMenuItem(value: c, child: Text(c)),
        ],
        onChanged: (c) => setState(() {
          _cup = c;
          _preset = null;
        }),
      ),
    );
  }

  /// Shows the body with `skin` at once (the body's shape stays).
  void _setSkin(String skin) {
    try {
      widget.engine.run(
        stepJson: jsonEncode({'type': 'avatar.set_skin', 'skin': skin}),
      );
      setState(() {
        _error = null;
        _skin = skin;
      });
      widget.onChanged();
      _drawPreviews();
    } on ApiError catch (e) {
      setState(() => _error = context.error(e));
    }
  }

  /// Shows the body with this hair at once.
  void _setHair({String? style, String? colour}) {
    try {
      widget.engine.run(
        stepJson: jsonEncode({
          'type': 'avatar.set_hair',
          'style': style ?? _hairStyle,
          'colour': colour ?? _hairColour,
        }),
      );
      setState(() {
        _error = null;
        _hairStyle = style ?? _hairStyle;
        _hairColour = colour ?? _hairColour;
      });
      widget.onChanged();
      if (colour != null) _drawPreviews();
    } on ApiError catch (e) {
      setState(() => _error = context.error(e));
    }
  }

  /// Shows the body with face `n` at once.
  void _setFace(int n) {
    try {
      widget.engine.run(
        stepJson: jsonEncode({'type': 'avatar.set_face', 'face': n}),
      );
      setState(() {
        _error = null;
        _face = n;
      });
      widget.onChanged();
    } on ApiError catch (e) {
      setState(() => _error = context.error(e));
    }
  }

  /// Draw the faces' pictures, and on a skin the hairstyles', for the
  /// body as it looks now, off the UI thread, while the appearance side
  /// is open.
  Future<void> _drawPreviews() async {
    if (!_lookOpen) return;
    final asked = ++_previewsAsked;
    try {
      final faces = await widget.engine.facePreviews(size: 160);
      if (!mounted || asked != _previewsAsked) return;
      setState(() => _facePreviews = {for (final p in faces) p.face: p.png});
      if (_skin == 'mannequin') return;
      final previews = await widget.engine.hairPreviews(size: 160);
      if (!mounted || asked != _previewsAsked) return;
      setState(() => _previews = {for (final p in previews) p.style: p.png});
    } on ApiError {
      // No pictures (no graphics card): the tiles keep their names.
    }
  }

  void _toggleLook() {
    setState(() => _lookOpen = !_lookOpen);
    _drawPreviews();
  }

  /// One round swatch, ringed when chosen, named by its tooltip.
  Widget _swatch({
    required Key key,
    required Color color,
    required String name,
    required bool chosen,
    required VoidCallback? onTap,
    double size = 26,
  }) {
    final p = Tokens.of(context);
    return Tooltip(
      message: name,
      child: InkWell(
        key: key,
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Opacity(
          opacity: onTap == null ? 0.4 : 1,
          child: Container(
            width: size,
            height: size,
            margin: const EdgeInsets.only(right: Space.s),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: chosen ? p.accent : p.textMuted.withValues(alpha: 0.3),
                width: chosen ? 2.5 : 1,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// A section's title, with what is chosen beside it.
  Widget _sectionTitle(String title, String? chosen) {
    final p = Tokens.of(context);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: title,
            style: ts(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          if (chosen != null)
            TextSpan(
              text: '  ·  $chosen',
              style: ts(fontSize: 13, color: p.textMuted),
            ),
        ],
      ),
    );
  }

  /// The hair (drawn on a skin, not on the dress form): one round swatch
  /// per colour, then no hair and every style group by group, each a
  /// picture of the body's head wearing it, the current one ringed.
  Widget _hairSection(L l, {required bool enabled}) {
    Widget hairTile(String style) => _PictureTile(
      key: Key('hair_$style'),
      name: _hairstyleName(l, style),
      picture: enabled ? _previews[style] : null,
      chosen: style == _hairStyle,
      onTap: enabled ? () => _setHair(style: style) : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          l.bodyHair,
          enabled ? _hairstyleName(l, _hairStyle) : null,
        ),
        const SizedBox(height: Space.s),
        Row(
          children: [
            for (final e in _hairColours.entries)
              _swatch(
                key: Key('hairColour_${e.key}'),
                color: e.value,
                name: _hairColourName(l, e.key),
                chosen: e.key == _hairColour,
                onTap: enabled ? () => _setHair(colour: e.key) : null,
              ),
          ],
        ),
        const SizedBox(height: Space.m),
        hairTile('none'),
        for (final (group, styles) in _hairGroups) ...[
          const SizedBox(height: Space.m),
          Text(
            _hairGroupName(l, group),
            style: ts(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Tokens.of(context).textMuted,
            ),
          ),
          const SizedBox(height: Space.s),
          Wrap(
            spacing: Space.s,
            runSpacing: Space.s,
            children: [for (final style in styles) hairTile(style)],
          ),
        ],
      ],
    );
  }

  /// The faces offered the body (an adult's), each a picture of its head
  /// with it, named by its rank, the current one ringed.
  Widget _faceSection(L l) {
    final rank = _faces.indexOf(_face) + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(l.bodyFace, rank > 0 ? l.faceName(rank) : null),
        const SizedBox(height: Space.s),
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          children: [
            for (final (i, n) in _faces.indexed)
              _PictureTile(
                key: Key('face_$n'),
                name: l.faceName(i + 1),
                picture: _facePreviews[n],
                chosen: n == _face,
                onTap: () => _setFace(n),
              ),
          ],
        ),
      ],
    );
  }

  /// Shows the body with this underwear at once: what is given changes,
  /// the rest stays.
  void _setUnderwear(Map<String, Object> change) {
    try {
      widget.engine.run(
        stepJson: jsonEncode({'type': 'avatar.set_underwear', ...change}),
      );
      final got = jsonDecode(
        widget.engine.run(stepJson: '{"type":"avatar.get"}'),
      );
      setState(() {
        _error = null;
        if (got is Map<String, dynamic>) {
          _underwear = (got['underwear'] as Map<String, dynamic>?) ?? const {};
        }
      });
      widget.onChanged();
    } on ApiError catch (e) {
      setState(() => _error = context.error(e));
    }
  }

  /// The underwear (painted on a skin, not on the dress form): shown or
  /// not, its top and bottom, one round swatch per colour.
  Widget _underwearSection(L l, {required bool enabled}) {
    final shown = _underwear['shown'] as bool? ?? true;
    final colour = _underwear['colour'] as String? ?? 'charcoal';
    final open = enabled && shown;
    Widget pieces(String field, String label, List<String> choices) => Expanded(
      child: DropdownButtonFormField<String>(
        key: Key('underwear_$field'),
        isExpanded: true,
        initialValue: _underwear[field] as String? ?? 'auto',
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        items: [
          for (final c in choices)
            DropdownMenuItem(
              value: c,
              key: Key('underwear_${field}_$c'),
              child: Text(
                _underwearName(l, c),
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: open
            ? (c) => c == null ? null : _setUnderwear({field: c})
            : null,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _sectionTitle(l.bodyUnderwear, null)),
            Switch(
              key: const Key('underwearShown'),
              value: shown,
              onChanged: enabled ? (v) => _setUnderwear({'shown': v}) : null,
            ),
          ],
        ),
        const SizedBox(height: Space.s),
        Row(
          children: [
            pieces('top', l.underwearTop, _underwearTops),
            const SizedBox(width: Space.m),
            pieces('bottom', l.underwearBottom, _underwearBottoms),
          ],
        ),
        const SizedBox(height: Space.m),
        Row(
          children: [
            for (final e in _underwearColours.entries)
              _swatch(
                key: Key('underwearColour_${e.key}'),
                color: e.value,
                name: _underwearColourName(l, e.key),
                chosen: e.key == colour,
                onTap: open ? () => _setUnderwear({'colour': e.key}) : null,
              ),
          ],
        ),
      ],
    );
  }

  /// The skin, one round swatch per look.
  Widget _skinSection(L l) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _sectionTitle(l.bodySkin, _skinName(l, _skin)),
      const SizedBox(height: Space.s),
      Row(
        children: [
          for (final e in _skins.entries)
            _swatch(
              key: Key('skin_${e.key}'),
              color: e.value,
              name: _skinName(l, e.key),
              chosen: e.key == _skin,
              onTap: () => _setSkin(e.key),
              size: 30,
            ),
        ],
      ),
    ],
  );

  /// The appearance side: the skin, an adult's face, then the hair and
  /// the underwear, which the dress form does not wear.
  Widget _lookSide(L l) {
    final p = Tokens.of(context);
    final onSkin = _skin != 'mannequin';
    return SingleChildScrollView(
      key: const Key('bodyLookSide'),
      padding: const EdgeInsets.all(Space.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.face_retouching_natural_rounded, color: p.accent),
              const SizedBox(width: Space.s),
              Text(
                l.bodyAppearance,
                style: ts(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              IconButton(
                key: const Key('bodyLookClose'),
                onPressed: _toggleLook,
                icon: Icon(Icons.close_rounded, color: p.textMuted),
              ),
            ],
          ),
          const SizedBox(height: Space.l),
          _skinSection(l),
          if (!onSkin) ...[
            const SizedBox(height: Space.m),
            Text(
              l.bodyAppearanceHint,
              style: ts(fontSize: 12.5, height: 1.45, color: p.textMuted),
            ),
          ],
          if (_faces.isNotEmpty) ...[
            const SizedBox(height: Space.xl),
            _faceSection(l),
          ],
          const SizedBox(height: Space.xl),
          _hairSection(l, enabled: onSkin),
          const SizedBox(height: Space.xl),
          _underwearSection(l, enabled: onSkin),
        ],
      ),
    );
  }

  /// Opens the Pose panel; says whether the avatar is posed.
  Widget _poseButton(L l) {
    final p = Tokens.of(context);
    final posed = currentPose(widget.engine).isNotEmpty;
    return Material(
      color: p.surfaceMuted,
      borderRadius: BorderRadius.circular(kRadius),
      child: InkWell(
        key: const Key('bodyPose'),
        borderRadius: BorderRadius.circular(kRadius),
        onTap: () {
          Navigator.pop(context);
          widget.onPose();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.m,
            vertical: Space.s,
          ),
          child: Row(
            children: [
              Icon(Icons.accessibility_new_rounded, color: p.accent),
              const SizedBox(width: Space.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.poseTitle,
                      style: ts(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      posed ? l.poseCustom : l.poseResting,
                      style: ts(fontSize: 12.5, color: p.textMuted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: p.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  /// Opens or closes the appearance side; says how the body looks now.
  Widget _lookButton(L l) {
    final p = Tokens.of(context);
    final summary = [
      _skinName(l, _skin),
      if (_skin != 'mannequin') _hairstyleName(l, _hairStyle),
    ].join(' · ');
    return Material(
      color: _lookOpen ? p.accent.withValues(alpha: 0.08) : p.surfaceMuted,
      borderRadius: BorderRadius.circular(kRadius),
      child: InkWell(
        key: const Key('bodyAppearance'),
        borderRadius: BorderRadius.circular(kRadius),
        onTap: _toggleLook,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.m,
            vertical: Space.s,
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: _skins[_skin],
                  shape: BoxShape.circle,
                  border: Border.all(color: p.textMuted.withValues(alpha: 0.3)),
                ),
                child: _skin == 'mannequin'
                    ? null
                    : Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          width: 30,
                          height: 11,
                          decoration: BoxDecoration(
                            color: _hairStyle == 'none'
                                ? null
                                : _hairColours[_hairColour],
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(15),
                            ),
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: Space.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.bodyAppearance,
                      style: ts(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      summary,
                      style: ts(fontSize: 12.5, color: p.textMuted),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                _lookOpen
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                color: p.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool get _isCustom =>
      _presets.any((p) => p['name'] == _preset && p['builtin'] == false);

  @override
  Widget build(BuildContext context) {
    final p = Tokens.of(context);
    final l = context.l;
    // The measurements on the left; the appearance side opens on the
    // right.
    return AnimatedSize(
      duration: Motion.normal,
      curve: Motion.curve,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 520, child: _measuresSide(context)),
          if (_lookOpen)
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: p.border)),
              ),
              child: SizedBox(width: 400, child: _lookSide(l)),
            ),
        ],
      ),
    );
  }

  /// The body's model, kind and measurements, its presets and Apply.
  Widget _measuresSide(BuildContext context) {
    final p = Tokens.of(context);
    final l = context.l;
    final builtin = _presets.where((x) => x['builtin'] == true);
    final mine = _presets.where((x) => x['builtin'] == false);
    // The other measurements make it taller than some screens.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.accessibility_new_rounded, color: p.accent),
              const SizedBox(width: Space.s),
              Text(
                l.body,
                style: ts(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close_rounded, color: p.textMuted),
              ),
            ],
          ),
          Text(
            l.bodySubtitle,
            style: ts(fontSize: 13, color: p.textMuted, height: 1.4),
          ),
          const SizedBox(height: Space.l),
          DropdownButtonFormField<String>(
            initialValue: _presets.any((x) => x['name'] == _preset)
                ? _preset
                : null,
            decoration: InputDecoration(
              labelText: l.bodyPreset,
              border: const OutlineInputBorder(),
            ),
            items: [
              for (final x in builtin)
                DropdownMenuItem(
                  value: x['name'] as String,
                  child: Text(context.presetName(x)),
                ),
              for (final x in mine)
                DropdownMenuItem(
                  value: x['name'] as String,
                  child: Row(
                    children: [
                      Icon(
                        Icons.person_outline_rounded,
                        size: 16,
                        color: p.accent,
                      ),
                      const SizedBox(width: 6),
                      Text(x['name'] as String),
                    ],
                  ),
                ),
            ],
            onChanged: _choosePreset,
          ),
          const SizedBox(height: Space.m),
          _lookButton(l),
          const SizedBox(height: Space.s),
          _poseButton(l),
          const SizedBox(height: Space.l),
          Wrap(
            spacing: Space.m,
            runSpacing: Space.m,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l.bodyAdult)),
                  ButtonSegment(value: true, label: Text(l.bodyChild)),
                ],
                selected: {_child},
                onSelectionChanged: (s) => setState(() {
                  _child = s.first;
                  if (_child && _age.text.isEmpty) _age.text = '6';
                  _preset = null;
                }),
              ),
              SegmentedButton<double>(
                segments: [
                  ButtonSegment(
                    value: 0,
                    label: Text(_child ? l.bodyGirl : l.bodyFeminine),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text(_child ? l.bodyBoy : l.bodyMasculine),
                  ),
                ],
                selected: {_masculinity < 0.5 ? 0 : 1},
                onSelectionChanged: (s) => setState(() {
                  _masculinity = s.first;
                  _preset = null;
                }),
              ),
              if (_child)
                SizedBox(
                  width: 120,
                  child: TextField(
                    controller: _age,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    onChanged: (_) => setState(() => _preset = null),
                    onSubmitted: (_) => _apply(),
                    decoration: InputDecoration(
                      labelText: l.bodyAge,
                      suffixText: l.bodyAgeYears,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Space.l),
          Wrap(
            spacing: Space.m,
            runSpacing: Space.m,
            children: [
              for (final e in _fields.entries)
                SizedBox(
                  width: 224,
                  child: TextField(
                    controller: e.value,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    onChanged: (_) => setState(() {
                      _preset = null;
                      _exact.remove(e.key);
                    }),
                    onSubmitted: (_) => _apply(),
                    decoration: InputDecoration(
                      labelText: _label(l, e.key),
                      suffixText: context.region.cmUnit(l),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              if (_hasCup) _cupField(l),
              const UnitsButton(),
            ],
          ),
          if (_nearestText(l) case final size?) ...[
            const SizedBox(height: Space.s),
            Text(
              size,
              key: const Key('bodyNearestSize'),
              style: ts(fontSize: 12.5, color: p.textMuted),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: Space.m),
            Text(_error!, style: ts(fontSize: 13, color: p.danger)),
          ],
          if (_achieved != null) ...[
            const SizedBox(height: Space.m),
            _Achieved(achieved: _achieved!),
          ],
          if (_measures.isNotEmpty) ...[
            const SizedBox(height: Space.m),
            MoreMeasurements(measures: _measures, onSet: _setMeasure),
          ],
          const SizedBox(height: Space.l),
          if (_naming)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _name,
                    autofocus: true,
                    onSubmitted: (_) => _savePreset(),
                    decoration: InputDecoration(
                      labelText: l.presetName,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: Space.s),
                FilledButton(onPressed: _savePreset, child: Text(l.save)),
              ],
            )
          else
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _naming = true),
                  icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                  label: Text(l.saveAsPreset),
                ),
                if (_isCustom)
                  TextButton.icon(
                    onPressed: _deletePreset,
                    style: TextButton.styleFrom(foregroundColor: p.danger),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(l.deletePreset),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: () => _apply(close: true),
                  child: Text(l.apply),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// A hairstyle or a face to pick: a picture of the body's head with it
/// (a plain tile until it is drawn) and its name, ringed when chosen.
class _PictureTile extends StatelessWidget {
  const _PictureTile({
    super.key,
    required this.name,
    required this.picture,
    required this.chosen,
    required this.onTap,
  });

  final String name;
  final Uint8List? picture;
  final bool chosen;

  /// `null` greys it out (the dress form has no hair).
  final VoidCallback? onTap;

  /// Side of the picture (logical pixels): four to a row.
  static const side = 80.0;

  @override
  Widget build(BuildContext context) {
    final p = Tokens.of(context);
    final radius = BorderRadius.circular(kRadius);
    final picture = this.picture;
    return Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          width: side,
          child: Column(
            children: [
              Container(
                width: side,
                height: side,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: p.surfaceMuted,
                  borderRadius: radius,
                  border: Border.all(
                    color: chosen ? p.accent : p.border,
                    width: chosen ? 2.5 : 1,
                  ),
                ),
                child: picture == null
                    ? Icon(
                        Icons.face_outlined,
                        size: 32,
                        color: p.textMuted.withValues(alpha: 0.5),
                      )
                    : Image.memory(
                        picture,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      ),
              ),
              const SizedBox(height: 4),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ts(
                  fontSize: 12,
                  fontWeight: chosen ? FontWeight.w600 : FontWeight.w400,
                  color: chosen ? p.text : p.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the fitted body actually measures.
class _Achieved extends StatelessWidget {
  const _Achieved({required this.achieved});

  final Map<String, dynamic> achieved;

  @override
  Widget build(BuildContext context) {
    final p = Tokens.of(context);
    final region = context.region;
    String v(String k) =>
        '${context.number(region.fromCm((achieved[k] as num).toDouble()), 1)} '
        '${region.cmUnit(context.l)}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Space.m),
      decoration: BoxDecoration(
        color: p.surfaceMuted,
        borderRadius: BorderRadius.circular(kRadius * 0.75),
      ),
      child: Text(
        context.l.fittedBody(
          v('height_cm'),
          v('bust_cm'),
          v('waist_cm'),
          v('hips_cm'),
        ),
        style: ts(fontSize: 12.5, color: p.textMuted, tabular: true),
      ),
    );
  }
}
