import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../core/theme/dimens.dart';
import '../../data/pdf/exam_pdf.dart';

/// Pinch-to-zoom viewer of a stack of A4 pages.
///
/// Pages are the ones rasterized by [PdfPreview] from the very same PDF as the
/// exports, but they are laid out by this widget instead of the stock list:
/// every page can be magnified with two fingers (or a pinch on a trackpad),
/// panned with one finger with inertia, and double-tapped to toggle between
/// fit-width and 2.5×.
class ExamPagesViewer extends StatefulWidget {
  const ExamPagesViewer({
    super.key,
    required this.pagesBuilder,
    required this.build,
    this.toolbar = const <Widget>[],
  });

  /// Paints one page at its natural A4 size (in points).
  final Widget Function(BuildContext context, PdfPreviewPageData page) pagesBuilder;

  /// Builds the PDF the pages come from (same renderer as the exports).
  final LayoutCallback build;

  /// Controls shown in the toolbar, laid out in a single scrolling line.
  final List<Widget> toolbar;

  @override
  State<ExamPagesViewer> createState() => ExamPagesViewerState();
}

class ExamPagesViewerState extends State<ExamPagesViewer> {
  static const double _minScale = 0.2;
  static const double _maxScale = 10;
  static const double _doubleTapScale = 2.5;
  static const double _buttonStep = 1.25;
  static const double _drag = 0.0000135;

  /// Space around and between pages, in page points.
  static const double padding = 16;
  static const double gap = 16;

  /// A4 in PDF points (the paper the PDF renderer uses).
  static double get pageWidth => ExamPdf.pageFormat.width;
  static double get pageHeight => ExamPdf.pageFormat.height;

  /// Current transform, as a value the pages area listens to so a pan or a
  /// pinch never rebuilds the toolbar nor the page images.
  final ValueNotifier<_ExamView> _view =
      ValueNotifier<_ExamView>(const _ExamView(1, Offset.zero));
  final FocusNode _focusNode = FocusNode(debugLabel: 'ExamPagesViewer');
  Ticker? _inertia;
  Offset _inertiaVelocity = Offset.zero;

  Size _viewport = Size.zero;
  bool _needsFit = true;
  int _pageCount = 1;

  double _gestureStartScale = 1;
  Offset _gestureFocalScene = Offset.zero;
  bool _gestureScaled = false;
  Offset? _doubleTapPosition;

  double get _scale => _view.value.scale;

  Size get _contentSize {
    final count = math.max(1, _pageCount);
    return Size(
      pageWidth + 2 * padding,
      count * pageHeight + (count - 1) * gap + 2 * padding,
    );
  }

  double get _effectiveMinScale => math.min(_minScale, _fitPageScale);

  double _fitWidthOf(Size viewport) => viewport.isEmpty
      ? 1
      : (viewport.width / _contentSize.width).clamp(_minScale, _maxScale).toDouble();

  double get _fitWidthScale => _fitWidthOf(_viewport);

  double get _fitPageScale {
    if (_viewport.isEmpty) return 1;
    return math
        .min(_viewport.width / (pageWidth + 2 * padding),
            _viewport.height / (pageHeight + 2 * padding))
        .clamp(0.05, _maxScale)
        .toDouble();
  }

  void zoomIn() => _zoomBy(_buttonStep);
  void zoomOut() => _zoomBy(1 / _buttonStep);
  void fitWidth() => _zoomTo(_fitWidthScale);

  @override
  void dispose() {
    _inertia?.dispose();
    _focusNode.dispose();
    _view.dispose();
    super.dispose();
  }

  // ---- Transform ----------------------------------------------------------

  _ExamView _clamp(_ExamView view) {
    final scale = view.scale.clamp(_effectiveMinScale, _maxScale).toDouble();
    final content = _contentSize * scale;
    double axis(double offset, double contentExtent, double viewportExtent) {
      if (contentExtent <= viewportExtent) return (viewportExtent - contentExtent) / 2;
      return offset.clamp(viewportExtent - contentExtent, 0.0).toDouble();
    }

    return _ExamView(
      scale,
      Offset(
        axis(view.offset.dx, content.width, _viewport.width),
        axis(view.offset.dy, content.height, _viewport.height),
      ),
    );
  }

