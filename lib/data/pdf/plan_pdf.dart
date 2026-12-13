import 'dart:io';
import 'dart:math' as math;

// `flutter/services` re-exports `Uint8List` and `Matrix4` (from vector_math),
// which is everything the page layer needs besides the `pdf` package.
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/theme/plan_sheet_style.dart';
import '../../domain/models/plan.dart';
import '../../domain/models/plan_sheet.dart';
import '../../domain/models/sheet_insert.dart';

/// English-only A4 PDF exports of the daily and annual teaching plans.
///
/// The sheet is built from the same [PlanBlock] list the on-screen A4 preview
/// paints, so the printed file and the preview always show the same sections,
/// in the same order, with the same table columns.
abstract final class PlanPdf {
  /// Classic content margin of the plan sheets, in PDF points.
  static const double defaultMargin = 28;

  static const PdfColor _ink = PdfColor.fromInt(0xff141c24);
  static const PdfColor _band = PdfColor.fromInt(0xff154c79);
  static const PdfColor _headFill = PdfColor.fromInt(0xffdce8f4);
  static const PdfColor _stripeFill = PdfColor.fromInt(0xfff4f8fb);
  static const PdfColor _rule = PdfColor.fromInt(0xff7d97ad);
  static const PdfColor _watermarkInk = PdfColor.fromInt(0xffe2eaf2);

  static Future<(pw.Font, pw.Font)> _fonts() async {
    final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/Arimo-Regular.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/Arimo-Bold.ttf'));
    return (regular, bold);
  }

  /// The name printed in the watermark: the teacher, then the school.
  static String watermarkText(PlanHeader header, PlanSheetSettings sheet) {
    if (!sheet.watermark) return '';
    if (header.teacher.trim().isNotEmpty) return header.teacher.trim();
    if (header.school.trim().isNotEmpty) return header.school.trim();
    final isSecondGrade = RegExp(r'(?:2nd|second|الثاني)', caseSensitive: false).hasMatch(header.className);
    return isSecondGrade ? '2nd Int' : '1st Int';
  }

  /// A4 portrait format with the margin the settings ask for.
  static PdfPageFormat sheetFormat(PlanSheetSettings sheet) {
    final margin = sheet.resolveMargin(defaultMargin);
    return PdfPageFormat.a4.copyWith(
      marginLeft: margin,
      marginRight: margin,
      marginTop: margin,
      marginBottom: margin,
    );
  }

  // --------------------------------------------------------------- matrices

  /// Top-down page coordinates: move the origin to the top-left corner and
  /// flip the y axis (native PDF space runs bottom-up).
  static Matrix4 _flip(double dx, double dy) => Matrix4.identity()
    ..translateByDouble(dx, dy, 0, 1)
    ..scaleByDouble(1, -1, 1, 1);

  /// Matrix of the rotated watermark: centre the text, rotate it with the
  /// page diagonal and shift it back by half of its run.
  static Matrix4 _watermarkMatrix(
    double cx,
    double cy,
    double angle,
    double runWidth,
    double fontSize,
  ) =>
      Matrix4.identity()
        ..translateByDouble(cx, cy, 0, 1)
        ..rotateZ(angle)
        ..translateByDouble(-runWidth / 2, -fontSize / 3, 0, 1);

  // ------------------------------------------------------------------ theme

  static pw.PageTheme _pageTheme({
    required PlanSheetSettings sheet,
    required pw.ThemeData theme,
    required String watermark,
    required pw.Font watermarkFont,
    required List<SheetInsert> inserts,
  }) {
    return pw.PageTheme(
      pageFormat: sheetFormat(sheet),
      textDirection: pw.TextDirection.ltr,
      theme: theme,
      buildBackground: (pw.Context context) => pw.FullPage(
        ignoreMargins: true,
        child: pw.CustomPaint(
          size: PdfPoint(PdfPageFormat.a4.width, PdfPageFormat.a4.height),
          painter: (PdfGraphics canvas, PdfPoint size) {
            // The canvas runs top-down with (0, 0) at the top-left corner;
            // PDF points run bottom-up, so flip the y axis once for the whole
            // page layer and draw everything in top-down coordinates.
            final height = PdfPageFormat.a4.height;
            canvas
              ..saveContext()
              ..setTransform(_flip(0, height));
            // Only vector work happens in the flipped (top-down) layer: text
            // and bitmaps drawn there would print mirrored, so the watermark
            // and the inserted pictures are painted afterwards, in the native
            // bottom-up space of the page.
            _paintFrame(canvas, size, sheet);
            _paintShapeInserts(canvas, context.pageNumber, inserts);
            canvas.restoreContext();
            _paintWatermark(canvas, size, watermark, watermarkFont, context);
            _paintImageInserts(canvas, context.pageNumber, inserts, context);
          },
        ),
      ),
    );
  }

