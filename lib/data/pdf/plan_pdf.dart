import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/models/plan.dart';

/// English-only A4 PDF exports for the daily and annual teaching plans.
abstract final class PlanPdf {
  static Future<(pw.Font, pw.Font)> _fonts() async {
    final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/Arimo-Regular.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/Arimo-Bold.ttf'));
    return (regular, bold);
  }

  static const PdfColor _headFill = PdfColor.fromInt(0xFFDCE8F4);
  static const PdfColor _frame = PdfColor.fromInt(0xFF154C79);
  static const PdfColor _watermarkColor = PdfColor.fromInt(0xFFE8EEF4);

  static pw.Widget _cell(String text, pw.TextStyle style, {bool head = false, pw.TextAlign align = pw.TextAlign.left}) =>
      pw.Container(
        color: head ? _headFill : null,
        padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        child: pw.Text(text, style: style, textDirection: pw.TextDirection.ltr, textAlign: align),
      );

  static String _watermarkText(PlanHeader header) =>
      header.teacher.trim().isNotEmpty ? header.teacher.trim() :
      header.school.trim().isNotEmpty ? header.school.trim() : '1st Int';

  static pw.PageTheme _pageTheme(PdfPageFormat format, PlanSheetSettings sheet, String watermark, pw.ThemeData theme) =>
      pw.PageTheme(
        pageFormat: format,
        textDirection: pw.TextDirection.ltr,
        theme: theme,
        buildBackground: (_) => pw.FullPage(
          ignoreMargins: true,
          child: pw.Container(
            margin: const pw.EdgeInsets.all(16),
            alignment: pw.Alignment.center,
            decoration: sheet.pageFrame ? pw.BoxDecoration(border: pw.Border.all(color: _frame, width: 1.4)) : null,
            child: sheet.watermark && watermark.trim().isNotEmpty
                ? pw.Transform.rotate(
                    angle: 0.6,
                    child: pw.Text(watermark.trim(), textDirection: pw.TextDirection.ltr,
                        style: pw.TextStyle(fontSize: 54, color: _watermarkColor, font: theme.defaultTextStyle.fontBold)),
                  )
                : null,
          ),
        ),
      );

