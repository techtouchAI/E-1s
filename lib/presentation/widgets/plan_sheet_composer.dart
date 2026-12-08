import 'dart:math' as math;
import 'dart:ui' as ui;

import '../../core/theme/plan_sheet_style.dart';
import '../../data/sheet_insert_image_cache.dart';
import '../../data/sheet_insert_painter.dart';
import '../../domain/models/plan.dart';
import '../../domain/models/plan_sheet.dart';
import '../../domain/models/sheet_insert.dart';

/// Composes the A4 plan sheets as resolution-independent [ui.Picture]s.
///
/// The composer paints exactly the blocks the PDF export lays out
/// ([dailyBlocks] / [annualBlocks]) with the same measurements in PDF points,
/// so the on-screen sheet shows the printed pagination, fonts, table columns
/// and spacing — and the same picture is what the preview paints at any zoom.
class PlanSheetComposer {
  const PlanSheetComposer._();

  /// Widest string width the composer accepts before it breaks a word.
  static double get pageWidth => PlanSheetGeometry.pageWidth;
  static double get pageHeight => PlanSheetGeometry.pageHeight;

  /// Composes one page per daily plan, each beginning on a fresh sheet.
  static PlanSheetDocument daily(
    List<LessonPlan> plans,
    PlanHeader header,
    PlanSheetSettings settings,
  ) {
    final painter = _SheetPainter(settings, header);
    for (final plan in plans) {
      painter.run(dailyBlocks(plan, header, settings));
    }
    return PlanSheetDocument(pages: painter.pages, settings: settings, header: header);
  }

  /// Composes the annual plan: the title, one table per term, then the notes,
  /// flowing over as many pages as the tables need.
  static PlanSheetDocument annual(
    AnnualPlan plan,
    PlanHeader header,
    PlanSheetSettings settings,
  ) {
    final painter = _SheetPainter(settings, header);
    painter.run(annualBlocks(plan, settings, header: header));
    return PlanSheetDocument(pages: painter.pages, settings: settings, header: header);
  }
}

/// The composed pages of one sheet plus the settings they were drawn with.
class PlanSheetDocument {
  const PlanSheetDocument({
    required this.pages,
    required this.settings,
    required this.header,
  });

  final List<PlanSheetPage> pages;
  final PlanSheetSettings settings;
  final PlanHeader header;

  bool get isEmpty => pages.isEmpty;

  void dispose() {
    for (final page in pages) {
      page.dispose();
    }
  }
}

/// One A4 page painted into a picture, with its painted inserts for the
/// viewer's drag/resize hit-testing.
class PlanSheetPage {
  PlanSheetPage({required this.number, required this.picture, required this.inserts});

  /// 1-based page number.
  final int number;
  final ui.Picture picture;

  /// The elements painted on this page as `(id, rect)` in page points.
  final List<(String, ui.Rect)> inserts;

  static double get width => PlanSheetGeometry.pageWidth;
  static double get height => PlanSheetGeometry.pageHeight;

  void dispose() => picture.dispose();
}

/// The line painter: text layout with `dart:ui` paragraphs, tables with the
/// shared column ratios, and the same furniture as the PDF export.
class _SheetPainter {
  _SheetPainter(this.settings, this.header);

  final PlanSheetSettings settings;
  final PlanHeader header;
  final List<PlanSheetPage> pages = <PlanSheetPage>[];

  static const double _defaultMargin = 28;

  ui.PictureRecorder? _recorder;
  ui.Canvas? _canvas;
  double _cursor = 0;
  double _contentTop = 0;
  List<(String, ui.Rect)> _inserts = <(String, ui.Rect)>[];

  double get _margin {
    final resolved = settings.resolveMargin(_defaultMargin);
    // Keep the frame (drawn [SheetFrameStyle.contentInset] points outside the
    // content box) clear of the page edge.
    return math.max(resolved, SheetFrameStyle.contentInset + PlanSheetStyle.minMargin);
  }
  double get _contentWidth => PlanSheetGeometry.pageWidth - 2 * _margin;
  double get _bottom => PlanSheetGeometry.pageHeight - _margin - PlanSheetStyle.footerSpace;

  void run(List<PlanBlock> blocks) {
    _startPage();
    for (final block in blocks) {
      _block(block);
    }
    _finishPage();
  }

