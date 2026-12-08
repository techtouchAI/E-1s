import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:printing/printing.dart';

import '../../core/theme/dimens.dart';
import '../../data/sheet_insert_image_cache.dart';
import '../../domain/models/plan.dart';
import '../../domain/models/sheet_insert.dart';
import '../state/app_state.dart';
import 'plan_page_viewer.dart';
import 'plan_sheet_composer.dart';
import 'radial_actions.dart';
import 'sheet_quick_actions.dart';

/// Composes the A4 pages of a sheet and owns their pictures.
///
/// [compose] runs again only when [inputs] changes (compared with `==`), so an
/// unrelated rebuild of the screen never re-lays out the sheet. The pictures
/// replaced by a recomposition are released after the next frame.
class PlanSheetPages extends StatefulWidget {
  const PlanSheetPages({
    super.key,
    required this.inputs,
    required this.compose,
    required this.builder,
    this.onDispose,
  });

  final Object inputs;
  final PlanSheetDocument Function() compose;
  final Widget Function(BuildContext context, PlanSheetDocument document) builder;

  /// Called with the previous document after its replacement is on screen, so
  /// callers can release anything else they held for it.
  final ValueChanged<PlanSheetDocument>? onDispose;

  @override
  State<PlanSheetPages> createState() => _PlanSheetPagesState();
}

class _PlanSheetPagesState extends State<PlanSheetPages> {
  PlanSheetDocument? _document;
  Object? _inputs;
  Object? _error;

  void _composeIfNeeded() {
    if (_inputs == widget.inputs) return;
    final previous = _document;
    try {
      _document = widget.compose();
      _error = null;
    } catch (error) {
      _document = null;
      _error = error;
    }
    _inputs = widget.inputs;
    if (previous != null) {
      // The old pictures may still be on screen this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        previous.dispose();
        widget.onDispose?.call(previous);
      });
    }
  }

  @override
  void dispose() {
    _document?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _composeIfNeeded();
    final error = _error;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text('تعذّر تنسيق الورقة: $error', textAlign: TextAlign.center),
        ),
      );
    }
    final document = _document;
    if (document == null) return const SizedBox.shrink();
    return widget.builder(context, document);
  }
}

/// The daily or annual plan as live A4 pages — the exact composition of the
/// PDF — with free zoom and pan on a shaded desk.
class PlanSheetSurface extends StatelessWidget {
  const PlanSheetSurface({
    super.key,
    required this.inputs,
    required this.compose,
    required this.controller,
    this.onInsertChanged,
    this.onInsertDragEnd,
    this.inserts = const <SheetInsert>[],
    this.onInsertDelete,
    this.onInsertShapeChanged,
    this.semanticLabel,
  });