  static void _paintFrame(PdfGraphics canvas, PdfPoint size, PlanSheetSettings sheet) {
    if (sheet.frameStyle == SheetFrameStyle.none) return;
    final margin = sheet.resolveMargin(defaultMargin);
    final inset = math.max(6.0, margin - SheetFrameStyle.contentInset);
    final width = size.x - 2 * inset;
    final height = size.y - 2 * inset;
    canvas
      ..setStrokeColor(_rule)
      ..setLineWidth(0.8);
    switch (sheet.frameStyle) {
      case SheetFrameStyle.none:
        break;
      case SheetFrameStyle.solid:
        canvas.drawRect(inset, inset, width, height);
        canvas.strokePath();
      case SheetFrameStyle.doubleLine:
        canvas.drawRect(inset, inset, width, height);
        canvas.strokePath();
        canvas
          ..setLineWidth(0.5)
          ..drawRect(inset + 2.5, inset + 2.5, width - 5, height - 5);
        canvas.strokePath();
      case SheetFrameStyle.dashed:
        canvas
          ..setLineDashPattern(<num>[SheetFrameStyle.dashOn, SheetFrameStyle.dashOff])
          ..drawRect(inset, inset, width, height)
          ..strokePath()
          ..setLineDashPattern();
    }
  }

  static void _paintWatermark(
    PdfGraphics canvas,
    PdfPoint size,
    String watermark,
    pw.Font font,
    pw.Context context,
  ) {
    final name = watermark.trim();
    if (name.isEmpty) return;
    const fontSize = 54.0;
    final runWidth = name.length * fontSize * 0.5;
    final cx = size.x / 2;
    final cy = size.y / 2;
    // Native PDF space runs bottom-up, so a positive rotation climbs from the
    // lower-left to the upper-right corner: the mark reads like a watermark.
    final angle = math.atan2(size.y, size.x);
    canvas
      ..saveContext()
      ..setFillColor(_watermarkInk)
      ..setFont(font.getFont(context), fontSize);
    canvas
      ..setTransform(_watermarkMatrix(cx, cy, angle, runWidth, fontSize))
      ..drawString(font.getFont(context), fontSize, name, 0, 0)
      ..restoreContext();
  }

  /// Draws the shapes the teacher has dropped on [pageNumber]. Called inside
  /// the flipped layer, so the geometry is top-down page points.
  static void _paintShapeInserts(
    PdfGraphics canvas,
    int pageNumber,
    List<SheetInsert> inserts,
  ) {
    for (final insert in inserts) {
      if (!insert.isValid || !insert.isPositioned) continue;
      if (insert.page + 1 != pageNumber) continue;
      if (insert.kind != SheetInsertKind.shape) continue;
      _paintShape(
        canvas,
        insert.shape,
        insert.x ?? 0,
        insert.y ?? 0,
        insert.widthPt,
        insert.heightPt,
      );
    }
  }

  /// Draws the pictures of [pageNumber] in the native coordinate system of the
  /// page (the y axis pointing up), which keeps them the right way up and
  /// avoids mirroring the bitmaps.
  static void _paintImageInserts(
    PdfGraphics canvas,
    int pageNumber,
    List<SheetInsert> inserts,
    pw.Context context,
  ) {
    final pageHeight = PdfPageFormat.a4.height;
    for (final insert in inserts) {
      if (!insert.isValid || !insert.isPositioned) continue;
      if (insert.page + 1 != pageNumber) continue;
      if (insert.kind != SheetInsertKind.image) continue;
      final left = insert.x ?? 0;
      final width = insert.widthPt;
      final height = insert.heightPt;
      final bottom = pageHeight - (insert.y ?? 0) - height;
      final image = _decode(insert.imagePath, context, width, height);
      if (image == null) {
        _strokeBox(canvas, left, bottom, width, height);
        continue;
      }
      canvas.drawImage(image, left, bottom, width, height);
    }
  }

