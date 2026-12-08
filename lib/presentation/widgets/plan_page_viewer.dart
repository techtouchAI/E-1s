import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
// `flutter/services` exports the keyboard tables; `flutter/scheduler` the
// `Ticker` that drives the pan inertia.
import 'package:flutter/services.dart';

import '../../domain/models/sheet_insert.dart';
import 'plan_sheet_composer.dart';

/// Screen-pixel size of an inserted element's corner resize handle.
const double _insertHandleSize = 10;

/// Smallest size an insert may be resized to, in page points.
const double _minInsertSize = 20;

/// Drives a [PlanPageViewer]: zoom buttons, fit requests and the zoom level
/// shown in the label. A controller serves one viewer at a time.
class PlanViewerController extends ChangeNotifier {
  _PlanPageViewerState? _viewer;

  /// The scale at which one PDF point covers 96/72 logical pixels — the
  /// physical size of the printed A4 sheet on a standard-density screen.
  static const double actualSizeScale = 96 / 72;

  /// Zoom relative to the printed size (1.0 = 100 %).
  double get zoom => (_viewer?._scale ?? actualSizeScale) / actualSizeScale;

  /// Zoom label, e.g. `85%`.
  String get zoomLabel => '${(zoom * 100).round()}%';

  bool get canZoomIn => _viewer?._canZoomIn ?? false;
  bool get canZoomOut => _viewer?._canZoomOut ?? false;

  void zoomIn() => _viewer?._zoomBy(_PlanPageViewerState._buttonStep);
  void zoomOut() => _viewer?._zoomBy(1 / _PlanPageViewerState._buttonStep);

  /// Fits the page width to the viewport.
  void fitWidth() => _viewer?._fitWidth(animate: true);

  /// Fits a whole page inside the viewport.
  void fitPage() => _viewer?._fitPage();

  /// Shows the sheet at its printed physical size.
  void actualSize() => _viewer?._zoomTo(actualSizeScale);

  void _attach(_PlanPageViewerState viewer) => _viewer = viewer;

  void _detach(_PlanPageViewerState viewer) {
    if (identical(_viewer, viewer)) _viewer = null;
  }

  void _changed() => notifyListeners();
}

/// Pan-and-zoom viewer for a vertical stack of composed A4 pages.
///
/// Pages are painted from their resolution-independent pictures in PDF
/// points, so text stays sharp at every zoom level and shows exactly the
/// printed font sizes and spacing. Only visible pages are painted.
///
/// Interaction:
/// - touch: drag to pan with inertia, pinch to zoom around the fingers,
///   double-tap to toggle between fit-width and 2.5×;
/// - trackpad: two-finger pan and pinch;
/// - mouse: wheel scrolls (Shift for horizontal), Ctrl/⌘ + wheel zooms around
///   the pointer;
/// - keyboard: Ctrl + `=`/`-`/`0`, arrow keys and Page Up/Down.
class PlanPageViewer extends StatefulWidget {
  const PlanPageViewer({
    super.key,
    required this.pages,
    this.controller,
    this.onInsertChanged,
    this.onInsertDragEnd,
    this.inserts = const <SheetInsert>[],
    this.onInsertDelete,
    this.onInsertShapeChanged,
    this.semanticLabel,
  });

  final List<PlanSheetPage> pages;
  final PlanViewerController? controller;

  /// Enables dragging and resizing the inserted elements. Called on every
  /// gesture step with the element's id, its zero-based page index and the
  /// new geometry in page points; null keeps the viewer read-only.
  final void Function(String id, int pageIndex, Rect rect)? onInsertChanged;

  /// Called once when a drag/resize gesture finishes, so the caller can persist
  /// the new geometry in a single write.
  final VoidCallback? onInsertDragEnd;

  /// The insert catalogue (id → kind) of the sheet being shown.
  final List<SheetInsert> inserts;

