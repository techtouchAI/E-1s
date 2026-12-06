import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/models/plan.dart';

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

  static Future<Uint8List> daily(List<LessonPlan> plans, PlanHeader header) async {
    final (regular, bold, latin) = await _fonts();
    final body = pw.TextStyle(font: regular, fontSize: 10.5, fontFallback: <pw.Font>[latin]);
    final strong = body.copyWith(font: bold);
    final doc = pw.Document(author: '1st Int', title: 'الخطة اليومية');
    for (final plan in plans) {
      pw.TableRow row(String label, String value) => pw.TableRow(children: <pw.Widget>[
            _cell(label, strong, head: true, align: pw.TextAlign.right),
            _cell(value, body),
          ]);
      doc.addPage(pw.MultiPage(
        pageFormat: PdfPageFormat.a4.copyWith(
          marginLeft: 30, marginRight: 30, marginTop: 30, marginBottom: 30),
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: regular, bold: bold, fontFallback: <pw.Font>[latin]),
        build: (_) => <pw.Widget>[
          pw.Center(
            child: pw.Text('الخطة اليومية لمادة اللغة الإنكليزية',
                style: strong.copyWith(fontSize: 15), textDirection: pw.TextDirection.rtl),
          ),
          pw.SizedBox(height: 6),
          pw.Table(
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
          pw.Table(
            border: pw.TableBorder.all(width: 0.6),
            columnWidths: const <int, pw.TableColumnWidth>{
              0: pw.FixedColumnWidth(95),
              1: pw.FlexColumnWidth(),
            },
            children: <pw.TableRow>[
              row('الموضوع', '${plan.title}${plan.pages.isEmpty ? '' : '  (${plan.pages})'}'),
              row('الأهداف السلوكية', plan.objectives.map((o) => '• $o').join('\n')),
              if (plan.vocabulary.isNotEmpty) row('المفردات', plan.vocabulary.join(' – ')),
              if (plan.structures.isNotEmpty) row('التراكيب اللغوية', plan.structures.join('\n')),
              row('الوسائل التعليمية', plan.aids.join('، ')),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Text('خطوات سير الدرس', style: strong.copyWith(fontSize: 12), textDirection: pw.TextDirection.rtl),
          pw.SizedBox(height: 3),
          pw.Table(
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
          pw.Table(
            border: pw.TableBorder.all(width: 0.6),
            columnWidths: const <int, pw.TableColumnWidth>{
              0: pw.FixedColumnWidth(95),
              1: pw.FlexColumnWidth(),
            },
            children: <pw.TableRow>[
              row('التقويم', plan.assessment),
              row('الواجب البيتي', plan.homework),
              if (plan.notes.trim().isNotEmpty) row('ملاحظات', plan.notes),
            ],
          ),
          pw.SizedBox(height: 18),
          pw.Text('توقيع المدرس: ....................            توقيع المشرف: ....................',
              style: body, textDirection: pw.TextDirection.rtl),
        ],
      ));
    }
    return doc.save();
  }

  static Future<Uint8List> annual(List<AnnualMonth> months, PlanHeader header, List<String> notes) async {
    final (regular, bold, latin) = await _fonts();
    final body = pw.TextStyle(font: regular, fontSize: 9.5, fontFallback: <pw.Font>[latin]);
    final strong = body.copyWith(font: bold);
    final doc = pw.Document(author: '1st Int', title: 'الخطة السنوية');
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape.copyWith(
          marginLeft: 28, marginRight: 28, marginTop: 28, marginBottom: 28),
      textDirection: pw.TextDirection.rtl,
      theme: pw.ThemeData.withFont(base: regular, bold: bold, fontFallback: <pw.Font>[latin]),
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
        pw.Table(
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
