/// Word export of the Arabic daily plan (الخطة اليومية) and the annual plan
/// (الخطة السنوية). A single embedded Arabic-capable font renders the whole
/// sheet; every run is marked right-to-left with an Arabic bidi language and
/// every paragraph/section is marked bidi, so Arabic tables and mixed
/// Arabic/English content order correctly in Word.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import '../../domain/models/plan.dart';
import 'embedded_docx_fonts.dart';
import 'stored_zip_writer.dart';

abstract final class PlanDocxBuilder {
  static const String _arabicFamily = 'Cairo';

  static Future<Uint8List> daily(
    List<LessonPlan> plans,
    PlanHeader header, {
    PlanSheetSettings sheet = const PlanSheetSettings(),
  }) async {
    final faces = await _loadFaces();
    _size = sheet.bodyHalfPoints;
    final b = StringBuffer();
    for (var i = 0; i < plans.length; i++) {
      if (i > 0) b.write('<w:p><w:r><w:br w:type="page"/></w:r></w:p>');
      b.write(_dailyPage(plans[i], header, sheet));
    }
    return _package(b.toString(), landscape: false, frame: sheet.pageFrame, faces: faces);
  }

  static Future<Uint8List> annual(
    List<AnnualMonth> months,
    PlanHeader header,
    List<String> notes, {
    PlanSheetSettings sheet = const PlanSheetSettings(),
  }) async {
    final faces = await _loadFaces();
    _size = sheet.bodyHalfPoints;
    final b = StringBuffer()
      ..write(_p('الخطة السنوية لمادة اللغة الإنكليزية — الصف الأول المتوسط', bold: true, size: 32, jc: 'center', after: 120))
      ..write(_p(_headerLine(header), size: 24, jc: 'center', after: 160));
    final rows = <List<String>>[
      <String>['الفصل', 'الشهر', 'الأسبوع الأول', 'الأسبوع الثاني', 'الأسبوع الثالث', 'الأسبوع الرابع'],
      for (final m in months)
        <String>[
          m.term == 1 ? 'الأول' : 'الثاني',
          m.month,
          for (var w = 0; w < 4; w++) w < m.weeks.length ? m.weeks[w] : '',
        ],
    ];
    b.write(_table(rows, const <int>[1100, 1500, 3000, 3000, 3000, 3000], headerRows: 1));
    for (final note in notes) {
      b.write(_p('• $note', before: 60));
    }
    return _package(b.toString(), landscape: true, frame: sheet.pageFrame, faces: faces);
  }

  static Future<EmbeddedDocxFonts> _loadFaces() async {
    final regular = await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
    final bold = await rootBundle.load('assets/fonts/Cairo-Bold.ttf');
    return EmbeddedDocxFonts(
      regular: regular.buffer.asUint8List(),
      bold: bold.buffer.asUint8List(),
    );
  }

  static String _headerLine(PlanHeader h) => <String>[
        if (h.school.trim().isNotEmpty) 'المدرسة: ${h.school.trim()}',
        if (h.teacher.trim().isNotEmpty) 'المدرس: ${h.teacher.trim()}',
        if (h.className.trim().isNotEmpty) 'الصف: ${h.className.trim()}',
      ].join('    ');

  /// Body size (half-points) of the export in progress.
  static int _size = 21;