  /// Deletes the insert chosen by a tap (wired to the toolbar's remove
  /// button); null hides the selection toolbar.
  final ValueChanged<String>? onInsertDelete;

  /// Swaps the drawing of the selected shape (wired to the toolbar's «Change
  /// shape» menu).
  final void Function(String id, SheetShape shape)? onInsertShapeChanged;

  final String? semanticLabel;

  /// Space around and between pages, in page points.
  static const double padding = 16;
  static const double gap = 16;

  @override
  State<PlanPageViewer> createState() => _PlanPageViewerState();
}

@immutable
class _View {
  const _View(this.scale, this.offset);
  final double scale;
  final Offset offset;

  Offset toScene(Offset local) => (local - offset) / scale;
}

/// A live drag or resize of one inserted element, anchored at the geometry the
/// gesture started from so recomposition mid-drag cannot drift it.
class _InsertGesture {
  const _InsertGesture({
    required this.id,
    required this.pageIndex,
    required this.startRect,
    required this.startScene,
    required this.resize,
  });

  final String id;
  final int pageIndex;
  final Rect startRect;
  final Offset startScene;
  final bool resize;
}

class _PlanPageViewerState extends State<PlanPageViewer>
    with SingleTickerProviderStateMixin {
  static const double _minScale = 0.2;
  static const double _maxScale = 8;
  static const double _buttonStep = 1.25;
  static const double _doubleTapScale = 2.5;

  /// Friction coefficient of the pan inertia (matches InteractiveViewer).
  static const double _drag = 0.0000135;

  final ValueNotifier<_View> _view = ValueNotifier<_View>(const _View(1, Offset.zero));
  final FocusNode _focusNode = FocusNode(debugLabel: 'PlanPageViewer');
  Ticker? _inertia;

  Size _viewport = Size.zero;
  bool _fitted = true;

  // Gesture state.
  double _gestureStartScale = 1;
  Offset _gestureFocalScene = Offset.zero;
  bool _gestureScaled = false;
  Offset? _doubleTapPosition;

  // Insert drag/resize state (see [PlanPageViewer.onInsertChanged]).
  _InsertGesture? _insertGesture;
  String? _activeInsertId;
  String? _selectedInsertId;

  /// Geometry being dragged right now. It is painted over the composed page
  /// and only stored when the gesture ends, so a drag never re-lays out the
  /// whole sheet on every frame.
  String? _liveInsertId;
  Rect? _liveRect;

  MouseCursor _cursor = SystemMouseCursors.basic;

  double get _scale => _view.value.scale;
  bool get _canZoomIn => _scale < _maxScale - 1e-6;
  bool get _canZoomOut => _scale > _effectiveMinScale + 1e-6;

  Size get _contentSize {
    final count = math.max(1, widget.pages.length);
    return Size(
      PlanSheetPage.width + 2 * PlanPageViewer.padding,
      count * PlanSheetPage.height + (count - 1) * PlanPageViewer.gap + 2 * PlanPageViewer.padding,
    );
  }

  /// Never allow zooming out below a whole page fitting the viewport.
  double get _effectiveMinScale => math.min(_minScale, _fitPageScale);

  double get _fitWidthScale => _viewport.isEmpty
      ? 1
      : (_viewport.width / _contentSize.width).clamp(_minScale, _maxScale).toDouble();

  double get _fitPageScale {
    if (_viewport.isEmpty) return 1;
    final page = Size(
      PlanSheetPage.width + 2 * PlanPageViewer.padding,
      PlanSheetPage.height + 2 * PlanPageViewer.padding,
    );
    return math.min(_viewport.width / page.width, _viewport.height / page.height)
        .clamp(0.05, _maxScale)
        .toDouble();
  }

  static Rect _pageRect(int index) => Rect.fromLTWH(
        PlanPageViewer.padding,
        PlanPageViewer.padding + index * (PlanSheetPage.height + PlanPageViewer.gap),
        PlanSheetPage.width,
        PlanSheetPage.height,
      );

  @override
  void initState() {
    super.initState();
    widget.controller?._attach(this);
  }

  @override
  void didUpdateWidget(PlanPageViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller?._detach(this);
      widget.controller?._attach(this);
    }
    if (oldWidget.pages.length != widget.pages.length) {
      // Content height changed (text flowed onto another page): keep the
      // current scale and position, only re-clamping to the new bounds.
      _setView(_clamp(_view.value));
    }
  }

  @override
  void dispose() {
    widget.controller?._detach(this);
    _inertia?.dispose();
    _focusNode.dispose();
    _view.dispose();
    super.dispose();
  }

  // ---- Transform ----------------------------------------------------------

  /// Centers content smaller than the viewport and keeps larger content inside
  /// it on each axis.
  _View _clamp(_View view) {
    final scale = view.scale.clamp(_effectiveMinScale, _maxScale).toDouble();
    final content = _contentSize * scale;
    double axis(double offset, double contentExtent, double viewportExtent) {
      if (contentExtent <= viewportExtent) return (viewportExtent - contentExtent) / 2;
      return offset.clamp(viewportExtent - contentExtent, 0.0).toDouble();
    }

    return _View(
      scale,
      Offset(
        axis(view.offset.dx, content.width, _viewport.width),
        axis(view.offset.dy, content.height, _viewport.height),
      ),
    );
  }

  void _setView(_View next) {
    _view.value = next;
    widget.controller?._changed();
  }

  void _onViewport(Size size) {
    if (size == _viewport) return;
    _viewport = size;
    if (_fitted) {
      _fitted = false;
      _view.value = _clamp(const _View(1, Offset.zero).copyWithScale(_fitWidthScale));
    } else {
      _view.value = _clamp(_view.value);
    }
    _notifyController();
  }

  /// Tells the controller that the view changed without breaking the build
  /// phase: the viewport is measured while laying out (inside a
  /// [LayoutBuilder]), and rebuilding a listener then throws. The zoom bar is
  /// refreshed on the next frame instead.
  void _notifyController() {
    final controller = widget.controller;
    if (controller == null) return;
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      scheduler.addPostFrameCallback((_) {
        if (mounted) controller._changed();
      });
    } else {
      controller._changed();
    }
  }

  void _zoomTo(double scale, {Offset? focal}) {
    _inertia?.dispose();
    _inertia = null;
    final focus = focal ?? _viewport.center(Offset.zero);
    final scene = _view.value.toScene(focus);
    final target = scale.clamp(_effectiveMinScale, _maxScale).toDouble();
    _setView(_clamp(_View(target, focus - scene * target)));
  }

  void _zoomBy(double factor) => _zoomTo(_scale * factor);

  void _fitWidth({required bool animate}) => _zoomTo(_fitWidthScale);

  void _fitPage() => _zoomTo(_fitPageScale);

  void _panBy(Offset delta) => _setView(_clamp(_View(_scale, _view.value.offset + delta)));

  // ---- Gestures -----------------------------------------------------------

  void _onScaleStart(ScaleStartDetails details) {
    _inertia?.dispose();
    _inertia = null;
    _focusNode.requestFocus();
    _selectInsert(null);
    final insertGesture = _insertAt(details.localFocalPoint);
    if (insertGesture != null) {
      _insertGesture = insertGesture;
      setState(() => _activeInsertId = insertGesture.id);
      return;
    }
    _gestureStartScale = _scale;
    _gestureFocalScene = _view.value.toScene(details.localFocalPoint);
    _gestureScaled = false;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final insertGesture = _insertGesture;
    if (insertGesture != null) {
      _updateInsert(insertGesture, details.localFocalPoint);
      return;
    }
    if (details.scale != 1) _gestureScaled = true;
    final scale = (_gestureStartScale * details.scale).clamp(_effectiveMinScale, _maxScale).toDouble();
    final offset = details.localFocalPoint - _gestureFocalScene * scale;
    _setView(_clamp(_View(scale, offset)));
  }

  void _onScaleEnd(ScaleEndDetails details) {
    final insertGesture = _insertGesture;
    if (insertGesture != null) {
      _insertGesture = null;
      setState(() => _activeInsertId = null);
      _commitLiveInsert(insertGesture.pageIndex);
      return;
    }
    final velocity = details.velocity.pixelsPerSecond;
    if (_gestureScaled || velocity.distance < 60) return;
    _inertia?.dispose();
    _inertia = Ticker(_onInertiaTick)..start();
    _inertiaVelocity = velocity;
  }

  Offset _inertiaVelocity = Offset.zero;

  void _onInertiaTick(Duration elapsed) {
    final ticker = _inertia;
    if (ticker == null) return;
    // One frame at 60 fps: velocity decays with the friction coefficient and
    // the view follows the remaining velocity in scene points.
    const dt = 1 / 60;
    final decay = math.exp(-_drag * _inertiaVelocity.distance * dt);
    _panBy(_inertiaVelocity * dt);
    _inertiaVelocity *= decay;
    if (_inertiaVelocity.distance < 12) {
      ticker.dispose();
      _inertia = null;
    }
  }

  void _onDoubleTap() {
    final position = _doubleTapPosition;
    if (position == null) return;
    if (_scale > _fitWidthScale * 1.4) {
      _zoomTo(_fitWidthScale);
    } else {
      _zoomTo(_fitWidthScale * _doubleTapScale, focal: position);
    }
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isMetaPressed) {
      final factor = math.exp(-event.scrollDelta.dy / 320);
      _zoomTo(_scale * factor, focal: event.localPosition);
      return;
    }
    if (keys.isShiftPressed) {
      _panBy(Offset(-event.scrollDelta.dy, 0));
    } else {
      _panBy(-event.scrollDelta);
    }
  }

  void _onHover(PointerHoverEvent event) {
    final gesture = _insertAt(event.localPosition);
    final cursor = gesture == null
        ? SystemMouseCursors.basic
        : (gesture.resize ? SystemMouseCursors.resizeDownRight : SystemMouseCursors.move);
    if (cursor != _cursor) setState(() => _cursor = cursor);
    final id = gesture?.id;
    if (id != _activeInsertId && _insertGesture == null) {
      setState(() => _activeInsertId = id);
    }
  }

  Map<ShortcutActivator, VoidCallback> get _shortcuts => <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.equal, control: true): () => _zoomBy(_buttonStep),
        const SingleActivator(LogicalKeyboardKey.add, control: true): () => _zoomBy(_buttonStep),
        const SingleActivator(LogicalKeyboardKey.minus, control: true): () => _zoomBy(1 / _buttonStep),
        const SingleActivator(LogicalKeyboardKey.digit0, control: true): () => _zoomTo(_fitWidthScale),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _panBy(const Offset(60, 0)),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _panBy(const Offset(-60, 0)),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _panBy(const Offset(0, 60)),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _panBy(const Offset(0, -60)),
        const SingleActivator(LogicalKeyboardKey.pageUp): () => _panBy(Offset(0, _viewport.height * 0.9)),
        const SingleActivator(LogicalKeyboardKey.pageDown): () => _panBy(Offset(0, -_viewport.height * 0.9)),
        const SingleActivator(LogicalKeyboardKey.escape): () => _selectInsert(null),
      };

  // ---- Inserts ------------------------------------------------------------

  /// The element under [local] (its corner handle first), or null when the
  /// viewer is read-only or nothing is there.
  _InsertGesture? _insertAt(Offset local) {
    if (widget.onInsertChanged == null) return null;
    final scene = _view.value.toScene(local);
    final count = widget.pages.length;
    for (var index = 0; index < count; index++) {
      final pageRect = _pageRect(index);
      if (!pageRect.contains(scene)) continue;
      final local = scene - pageRect.topLeft;
      final inserts = widget.pages[index].inserts;
      for (final (id, rect) in inserts.reversed) {
        final handle = Rect.fromCenter(
          center: Offset(rect.right, rect.bottom),
          width: math.max(_insertHandleSize * 2, 18 / _scale),
          height: math.max(_insertHandleSize * 2, 18 / _scale),
        );
        if (handle.contains(local)) {
          return _InsertGesture(
            id: id,
            pageIndex: index,
            startRect: rect,
            startScene: local,
            resize: true,
          );
        }
      }
      for (final (id, rect) in inserts.reversed) {
        if (rect.contains(local)) {
          return _InsertGesture(
            id: id,
            pageIndex: index,
            startRect: rect,
            startScene: local,
            resize: false,
          );
        }
      }
    }
    return null;
  }

  void _updateInsert(_InsertGesture gesture, Offset localFocal) {
    final scene = _view.value.toScene(localFocal);
    final page = _pageRect(gesture.pageIndex);
    final local = scene - page.topLeft;
    final delta = local - gesture.startScene;
    final start = gesture.startRect;
    Rect next;
    if (gesture.resize) {
      next = Rect.fromLTWH(
        start.left,
        start.top,
        math.max(_minInsertSize, start.width + delta.dx),
        math.max(_minInsertSize, start.height + delta.dy),
      );
    } else {
      next = start.shift(delta);
    }
    next = Rect.fromLTWH(
      next.left.clamp(-start.width + _minInsertSize, PlanSheetPage.width - _minInsertSize).toDouble(),
      next.top.clamp(0.0, PlanSheetPage.height - _minInsertSize).toDouble(),
      next.width,
      next.height,
    );
    setState(() {
      _liveInsertId = gesture.id;
      _liveRect = next;
    });
  }

  /// Stores the geometry the gesture produced, once, and clears the preview.
  void _commitLiveInsert(int pageIndex) {
    final id = _liveInsertId;
    final rect = _liveRect;
    if (id != null && rect != null) {
      widget.onInsertChanged?.call(id, pageIndex, rect);
    }
    if (_liveInsertId != null || _liveRect != null) {
      setState(() {
        _liveInsertId = null;
        _liveRect = null;
      });
    }
    widget.onInsertDragEnd?.call();
  }

  void _selectInsert(String? id) {
    if (_selectedInsertId == id) return;
    setState(() => _selectedInsertId = id);
  }

  void _onTapUp(TapUpDetails details) {
    _focusNode.requestFocus();
    final insert = _insertAt(details.localPosition);
    if (insert == null) {
      _selectInsert(null);
      return;
    }
    if (widget.onInsertDelete == null) return;
    _selectInsert(insert.id);
  }

  SheetShape? _shapeOf(String id) {
    for (final insert in widget.inserts) {
      if (insert.id == id && insert.kind == SheetInsertKind.shape) return insert.shape;
    }
    return null;
  }

  static const double _toolbarMinWidth = 40;
  static const double _toolbarMaxWidth = 480;

  /// Contextual toolbar of the selected insert, floating over the sheet.
  Widget? _insertToolbar(ThemeData theme, Size size, _View view) {
    final id = _selectedInsertId;
    if (id == null || widget.onInsertDelete == null) return null;
    Rect? geometry;
    var pageIndex = 0;
    for (var index = 0; index < widget.pages.length; index++) {
      for (final (insertId, rect) in widget.pages[index].inserts) {
        if (insertId == id) {
          geometry = rect;
          pageIndex = index;
        }
      }
    }
    if (geometry == null) return null;
    if (_liveInsertId == id && _liveRect != null) geometry = _liveRect!;
    final scene = _pageRect(pageIndex).topLeft + geometry.bottomRight;
    final screen = scene * view.scale + view.offset;
    final shape = _shapeOf(id);
    return Positioned(
      left: (screen.dx - 200).clamp(4.0, math.max(4.0, size.width - 404)).toDouble(),
      top: (screen.dy + 8).clamp(4.0, size.height - 60).toDouble(),
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(10),
        color: theme.colorScheme.surface,
        child: SizedBox(
          width: 400,
          child: Row(
            children: <Widget>[
              IconButton(
                tooltip: 'حذف العنصر',
                onPressed: () {
                  widget.onInsertDelete!(id);
                  _selectInsert(null);
                },
                icon: const Icon(Icons.delete_outline, size: 20),
              ),
              if (shape != null)
                PopupMenuButton<SheetShape>(
                  tooltip: 'تغيير الشكل',
                  onSelected: (next) => widget.onInsertShapeChanged?.call(id, next),
                  itemBuilder: (BuildContext context) => <PopupMenuEntry<SheetShape>>[
                    for (final option in SheetShape.values)
                      PopupMenuItem<SheetShape>(value: option, child: Text(option.label)),
                  ],
                ),
              Expanded(
                child: Slider(
                  value: geometry.width.clamp(_toolbarMinWidth, _toolbarMaxWidth).toDouble(),
                  min: _toolbarMinWidth,
                  max: _toolbarMaxWidth,
                  onChanged: (double width) {
                    final current = geometry;
                    if (current == null) return;
                    final height = current.width > 0
                        ? current.height * (width / current.width)
                        : current.height;
                    setState(() {
                      _liveInsertId = id;
                      _liveRect = Rect.fromLTWH(current.left, current.top, width, height);
                    });
                  },
                  onChangeEnd: (_) => _commitLiveInsert(pageIndex),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(builder: (BuildContext context, BoxConstraints constraints) {
      final size = constraints.biggest;
      // Adjusting the transform repaints only the painter (zoom listeners are
      // notified after the frame), so this is safe during layout.
      if (size.isFinite) _onViewport(size);
      final content = CallbackShortcuts(
        bindings: _shortcuts,
        child: Focus(
          focusNode: _focusNode,
          child: Semantics(
            container: true,
            label: widget.semanticLabel ?? 'ورقة A4',
            hint: widget.onInsertChanged == null
                ? null
                : 'اسحب أي عنصر لإزاحته، أو مقبض زاويته لتحجيمه',
            child: Listener(
              onPointerSignal: _onPointerSignal,
              child: MouseRegion(
                cursor: _cursor,
                onHover: _onHover,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onScaleStart: _onScaleStart,
                  onScaleUpdate: _onScaleUpdate,
                  onScaleEnd: _onScaleEnd,
                  onTapUp: _onTapUp,
                  onDoubleTapDown: (TapDownDetails details) => _doubleTapPosition = details.localPosition,
                  onDoubleTap: _onDoubleTap,
                  child: ClipRect(
                    child: CustomPaint(
                      size: size,
                      painter: _PagesPainter(
                        pages: widget.pages,
                        view: _view,
                        shadowColor: theme.shadowColor,
                        showInserts: widget.onInsertChanged != null,
                        activeInsertId: _activeInsertId ?? _selectedInsertId,
                        liveInsertId: _liveInsertId,
                        liveRect: _liveRect,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      if (_selectedInsertId == null) return content;
      // The toolbar follows the sheet while it is panned or zoomed.
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          content,
          ValueListenableBuilder<_View>(
            valueListenable: _view,
            builder: (BuildContext context, _View view, Widget? _) =>
                _insertToolbar(theme, size, view) ?? const SizedBox.shrink(),
          ),
        ],
      );
    });
  }
}

extension on _View {
  _View copyWithScale(double scale) => _View(scale, offset);
}

class _PagesPainter extends CustomPainter {
  _PagesPainter({
    required this.pages,
    required this.view,
    required this.shadowColor,
    this.showInserts = false,
    this.activeInsertId,
    this.liveInsertId,
    this.liveRect,
  }) : super(repaint: view);

  final List<PlanSheetPage> pages;
  final ValueNotifier<_View> view;
  final Color shadowColor;
  final bool showInserts;
  final String? activeInsertId;

  /// The element being dragged right now and its uncommitted geometry.
  final String? liveInsertId;
  final Rect? liveRect;

  static const Color _insertColor = Color(0xff154c79);

  @override
  void paint(Canvas canvas, Size size) {
    final current = view.value;
    final visible = current.toScene(Offset.zero) & (size / current.scale);
    canvas.save();
    canvas.translate(current.offset.dx, current.offset.dy);
    canvas.scale(current.scale);
    for (var i = 0; i < pages.length; i++) {
      final page = pages[i];
      final rect = _PlanPageViewerState._pageRect(i);
      if (!rect.inflate(PlanPageViewer.gap).overlaps(visible)) continue;
      canvas.drawShadow(Path()..addRect(rect), shadowColor, 3, false);
      canvas.save();
      canvas.translate(rect.left, rect.top);
      canvas.clipRect(Offset.zero & rect.size);
      canvas.drawPicture(page.picture);
      if (showInserts) {
        final stroke = math.max(1.0, 1.4 / current.scale);
        for (final (id, composedRect) in page.inserts) {
          final insertRect = id == liveInsertId && liveRect != null ? liveRect! : composedRect;
          final active = id == activeInsertId || id == liveInsertId;
          canvas.drawRect(
            insertRect.deflate(stroke / 2),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = stroke
              ..color = _insertColor.withValues(alpha: active ? 0.9 : 0.4),
          );
          if (!active) continue;
          final handleSize = math.max(6.0, _insertHandleSize / current.scale);
          final handleRect = Rect.fromCenter(
            center: Offset(insertRect.right, insertRect.bottom),
            width: handleSize,
            height: handleSize,
          );
          canvas.drawRect(handleRect, Paint()..color = Colors.white);
          canvas.drawRect(
            handleRect,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = stroke
              ..color = _insertColor,
          );
        }
      }
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PagesPainter oldDelegate) =>
      !identical(oldDelegate.pages, pages) ||
      oldDelegate.shadowColor != shadowColor ||
      oldDelegate.showInserts != showInserts ||
      oldDelegate.activeInsertId != activeInsertId ||
      oldDelegate.liveInsertId != liveInsertId ||
      oldDelegate.liveRect != liveRect;
}

/// Compact floating zoom control: zoom out, the current zoom (tap for the
/// printed physical size) and zoom in.
class PlanZoomBar extends StatelessWidget {
  const PlanZoomBar({super.key, required this.controller, this.onFitWidth});

  final PlanViewerController controller;
  final VoidCallback? onFitWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 2,
      color: theme.colorScheme.surface.withValues(alpha: 0.94),
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: ListenableBuilder(
        listenable: controller,
        builder: (BuildContext context, Widget? _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            IconButton(
              tooltip: 'تصغير',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.zoom_out),
              onPressed: controller.canZoomOut ? controller.zoomOut : null,
            ),
            Tooltip(
              message: 'حجم الطباعة الحقيقي',
              child: InkWell(
                key: const ValueKey<String>('plan-zoom-level'),
                customBorder: const StadiumBorder(),
                onTap: controller.actualSize,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 52, minHeight: 40),
                  child: Center(
                    child: Text(
                      controller.zoomLabel,
                      style: theme.textTheme.labelLarge,
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'تكبير',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.zoom_in),
              onPressed: controller.canZoomIn ? controller.zoomIn : null,
            ),
            if (onFitWidth != null) ...<Widget>[
              const VerticalDivider(width: 1, indent: 8, endIndent: 8),
              IconButton(
                tooltip: 'ملاءمة العرض',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.fit_screen_outlined),
                onPressed: onFitWidth,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