  /// Decodes an inserted picture, or null when the file is missing or in a
  /// format the PDF writer cannot embed (the sheet then prints a placeholder
  /// frame instead of failing the whole export).
  static PdfImage? _decode(String path, pw.Context context, double width, double height) {
    final bytes = _readImage(path);
    if (bytes == null) return null;
    try {
      return pw.MemoryImage(bytes).resolve(
        context,
        PdfPoint(width <= 0 ? 1 : width, height <= 0 ? 1 : height),
      );
    } catch (_) {
      return null;
    }
  }

  static Uint8List? _readImage(String path) {
    if (path.isEmpty) return null;
    try {
      final file = File(path);
      if (!file.existsSync()) return null;
      return file.readAsBytesSync();
    } catch (_) {
      return null;
    }
  }

  static void _strokeBox(PdfGraphics canvas, double left, double top, double width, double height) {
    canvas
      ..setStrokeColor(_rule)
      ..setLineWidth(0.7)
      ..drawRect(left, top, width, height)
      ..strokePath();
  }

  /// Draws one of the predefined shapes inside the top-down box whose top-left
  /// corner is ([left], [top]). Mirrors the screen painter of the same shapes.
  static void _paintShape(
    PdfGraphics canvas,
    SheetShape shape,
    double left,
    double top,
    double width,
    double height,
  ) {
    final right = left + width;
    final bottom = top + height;
    final cx = left + width / 2;
    final cy = top + height / 2;
    canvas
      ..setStrokeColor(_ink)
      ..setLineWidth(1.4)
      ..setLineCap(PdfLineCap.round)
      ..setLineJoin(PdfLineJoin.round);
    switch (shape) {
      case SheetShape.line:
        canvas.drawLine(left, cy, right, cy);
      case SheetShape.rectangle:
      case SheetShape.flowProcess:
        canvas.drawRect(left, top, width, height);
        canvas.strokePath();
      case SheetShape.ellipse:
        canvas.drawEllipse(cx, cy, width / 2, height / 2);
        canvas.strokePath();
      case SheetShape.triangle:
        canvas
          ..moveTo(cx, top)
          ..lineTo(right, bottom)
          ..lineTo(left, bottom)
          ..closePath();
        canvas.strokePath();
      case SheetShape.arrowRight:
        _arrow(canvas, tail: PdfPoint(left, cy), tip: PdfPoint(right, cy), width: width, height: height, horizontal: true);
      case SheetShape.arrowLeft:
        _arrow(canvas, tail: PdfPoint(right, cy), tip: PdfPoint(left, cy), width: width, height: height, horizontal: true);
      case SheetShape.arrowUp:
        _arrow(canvas, tail: PdfPoint(cx, bottom), tip: PdfPoint(cx, top), width: width, height: height, horizontal: false);
      case SheetShape.arrowDown:
        _arrow(canvas, tail: PdfPoint(cx, top), tip: PdfPoint(cx, bottom), width: width, height: height, horizontal: false);
      case SheetShape.flowDecision:
        canvas
          ..moveTo(cx, top)
          ..lineTo(right, cy)
          ..lineTo(cx, bottom)
          ..lineTo(left, cy)
          ..closePath();
        canvas.strokePath();
      case SheetShape.flowData:
        final skew = width * 0.18;
        canvas
          ..moveTo(left + skew, top)
          ..lineTo(right, top)
          ..lineTo(right - skew, bottom)
          ..lineTo(left, bottom)
          ..closePath();
        canvas.strokePath();
      case SheetShape.flowDocument:
        canvas
          ..moveTo(left, top)
          ..lineTo(right, top)
          ..lineTo(right, bottom - height * 0.18)
          ..curveTo(cx + width * 0.25, bottom - height * 0.34, right - width * 0.25, bottom - height * 0.34, cx, bottom - height * 0.1)
          ..curveTo(left + width * 0.25, bottom + height * 0.12, left + width * 0.1, bottom, left, bottom - height * 0.18)
          ..closePath();
        canvas.strokePath();
      case SheetShape.aidBook:
        canvas.drawRect(left, top, width, height);
        canvas.strokePath();
        canvas
          ..drawLine(cx, top, cx, bottom)
          ..drawLine(left + width * 0.12, top + height * 0.3, cx - width * 0.08, top + height * 0.3)
          ..drawLine(cx + width * 0.08, top + height * 0.3, right - width * 0.12, top + height * 0.3);
      case SheetShape.aidBoard:
        final boardBottom = bottom - height * 0.22;
        canvas.drawRect(left, top, width, boardBottom - top);
        canvas.strokePath();
        canvas
          ..drawLine(left, boardBottom, right, boardBottom)
          ..drawLine(left + width * 0.18, boardBottom, left + width * 0.1, bottom)
          ..drawLine(right - width * 0.18, boardBottom, right - width * 0.1, bottom);
      case SheetShape.aidScreen:
        final screenBottom = bottom - height * 0.3;
        canvas.drawRect(left, top, width, screenBottom - top);
        canvas.strokePath();
        canvas
          ..drawLine(cx, screenBottom, cx, bottom - height * 0.08)
          ..drawLine(cx - width * 0.2, bottom, cx + width * 0.2, bottom);
    }
  }