  // ------------------------------------------------------------------ page

  void _startPage() {
    final recorder = ui.PictureRecorder();
    _recorder = recorder;
    final canvas = ui.Canvas(recorder, ui.Rect.fromLTWH(0, 0, PlanSheetGeometry.pageWidth, PlanSheetGeometry.pageHeight));
    _canvas = canvas;
    _cursor = _margin;
    _contentTop = _margin;
    _inserts = <(String, ui.Rect)>[];
    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, PlanSheetGeometry.pageWidth, PlanSheetGeometry.pageHeight),
      ui.Paint()..color = const ui.Color(0xffffffff),
    );
    _frame(canvas);
    _watermark(canvas);
  }

  void _finishPage() {
    final recorder = _recorder;
    final canvas = _canvas;
    if (recorder == null || canvas == null) return;
    _footer(canvas);
    _paintPlacedInserts(canvas, pages.length);
    pages.add(PlanSheetPage(
      number: pages.length + 1,
      picture: recorder.endRecording(),
      inserts: _inserts,
    ));
    _recorder = null;
    _canvas = null;
  }

  void _break() {
    _finishPage();
    _startPage();
  }

  /// Starts a new page when [height] does not fit, unless the page is still
  /// empty (a block taller than a page is then simply clipped by the printer
  /// instead of looping forever).
  void _ensure(double height) {
    if (_cursor + height > _bottom && _cursor > _contentTop + 0.5) _break();
  }

  // ------------------------------------------------------------- furniture

  void _frame(ui.Canvas canvas) {
    final style = settings.frameStyle;
    if (style == SheetFrameStyle.none) return;
    final inset = math.max(6.0, _margin - SheetFrameStyle.contentInset);
    final rect = ui.Rect.fromLTWH(
      inset,
      inset,
      PlanSheetGeometry.pageWidth - 2 * inset,
      PlanSheetGeometry.pageHeight - 2 * inset,
    );
    final paint = ui.Paint()
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = PlanSheetStyle.rule;
    switch (style) {
      case SheetFrameStyle.none:
        break;
      case SheetFrameStyle.solid:
        canvas.drawRect(rect, paint);
      case SheetFrameStyle.doubleLine:
        canvas.drawRect(rect, paint);
        canvas.drawRect(rect.deflate(2.5), paint..strokeWidth = 0.5);
      case SheetFrameStyle.dashed:
        _dashedRect(canvas, rect, paint);
    }
  }

  void _dashedRect(ui.Canvas canvas, ui.Rect rect, ui.Paint paint) {
    final corners = <(ui.Offset, ui.Offset)>[
      (rect.topLeft, rect.topRight),
      (rect.topRight, rect.bottomRight),
      (rect.bottomRight, rect.bottomLeft),
      (rect.bottomLeft, rect.topLeft),
    ];
    for (final (from, to) in corners) {
      final dx = to.dx - from.dx;
      final dy = to.dy - from.dy;
      final length = math.sqrt(dx * dx + dy * dy);
      if (length <= 0) continue;
      var position = 0.0;
      var drawing = true;
      while (position < length) {
        final end = math.min(position + (drawing ? SheetFrameStyle.dashOn : SheetFrameStyle.dashOff), length);
        if (drawing) {
          canvas.drawLine(
            ui.Offset(from.dx + dx * position / length, from.dy + dy * position / length),
            ui.Offset(from.dx + dx * end / length, from.dy + dy * end / length),
            paint,
          );
        }
        position = end;
        drawing = !drawing;
      }
    }
  }

  String get _watermarkName {
    if (!settings.watermark) return '';
    if (header.teacher.trim().isNotEmpty) return header.teacher.trim();
    if (header.school.trim().isNotEmpty) return header.school.trim();
    return '1st Int';
  }

  void _watermark(ui.Canvas canvas) {
    final name = _watermarkName;
    if (name.isEmpty) return;
    const fontSize = 54.0;
    final probe = _text(name, fontSize, bold: true, color: PlanSheetStyle.watermark);
    final width = probe.maxIntrinsicWidth;
    final angle = math.atan2(PlanSheetGeometry.pageHeight, PlanSheetGeometry.pageWidth);
    canvas
      ..save()
      ..translate(PlanSheetGeometry.pageWidth / 2, PlanSheetGeometry.pageHeight / 2)
      ..rotate(-angle)
      ..translate(-width / 2, fontSize / 3);
    probe.paint(canvas, ui.Offset.zero);
    canvas.restore();
    probe.dispose();
  }

  void _footer(ui.Canvas canvas) {
    final footer = _text(
      'Page ${pages.length + 1}',
      settings.fontSizePt - 1.5,
      color: const ui.Color(0xff5c6b7a),
      align: ui.TextAlign.right,
      width: _contentWidth,
    );
    footer.paint(canvas, ui.Offset(_margin, PlanSheetGeometry.pageHeight - _margin - footer.height - 2));
    footer.dispose();
  }

  // ------------------------------------------------------------------ text

  ui.Paragraph _text(
    String text,
    double size, {
    bool bold = false,
    ui.Color color = PlanSheetStyle.ink,
    ui.TextAlign align = ui.TextAlign.left,
    double? width,
    double heightFactor = 1.22,
  }) {
    // The line spacing of the sheet settings adds to the natural leading, in
    // points, so the preview, the PDF and the Word file breathe the same way.
    final height = heightFactor + settings.lineSpacingPt / (size < 1 ? 1 : size);
    final builder = ui.ParagraphBuilder(ui.ParagraphStyle(
      textDirection: ui.TextDirection.ltr,
      textAlign: align,
      fontFamily: 'Arimo',
      fontSize: size,
      height: height,
    ));
    builder.pushStyle(ui.TextStyle(
      fontFamily: 'Arimo',
      fontWeight: bold ? ui.FontWeight.w700 : ui.FontWeight.w400,
      color: color,
      fontSize: size,
      height: height,
    ));
    builder.addText(text.isEmpty ? ' ' : text);
    final paragraph = builder.build();
    paragraph.layout(ui.ParagraphConstraints(width: math.max(1, width ?? _contentWidth)));
    return paragraph;
  }

  // ----------------------------------------------------------------- blocks

  void _block(PlanBlock block) {
    switch (block) {
      case PlanTitleBlock(:final text, :final subtitle, :final meta):
        _title(text, subtitle, meta);
      case PlanHeadingBlock(:final text):
        _heading(text);
      case PlanFieldBlock(:final label, :final value):
        _field(label, value);
      case PlanStepsBlock(:final steps):
        _steps(steps);
      case PlanTableBlock(:final columns, :final rows, :final widths, :final repeatHeader):
        _table(columns, rows, widths, repeatHeader);
      case PlanSignatureBlock(:final left, :final right):
        _signatures(left, right);
    }
  }

  void _title(String text, String subtitle, String meta) {
    final canvas = _canvas!;
    final title = _text(text, settings.headingFontSizePt + 2,
        bold: true, color: const ui.Color(0xffffffff), align: ui.TextAlign.center, width: _contentWidth - 16);
    final lines = <ui.Paragraph>[
      if (subtitle.trim().isNotEmpty)
        _text(subtitle, settings.fontSizePt,
            color: const ui.Color(0xffffffff), align: ui.TextAlign.center, width: _contentWidth - 16),
      if (meta.trim().isNotEmpty)
        _text(meta, settings.fontSizePt,
            color: const ui.Color(0xffffffff), align: ui.TextAlign.center, width: _contentWidth - 16),
    ];
    final height = 14 + title.height + lines.fold<double>(0, (sum, p) => sum + p.height) + 2;
    _ensure(height);
    final rect = ui.Rect.fromLTWH(_margin, _cursor, _contentWidth, height);
    canvas.drawRect(rect, ui.Paint()..color = PlanSheetStyle.band);
    var y = _cursor + 7;
    title.paint(canvas, ui.Offset(_margin + 8, y));
    y += title.height;
    for (final line in lines) {
      line.paint(canvas, ui.Offset(_margin + 8, y));
      y += line.height;
      line.dispose();
    }
    title.dispose();
    _cursor += height + 6 + settings.rowSpacingPt;
  }

  void _heading(String text) {
    final canvas = _canvas!;
    final paragraph = _text(text, settings.headingFontSizePt, bold: true);
    _ensure(paragraph.height + 10);
    final y = _cursor + 6;
    canvas.drawRect(
      ui.Rect.fromLTWH(_margin, y + 1, 3, paragraph.height - 2),
      ui.Paint()..color = PlanSheetStyle.band,
    );
    paragraph.paint(canvas, ui.Offset(_margin + 7, y));
    _cursor = y + paragraph.height + 4;
    paragraph.dispose();
  }

  void _field(String label, String value) {
    final canvas = _canvas!;
    final pad = settings.rowSpacingPt / 2;
    if (label.trim().isEmpty) {
      final body = _text(value, settings.fontSizePt);
      _ensure(body.height + 2 * pad + 2);
      body.paint(canvas, ui.Offset(_margin, _cursor + pad));
      _cursor += body.height + 2 * pad + 2 + settings.rowSpacingPt;
      body.dispose();
      return;
    }
    final labelWidth = PlanSheetStyle.dailyLabelWidth;
    final valueWidth = _contentWidth - labelWidth;
    final head = _text(label, settings.fontSizePt, bold: true, width: labelWidth - 8);
    final body = _text(value, settings.fontSizePt, width: valueWidth - 8);
    final height = math.max(head.height, body.height) + 2 * pad + 2 * PlanSheetStyle.cellPaddingY;
    _ensure(height);
    final rect = ui.Rect.fromLTWH(_margin, _cursor, _contentWidth, height);
    _cellBackground(canvas, ui.Rect.fromLTWH(_margin, _cursor, labelWidth, height), PlanSheetStyle.headFill);
    canvas.drawLine(ui.Offset(_margin + labelWidth, _cursor), ui.Offset(_margin + labelWidth, _cursor + height),
        _rulePaint);
    head.paint(canvas, ui.Offset(_margin + SheetPlanPadding.x, _cursor + pad + PlanSheetStyle.cellPaddingY));
    body.paint(canvas, ui.Offset(_margin + labelWidth + SheetPlanPadding.x, _cursor + pad + PlanSheetStyle.cellPaddingY));
    _cellBorder(canvas, rect);
    _cursor += height + settings.rowSpacingPt;
    head.dispose();
    body.dispose();
  }

  void _steps(List<PlanStep> steps) {
    final labelWidth = PlanSheetStyle.dailyLabelWidth;
    final minutesWidth = PlanSheetStyle.dailyMinutesWidth;
    final textWidth = _contentWidth - labelWidth - minutesWidth;
    final pad = settings.rowSpacingPt / 2 + PlanSheetStyle.cellPaddingY;
    final headers = <String>['Stage', 'Minutes', 'Teaching and Learning Procedures'];
    _tableRow(
      <_CellSpec>[
        _CellSpec(headers[0], labelWidth, bold: true, fill: PlanSheetStyle.headFill),
        _CellSpec(headers[1], minutesWidth, bold: true, fill: PlanSheetStyle.headFill, align: ui.TextAlign.center),
        _CellSpec(headers[2], textWidth, bold: true, fill: PlanSheetStyle.headFill),
      ],
      pad,
    );
    for (final step in steps) {
      _tableRow(
        <_CellSpec>[
          _CellSpec(step.title, labelWidth, bold: true),
          _CellSpec(step.minutes > 0 ? '${step.minutes}' : '', minutesWidth, align: ui.TextAlign.center),
          _CellSpec(step.text, textWidth),
        ],
        pad,
      );
    }
    _cursor += settings.rowSpacingPt;
  }

  void _table(List<String> columns, List<PlanRow> rows, List<double> widths, bool repeatHeader) {
    if (columns.isEmpty) return;
    final ratios = widths.length == columns.length ? widths : List<double>.filled(columns.length, 1);
    final total = ratios.fold<double>(0, (sum, value) => sum + value);
    final columnWidths = <double>[
      for (final ratio in ratios) _contentWidth * ratio / total,
    ];
    final pad = settings.rowSpacingPt / 2 + PlanSheetStyle.cellPaddingY;
    _tableRow(
      <_CellSpec>[
        for (var i = 0; i < columns.length; i++)
          _CellSpec(columns[i], columnWidths[i],
              bold: true,
              fill: PlanSheetStyle.band,
              color: const ui.Color(0xffffffff),
              align: ui.TextAlign.center),
      ],
      pad,
    );
    for (var r = 0; r < rows.length; r++) {
      final row = rows[r];
      if (row.cells.length != columnWidths.length) continue;
      _tableRow(
        <_CellSpec>[
          for (var i = 0; i < row.cells.length; i++)
            _CellSpec(
              row.cells[i].text,
              columnWidths[i],
              bold: row.cells[i].bold,
              fill: r.isOdd ? PlanSheetStyle.stripeFill : null,
              align: switch (row.cells[i].align) {
                PlanCellAlign.left => ui.TextAlign.left,
                PlanCellAlign.center => ui.TextAlign.center,
                PlanCellAlign.right => ui.TextAlign.right,
              },
            ),
        ],
        pad,
      );
    }
  }

  void _tableRow(List<_CellSpec> cells, double pad) {
    final paragraphs = <ui.Paragraph>[
      for (final cell in cells)
        _text(cell.text, settings.fontSizePt,
            bold: cell.bold,
            color: cell.color ?? PlanSheetStyle.ink,
            align: cell.align,
            width: cell.width - 2 * SheetPlanPadding.x),
    ];
    final contentHeight = paragraphs.fold<double>(0, (best, p) => math.max(best, p.height));
    final height = contentHeight + 2 * pad;
    _ensure(height);
    final canvas = _canvas!;
    var x = _margin;
    for (var i = 0; i < cells.length; i++) {
      final cell = cells[i];
      if (cell.fill != null) {
        _cellBackground(canvas, ui.Rect.fromLTWH(x, _cursor, cell.width, height), cell.fill!);
      }
      paragraphs[i].paint(canvas, ui.Offset(x + SheetPlanPadding.x, _cursor + pad));
      paragraphs[i].dispose();
      x += cell.width;
    }
    _rowBorder(canvas, _cursor, height, cells);
    _cursor += height;
  }

  void _signatures(String left, String right) {
    final canvas = _canvas!;
    final half = _contentWidth / 2;
    final a = _text('$left: ______________________', settings.fontSizePt, width: half - 8);
    final b = _text('$right: ______________________', settings.fontSizePt, width: half - 8);
    final height = math.max(a.height, b.height);
    _ensure(height + 14);
    _cursor += 14;
    a.paint(canvas, ui.Offset(_margin, _cursor));
    b.paint(canvas, ui.Offset(_margin + half, _cursor));
    _cursor += height;
    a.dispose();
    b.dispose();
  }

  // --------------------------------------------------------------- borders

  final ui.Paint _rulePaint = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 0.6
    ..color = PlanSheetStyle.rule;

  void _cellBackground(ui.Canvas canvas, ui.Rect rect, ui.Color color) {
    canvas.drawRect(rect, ui.Paint()..color = color);
  }

  void _cellBorder(ui.Canvas canvas, ui.Rect rect) => canvas.drawRect(rect, _rulePaint);

  void _rowBorder(ui.Canvas canvas, double top, double height, List<_CellSpec> cells) {
    var x = _margin;
    for (final cell in cells) {
      canvas.drawRect(ui.Rect.fromLTWH(x, top, cell.width, height), _rulePaint);
      x += cell.width;
    }
  }

  // --------------------------------------------------------------- inserts

  void _paintPlacedInserts(ui.Canvas canvas, int pageIndex) {
    for (final insert in settings.inserts) {
      if (!insert.isValid || !insert.isPositioned) continue;
      if (insert.page != pageIndex) continue;
      final rect = ui.Rect.fromLTWH(
        insert.x ?? 0,
        insert.y ?? 0,
        insert.widthPt,
        insert.heightPt,
      );
      drawSheetInsert(canvas, rect, insert);
      _inserts.add((insert.id, rect));
    }
  }

  /// Pictures must be decoded before the sheet is composed; the caller warms
  /// the cache (see [SheetInsertImageCache.warm]).
  static Future<void> prepareInserts(Iterable<SheetInsert> inserts) =>
      SheetInsertImageCache.warm(inserts);
}

/// Horizontal padding inside a painted cell.
abstract final class SheetPlanPadding {
  static const double x = PlanSheetStyle.cellPaddingX;
}

class _CellSpec {
  const _CellSpec(
    this.text,
    this.width, {
    this.bold = false,
    this.fill,
    this.color,
    this.align = ui.TextAlign.left,
  });

  final String text;
  final double width;
  final bool bold;
  final ui.Color? fill;
  final ui.Color? color;
  final ui.TextAlign align;
}
