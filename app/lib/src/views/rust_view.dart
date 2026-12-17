// A view rendered by the Rust core into a GPU texture shared with Flutter
// (no copy: macOS, Windows, Linux), or into a texture of its own whose
// pixels are read back and shown as an image when the texture cannot be
// shared (WSL, software GPUs). The widget re-renders it every frame and
// forwards pointer input to the engine.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../design/tokens.dart';
import '../i18n.dart';
import '../region.dart';
import '../rust/api/engine.dart';

const _channel = MethodChannel('dev.rustle3d/texture');

/// Tell the engine which GPU the UI composites on (Windows: its LUID;
/// Linux: its DRM render node), so the views render on it and share their
/// textures. Call before the first view.
Future<void> prepareSharedTextures() async {
  if (!Platform.isWindows && !Platform.isLinux) return;
  try {
    final adapter = await _channel.invokeMethod<int>('adapter');
    if (adapter != null) setUiAdapter(adapter: adapter);
  } on PlatformException {
    // No adapter: the views read their pixels back.
  }
}

/// What a board tool (Polygon, Notch, Curve) does with the pointer, in
/// pattern coordinates (mm) with the board's millimetres per pixel.
class PatternPointer {
  const PatternPointer({
    this.onTap,
    this.onPress,
    this.onDrag,
    this.onRelease,
    this.onHover,
  });

  /// A click (no drag).
  final void Function(Offset mm, double mmPerPx)? onTap;

  /// The pointer moved over the board, no button down.
  final void Function(Offset mm, double mmPerPx)? onHover;

  /// A press: true holds it (the next moves go to [onDrag], not to
  /// panning).
  final bool Function(Offset mm, double mmPerPx)? onPress;
  final ValueChanged<Offset>? onDrag;
  final VoidCallback? onRelease;
}

/// Paints over a board; `toScreen` places a pattern point (mm).
typedef BoardOverlay = void Function(
  Canvas canvas,
  Offset Function(Offset mm) toScreen,
);

class RustView extends StatefulWidget {
  /// View pixels per logical pixel on a screen of `device` pixels per
  /// logical pixel: the screen's when the texture is shared, 1 when the
  /// pixels are copied.
  static double pixelRatio(double device) =>
      _RustViewState._shared ? device : 1;

  const RustView({
    super.key,
    required this.engine,
    required this.kind,
    this.onSelection,
    this.onFrameTime,
    this.onPinned,
    this.drawing = false,
    this.onDrawn,
    this.onMeasure,
    this.holding = true,
    this.pattern,
    this.overlay,
    this.bodyPoints = false,
    this.onBodyPoint,
    this.fitRequests,
    this.gizmo,
  });

  final Engine engine;
  final ViewKind kind;

  /// Called with the new selection after a click.
  final ValueChanged<List<String>>? onSelection;

  /// Called with the Rust render time (CPU + GPU, ms) of each frame.
  final ValueChanged<double>? onFrameTime;

  /// Called with the new pin's id after an ⌥-click on the cloth.
  final ValueChanged<String>? onPinned;

  /// The Draw-on-garment tool is active: drags draw on the cloth.
  final bool drawing;

  /// Called with the new internal line's id after a stroke.
  final ValueChanged<String>? onDrawn;

  /// The Tape measure tool is active (3D view): called with the view and
  /// the clicked pixel (physical) to measure there; drags still turn the
  /// view.
  final void Function(int view, double x, double y)? onMeasure;

  /// A press may hold what is under the pointer to drag it (on the board:
  /// a corner or an edge). Off, drags only pan or turn the view.
  final bool holding;

  /// A board tool's own pointer handling, instead of selecting and
  /// holding.
  final PatternPointer? pattern;

  /// Drawn over the board every frame.
  final BoardOverlay? overlay;

  /// The imported body's arrangement points are drawn over the 3D view;
  /// dragging one moves it (in the plane facing the camera).
  final bool bodyPoints;

  /// Called after an arrangement point was moved.
  final VoidCallback? onBodyPoint;

  /// A board fits its pattern again each time this notifies.
  final Listenable? fitRequests;

