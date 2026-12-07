import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/models/plan.dart';

/// Builds a table laid out for right-to-left (Arabic) reading order.
///
/// The pdf `Table` widget lays columns out left-to-right regardless of the
/// document direction, which misorders Arabic table columns. We therefore
/// reverse the `columnWidths` and each row's cell list so the first logical
/// column is rendered on the right.
pw.Table _rtlTable({
  Map<int, pw.TableColumnWidth>? columnWidths,
  required List<pw.TableRow> children,
  pw.TableBorder? border,
}) {
  Map<int, pw.TableColumnWidth>? reversedWidths;
  if (columnWidths != null) {
    final keys = columnWidths.keys.toList();
    keys.sort();
    reversedWidths = <int, pw.TableColumnWidth>{
      for (var i = 0; i < keys.length; i++)
        i: columnWidths[keys[keys.length - 1 - i]]!,
    };
  }
  final rows = <pw.TableRow>[
    for (final row in children)
      pw.TableRow(
        children: <pw.Widget>[
          for (var i = row.children.length - 1; i >= 0; i--)
            row.children[i],
        ],
      ),
  ];
  return pw.Table(
    columnWidths: reversedWidths,
    border: border,
    children: rows,
  );
}

/// PDF export of the Arabic daily and annual plans.
abstract final class PlanPdf {
  static Future<(pw.Font, pw.Font, pw.Font)> _fonts() async {
    final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/Cairo-Regular.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/Cairo-Bold.ttf'));
    final latin = pw.Font.ttf(await rootBundle.load('assets/fonts/Arimo-Regular.ttf'));
    return (regular, bold, latin);
  }

  static const PdfColor _headFill = PdfColor.fromInt(0xFFDCE8F4);

  static pw.Widget _cell(String text, pw.TextStyle style, {bool head = false, pw.TextAlign? align}) =>
      pw.Container(
        color: head ? _headFill : null,
        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
        child: pw.Text(
          text,
          style: style,
          textDirection: pw.TextDirection.rtl,
          textAlign: align ?? (head ? pw.TextAlign.center : pw.TextAlign.right),
        ),
      );

  /// Page frame and diagonal watermark from the sheet settings.
  static pw.PageTheme _pageTheme(
    PdfPageFormat format,
    PlanSheetSettings sheet,
    String watermark,
    pw.ThemeData theme,
  ) =>
      pw.PageTheme(
        pageFormat: format,
        textDirection: pw.TextDirection.rtl,
        theme: theme,
        buildBackground: (context) => pw.FullPage(
          ignoreMargins: true,
          child: pw.Container(
            margin: const pw.EdgeInsets.all(16),
            alignment: pw.Alignment.center,
            decoration: sheet.pageFrame
                ? pw.BoxDecoration(border: pw.Border.all(color: _frame, width: 1.4))
                : null,
            child: sheet.watermark && watermark.trim().isNotEmpty
                ? pw.Transform.rotate(
                    angle: 0.6,
                    child: pw.Text(
                      watermark.trim(),
                      textDirection: pw.TextDirection.rtl,
                      style: pw.TextStyle(
                        fontSize: 54,
                        color: _watermarkColor,
                        font: theme.defaultTextStyle.fontBold,
                      ),
                    ),
                  )
                : null,
          ),
        ),
      );

  static const PdfColor _frame = PdfColor.fromInt(0xFF154C79);
  static const PdfColor _watermarkColor = PdfColor.fromInt(0xFFE8EEF4);

  static String _watermarkText(PlanHeader header) {
    if (header.teacher.trim().isNotEmpty) return header.teacher.trim();
    if (header.school.trim().isNotEmpty) return header.school.trim();
    return '1st Int';
  }