  static String _dailyPage(LessonPlan plan, PlanHeader h, PlanSheetSettings sheet) {
    final b = StringBuffer()
      ..write(_p('الخطة اليومية لمادة اللغة الإنكليزية', bold: true, size: 30, jc: 'center', after: 100))
      ..write(_table(<List<String>>[
        <String>['المدرسة', 'المدرس', 'الصف والشعبة', 'التاريخ'],
        <String>[h.school, h.teacher, '${h.className} ${h.section}'.trim(), h.date],
      ], const <int>[2550, 2550, 2550, 2550], headerRows: 1))
      ..write(_p('', after: 80));
    final rows = <List<String>>[
      <String>['الموضوع', '${plan.title}${plan.pages.isEmpty ? '' : '   (${plan.pages})'}'],
      <String>['الأهداف السلوكية', _lines(plan.objectives)],
      if (sheet.showVocabulary && plan.vocabulary.isNotEmpty) <String>['المفردات', plan.vocabulary.join(' – ')],
      if (sheet.showStructures && plan.structures.isNotEmpty)
        <String>['التراكيب اللغوية', _lines(plan.structures, bullet: false)],
      if (sheet.showAids) <String>['الوسائل التعليمية', plan.aids.join('، ')],
    ];
    b
      ..write(_table(rows, const <int>[2300, 7900], headerColumn: true))
      ..write(_p('خطوات سير الدرس', bold: true, size: 26, before: 120, after: 60))
      ..write(_table(<List<String>>[
        <String>['الخطوة', 'الزمن', 'الإجراءات'],
        for (final s in plan.steps)
          <String>[s.title, s.minutes > 0 ? '${s.minutes} د' : '', s.text],
      ], const <int>[2000, 900, 7300], headerRows: 1))
      ..write(_p('', after: 80));
    final closing = <List<String>>[
      if (sheet.showAssessment) <String>['التقويم', plan.assessment],
      if (sheet.showHomework) <String>['الواجب البيتي', plan.homework],
      if (sheet.showNotes && plan.notes.trim().isNotEmpty) <String>['ملاحظات', plan.notes],
    ];
    if (closing.isNotEmpty) b.write(_table(closing, const <int>[2300, 7900], headerColumn: true));
    if (sheet.showSignatures) {
      b.write(_p('توقيع المدرس: ......................          توقيع المشرف: ......................',
          before: 200));
    }
    return b.toString();
  }

  static String _lines(List<String> lines, {bool bullet = true}) =>
      lines.map((l) => bullet ? '• $l' : l).join('\n');

  static String _escape(String value) {
    final safe = StringBuffer();
    for (final rune in value.runes) {
      if (rune < 32 && rune != 9 && rune != 10 && rune != 13) {
        safe.writeCharCode(0x2400 + rune);
      } else if (rune == 0xfffe || rune == 0xffff) {
        safe.write('�');
      } else {
        safe.writeCharCode(rune);
      }
    }
    return safe.toString()
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll('\'', '&apos;');
  }

  /// One run in the single embedded font, marked right-to-left with an
  /// Arabic bidi language so mixed content orders correctly.
  static String _runs(String text, {bool bold = false, int? size}) {
    final sz = size ?? _size;
    final b = StringBuffer();
    for (var li = 0; li < text.split('\n').length; li++) {
      final line = text.split('\n')[li];
      if (li > 0) b.write('<w:r><w:br/></w:r>');
      b
        ..write('<w:r><w:rPr><w:rFonts w:ascii="$_arabicFamily" w:hAnsi="$_arabicFamily" w:cs="$_arabicFamily"/>')
        ..write(bold ? '<w:b/><w:bCs/>' : '')
        ..write('<w:sz w:val="$sz"/><w:szCs w:val="$sz"/>')
        ..write('<w:rtl/><w:lang w:bidi="ar-IQ"/>')
        ..write('</w:rPr><w:t xml:space="preserve">${_escape(line)}</w:t></w:r>');
    }
    return b.toString();
  }

  static String _p(String text,
      {bool bold = false, int? size, String jc = 'right', int before = 0, int after = 40}) {
    // A bidi paragraph starts on the right; only centring needs `w:jc`.
    final align = jc == 'center' ? '<w:jc w:val="center"/>' : '';
    return '<w:p><w:pPr><w:bidi/><w:spacing w:before="$before" w:after="$after"/>'
        '$align</w:pPr>${_runs(text, bold: bold, size: size)}</w:p>';
  }