  static Future<Uint8List> daily(
    List<LessonPlan> plans,
    PlanHeader header, {
    PlanSheetSettings sheet = const PlanSheetSettings(),
  }) async {
    final (regular, bold) = await _fonts();
    final body = pw.TextStyle(font: regular, fontSize: sheet.fontSizePt);
    final strong = body.copyWith(font: bold);
    final theme = pw.ThemeData.withFont(base: regular, bold: bold);
    final doc = pw.Document(author: '1st Int', title: 'Daily Teaching Plan');
    for (final plan in plans) {
      pw.TableRow row(String label, String value) => pw.TableRow(children: <pw.Widget>[
            _cell(label, strong, head: true),
            _cell(value, body),
          ]);
      final headerFields = <(String, String)>[
        ('School', header.school),
        ('Teacher', header.teacher),
        ('Class / Section', '${header.className} ${header.section}'.trim()),
        ('Date', header.date),
      ].where((entry) => entry.$2.trim().isNotEmpty).toList();
      final details = <pw.TableRow>[
        row('Lesson', '${plan.title}${plan.pages.isEmpty ? '' : '  •  ${plan.pages}'}'),
        row('Learning Objectives', plan.objectives.map((item) => '• $item').join('\n')),
        if (sheet.showVocabulary && plan.vocabulary.isNotEmpty) row('Key Vocabulary', plan.vocabulary.join('  •  ')),
        if (sheet.showStructures && plan.structures.isNotEmpty) row('Target Language', plan.structures.join('\n')),
        if (sheet.showAids && plan.aids.isNotEmpty) row('Teaching Aids', plan.aids.join('  •  ')),
      ];
      final lessonSteps = <pw.TableRow>[
        pw.TableRow(children: <pw.Widget>[
          _cell('Stage', strong, head: true),
          _cell('Minutes', strong, head: true, align: pw.TextAlign.center),
          _cell('Teaching and Learning Procedures', strong, head: true),
        ]),
        for (final step in plan.steps)
          pw.TableRow(children: <pw.Widget>[
            _cell(step.title, strong),
            _cell(step.minutes > 0 ? '${step.minutes}' : '', body, align: pw.TextAlign.center),
            _cell(step.text, body),
          ]),
      ];
      final closing = <pw.TableRow>[
        if (sheet.showAssessment) row('Assessment', plan.assessment),
        if (sheet.showHomework) row('Homework', plan.homework),
        if (sheet.showNotes && plan.notes.trim().isNotEmpty) row('Notes', plan.notes),
      ];
      doc.addPage(pw.MultiPage(
        pageTheme: _pageTheme(
          PdfPageFormat.a4.copyWith(marginLeft: 28, marginRight: 28, marginTop: 28, marginBottom: 28),
          sheet,
          _watermarkText(header),
          theme,
        ),
        build: (_) => <pw.Widget>[
          pw.Center(child: pw.Text('DAILY TEACHING PLAN — ENGLISH', style: strong.copyWith(fontSize: 15))),
          pw.SizedBox(height: 6),
          if (headerFields.isNotEmpty)
            pw.Table(
              border: pw.TableBorder.all(width: 0.6),
              columnWidths: <int, pw.TableColumnWidth>{
                for (var i = 0; i < headerFields.length; i++) i: const pw.FlexColumnWidth(),
              },
              children: <pw.TableRow>[
                pw.TableRow(children: <pw.Widget>[
                  for (final entry in headerFields) _cell(entry.$1, strong, head: true),
                ]),
                pw.TableRow(children: <pw.Widget>[
                  for (final entry in headerFields) _cell(entry.$2, body),
                ]),
              ],
            ),
          pw.SizedBox(height: 6),
          pw.Table(
            border: pw.TableBorder.all(width: 0.6),
            columnWidths: const <int, pw.TableColumnWidth>{0: pw.FixedColumnWidth(105), 1: pw.FlexColumnWidth()},
            children: details,
          ),
          pw.SizedBox(height: 7),
          pw.Text('Lesson Procedure', style: strong.copyWith(fontSize: 12)),
          pw.SizedBox(height: 3),
          pw.Table(
            border: pw.TableBorder.all(width: 0.6),
            columnWidths: const <int, pw.TableColumnWidth>{
              0: pw.FixedColumnWidth(105), 1: pw.FixedColumnWidth(48), 2: pw.FlexColumnWidth(),
            },
            children: lessonSteps,
          ),
          if (closing.isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 6),
            pw.Table(
              border: pw.TableBorder.all(width: 0.6),
              columnWidths: const <int, pw.TableColumnWidth>{0: pw.FixedColumnWidth(105), 1: pw.FlexColumnWidth()},
              children: closing,
            ),
          ],
          if (sheet.showSignatures) ...<pw.Widget>[
            pw.SizedBox(height: 16),
            pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: <pw.Widget>[
              pw.Text('Teacher’s Signature: ____________________', style: body),
              pw.Text('Supervisor’s Signature: ____________________', style: body),
            ]),
          ],
        ],
      ));
    }
    return doc.save();
  }

  static Future<Uint8List> annual(
    List<AnnualMonth> months,
    PlanHeader header,
    List<String> notes, {
    PlanSheetSettings sheet = const PlanSheetSettings(),
  }) async {
    final (regular, bold) = await _fonts();
    const annualSize = 7.3;
    final body = pw.TextStyle(font: regular, fontSize: annualSize, lineSpacing: 1.05);
    final strong = body.copyWith(font: bold);
    final theme = pw.ThemeData.withFont(base: regular, bold: bold);
    final doc = pw.Document(author: '1st Int', title: 'Annual Teaching Plan');
    final terms = <int>[1, 2];
    for (final term in terms) {
      final termMonths = months.where((month) => month.term == term).toList(growable: false);
      final cards = <pw.Widget>[
        for (final month in termMonths)
          pw.Container(
            height: 333,
            padding: const pw.EdgeInsets.all(7),
            decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey700, width: 0.6)),
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: <pw.Widget>[
              pw.Text(month.month.toUpperCase(), style: strong.copyWith(fontSize: 10)),
              pw.SizedBox(height: 4),
              for (var index = 0; index < month.weeks.length; index++)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 3),
                  child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: <pw.Widget>[
                    pw.SizedBox(width: 43, child: pw.Text('Week ${index + 1}:', style: strong)),
                    pw.Expanded(child: pw.Text(month.weeks[index], style: body)),
                  ]),
                ),
            ]),
          ),
      ];
      final rows = <pw.TableRow>[];
      for (var index = 0; index < cards.length; index += 2) {
        rows.add(pw.TableRow(children: <pw.Widget>[
          cards[index],
          index + 1 < cards.length ? cards[index + 1] : pw.SizedBox(height: 333),
        ]));
      }
      doc.addPage(pw.Page(
        pageTheme: _pageTheme(
          PdfPageFormat.a4.copyWith(marginLeft: 26, marginRight: 26, marginTop: 24, marginBottom: 24),
          sheet,
          _watermarkText(header),
          theme,
        ),
        build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: <pw.Widget>[
          pw.Center(child: pw.Text('ANNUAL TEACHING PLAN — ENGLISH', style: strong.copyWith(fontSize: 14))),
          pw.Center(child: pw.Text('First Intermediate  •  Term $term', style: strong.copyWith(fontSize: 10))),
          if (header.school.trim().isNotEmpty || header.teacher.trim().isNotEmpty)
            pw.Center(child: pw.Text(<String>[
              if (header.school.trim().isNotEmpty) 'School: ${header.school.trim()}',
              if (header.teacher.trim().isNotEmpty) 'Teacher: ${header.teacher.trim()}',
              if (header.className.trim().isNotEmpty)
                'Class: ${header.className.trim()}${header.section.trim().isEmpty ? '' : ' / ${header.section.trim()}'}',
            ].join('     '), style: body)),
          pw.SizedBox(height: 8),
          pw.Table(
            columnWidths: const <int, pw.TableColumnWidth>{0: pw.FlexColumnWidth(), 1: pw.FlexColumnWidth()},
            children: rows,
          ),
          if (term == 2 && notes.isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 5),
            for (final note in notes) pw.Text('• $note', style: body),
          ],
        ]),
      ));
    }
    return doc.save();
  }
}
