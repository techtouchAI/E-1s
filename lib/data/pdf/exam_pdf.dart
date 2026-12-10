/// PDF rendering of an exam paper that mirrors the Word layout
/// (A4, the same margins, header table, title rows, separators and the
/// Arabic signature table). Used by the print preview and «حفظ PDF».
library;

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/models/exam.dart';
import '../../domain/services/exam_layout.dart';

class ExamPdfFonts {
  const ExamPdfFonts({
    required this.regular,
    required this.bold,
    required this.arabic,
    required this.arabicBold,
  });

  final pw.Font regular;
  final pw.Font bold;
  final pw.Font arabic;
  final pw.Font arabicBold;

  static final Map<ExamFont, ExamPdfFonts> _cache = <ExamFont, ExamPdfFonts>{};

  static Future<ExamPdfFonts> load(ExamFont font, {AssetBundle? bundle}) async {
    final cached = _cache[font];
    if (cached != null) return cached;
    final assets = bundle ?? rootBundle;
    Future<pw.Font> ttf(String path) async => pw.Font.ttf(await assets.load(path));
    final family = font.previewFamily;
    final fonts = ExamPdfFonts(
      regular: await ttf('assets/fonts/$family-Regular.ttf'),
      bold: await ttf('assets/fonts/$family-Bold.ttf'),
      arabic: await ttf('assets/fonts/Cairo-Regular.ttf'),
      arabicBold: await ttf('assets/fonts/Cairo-Bold.ttf'),
    );
    return _cache[font] = fonts;
  }
}

abstract final class ExamPdf {
  /// 1 twip = 1/20 pt.
  static const double marginTopBottom = 765 / 20;
  static const double marginLeftRight = 822 / 20;

  static const PdfPageFormat pageFormat = PdfPageFormat.a4;

  /// Height of the printable area of one A4 page.
  static double get contentHeight => pageFormat.height - 2 * marginTopBottom;