  static Future<Uint8List> daily(
    List<LessonPlan> plans,
    PlanHeader header, {
    PlanSheetSettings sheet = const PlanSheetSettings(),
  }) async {
    final (regular, bold, latin) = await _fonts();
    final body = pw.TextStyle(font: regular, fontSize: sheet.fontSizePt, fontFallback: <pw.Font>[latin]);
    final strong = body.copyWith(font: bold);
    final doc = pw.Document(author: '1st Int', title: 'الخطة اليومية');
    for (final plan in plans) {
      pw.TableRow row(String label, String value) => pw.TableRow(children: <pw.Widget>[
            _cell(label, strong, head: true, align: pw.TextAlign.right),
            _cell(value, body),
          ]);
      doc.addPage(pw.MultiPage(
        pageTheme: _pageTheme(
          PdfPageFormat.a4.copyWith(marginLeft: 30, marginRight: 30, marginTop: 30, marginBottom: 30),
          sheet,
          _watermarkText(header),
          pw.ThemeData.withFont(base: regular, bold: bold, fontFallback: <pw.Font>[latin]),
        ),
        build: (_) => <pw.Widget>[
          pw.Center(
            child: pw.Text('الخطة اليومية لمادة اللغة الإنكليزية',
                style: strong.copyWith(fontSize: 15), textDirection: pw.TextDirection.rtl),
          ),
          pw.SizedBox(height: 6),
          _rtlTable(
            border: pw.TableBorder.all(width: 0.6),
            children: <pw.TableRow>[
              pw.TableRow(children: <pw.Widget>[
                for (final t in <String>['المدرسة', 'المدرس', 'الصف والشعبة', 'التاريخ'])
                  _cell(t, strong, head: true),
              ]),
              pw.TableRow(children: <pw.Widget>[
                _cell(header.school, body),
                _cell(header.teacher, body),
                _cell('${header.className} ${header.section}'.trim(), body),
                _cell(header.date, body),
              ]),
            ],
          ),
          pw.SizedBox(height: 6),
          _rtlTable(
            border: pw.TableBorder.all(width: 0.6),
            columnWidths: const <int, pw.TableColumnWidth>{
              0: pw.FixedColumnWidth(95),
              1: pw.FlexColumnWidth(),
            },
            children: <pw.TableRow>[
              row('الموضوع', '${plan.title}${plan.pages.isEmpty ? '' : '  (${plan.pages})'}'),
              row('الأهداف السلوكية', plan.objectives.map((o) => '• $o').join('\n')),
              if (sheet.showVocabulary && plan.vocabulary.isNotEmpty) row('المفردات', plan.vocabulary.join(' – ')),
              if (sheet.showStructures && plan.structures.isNotEmpty)
                row('التراكيب اللغوية', plan.structures.join('\n')),
              if (sheet.showAids) row('الوسائل التعليمية', plan.aids.join('، ')),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Text('خطوات سير الدرس', style: strong.copyWith(fontSize: 12), textDirection: pw.TextDirection.rtl),
          pw.SizedBox(height: 3),
          _rtlTable(
            border: pw.TableBorder.all(width: 0.6),
            columnWidths: const <int, pw.TableColumnWidth>{
              0: pw.FixedColumnWidth(80),
              1: pw.FixedColumnWidth(36),
              2: pw.FlexColumnWidth(),
            },
            children: <pw.TableRow>[
              pw.TableRow(children: <pw.Widget>[
                for (final t in <String>['الخطوة', 'الزمن', 'الإجراءات']) _cell(t, strong, head: true),
              ]),
              for (final s in plan.steps)
                pw.TableRow(children: <pw.Widget>[
                  _cell(s.title, strong),
                  _cell(s.minutes > 0 ? '${s.minutes} د' : '', body, align: pw.TextAlign.center),
                  _cell(s.text, body),
                ]),
            ],
          ),
          pw.SizedBox(height: 6),
          if (sheet.showAssessment || sheet.showHomework || (sheet.showNotes && plan.notes.trim().isNotEmpty))
            _rtlTable(
              border: pw.TableBorder.all(width: 0.6),
              columnWidths: const <int, pw.TableColumnWidth>{
                0: pw.FixedColumnWidth(95),
                1: pw.FlexColumnWidth(),
              },
              children: <pw.TableRow>[
                if (sheet.showAssessment) row('التقويم', plan.assessment),
                if (sheet.showHomework) row('الواجب البيتي', plan.homework),
                if (sheet.showNotes && plan.notes.trim().isNotEmpty) row('ملاحظات', plan.notes),
              ],
            ),
          if (sheet.showSignatures) ...<pw.Widget>[
            pw.SizedBox(height: 18),
            pw.Text('توقيع المدرس: ....................            توقيع المشرف: ....................',
                style: body, textDirection: pw.TextDirection.rtl),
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
    final (regular, bold, latin) = await _fonts();
    final body = pw.TextStyle(font: regular, fontSize: sheet.fontSizePt - 1, fontFallback: <pw.Font>[latin]);
    final strong = body.copyWith(font: bold);
    final doc = pw.Document(author: '1st Int', title: 'الخطة السنوية');
    doc.addPage(pw.MultiPage(
      pageTheme: _pageTheme(
        PdfPageFormat.a4.landscape.copyWith(marginLeft: 28, marginRight: 28, marginTop: 28, marginBottom: 28),
        sheet,
        _watermarkText(header),
        pw.ThemeData.withFont(base: regular, bold: bold, fontFallback: <pw.Font>[latin]),
      ),
      build: (_) => <pw.Widget>[
        pw.Center(
          child: pw.Text('الخطة السنوية لمادة اللغة الإنكليزية — الصف الأول المتوسط',
              style: strong.copyWith(fontSize: 15), textDirection: pw.TextDirection.rtl),
        ),
        if (header.school.isNotEmpty || header.teacher.isNotEmpty)
          pw.Center(
            child: pw.Text(
              <String>[
                if (header.school.isNotEmpty) 'المدرسة: ${header.school}',
                if (header.teacher.isNotEmpty) 'المدرس: ${header.teacher}',
              ].join('     '),
              style: body,
              textDirection: pw.TextDirection.rtl,
            ),
          ),
        pw.SizedBox(height: 8),
        _rtlTable(
          border: pw.TableBorder.all(width: 0.6),
          columnWidths: const <int, pw.TableColumnWidth>{
            0: pw.FixedColumnWidth(40),
            1: pw.FixedColumnWidth(62),
          },
          children: <pw.TableRow>[
            pw.TableRow(children: <pw.Widget>[
              for (final t in <String>['الفصل', 'الشهر', 'الأسبوع الأول', 'الأسبوع الثاني', 'الأسبوع الثالث', 'الأسبوع الرابع'])
                _cell(t, strong, head: true),
            ]),
            for (final m in months)
              pw.TableRow(children: <pw.Widget>[
                _cell(m.term == 1 ? 'الأول' : 'الثاني', body, align: pw.TextAlign.center),
                _cell(m.month, strong, align: pw.TextAlign.center),
                for (var w = 0; w < 4; w++) _cell(w < m.weeks.length ? m.weeks[w] : '', body),
              ]),
          ],
        ),
        pw.SizedBox(height: 8),
        for (final note in notes)
          pw.Text('• $note', style: body, textDirection: pw.TextDirection.rtl),
      ],
    ));
    return doc.save();
  }
}