  /// Publishes the transform. Called from gestures (outside the layout), so
  /// the listeners rebuild normally.
  void _setView(_ExamView next) => _view.value = next;

  /// Applies a transform discovered while laying out. Building listeners from
  /// inside the layout phase would break the current frame, so the value is
  /// published right after it.
  void _publishAfterLayout(_ExamView next) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _view.value != next) _view.value = next;
    });
  }

  /// The transform to paint with. The first layout of a viewport fits the
  /// paper to the available width; `zoom` is the transform itself, so a
  /// gesture applies on the very next frame, while a change discovered here
  /// (during layout) is published after the frame.
  _ExamView _resolveView(Size viewport, int pageCount, _ExamView zoom) {
    if (viewport != _viewport) {
      // Fit to width the first time (and after an empty layout); a resize
      // keeps the magnification the reader chose.
      final first = _viewport.isEmpty;
      _viewport = viewport;
      if (first) _needsFit = true;
    }
    if (pageCount != _pageCount) {
      // More pages means a taller sheet: keep the magnification and let the
      // clamp below re-centre it.
      _pageCount = pageCount;
    }

    if (viewport.isEmpty) return zoom;
    if (_needsFit) {
      _needsFit = false;
      final fitted = _clamp(_ExamView(_fitWidthOf(viewport), Offset.zero));
      _publishAfterLayout(fitted);
      return fitted;
    }
    final clamped = _clamp(zoom);
    if (clamped != zoom) _publishAfterLayout(clamped);
    return clamped;
  }

  void _zoomTo(double scale, {Offset? focal}) {
    _inertia?.dispose();
    _inertia = null;
    final focus = focal ?? _viewport.center(Offset.zero);
    final scene = _view.value.toScene(focus);
    final target = scale.clamp(_effectiveMinScale, _maxScale).toDouble();
    _setView(_clamp(_ExamView(target, focus - scene * target)));
  }

  void _zoomBy(double factor) => _zoomTo(_scale * factor);

  void _panBy(Offset delta) =>
      _setView(_clamp(_ExamView(_scale, _view.value.offset + delta)));

  // ---- Gestures -----------------------------------------------------------

  void _onScaleStart(ScaleStartDetails details) {
    _inertia?.dispose();
    _inertia = null;
    _focusNode.requestFocus();
    _gestureStartScale = _scale;
    _gestureFocalScene = _view.value.toScene(details.localFocalPoint);
    _gestureScaled = false;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (details.scale != 1) _gestureScaled = true;
    final scale = (_gestureStartScale * details.scale)
        .clamp(_effectiveMinScale, _maxScale)
        .toDouble();
    final offset = details.localFocalPoint - _gestureFocalScene * scale;
    _setView(_clamp(_ExamView(scale, offset)));
  }

  void _onScaleEnd(ScaleEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond;
    if (_gestureScaled || velocity.distance < 60) return;
    _inertia?.dispose();
    _inertia = Ticker(_onInertiaTick)..start();
    _inertiaVelocity = velocity;
  }

  void _onInertiaTick(Duration elapsed) {
    final ticker = _inertia;
    if (ticker == null) return;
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

  Map<ShortcutActivator, VoidCallback> get _shortcuts => <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.equal, control: true): zoomIn,
        const SingleActivator(LogicalKeyboardKey.add, control: true): zoomIn,
        const SingleActivator(LogicalKeyboardKey.minus, control: true): zoomOut,
        const SingleActivator(LogicalKeyboardKey.digit0, control: true): fitWidth,
        const SingleActivator(LogicalKeyboardKey.numpad0, control: true): fitWidth,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: <Widget>[
          // One single line — answers switch, download, full screen — with the
          // zoom controls after them. The row never wraps: on a narrow screen
          // it scrolls sideways instead of pushing content to a second row.
          _ExamPreviewToolbar(
            children: <Widget>[
              ...widget.toolbar,
              const _ToolbarDivider(),
              _ZoomButton(
                tooltip: 'تكبير',
                icon: Icons.zoom_in,
                view: _view,
                enabled: (view) => view.scale < _maxScale - 1e-6,
                onPressed: zoomIn,
              ),
              AnimatedBuilder(
                animation: _view,
                builder: (context, _) => Text(
                  '${(100 * _view.value.scale * 72 / 96).round()}%',
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.labelMedium,
                ),
              ),
              _ZoomButton(
                tooltip: 'تصغير',
                icon: Icons.zoom_out,
                view: _view,
                enabled: (view) => view.scale > _effectiveMinScale + 1e-6,
                onPressed: zoomOut,
              ),
              IconButton(
                tooltip: 'ملاءمة العرض',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.fit_screen_outlined, size: 20),
                onPressed: fitWidth,
              ),
            ],
          ),
          Expanded(
            child: PdfPreview.builder(
              build: widget.build,
              useActions: false,
              allowPrinting: false,
              allowSharing: false,
              canChangeOrientation: false,
              canChangePageFormat: false,
              canDebug: false,
              initialPageFormat: PdfPageFormat.a4,
              pdfFileName: 'exam.pdf',
              scrollViewDecoration: const BoxDecoration(color: Color(0xFFE4E7EC)),
              pagesBuilder: (context, pages) => LayoutBuilder(
                builder: (context, constraints) {
                  final viewport = constraints.biggest;
                  return CallbackShortcuts(
                    bindings: _shortcuts,
                    child: Focus(
                      focusNode: _focusNode,
                      child: Listener(
                        onPointerSignal: _onPointerSignal,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onScaleStart: _onScaleStart,
                          onScaleUpdate: _onScaleUpdate,
                          onScaleEnd: _onScaleEnd,
                          onDoubleTapDown: (details) =>
                              _doubleTapPosition = details.localPosition,
                          onDoubleTap: _onDoubleTap,
                          child: ClipRect(
                            child: ColoredBox(
                              color: const Color(0xFFE4E7EC),
                              child: AnimatedBuilder(
                                animation: _view,
                                // `zoom` arrives as `Object?`, so it is read
                                // back from the notifier instead of cast.
                                child: const SizedBox.shrink(),
                                builder: (context, _) {
                                  final view = _resolveView(
                                      viewport, pages.length, _view.value);
                                  return Stack(
                                    children: <Widget>[
                                      for (var i = 0; i < pages.length; i++)
                                        _positionedPage(context, pages[i], i, view),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _positionedPage(
      BuildContext context, PdfPreviewPageData page, int index, _ExamView view) {
    final left = view.offset.dx + padding * view.scale;
    final top = view.offset.dy + (padding + index * (pageHeight + gap)) * view.scale;
    return Positioned(
      left: left,
      top: top,
      width: pageWidth * view.scale,
      height: pageHeight * view.scale,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: <BoxShadow>[
              BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 2)),
            ],
          ),
          child: FittedBox(
            fit: BoxFit.fill,
            child: SizedBox(
              width: pageWidth,
              height: pageHeight,
              child: widget.pagesBuilder(context, page),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExamView {
  const _ExamView(this.scale, this.offset);

  final double scale;
  final Offset offset;

  Offset toScene(Offset local) => (local - offset) / scale;

  @override
  bool operator ==(Object other) =>
      other is _ExamView && other.scale == scale && other.offset == offset;

  @override
  int get hashCode => Object.hash(scale, offset);
}

/// A compact zoom button that follows the current transform without rebuilding
/// the rest of the screen.
class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    required this.tooltip,
    required this.icon,
    required this.view,
    required this.enabled,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final ValueListenable<_ExamView> view;
  final bool Function(_ExamView view) enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: view,
      builder: (context, _) => IconButton(
        tooltip: tooltip,
        visualDensity: VisualDensity.compact,
        icon: Icon(icon, size: 20),
        onPressed: enabled(view.value) ? onPressed : null,
      ),
    );
  }
}

/// The preview toolbar: one line, never wrapping; it scrolls sideways when the
/// screen is too narrow to show everything.
class _ExamPreviewToolbar extends StatelessWidget {
  const _ExamPreviewToolbar({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      elevation: 1,
      child: SizedBox(
        height: 44,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (final child in children)
                  Align(
                    alignment: Alignment.center,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 44),
                      child: child,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolbarDivider extends StatelessWidget {
  const _ToolbarDivider();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4),
        child: SizedBox(height: 20, child: VerticalDivider(width: 1)),
      );
}