  /// The move / turn gizmo is drawn on the selected piece of the 3D view
  /// while the drape is not running: its value says whether it turns
  /// (rings) or moves (arrows). Null: no gizmo.
  final ValueListenable<bool>? gizmo;

  @override
  State<RustView> createState() => _RustViewState();
}

class _RustViewState extends State<RustView>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((_) => _renderFrame());
  int? _textureId;
  int? _viewId;

  /// The surface the view renders into (shared mode): the texture's, or
  /// after a resize the one it switches to at its first frame.
  int? _surface;

  /// Shared textures (macOS, Windows, Linux); otherwise the pixels are
  /// copied.
  /// `--dart-define=R3D_COPY_PIXELS=true` tries the copied path there.
  /// Turned off for the session when a texture cannot be shared (e.g.
  /// the engine's GPU is not the one the UI composites on).
  static bool _shared =
      (Platform.isMacOS || Platform.isWindows || Platform.isLinux) &&
      !const bool.fromEnvironment('R3D_COPY_PIXELS');

  /// The last frame read back (copied mode), and a read in flight.
  ui.Image? _image;
  bool _reading = false;

  /// A frame is rendering (shared mode).
  bool _rendering = false;

  /// The view's size, and the layout's latest (physical pixels).
  Size _physical = Size.zero;
  Size _wanted = Size.zero;
  double _ratio = 1;
  bool _resizing = false;
  Offset _downAt = Offset.zero;
  bool _dragged = false;

  /// The pointer holds the cloth (3D view): moves pull it instead of
  /// orbiting.
  bool _holding = false;

  /// The pointer holds a handle of the gizmo: moves drag it.
  bool _gizmoHeld = false;

  /// The right or middle button slides the 3D view.
  bool _panning = false;

  /// While lengthening a hem in 3D: the change so far (mm) and where to
  /// show it.
  PatternChange? _change;

  /// The stroke being drawn on the garment (screen points), if any.
  List<Offset>? _stroke;
  Offset _labelAt = Offset.zero;

  /// The trackpad pinch's scale at the last update.
  double _pinch = 1;

  /// A board tool holds the pointer.
  bool _patternHeld = false;

  /// Ticks every frame, to repaint the overlay.
  final _frames = ValueNotifier<int>(0);

  /// The arrangement point being dragged, and where to (local).
  String? _pointHeld;
  Offset _pointAt = Offset.zero;

  /// The arrangement points as drawn now (local positions).
  List<(BodyPointView, Offset)> _bodyPoints() {
    final view = _viewId;
    if (!widget.bodyPoints || view == null) return const [];
    try {
      return [
        for (final p in widget.engine.bodyPoints(view: view))
          (p, Offset(p.x / _ratio, p.y / _ratio)),
      ];
    } on ApiError {
      return const [];
    }
  }

  /// The gizmo as drawn now (device pixels), if there is one.
  GizmoView? _gizmo() {
    final view = _viewId;
    if (view == null) return null;
    try {
      return widget.engine.gizmo(view: view);
    } on ApiError {
      return null;
    }
  }

  /// The arrangement point within a few pixels of `local`, if any.
  String? _pointNear(Offset local) {
    String? best;
    var nearest = 12.0;
    for (final (p, at) in _bodyPoints()) {
      final d = (at - local).distance;
      if (d < nearest) {
        nearest = d;
        best = p.name;
      }
    }
    return best;
  }

  /// The pattern point (mm) under a local position of a board.
  Offset? _toPattern(Offset local) {
    final view = _viewId;
    if (view == null) return null;
    final p = widget.engine.toPattern(
      view: view,
      x: local.dx * _ratio,
      y: local.dy * _ratio,
    );
    return p == null ? null : Offset(p[0], p[1]);
  }

  /// Millimetres per logical pixel at `local`.
  double _mmPerPx(Offset local) {
    final (a, b) = (_toPattern(local), _toPattern(local + const Offset(1, 0)));
    return a == null || b == null ? 1 : (b - a).distance;
  }

  Offset _toScreen(Offset mm) {
    final view = _viewId;
    if (view == null) return Offset.zero;
    final p = widget.engine.toView(view: view, xMm: mm.dx, yMm: mm.dy);
    return p == null ? Offset.zero : Offset(p[0], p[1]) / _ratio;
  }

  /// Zoom by `amount` (positive = in) about the point under the pointer.
  void _zoom(Offset at, double amount) {
    final view = _viewId;
    if (view == null || amount == 0 || !amount.isFinite) return;
    widget.engine.zoom(
      view: view,
      x: at.dx * _ratio,
      y: at.dy * _ratio,
      amount: amount,
    );
  }

  void _fit() {
    final view = _viewId;
    if (view != null) widget.engine.fitBoard(view: view);
  }

  @override
  void initState() {
    super.initState();
    _ticker.start();
    widget.fitRequests?.addListener(_fit);
  }

  @override
  void didUpdateWidget(RustView old) {
    super.didUpdateWidget(old);
    if (old.fitRequests != widget.fitRequests) {
      old.fitRequests?.removeListener(_fit);
      widget.fitRequests?.addListener(_fit);
    }
  }

  @override
  void dispose() {
    widget.fitRequests?.removeListener(_fit);
    _ticker.dispose();
    _frames.dispose();
    _release();
    _image?.dispose();
    super.dispose();
  }

  void _release() {
    _detach();
    final texture = _textureId;
    _textureId = null;
    _surface = null;
    if (texture != null) {
      _channel.invokeMethod('dispose', {'textureId': texture});
    }
  }

  void _detach() {
    final view = _viewId;
    _viewId = null;
    if (view != null) widget.engine.detachView(view: view);
  }

  /// Size the view to the layout's `physical` size, then to any size asked
  /// for meanwhile (a window resize asks for many).
  Future<void> _resize(Size physical) async {
    _wanted = physical;
    if (_resizing) return;
    _resizing = true;
    while (mounted && _wanted != _physical && !_wanted.isEmpty) {
      _physical = _wanted;
      await _attach(_physical);
    }
    _resizing = false;
  }

  /// Attach a view of `physical` size, replacing the current one. Shared
  /// mode keeps the texture registered and only swaps its surface:
  /// registering and unregistering textures while the window resizes
  /// crashed Flutter's compositor on macOS.
  Future<void> _attach(Size physical) async {
    final width = physical.width.round();
    final height = physical.height.round();
    if (!_shared) {
      _detach();
      _viewId = widget.engine.attachView(
        kind: widget.kind,
        surface: null,
        width: width,
        height: height,
      );
      return;
    }
    final texture = _textureId;
    final Map<String, Object>? reply;
    try {
      reply = await _channel.invokeMapMethod<String, Object>(
        texture == null ? 'create' : 'resize',
        {'textureId': ?texture, 'width': width, 'height': height},
      );
    } on PlatformException {
      _stopSharing();
      return;
    }
    final textureId = reply?['textureId'] as int?;
    final surface = reply?['surface'] as int?;
    if (textureId == null || surface == null) {
      _stopSharing();
      return;
    }
    if (!mounted) {
      // dispose() released the texture it knew of, not a new one.
      if (textureId != texture) {
        _channel.invokeMethod('dispose', {'textureId': textureId});
      }
      return;
    }
    _detach();
    _textureId = textureId;
    try {
      _viewId = widget.engine.attachView(
        kind: widget.kind,
        surface: BigInt.from(surface),
        width: width,
        height: height,
      );
      _surface = surface;
    } on ApiError catch (e) {
      if (e.code != 'ui_surface') rethrow;
      _stopSharing();
      return;
    }
    if (textureId != texture) setState(() {});
  }

  /// Read the pixels back instead, from now on.
  void _stopSharing() {
    _release();
    _shared = false;
    _physical = Size.zero;
    if (mounted) setState(() {});
  }

  void _renderFrame() {
    final view = _viewId;
    if (view == null) return;
    if (widget.overlay != null || widget.bodyPoints || widget.gizmo != null) {
      _frames.value++;
    }
    if (!_shared) {
      if (!_reading) _readBack(view);
      return;
    }
    final texture = _textureId;
    final surface = _surface;
    if (texture == null || surface == null || _rendering) return;
    _render(view, texture, surface);
  }

  /// Shared mode: render off the UI thread, then hand the frame to the
  /// compositor; one frame at a time.
  Future<void> _render(int view, int texture, int surface) async {
    _rendering = true;
    try {
      final ms = await widget.engine.renderView(view: view);
      // Null: nothing changed, the last frame stays.
      if (ms == null || !mounted || view != _viewId) return;
      _channel.invokeMethod('frame', {
        'textureId': texture,
        'surface': surface,
      });
      widget.onFrameTime?.call(ms);
    } on ApiError {
      // The view went away while it rendered.
    } finally {
      _rendering = false;
    }
  }

  /// Copied mode: render, read the pixels back and show them; one frame
  /// at a time.
  Future<void> _readBack(int view) async {
    _reading = true;
    final double? ms;
    try {
      ms = await widget.engine.renderView(view: view);
    } on ApiError {
      _reading = false;
      return;
    }
    // Null: nothing changed, the last pixels stay.
    if (ms == null || !mounted || view != _viewId) {
      _reading = false;
      return;
    }
    widget.onFrameTime?.call(ms);
    final Uint8List pixels;
    try {
      pixels = await widget.engine.readView(view: view);
    } on ApiError {
      // The view went away (resized) between the render and the read.
      _reading = false;
      return;
    }
    if (!mounted || view != _viewId) {
      _reading = false;
      return;
    }
    // Still the view the pixels came from, so still its size.
    final size = _physical;
    ui.decodeImageFromPixels(
      pixels,
      size.width.round(),
      size.height.round(),
      ui.PixelFormat.bgra8888,
      (image) {
        _reading = false;
        if (!mounted || view != _viewId) {
          image.dispose();
          return;
        }
        setState(() {
          _image?.dispose();
          _image = image;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Copied pixels cost bandwidth: render those at one pixel per point.
    _ratio = RustView.pixelRatio(MediaQuery.devicePixelRatioOf(context));
    return LayoutBuilder(
      builder: (context, constraints) {
        final physical = Size(
          (constraints.maxWidth * _ratio).floorToDouble(),
          (constraints.maxHeight * _ratio).floorToDouble(),
        );
        if (physical != _physical) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _resize(physical),
          );
        }
        final texture = _textureId;
        return Listener(
          onPointerDown: (e) {
            _downAt = e.localPosition;
            _dragged = false;
            if (widget.kind == ViewKind.garment &&
                e.buttons & (kSecondaryMouseButton | kMiddleMouseButton) != 0) {
              _panning = true;
              return;
            }
            if (_pointNear(e.localPosition) case final name?) {
              setState(() {
                _pointHeld = name;
                _pointAt = e.localPosition;
              });
              return;
            }
            if (widget.gizmo case final turn? when widget.holding) {
              final view = _viewId;
              if (view != null &&
                  widget.kind == ViewKind.garment &&
                  !widget.drawing &&
                  widget.onMeasure == null &&
                  widget.engine.gizmoPress(
                    view: view,
                    x: e.localPosition.dx * _ratio,
                    y: e.localPosition.dy * _ratio,
                    rotate: turn.value,
                  )) {
                _gizmoHeld = true;
                _dragged = true; // not a selection click
                return;
              }
            }
            final press = widget.pattern?.onPress;
            if (press != null) {
              final mm = _toPattern(e.localPosition);
              _patternHeld = mm != null && press(mm, _mmPerPx(e.localPosition));
              if (_patternHeld) return;
            }
            final view = _viewId;
            // ⌥-click pins the cloth under the cursor.
            if (widget.onMeasure != null) return;
            if (view != null && widget.drawing) {
              final started = widget.engine.strokeStart(
                view: view,
                x: e.localPosition.dx * _ratio,
                y: e.localPosition.dy * _ratio,
              );
              if (started) setState(() => _stroke = [e.localPosition]);
              return;
            }
            if (view != null && HardwareKeyboard.instance.isAltPressed) {
              final pin = widget.engine.pinAt(
                view: view,
                x: e.localPosition.dx * _ratio,
                y: e.localPosition.dy * _ratio,
              );
              if (pin != null) {
                _dragged = true; // not a selection click
                widget.onPinned?.call(pin);
                return;
              }
            }
            _holding =
                view != null &&
                // (A tool's own press, above, came first.)
                widget.holding &&
                widget.engine.press(
                  view: view,
                  x: e.localPosition.dx * _ratio,
                  y: e.localPosition.dy * _ratio,
                  // ⇧-drag on a hem lengthens the garment; ⌘-drag (Ctrl
                  // elsewhere) moves the piece around the body.
                  gesture: switch (HardwareKeyboard.instance) {
                    final k when k.isMetaPressed || k.isControlPressed =>
                      Gesture.move,
                    final k when k.isShiftPressed => Gesture.adjust,
                    _ => Gesture.pull,
                  },
                );
          },
          onPointerMove: (e) {
            final view = _viewId;
            if (view == null) return;
            if (_pointHeld != null) {
              setState(() => _pointAt = e.localPosition);
              return;
            }
            if ((e.localPosition - _downAt).distance > 3) _dragged = true;
            // A click's jitter is not a pan: the board would stop following
            // an agent's pieces.
            final jitter = !_dragged && widget.kind == ViewKind.board;
            if (_panning) {
              widget.engine.pan(
                view: view,
                dx: e.delta.dx * _ratio,
                dy: e.delta.dy * _ratio,
              );
              return;
            }
            if (_gizmoHeld) {
              try {
                widget.engine.pull(
                  view: view,
                  x: e.localPosition.dx * _ratio,
                  y: e.localPosition.dy * _ratio,
                );
              } on ApiError catch (error) {
                ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                  SnackBar(
                    content: Text(context.error(error)),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
              return;
            }
            if (_patternHeld) {
              if (_toPattern(e.localPosition) case final mm?) {
                widget.pattern?.onDrag?.call(mm);
              }
              return;
            }
            if (_stroke case final stroke?) {
              widget.engine.strokeTo(
                view: view,
                x: e.localPosition.dx * _ratio,
                y: e.localPosition.dy * _ratio,
              );
              setState(() => stroke.add(e.localPosition));
              return;
            }
            if (widget.drawing) return;
            if (_holding) {
              final change = widget.engine.pull(
                view: view,
                x: e.localPosition.dx * _ratio,
                y: e.localPosition.dy * _ratio,
              );
              if (change != null) {
                setState(() {
                  _change = change;
                  _labelAt = e.localPosition;
                });
              }
              return;
            }
            if (jitter) return;
            widget.engine.drag(
              view: view,
              dx: e.delta.dx * _ratio,
              dy: e.delta.dy * _ratio,
            );
          },
          onPointerUp: (e) {
            if (_panning) {
              _panning = false;
              return;
            }
            if (_gizmoHeld) {
              // One undo step for the whole drag; the shell refreshes.
              _gizmoHeld = false;
              widget.engine.release();
              widget.onSelection?.call(widget.engine.selection());
              return;
            }
            if (_pointHeld case final name?) {
              setState(() => _pointHeld = null);
              final view = _viewId;
              if (view == null || (e.localPosition - _downAt).distance < 3) {
                return;
              }
              try {
                widget.engine.moveBodyPoint(
                  view: view,
                  name: name,
                  x: e.localPosition.dx * _ratio,
                  y: e.localPosition.dy * _ratio,
                );
                widget.engine.release();
                widget.onBodyPoint?.call();
              } on ApiError catch (error) {
                ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                  SnackBar(
                    content: Text(context.error(error)),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
              return;
            }
            if (_patternHeld) {
              _patternHeld = false;
              widget.pattern?.onRelease?.call();
              return;
            }
            final tap = widget.pattern?.onTap;
            if (tap != null) {
              final mm = _dragged ? null : _toPattern(e.localPosition);
              if (mm != null) tap(mm, _mmPerPx(e.localPosition));
              return;
            }
            if (_stroke != null) {
              setState(() => _stroke = null);
              try {
                final line = widget.engine.strokeEnd();
                if (line != null) widget.onDrawn?.call(line);
              } on ApiError catch (error) {
                ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                  SnackBar(
                    content: Text(context.error(error)),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
              return;
            }
            if (widget.drawing) return;
            if (widget.onMeasure case final measure?) {
              final view = _viewId;
              if (view == null || _dragged) return;
              measure(
                view,
                e.localPosition.dx * _ratio,
                e.localPosition.dy * _ratio,
              );
              return;
            }
            if (_holding) {
              _holding = false;
              widget.engine.release();
              if (_change != null) {
                setState(() => _change = null);
                // The pattern changed: let the shell refresh.
                widget.onSelection?.call(widget.engine.selection());
              }
            }
            final view = _viewId;
            if (view == null || _dragged) return;
            final keys = HardwareKeyboard.instance;
            final selection = widget.engine.click(
              view: view,
              x: e.localPosition.dx * _ratio,
              y: e.localPosition.dy * _ratio,
              // ⇧- or Ctrl-click (⌘ on macOS) adds a corner or an edge:
              // to measure between them or constrain them together.
              extend:
                  keys.isShiftPressed ||
                  keys.isControlPressed ||
                  keys.isMetaPressed,
            );
            widget.onSelection?.call(selection);
          },
          onPointerHover: (e) {
            final hover = widget.pattern?.onHover;
            if (hover == null) return;
            final mm = _toPattern(e.localPosition);
            if (mm != null) hover(mm, _mmPerPx(e.localPosition));
          },
          onPointerSignal: (e) {
            if (e is PointerScrollEvent) {
              _zoom(e.localPosition, -e.scrollDelta.dy / 120);
            }
          },
          // Trackpads send gestures, not scrolls: a pinch zooms by its
          // scale, two fingers moving up or down zoom like a wheel; with
          // ⇧ they slide the 3D view.
          onPointerPanZoomStart: (_) => _pinch = 1,
          onPointerPanZoomUpdate: (e) {
            final view = _viewId;
            if (widget.kind == ViewKind.garment &&
                view != null &&
                HardwareKeyboard.instance.isShiftPressed) {
              widget.engine.pan(
                view: view,
                dx: e.localPanDelta.dx * _ratio,
                dy: e.localPanDelta.dy * _ratio,
              );
              _pinch = e.scale;
              return;
            }
            final ratio = e.scale / _pinch;
            _pinch = e.scale;
            // The engine scales by (1 − amount / 10).
            _zoom(e.localPosition, 10 * (1 - 1 / ratio) + e.panDelta.dy / 120);
          },
          child: Stack(
            children: [
              Positioned.fill(
                child: AnimatedOpacity(
                  opacity: texture == null && _image == null ? 0 : 1,
                  duration: const Duration(milliseconds: 220),
                  child: switch ((texture, _image)) {
                    (final int id, _) => Texture(textureId: id),
                    (_, final ui.Image image) => RawImage(
                      image: image,
                      fit: BoxFit.fill,
                    ),
                    _ => const SizedBox.expand(),
                  },
                ),
              ),
              if (_stroke case final stroke?)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _StrokePainter(
                        stroke,
                        Tokens.of(context).accent,
                      ),
                    ),
                  ),
                ),
              if (widget.overlay case final overlay?)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _OverlayPainter(overlay, _toScreen, _frames),
                    ),
                  ),
                ),
              if (widget.bodyPoints)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _PointsPainter(
                        _bodyPoints,
                        held: _pointHeld,
                        heldAt: _pointAt,
                        color: Tokens.of(context).accent,
                        flagged: Tokens.of(context).danger,
                        frames: _frames,
                      ),
                    ),
                  ),
                ),
              if (widget.gizmo case final turn?)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _GizmoPainter(_gizmo, turn, _ratio, _frames),
                    ),
                  ),
                ),
              if (_change case final change?)
                Positioned(
                  left: _labelAt.dx + 14,
                  top: _labelAt.dy - 30,
                  child: _ChangeLabel(change: change),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// "Longer 30 mm", "Taken in 12 mm", "Moved 8 mm" (or in inches)… next to
/// the cursor while changing the pattern in 3D.
class _ChangeLabel extends StatelessWidget {
  const _ChangeLabel({required this.change});

  final PatternChange change;

  String _text(BuildContext context) {
    final l = context.l;
    final mm = change.mm;
    final amount = context.measure(Quantity.mm, mm.abs());
    return switch (change.kind) {
      'fit' => mm >= 0 ? l.changeTakenIn(amount) : l.changeLetOut(amount),
      'move' => l.changeMoved(amount),
      _ => mm >= 0 ? l.changeLonger(amount) : l.changeShorter(amount),
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = Tokens.of(context);
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: p.text.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          _text(context),
          style: ts(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: p.surface,
          ),
        ),
      ),
    );
  }
}

/// The line being drawn on the garment, under the cursor.
class _StrokePainter extends CustomPainter {
  _StrokePainter(this.points, this.color);

  final List<Offset> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_StrokePainter old) => true;
}