  static Future<Uint8List> build(
    ExamPaper paper, {
    bool withAnswers = false,
    ExamPdfFonts? fonts,
  }) async {
    final f = fonts ?? await ExamPdfFonts.load(paper.style.font);
    final body = paper.style.bodySizePt;
    final lineGap = 1.5 + (paper.style.lineSpacing - 1) * body;
    final itemGap = paper.style.itemSpacingPt;
    final questionGap = paper.style.questionSpacingPt / 2;
    final theme = pw.ThemeData.withFont(
      base: f.regular,
      bold: f.bold,
      fontFallback: <pw.Font>[f.arabic],
    );

    pw.TextStyle style({bool bold = false, double? size, bool underline = false, bool italic = false, PdfColor? color}) =>
        pw.TextStyle(
          font: bold ? f.bold : f.regular,
          fontFallback: <pw.Font>[bold ? f.arabicBold : f.arabic],
          fontSize: size ?? body,
          decoration: underline ? pw.TextDecoration.underline : null,
          fontStyle: italic ? pw.FontStyle.italic : pw.FontStyle.normal,
          color: color ?? PdfColors.black,
          lineSpacing: lineGap,
        );

    pw.Widget marked(String text, pw.TextStyle base, {bool forceUnderline = false, pw.TextAlign align = pw.TextAlign.left}) {
      final spans = <pw.TextSpan>[
        for (final (part, underlined) in ExamLayout.underlineRuns(text))
          pw.TextSpan(
            text: part,
            style: base.copyWith(
              decoration: (underlined || forceUnderline) ? pw.TextDecoration.underline : null,
            ),
          ),
      ];
      return pw.RichText(text: pw.TextSpan(children: spans), textAlign: align);
    }

    final headerSize = body + 0.5;
    final header = _headerTable(paper.header, withAnswers, style(bold: true, size: headerSize));

    pw.Widget blockWidget(LayoutBlock block) {
      switch (block.kind) {
        case LayoutBlockKind.heading:
          return pw.Padding(
            padding: const pw.EdgeInsets.only(top: 4, bottom: 5),
            child: marked(block.text, style(bold: true, size: headerSize), forceUnderline: true),
          );
        case LayoutBlockKind.titleRow:
          return pw.Padding(
            padding: const pw.EdgeInsets.only(top: 2, bottom: 3),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: <pw.Widget>[
                marked(block.text, style(bold: true), forceUnderline: block.underline),
                if (block.right.isNotEmpty)
                  pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(block.right, style: style(bold: true))),
              ],
            ),
          );
        case LayoutBlockKind.passage:
          return pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 2),
            child: marked(block.text, style(), align: pw.TextAlign.justify),
          );
        case LayoutBlockKind.instruction:
          return pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 2),
            child: marked(block.text, style(bold: true)),
          );
        case LayoutBlockKind.wordBox:
          return pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 3),
            child: pw.Center(child: pw.Text(block.text, style: style(bold: true))),
          );
        case LayoutBlockKind.item:
          return pw.Padding(
            padding: pw.EdgeInsets.only(bottom: 1.5 + itemGap),
            child: marked(block.text, style()),
          );
        case LayoutBlockKind.plainBold:
          return pw.Padding(
            padding: pw.EdgeInsets.only(top: 1, bottom: 3 + itemGap),
            child: marked(block.text, style(bold: true)),
          );
        case LayoutBlockKind.answer:
          return pw.Padding(
            padding: const pw.EdgeInsets.only(left: 18, bottom: 2),
            child: marked('Answer: ${block.text}',
                style(italic: true, color: const PdfColor.fromInt(0xFF1F4E79))),
          );
        case LayoutBlockKind.separator:
          return pw.Padding(
            padding: pw.EdgeInsets.only(top: 3 + questionGap, bottom: 4 + questionGap),
            child: pw.Divider(thickness: 1, height: 1, color: PdfColors.black),
          );
        case LayoutBlockKind.closing:
          return pw.Padding(
            padding: const pw.EdgeInsets.only(top: 4, bottom: 8),
            child: pw.Center(child: pw.Text(block.text, style: style(bold: true, size: body + 1.5))),
          );
      }
    }

    pw.Widget column(List<LayoutBlock> blocks) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          mainAxisSize: pw.MainAxisSize.min,
          children: <pw.Widget>[for (final block in blocks) blockWidget(block)],
        );

    final groups = ExamLayout.groupedBlocks(paper, withAnswers: withAnswers)
        .where((group) => group.isNotEmpty)
        .toList(growable: false);
    final signature = _signatureTable(paper.header, f, headerSize);

    // Every question is handed to the paginator as one unbreakable block
    // (`Inseparable`, the default): when it does not fit in the space left at
    // the bottom of a page, the whole question moves to the next page instead
    // of being cut in two. `spannable` keeps a question longer than a full
    // page printable at all — such a question can only go on spanning pages.
    final bodyWidgets = <pw.Widget>[
      for (final group in groups) column(group),
    ];
    try {
      return await _layout(
        title: paper.header.examTitle,
        theme: theme,
        header: header,
        body: bodyWidgets,
        signature: signature,
        spannable: false,
      );
    } catch (_) {
      // A single question is taller than a whole page: the paginator refuses
      // to place an unbreakable block that big. Lay the paper out again,
      // letting such an oversized question span pages instead of failing.
      return _layout(
        title: paper.header.examTitle,
        theme: theme,
        header: header,
        body: bodyWidgets,
        signature: signature,
        spannable: true,
      );
    }
  }

  static Future<Uint8List> _layout({
    required String title,
    required pw.ThemeData theme,
    required pw.Widget header,
    required List<pw.Widget> body,
    required pw.Widget? signature,
    required bool spannable,
  }) async {
    final doc = pw.Document(title: title, author: '1st Int');
    doc.addPage(pw.MultiPage(
      theme: theme,
      pageFormat: pageFormat.copyWith(
        marginTop: marginTopBottom,
        marginBottom: marginTopBottom,
        marginLeft: marginLeftRight,
        marginRight: marginLeftRight,
      ),
      maxPages: 200,
      build: (_) => <pw.Widget>[
        header,
        pw.SizedBox(height: 6),
        for (final widget in body)
          if (spannable)
            pw.Inseparable(canSpan: true, child: widget)
          else
            pw.Inseparable(child: widget),
        if (signature != null) signature,
      ],
    ));
    return doc.save();
  }

  static pw.Widget _headerTable(ExamHeader h, bool withAnswers, pw.TextStyle bold) {
    final title = withAnswers ? '${h.examTitle} — Answer Key' : h.examTitle;
    final centre = <String>[title, h.academicYear].where((t) => t.trim().isNotEmpty).join('\n');
    final role = <String>[h.roleLine, h.timeLine].where((t) => t.trim().isNotEmpty).join('\n');
    pw.Widget cell(String text, pw.TextAlign align) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 1),
          child: pw.Text(text, style: bold, textAlign: align),
        );
    return pw.Table(
      columnWidths: const <int, pw.TableColumnWidth>{
        0: pw.FlexColumnWidth(3061),
        1: pw.FlexColumnWidth(4140),
        2: pw.FlexColumnWidth(3061),
      },
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      children: <pw.TableRow>[
        pw.TableRow(children: <pw.Widget>[
          cell(h.schoolLabel, pw.TextAlign.left),
          cell(centre, pw.TextAlign.center),
          cell(h.gradeLine, pw.TextAlign.right),
        ]),
        pw.TableRow(children: <pw.Widget>[
          cell(h.dateLabel, pw.TextAlign.left),
          cell('', pw.TextAlign.center),
          cell(role, pw.TextAlign.right),
        ]),
      ],
    );
  }

  static pw.Widget? _signatureTable(ExamHeader h, ExamPdfFonts f, double size) {
    final names = h.teacherNames.isEmpty ? const <String>[''] : h.teacherNames;
    if (h.teacherTitle.trim().isEmpty && names.every((n) => n.trim().isEmpty)) return null;
    final style = pw.TextStyle(font: f.arabicBold, fontSize: size, fontFallback: <pw.Font>[f.bold]);
    pw.Widget cell(String text) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 2),
          child: pw.Text(
            text.trim(),
            style: style,
            textAlign: pw.TextAlign.center,
            textDirection: pw.TextDirection.rtl,
          ),
        );
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Table(
        children: <pw.TableRow>[
          pw.TableRow(children: names.map((_) => cell(h.teacherTitle)).toList()),
          pw.TableRow(children: names.map(cell).toList()),
        ],
      ),
    );
  }
}
