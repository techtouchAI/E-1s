/// A4 PDF rendering of a [PrintDocument] (student summary / textbook
/// solutions). Same structure as the Word export.
///
/// A single Arabic-capable font renders the whole sheet (Arabic and Latin
/// together) with a right-to-left base direction, so Arabic text is not
/// garbled by per-script font switching.
library;

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/models/print_document.dart';
import '../../domain/models/question_print_settings.dart';

abstract final class PrintDocumentPdf {
  static const PdfColor _answer = PdfColor.fromInt(0xFF1F4E79);
  static const PdfColor _shade = PdfColor.fromInt(0xFFDCE8F4);

  static Future<Uint8List> build(PrintDocument doc, PrintOptions o, {AssetBundle? bundle}) async {
    final assets = bundle ?? rootBundle;
    // One font family for the whole sheet: regular for body, bold for
    // headings. Both faces support Arabic and Latin, so no per-text font
    // switching is needed.
    final regular = pw.Font.ttf(await assets.load(o.font.regularAsset));
    final bold = pw.Font.ttf(await assets.load(o.font.boldAsset));

    final bodySize = o.bodySizePt;
    final headingSize = o.titleSizePt;
    final lineSpacing = o.lineGap;
    final itemGap = o.entryGap;
    final headingGap = o.compact ? 6.0 : 10.0;
    final marginPt = o.effectiveMarginPt;

    pw.TextStyle baseStyle({double? size}) => pw.TextStyle(
          font: regular,
          fontBold: bold,
          fontSize: size ?? bodySize,
          lineSpacing: lineSpacing,
        );
    pw.TextStyle boldStyle({double? size}) => pw.TextStyle(
          font: bold,
          fontSize: size ?? bodySize,
          fontWeight: pw.FontWeight.bold,
          lineSpacing: lineSpacing,
        );

    // Hairline page frame drawn along the margins when a frame style is
    // selected. Keeps a clear inset from the content box so it never
    // touches the text.
    final frameInset = math.min(SheetFrameStyle.contentInset, marginPt - 4);

    void strokeDashedRect(PdfGraphics canvas, PdfPoint size, double inset) {
      const on = 6;
      const off = 4;
      final left = -inset;
      final top = -inset;
      final right = size.x + inset;
      final bottom = size.y + inset;
      final corners = <(double, double, double, double)>[
        (left, top, right, top),
        (right, top, right, bottom),
        (right, bottom, left, bottom),
        (left, bottom, left, top),
      ];
      for (final (x1, y1, x2, y2) in corners) {
        final dx = x2 - x1;
        final dy = y2 - y1;
        final length = math.sqrt(dx * dx + dy * dy);
        if (length <= 0) continue;
        var position = 0.0;
        var drawing = true;
        while (position < length) {
          final end = math.min(position + (drawing ? on : off), length);
          if (drawing) {
            canvas
              ..moveTo(x1 + dx * position / length, y1 + dy * position / length)
              ..lineTo(x1 + dx * end / length, y1 + dy * end / length);
          }
          position = end;
          drawing = !drawing;
        }
      }
      canvas.strokePath();
    }

    pw.Widget frameBackground(pw.Context ctx) {
      return pw.CustomPaint(
        size: PdfPoint(
          PdfPageFormat.a4.width - 2 * marginPt,
          PdfPageFormat.a4.height - 2 * marginPt,
        ),
        painter: (PdfGraphics canvas, PdfPoint size) {
          canvas
            ..setStrokeColor(const PdfColor(0.580, 0.639, 0.722))
            ..setLineWidth(0.75);
          switch (o.frameStyle) {
            case SheetFrameStyle.none:
              break;
            case SheetFrameStyle.solid:
              canvas
                ..drawRect(-frameInset, -frameInset, size.x + 2 * frameInset,
                    size.y + 2 * frameInset)
                ..strokePath();
            case SheetFrameStyle.doubleLine:
              canvas
                ..drawRect(-frameInset, -frameInset, size.x + 2 * frameInset,
                    size.y + 2 * frameInset)
                ..drawRect(-frameInset + 2.5, -frameInset + 2.5,
                    size.x + 2 * frameInset - 5, size.y + 2 * frameInset - 5)
                ..strokePath();
            case SheetFrameStyle.dashed:
              strokeDashedRect(canvas, size, frameInset);
          }
        },
      );
    }

    pw.Widget text(String value, pw.TextStyle s, {double indent = 0, bool center = false}) {
      return pw.Padding(
        padding: pw.EdgeInsets.only(right: indent),
        child: pw.Text(
          value,
          style: s,
          textDirection: pw.TextDirection.rtl,
          textAlign: center ? pw.TextAlign.center : pw.TextAlign.right,
        ),
      );
    }

    final widgets = <pw.Widget>[
      text(doc.title, boldStyle(size: headingSize + 2), center: true),
      if (doc.subtitle.isNotEmpty) text(doc.subtitle, baseStyle(), center: true),
      pw.SizedBox(height: 8),
    ];
    for (final section in doc.sections) {
      widgets
        ..add(pw.SizedBox(height: headingGap))
        ..add(pw.Container(
          color: _shade,
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          child: text(section.heading, boldStyle(size: headingSize)),
        ));
      if (section.subheading.isNotEmpty) {
        widgets.add(text(section.subheading, baseStyle(size: bodySize - 1)));
      }
      var number = 0;
      for (final e in section.entries) {
        switch (e.kind) {
          case PrintEntryKind.subtitle:
            number = 0;
            widgets
              ..add(pw.SizedBox(height: itemGap * 1.5))
              ..add(text(e.note.isEmpty ? e.text : '${e.text}   (${e.note})', boldStyle()));
          case PrintEntryKind.item:
            number++;
            widgets
              ..add(pw.SizedBox(height: itemGap / 2))
              ..add(text('$number.  ${e.text}', baseStyle(), indent: 12));
            if (o.showAnswers && e.answer.isNotEmpty) {
              widgets.add(text('Answer: ${e.answer}', baseStyle(size: bodySize).copyWith(color: _answer), indent: 30));
            }
          case PrintEntryKind.paragraph:
            widgets
              ..add(pw.SizedBox(height: itemGap / 2))
              ..add(text(e.text, baseStyle(), indent: 12));
          case PrintEntryKind.arabic:
            widgets
              ..add(pw.SizedBox(height: itemGap / 2))
              ..add(text(e.text, baseStyle()));
          case PrintEntryKind.table:
            if (e.rows.isEmpty) continue;
            widgets
              ..add(pw.SizedBox(height: itemGap))
              ..add(pw.TableHelper.fromTextArray(
                data: e.rows.skip(1).toList(),
                headers: e.rows.first,
                cellStyle: baseStyle(),
                headerStyle: boldStyle(),
                headerDecoration: const pw.BoxDecoration(color: _shade),
                cellAlignment: pw.Alignment.center,
                border: pw.TableBorder.all(width: 0.5),
              ));
        }
      }
    }

    final document = pw.Document(title: doc.title, author: '1st Int');
    document.addPage(pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(marginPt),
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: regular, bold: bold),
        buildBackground: o.frameStyle == SheetFrameStyle.none ? null : frameBackground,
      ),
      footer: (context) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: <pw.Widget>[
          pw.Text('صفحة ${context.pageNumber} من ${context.pagesCount}', style: baseStyle(size: 8.0)),
          text(doc.footer, baseStyle(size: 8.0)),
        ],
      ),
      build: (_) => widgets,
    ));
    return document.save();
  }
}