/// A board overlay, repainted every frame (the board may pan or zoom).
/// The imported body's arrangement points over the 3D view: a dot each
/// (flagged ones in the warning colour), the one dragged at the pointer.
class _PointsPainter extends CustomPainter {
  _PointsPainter(
    this.points, {
    required this.held,
    required this.heldAt,
    required this.color,
    required this.flagged,
    required Listenable frames,
  }) : super(repaint: frames);

  final List<(BodyPointView, Offset)> Function() points;
  final String? held;
  final Offset heldAt;
  final Color color;
  final Color flagged;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFFFFFFFF);
    for (final (p, at) in points()) {
      final centre = p.name == held ? heldAt : at;
      canvas.drawCircle(
        centre,
        6,
        Paint()..color = p.flagged ? flagged : color,
      );
      canvas.drawCircle(centre, 6, ring);
    }
  }

  @override
  bool shouldRepaint(_PointsPainter old) => true;
}

/// The colour of the gizmo's x, y and z handles.
const _gizmoColours = [Color(0xFFE59A2F), Color(0xFF22A99B), Color(0xFF7C66E0)];

/// The move / turn gizmo over the 3D view: three arrows, or with turn on
/// three rings, along the world's x, y and z.
class _GizmoPainter extends CustomPainter {
  _GizmoPainter(this.gizmo, this.turn, this.ratio, Listenable frames)
    : super(repaint: Listenable.merge([frames, turn]));

