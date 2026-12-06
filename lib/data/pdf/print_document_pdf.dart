/// A4 PDF rendering of a [PrintDocument] (student summary / textbook
/// solutions). Same structure as the Word export.
library;

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/models/print_document.dart';

abstract final class PrintDocumentPdf {
  static final RegExp _arabic = RegExp('[\u0600-\u06FF]');
  static const PdfColor _answer = PdfColor.fromInt(0xFF1F4E79);
  static const PdfColor _shade = PdfColor.fromInt(0xFFDCE8F4);

  static Future<Uint8List> build(PrintDocument doc, PrintOptions o, {AssetBundle? bundle}) async {
    final assets = bundle ?? rootBundle;
    Future<pw.Font> ttf(String path) async => pw.Font.ttf(await assets.load(path));
    final latin = await ttf('assets/fonts/Tinos-Regular.ttf');
    final latinBold = await ttf('assets/fonts/Tinos-Bold.ttf');
    final arabic = await ttf('assets/fonts/Cairo-Regular.ttf');
    final arabicBold = await ttf('assets/fonts/Cairo-Bold.ttf');

    pw.TextStyle style({bool bold = false, double? size, PdfColor? color}) => pw.TextStyle(
          font: bold ? latinBold : latin,
          fontFallback: <pw.Font>[bold ? arabicBold : arabic],
          fontSize: size ?? o.bodySizePt,
          color: color ?? PdfColors.black,
          lineSpacing: o.lineGap,
        );

    bool isRtl(String text) =>
        _arabic.hasMatch(text) && !RegExp(r'^[A-Za-z0-9]').hasMatch(text.trim());

    pw.Widget text(String value, pw.TextStyle s, {double indent = 0, bool center = false}) {
      final rtl = isRtl(value);
      final arabicStyle = rtl
          ? s.copyWith(font: s.font == latinBold ? arabicBold : arabic, fontFallback: <pw.Font>[latin])
          : s;
      return pw.Padding(
        padding: rtl ? pw.EdgeInsets.only(right: indent) : pw.EdgeInsets.only(left: indent),
        child: pw.Text(
          value,
          style: arabicStyle,
          textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
          textAlign: center ? pw.TextAlign.center : (rtl ? pw.TextAlign.right : pw.TextAlign.left),
        ),
      );
    }

    final widgets = <pw.Widget>[
      text(doc.title, style(bold: true, size: o.titleSizePt + 2), center: true),
      if (doc.subtitle.isNotEmpty) text(doc.subtitle, style(), center: true),
      pw.SizedBox(height: 8),
    ];
    for (final section in doc.sections) {
      widgets
        ..add(pw.SizedBox(height: o.entryGap * 2))
        ..add(pw.Container(
          color: _shade,
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          child: text(section.heading, style(bold: true, size: o.titleSizePt)),
        ));
      if (section.subheading.isNotEmpty) {
        widgets.add(text(section.subheading, style(size: o.bodySizePt - 1)));
      }
      var number = 0;
      for (final e in section.entries) {
        switch (e.kind) {
          case PrintEntryKind.subtitle:
            number = 0;
            widgets
              ..add(pw.SizedBox(height: o.entryGap * 1.5))
              ..add(text(e.note.isEmpty ? e.text : '${e.text}   (${e.note})', style(bold: true)));
          case PrintEntryKind.item:
            number++;
            widgets
              ..add(pw.SizedBox(height: o.entryGap / 2))
              ..add(text('$number.  ${e.text}', style(), indent: 12));
            if (o.showAnswers && e.answer.isNotEmpty) {
              widgets.add(text('Answer: ${e.answer}', style(color: _answer), indent: 30));
            }
          case PrintEntryKind.paragraph:
            widgets
              ..add(pw.SizedBox(height: o.entryGap / 2))
              ..add(text(e.text, style(), indent: 12));
          case PrintEntryKind.arabic:
            widgets
              ..add(pw.SizedBox(height: o.entryGap / 2))
              ..add(text(e.text, style()));
          case PrintEntryKind.table:
            if (e.rows.isEmpty) continue;
            widgets
              ..add(pw.SizedBox(height: o.entryGap))
              ..add(pw.TableHelper.fromTextArray(
                data: e.rows.skip(1).toList(),
                headers: e.rows.first,
                cellStyle: style(),
                headerStyle: style(bold: true),
                headerDecoration: const pw.BoxDecoration(color: _shade),
                cellAlignment: pw.Alignment.center,
                border: pw.TableBorder.all(width: 0.5),
              ));
        }
      }
    }

    final document = pw.Document(title: doc.title, author: '1st Int');
    document.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4.copyWith(
        marginLeft: o.marginPt,
        marginRight: o.marginPt,
        marginTop: o.marginPt,
        marginBottom: o.marginPt,
      ),
      theme: pw.ThemeData.withFont(base: latin, bold: latinBold, fontFallback: <pw.Font>[arabic]),
      footer: (context) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: <pw.Widget>[
          pw.Text('${context.pageNumber} / ${context.pagesCount}', style: style(size: 8)),
          text(doc.footer, style(size: 8)),
        ],
      ),
      build: (_) => widgets,
    ));
    return document.save();
  }
}