  static void _arrow(
    PdfGraphics canvas, {
    required PdfPoint tail,
    required PdfPoint tip,
    required double width,
    required double height,
    required bool horizontal,
  }) {
    final size = horizontal
        ? math.min(height * 0.45, width * 0.3)
        : math.min(width * 0.45, height * 0.3);
    canvas.drawLine(tail.x, tail.y, tip.x, tip.y);
    final axisX = horizontal ? (tip.x > tail.x ? 1.0 : -1.0) : 0.0;
    final axisY = horizontal ? 0.0 : (tip.y > tail.y ? 1.0 : -1.0);
    final barbAX = tip.x - (axisX * size + axisY * size * 0.6);
    final barbAY = tip.y - (axisY * size - axisX * size * 0.6);
    final barbBX = tip.x - (axisX * size - axisY * size * 0.6);
    final barbBY = tip.y - (axisY * size + axisX * size * 0.6);
    canvas
      ..drawLine(tip.x, tip.y, barbAX, barbAY)
      ..drawLine(tip.x, tip.y, barbBX, barbBY);
  }

  // ----------------------------------------------------------------- blocks

  static pw.TextStyle _body(
    double size,
    PlanSheetSettings sheet,
    pw.Font regular, {
    bool bold = false,
    pw.Font? boldFont,
  }) =>
      pw.TextStyle(
        font: bold ? (boldFont ?? regular) : regular,
        fontSize: size,
        color: _ink,
        lineSpacing: sheet.lineSpacingPt / 2,
      );