  final GizmoView? Function() gizmo;
  final ValueListenable<bool> turn;

  /// View pixels per logical pixel.
  final double ratio;

  @override
  void paint(Canvas canvas, Size size) {
    final g = gizmo();
    if (g == null) return;
    Offset at(double x, double y) => Offset(x, y) / ratio;
    final centre = at(g.centreX, g.centreY);
    final halo = Paint()
      ..color = const Color(0xCCFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (var i = 0; i < 3; i++) {
      final line = Paint()
        ..color = _gizmoColours[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      if (turn.value) {
        final points = g.rings[i];
        final path = Path();
        for (var k = 0; k + 1 < points.length; k += 2) {
          final p = at(points[k], points[k + 1]);
          k == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path, halo);
        canvas.drawPath(path, line);
      } else {
        final tip = at(g.tips[2 * i], g.tips[2 * i + 1]);
        canvas.drawLine(centre, tip, halo);
        canvas.drawLine(centre, tip, line);
        // The head: a triangle at the tip.
        final dir = tip - centre;
        if (dir.distance > 1) {
          final u = dir / dir.distance;
          final n = Offset(-u.dy, u.dx);
          final head = Path()
            ..moveTo(tip.dx + u.dx * 8, tip.dy + u.dy * 8)
            ..lineTo(tip.dx - u.dx * 6 + n.dx * 6, tip.dy - u.dy * 6 + n.dy * 6)
            ..lineTo(tip.dx - u.dx * 6 - n.dx * 6, tip.dy - u.dy * 6 - n.dy * 6)
            ..close();
          canvas.drawPath(head, Paint()..color = _gizmoColours[i]);
        }
      }
    }
    canvas.drawCircle(centre, 4, Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawCircle(
      centre,
      4,
      Paint()
        ..color = const Color(0xFF3A3A44)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_GizmoPainter old) => true;
}

class _OverlayPainter extends CustomPainter {
  _OverlayPainter(this.overlay, this.toScreen, Listenable frames)
    : super(repaint: frames);

  final BoardOverlay overlay;
  final Offset Function(Offset mm) toScreen;

  @override
  void paint(Canvas canvas, Size size) => overlay(canvas, toScreen);

  @override
  bool shouldRepaint(_OverlayPainter old) => true;
}