  static String _table(List<List<String>> rows, List<int> widths,
      {int headerRows = 0, bool headerColumn = false}) {
    final total = widths.reduce((a, c) => a + c);
    final b = StringBuffer()
      ..write('<w:tbl><w:tblPr><w:bidiVisual/><w:tblW w:type="dxa" w:w="$total"/>')
      ..write('<w:jc w:val="center"/><w:tblLayout w:type="fixed"/><w:tblBorders>')
      ..write(<String>['top', 'left', 'bottom', 'right', 'insideH', 'insideV']
          .map((e) => '<w:$e w:val="single" w:sz="6" w:space="0" w:color="000000"/>')
          .join())
      ..write('</w:tblBorders><w:tblCellMar><w:left w:w="90" w:type="dxa"/>'
          '<w:right w:w="90" w:type="dxa"/></w:tblCellMar></w:tblPr><w:tblGrid>');
    for (final w in widths) {
      b.write('<w:gridCol w:w="$w"/>');
    }
    b.write('</w:tblGrid>');
    for (var r = 0; r < rows.length; r++) {
      b.write('<w:tr>');
      for (var c = 0; c < rows[r].length; c++) {
        final head = r < headerRows || (headerColumn && c == 0);
        b
          ..write('<w:tc><w:tcPr><w:tcW w:type="dxa" w:w="${widths[c]}"/>')
          ..write(head ? '<w:shd w:val="clear" w:color="auto" w:fill="DCE8F4"/>' : '')
          ..write('<w:vAlign w:val="center"/></w:tcPr>')
          ..write(_p(rows[r][c], bold: head, jc: head && !headerColumn ? 'center' : 'right', after: 20))
          ..write('</w:tc>');
      }
      b.write('</w:tr>');
    }
    b.write('</w:tbl>');
    return b.toString();
  }

  static Uint8List _package(String body, {required bool landscape, bool frame = false, required EmbeddedDocxFonts faces}) {
    const border = 'w:val="single" w:sz="12" w:space="18" w:color="154C79"';
    final pageBorders = frame
        ? '<w:pgBorders w:offsetFrom="text"><w:top $border/><w:left $border/>'
            '<w:bottom $border/><w:right $border/></w:pgBorders>'
        : '';
    final w = landscape ? 16838 : 11906;
    final h = landscape ? 11906 : 16838;
    final document = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        '<w:body>$body<w:sectPr><w:pgSz w:w="$w" w:h="$h"${landscape ? ' w:orient="landscape"' : ''}/>'
        '<w:pgMar w:top="850" w:right="850" w:bottom="850" w:left="850" w:header="567" w:footer="567" w:gutter="0"/>'
        '$pageBorders'
        '<w:bidi/></w:sectPr></w:body></w:document>';
    final fontTable = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:fonts xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
        '<w:font w:name="$_arabicFamily"><w:charset w:val="00"/><w:family w:val="auto"/>'
        '${EmbeddedDocxFonts.fontTableElements}</w:font></w:fonts>';
    final contentTypes = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '${EmbeddedDocxFonts.contentType}'
        '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
        '<Override PartName="/word/fontTable.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.fontTable+xml"/>'
        '<Override PartName="/word/settings.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.settings+xml"/>'
        '</Types>';
    final rels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
        '</Relationships>';
    final documentRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rIdFont" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/fontTable" Target="fontTable.xml"/>'
        '<Relationship Id="rIdSettings" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/settings" Target="settings.xml"/>'
        '</Relationships>';
    const settings = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:settings xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        '<w:embedTrueTypeFonts/></w:settings>';
    return buildStoredZip(<String, List<int>>{
      '[Content_Types].xml': utf8.encode(contentTypes),
      '_rels/.rels': utf8.encode(rels),
      'word/document.xml': utf8.encode(document),
      'word/_rels/document.xml.rels': utf8.encode(documentRels),
      'word/fontTable.xml': utf8.encode(fontTable),
      'word/settings.xml': utf8.encode(settings),
      ...faces.parts,
    });
  }
}