  static List<pw.Widget> _blockWidgets(
    List<PlanBlock> blocks,
    PlanSheetSettings sheet,
    pw.Font regular,
    pw.Font bold,
  ) {
    final body = _body(sheet.fontSizePt, sheet, regular);
    final bodyBold = _body(sheet.fontSizePt, sheet, regular, bold: true, boldFont: bold);
    final heading = _body(sheet.headingFontSizePt, sheet, regular, bold: true, boldFont: bold);
    final widgets = <pw.Widget>[];
    final rowPad = pw.EdgeInsets.symmetric(
      horizontal: PlanSheetStyle.cellPaddingX,
      vertical: PlanSheetStyle.cellPaddingY + sheet.rowSpacingPt / 2,
    );
    for (final block in blocks) {
      switch (block) {
        case PlanTitleBlock(:final text, :final subtitle, :final meta):
          widgets.add(pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(vertical: 7, horizontal: 8),
            margin: const pw.EdgeInsets.only(bottom: 6),
            decoration: const pw.BoxDecoration(color: _band),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: <pw.Widget>[
                pw.Text(text,
                    style: pw.TextStyle(
                      font: bold,
                      fontSize: sheet.headingFontSizePt + 2,
                      color: PdfColors.white,
                    ),
                    textAlign: pw.TextAlign.center),
                if (subtitle.trim().isNotEmpty)
                  pw.Text(subtitle,
                      style: pw.TextStyle(font: regular, fontSize: sheet.fontSizePt, color: PdfColors.white),
                      textAlign: pw.TextAlign.center),
                if (meta.trim().isNotEmpty)
                  pw.Text(meta,
                      style: pw.TextStyle(font: regular, fontSize: sheet.fontSizePt, color: PdfColors.white),
                      textAlign: pw.TextAlign.center),
              ],
            ),
          ));
        case PlanHeadingBlock(:final text):
          widgets.add(pw.Padding(
            padding: const pw.EdgeInsets.only(top: 6, bottom: 3),
            child: pw.Text(text, style: heading),
          ));
        case PlanFieldBlock(:final label, :final value):
          if (label.trim().isEmpty) {
            widgets.add(pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Text(value, style: body),
            ));
          } else {
            widgets.add(pw.Table(
              border: pw.TableBorder.all(color: _rule, width: 0.6),
              columnWidths: const <int, pw.TableColumnWidth>{
                0: pw.FixedColumnWidth(PlanSheetStyle.dailyLabelWidth),
                1: pw.FlexColumnWidth(),
              },
              children: <pw.TableRow>[
                pw.TableRow(children: <pw.Widget>[
                  _cell(label, bodyBold, rowPad, fill: _headFill),
                  _cell(value, body, rowPad),
                ]),
              ],
            ));
          }
          widgets.add(pw.SizedBox(height: sheet.rowSpacingPt));
        case PlanStepsBlock(:final steps):
          widgets.add(pw.Table(
            border: pw.TableBorder.all(color: _rule, width: 0.6),
            columnWidths: const <int, pw.TableColumnWidth>{
              0: pw.FixedColumnWidth(PlanSheetStyle.dailyLabelWidth),
              1: pw.FixedColumnWidth(PlanSheetStyle.dailyMinutesWidth),
              2: pw.FlexColumnWidth(),
            },
            children: <pw.TableRow>[
              pw.TableRow(
                repeat: true,
                decoration: const pw.BoxDecoration(color: _headFill),
                children: <pw.Widget>[
                  _cell('Stage', bodyBold, rowPad),
                  _cell('Minutes', bodyBold, rowPad, align: pw.TextAlign.center),
                  _cell('Teaching and Learning Procedures', bodyBold, rowPad),
                ],
              ),
              for (final step in steps)
                pw.TableRow(children: <pw.Widget>[
                  _cell(step.title, bodyBold, rowPad),
                  _cell(step.minutes > 0 ? '${step.minutes}' : '', body, rowPad,
                      align: pw.TextAlign.center),
                  _cell(step.text, body, rowPad),
                ]),
            ],
          ));
          widgets.add(pw.SizedBox(height: sheet.rowSpacingPt));
        case PlanTableBlock(:final columns, :final rows, :final widths):
          if (columns.isEmpty) break;
          final ratios = widths.length == columns.length ? widths : const <double>[];
          final table = pw.Table(
            border: pw.TableBorder.all(color: _rule, width: 0.6),
            defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
            columnWidths: <int, pw.TableColumnWidth>{
              for (var i = 0; i < columns.length; i++)
                i: ratios.isEmpty ? const pw.FlexColumnWidth() : pw.FlexColumnWidth(ratios[i]),
            },
            children: <pw.TableRow>[
              pw.TableRow(
                repeat: true,
                decoration: const pw.BoxDecoration(color: _band),
                children: <pw.Widget>[
                  for (final column in columns)
                    _cell(column, bodyBold, rowPad,
                        color: PdfColors.white, align: pw.TextAlign.center),
                ],
              ),
              for (var r = 0; r < rows.length; r++)
                pw.TableRow(
                  decoration: r.isOdd ? const pw.BoxDecoration(color: _stripeFill) : null,
                  children: <pw.Widget>[
                    for (final cell in rows[r].cells)
                      _cell(
                        cell.text,
                        cell.bold ? bodyBold : body,
                        rowPad,
                        align: switch (cell.align) {
                          PlanCellAlign.left => pw.TextAlign.left,
                          PlanCellAlign.center => pw.TextAlign.center,
                          PlanCellAlign.right => pw.TextAlign.right,
                        },
                      ),
                  ],
                ),
            ],
          );
          widgets.add(table);
        case PlanSignatureBlock(:final left, :final right):
          widgets.add(pw.Padding(
            padding: const pw.EdgeInsets.only(top: 14),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: <pw.Widget>[
                pw.Text('$left: ______________________', style: body),
                pw.Text('$right: ______________________', style: body),
              ],
            ),
          ));
      }
    }
    return widgets;
  }

  static pw.Widget _cell(
    String text,
    pw.TextStyle style,
    pw.EdgeInsets padding, {
    PdfColor? fill,
    PdfColor color = PdfColors.black,
    pw.TextAlign align = pw.TextAlign.left,
  }) =>
      pw.Container(
        color: fill,
        padding: padding,
        child: pw.Text(
          text.isEmpty ? ' ' : text,
          style: style.copyWith(color: color),
          textAlign: align,
          textDirection: pw.TextDirection.ltr,
        ),
      );

  static pw.Widget _footer(pw.Context context, pw.TextStyle style) => pw.Container(
        alignment: pw.Alignment.centerRight,
        padding: const pw.EdgeInsets.only(top: 4),
        child: pw.Text(
          'Page ${context.pageNumber} of ${context.pagesCount}',
          style: style,
          textDirection: pw.TextDirection.ltr,
        ),
      );

  // ------------------------------------------------------------------ daily

  static Future<Uint8List> daily(
    List<LessonPlan> plans,
    PlanHeader header, {
    PlanSheetSettings sheet = const PlanSheetSettings(),
  }) async {
    final (regular, bold) = await _fonts();
    final theme = pw.ThemeData.withFont(base: regular, bold: bold);
    final doc = pw.Document(author: '1st Int', title: 'Daily Teaching Plan');
    final watermark = watermarkText(header, sheet);
    final body = _body(sheet.fontSizePt, sheet, regular);
    final flow = _flowInserts(sheet);
    doc.addPage(pw.MultiPage(
      pageTheme: _pageTheme(
        sheet: sheet,
        theme: theme,
        watermark: watermark,
        watermarkFont: bold,
        inserts: sheet.inserts,
      ),
      footer: (context) => _footer(context, body),
      build: (context) => <pw.Widget>[
        for (var i = 0; i < plans.length; i++) ...<pw.Widget>[
          if (i > 0) pw.NewPage(),
          ..._blockWidgets(dailyBlocks(plans[i], header, sheet), sheet, regular, bold),
          ...flow,
        ],
      ],
    ));
    return doc.save();
  }

  // ----------------------------------------------------------------- annual

  static Future<Uint8List> annual(
    AnnualPlan plan,
    PlanHeader header, {
    PlanSheetSettings sheet = const PlanSheetSettings(),
  }) async {
    final (regular, bold) = await _fonts();
    final theme = pw.ThemeData.withFont(base: regular, bold: bold);
    final doc = pw.Document(author: '1st Int', title: 'Annual Teaching Plan');
    final watermark = watermarkText(header, sheet);
    final body = _body(sheet.fontSizePt, sheet, regular);
    final flow = _flowInserts(sheet);
    doc.addPage(pw.MultiPage(
      pageTheme: _pageTheme(
        sheet: sheet,
        theme: theme,
        watermark: watermark,
        watermarkFont: bold,
        inserts: sheet.inserts,
      ),
      footer: (context) => _footer(context, body),
      build: (context) => <pw.Widget>[
        ..._blockWidgets(
          annualBlocks(plan, sheet, header: header),
          sheet,
          regular,
          bold,
        ),
        ...flow,
      ],
    ));
    return doc.save();
  }

  /// Inserts the teacher has not dragged into place: printed one after the
  /// other at the end of the sheet, scaled down to the content width.
  static List<pw.Widget> _flowInserts(PlanSheetSettings sheet) {
    final widgets = <pw.Widget>[];
    final contentWidth = PdfPageFormat.a4.width - 2 * sheet.resolveMargin(defaultMargin);
    for (final insert in sheet.inserts) {
      if (!insert.isValid || insert.isPositioned) continue;
      final width = math.min(insert.widthPt, contentWidth);
      final height = insert.widthPt <= 0 ? insert.heightPt : insert.heightPt * (width / insert.widthPt);
      widgets.add(pw.Padding(
        padding: const pw.EdgeInsets.only(top: 6),
        child: insert.kind == SheetInsertKind.image
            ? _flowImage(insert, width, height)
            : pw.CustomPaint(
                size: PdfPoint(width, height),
                painter: (PdfGraphics canvas, PdfPoint size) {
                  final height = size.y;
                  canvas
                    ..saveContext()
                    ..setTransform(_flip(0, height));
                  _paintShape(canvas, insert.shape, 0, 0, size.x, size.y);
                  canvas.restoreContext();
                },
              ),
      ));
    }
    return widgets;
  }

  static pw.Widget _flowImage(SheetInsert insert, double width, double height) {
    final bytes = _readImage(insert.imagePath);
    pw.MemoryImage? image;
    if (bytes != null) {
      try {
        image = pw.MemoryImage(bytes);
      } catch (_) {
        image = null;
      }
    }
    if (image == null) {
      return pw.CustomPaint(
        size: PdfPoint(width, height),
        painter: (PdfGraphics canvas, PdfPoint size) =>
            _strokeBox(canvas, 0, 0, size.x, size.y),
      );
    }
    return pw.Image(image, width: width, height: height, fit: pw.BoxFit.contain);
  }
}