  final Object inputs;
  final PlanSheetDocument Function() compose;
  final PlanViewerController controller;
  final void Function(String id, int pageIndex, Rect rect)? onInsertChanged;
  final VoidCallback? onInsertDragEnd;
  final List<SheetInsert> inserts;
  final ValueChanged<String>? onInsertDelete;
  final void Function(String id, SheetShape shape)? onInsertShapeChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: ColoredBox(
        color: theme.colorScheme.surfaceContainerHighest,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: PlanSheetPages(
            inputs: inputs,
            compose: compose,
            builder: (BuildContext context, PlanSheetDocument document) => Stack(
              children: <Widget>[
                Positioned.fill(
                  child: PlanPageViewer(
                    pages: document.pages,
                    controller: controller,
                    onInsertChanged: onInsertChanged,
                    onInsertDragEnd: onInsertDragEnd,
                    inserts: inserts,
                    onInsertDelete: onInsertDelete,
                    onInsertShapeChanged: onInsertShapeChanged,
                    semanticLabel: semanticLabel,
                  ),
                ),
                PositionedDirectional(
                  top: 4,
                  end: 4,
                  child: PlanZoomBar(controller: controller, onFitWidth: controller.fitWidth),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A live plan sheet with its «+» control menu: the elements a teacher can add
/// to the paper, the sheet settings, the zoom fit and the print/share actions.
///
/// One widget serves the plans tabs and the full-screen «عرض الخطة» preview, so
/// the preview and the tab always behave, and print, the same way.
class PlanSheetCanvas extends StatefulWidget {
  const PlanSheetCanvas({
    super.key,
    required this.compose,
    required this.inputs,
    required this.annual,
    required this.sheetTitle,
    required this.buildPdf,
    this.semanticLabel,
    this.showOverlayActions = true,
    this.extraActions = const <RadialAction>[],
  });

  /// Lays out the pages of the sheet from the current models.
  final PlanSheetDocument Function() compose;

  /// Changes whenever anything that affects the layout changed.
  final Object inputs;

  /// Which settings panel the sheet menu edits.
  final bool annual;

  /// Title shown on the sheet's quick-actions sheet.
  final String sheetTitle;

  /// Builds the PDF the print and share actions send to the system.
  final Future<Uint8List> Function() buildPdf;

  final String? semanticLabel;

  /// Whether the zoom bar is shown over the sheet.
  final bool showOverlayActions;

  /// Extra entries of the radial menu, before the built-in ones.
  final List<RadialAction> extraActions;

  @override
  State<PlanSheetCanvas> createState() => _PlanSheetCanvasState();
}

class _PlanSheetCanvasState extends State<PlanSheetCanvas> {
  final PlanViewerController _controller = PlanViewerController();
  bool _prepared = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prepared) return;
    _prepared = true;
    // Decode the pictures of the saved inserts before the first paint, so the
    // sheet opens with the pictures in place instead of their placeholders.
    SheetInsertImageCache.warm(AppScope.of(context).planState.sheet.inserts);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _print() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await Printing.layoutPdf(onLayout: (PdfPageFormat format) => widget.buildPdf());
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text('تعذّرت الطباعة: $error')));
    }
  }

  Future<void> _share() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await Printing.sharePdf(bytes: await widget.buildPdf(), filename: '${widget.sheetTitle}.pdf');
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text('تعذّرت المشاركة: $error')));
    }
  }

  List<RadialAction> _actions(AppState app) => <RadialAction>[
        ...widget.extraActions,
        RadialAction(
          label: 'إطارات وإدراج',
          icon: Icons.add_to_photos_outlined,
          onPressed: () => showSheetQuickActions(
            context,
            title: widget.sheetTitle,
            settings: app.planState.sheet,
            onChanged: app.setPlanSheet,
          ),
        ),
        RadialAction(
          label: 'إعدادات الورقة',
          icon: Icons.tune,
          onPressed: () => PlanSheetSettingsPanel.show(context, annual: widget.annual),
        ),
        RadialAction(
          label: 'ملاءمة العرض',
          icon: Icons.fit_screen_outlined,
          onPressed: _controller.fitWidth,
        ),
        RadialAction(
          label: 'طباعة',
          icon: Icons.print_outlined,
          onPressed: _print,
        ),
        RadialAction(
          label: 'مشاركة PDF',
          icon: Icons.share_outlined,
          onPressed: _share,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final sheet = app.planState.sheet;
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: PlanSheetSurface(
            inputs: sheetInputs(<Object?>[widget.inputs, SheetInsertImageCache.version]),
            compose: widget.compose,
            controller: _controller,
            inserts: sheet.inserts,
            onInsertChanged: app.placePlanInsert,
            onInsertDelete: app.removePlanInsert,
            onInsertShapeChanged: app.changePlanInsertShape,
            semanticLabel: widget.semanticLabel,
          ),
        ),
        PositionedDirectional(
          bottom: 0,
          start: 0,
          child: RadialActions(
            heroTag: null,
            expandLabel: 'خيارات الورقة',
            collapseLabel: 'إغلاق خيارات الورقة',
            actions: _actions(app),
          ),
        ),
      ],
    );
  }
}

/// A stable value key of a composed sheet: the surface recomposes only when
/// something that affects the layout really changed.
///
/// Plans are immutable value objects that are rebuilt on every screen build,
/// so identity is not a usable cache key — the saved JSON of each part is.
Object sheetInputs(List<Object?> parts) => Object.hashAll(parts.map(_describePart));

String _describePart(Object? part) => switch (part) {
      null => 'null',
      LessonPlan plan => plan.toJson().toString(),
      PlanHeader header => header.toJson().toString(),
      PlanSheetSettings settings => settings.toJson().toString(),
      AnnualPlan plan => plan.toJson().toString(),
      Iterable<Object?> items => '[${items.map(_describePart).join('|')}]',
      _ => part.toString(),
    };
