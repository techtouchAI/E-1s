/// English-only Word exports of daily and annual teaching plans.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/models/plan.dart';
import 'embedded_docx_fonts.dart';
import 'stored_zip_writer.dart';

abstract final class PlanDocxBuilder {
  static const String _fontFamily = 'Arimo';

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
    _size = 16; // Compact 8 pt body keeps each term on its own A4 portrait page.
    final b = StringBuffer();
    for (final term in <int>[1, 2]) {
      final termMonths = months.where((month) => month.term == term).toList(growable: false);
      if (term == 2) b.write('<w:p><w:r><w:br w:type="page"/></w:r></w:p>');
      b
        ..write(_p('ANNUAL TEACHING PLAN — ENGLISH', bold: true, size: 30, jc: 'center', after: 40))
        ..write(_p('First Intermediate  •  Term $term', bold: true, size: 22, jc: 'center', after: 60));
      final schoolLine = <String>[
        if (header.school.trim().isNotEmpty) 'School: ${header.school.trim()}',
        if (header.teacher.trim().isNotEmpty) 'Teacher: ${header.teacher.trim()}',
        if (header.className.trim().isNotEmpty)
          'Class: ${header.className.trim()}${header.section.trim().isEmpty ? '' : ' / ${header.section.trim()}'}',
      ].join('     ');
      if (schoolLine.isNotEmpty) b.write(_p(schoolLine, size: 17, jc: 'center', after: 60));
      final rows = <List<String>>[];
      for (var i = 0; i < termMonths.length; i += 2) {
        String monthCell(AnnualMonth month) => <String>[
              month.month.toUpperCase(),
              for (var week = 0; week < month.weeks.length; week++) 'Week ${week + 1}: ${month.weeks[week]}',
            ].join('\n');
        rows.add(<String>[
          monthCell(termMonths[i]),
          i + 1 < termMonths.length ? monthCell(termMonths[i + 1]) : '',
        ]);
      }
      b.write(_table(rows, const <int>[5000, 5000]));
      if (term == 2) {
        for (final note in notes) {
          b.write(_p('• $note', size: 15, before: 30, after: 10));
        }
      }
    }
    return _package(b.toString(), landscape: false, frame: sheet.pageFrame, faces: faces);
  }

  static Future<EmbeddedDocxFonts> _loadFaces() async {
    final regular = await rootBundle.load('assets/fonts/Arimo-Regular.ttf');
    final bold = await rootBundle.load('assets/fonts/Arimo-Bold.ttf');
    return EmbeddedDocxFonts(
      regular: regular.buffer.asUint8List(),
      bold: bold.buffer.asUint8List(),
    );
  }

  /// Body size (half-points) of the export in progress.
  static int _size = 21;

  static String _dailyPage(LessonPlan plan, PlanHeader h, PlanSheetSettings sheet) {
    final b = StringBuffer()
      ..write(_p('DAILY TEACHING PLAN — ENGLISH', bold: true, size: 30, jc: 'center', after: 70))
      ..write(_table(<List<String>>[
        <String>['School', 'Teacher', 'Class / Section', 'Date'],
        <String>[h.school, h.teacher, '${h.className} ${h.section}'.trim(), h.date],
      ], const <int>[2500, 2500, 2500, 2500], headerRows: 1))
      ..write(_p('', after: 40));
    final rows = <List<String>>[
      <String>['Lesson', '${plan.title}${plan.pages.isEmpty ? '' : '   (${plan.pages})'}'],
      <String>['Learning Objectives', _lines(plan.objectives)],
      if (sheet.showVocabulary && plan.vocabulary.isNotEmpty) <String>['Key Vocabulary', plan.vocabulary.join(' – ')],
      if (sheet.showStructures && plan.structures.isNotEmpty) <String>['Target Language', _lines(plan.structures, bullet: false)],
      if (sheet.showAids && plan.aids.isNotEmpty) <String>['Teaching Aids', plan.aids.join(' • ')],
    ];
    b
      ..write(_table(rows, const <int>[2300, 7700], headerColumn: true))
      ..write(_p('Lesson Procedure', bold: true, size: 24, before: 80, after: 40))
      ..write(_table(<List<String>>[
        <String>['Stage', 'Minutes', 'Teaching and Learning Procedures'],
        for (final step in plan.steps)
          <String>[step.title, step.minutes > 0 ? '${step.minutes}' : '', step.text],
      ], const <int>[2200, 1000, 6800], headerRows: 1));
    final closing = <List<String>>[
      if (sheet.showAssessment) <String>['Assessment', plan.assessment],
      if (sheet.showHomework) <String>['Homework', plan.homework],
      if (sheet.showNotes && plan.notes.trim().isNotEmpty) <String>['Notes', plan.notes],
    ];
    if (closing.isNotEmpty) b.write(_table(closing, const <int>[2300, 7700], headerColumn: true));
    if (sheet.showSignatures) {
      b.write(_p('Teacher’s Signature: ____________________        Supervisor’s Signature: ____________________',
          size: 18, before: 100));
    }
    return b.toString();
  }

  static String _lines(List<String> lines, {bool bullet = true}) =>
      lines.map((line) => bullet ? '• $line' : line).join('\n');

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

  /// A left-to-right English run using the embedded Latin font.
  static String _runs(String text, {bool bold = false, int? size}) {
    final sz = size ?? _size;
    final b = StringBuffer();
    for (var li = 0; li < text.split('\n').length; li++) {
      final line = text.split('\n')[li];
      if (li > 0) b.write('<w:r><w:br/></w:r>');
      b
        ..write('<w:r><w:rPr><w:rFonts w:ascii="$_fontFamily" w:hAnsi="$_fontFamily" w:cs="$_fontFamily"/>')
        ..write(bold ? '<w:b/><w:bCs/>' : '')
        ..write('<w:sz w:val="$sz"/><w:szCs w:val="$sz"/>')
        ..write('<w:lang w:val="en-US"/>')
        ..write('</w:rPr><w:t xml:space="preserve">${_escape(line)}</w:t></w:r>');
    }
    return b.toString();
  }

  static String _p(String text,
      {bool bold = false, int? size, String jc = 'left', int before = 0, int after = 40}) {
    final align = jc == 'center' ? '<w:jc w:val="center"/>' : (jc == 'left' ? '<w:jc w:val="left"/>' : '');
    return '<w:p><w:pPr><w:spacing w:before="$before" w:after="$after"/>'
        '$align</w:pPr>${_runs(text, bold: bold, size: size)}</w:p>';
  }

  static String _table(List<List<String>> rows, List<int> widths,
      {int headerRows = 0, bool headerColumn = false}) {
    final total = widths.reduce((a, c) => a + c);
    final b = StringBuffer()
      ..write('<w:tbl><w:tblPr><w:tblW w:type="dxa" w:w="$total"/>')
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
          ..write(_p(rows[r][c], bold: head, jc: head && !headerColumn ? 'center' : 'left', after: 20))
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
        '</w:sectPr></w:body></w:document>';
    const fontTable = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:fonts xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
        '<w:font w:name="$_fontFamily"><w:charset w:val="00"/><w:family w:val="auto"/>'
        '${EmbeddedDocxFonts.fontTableElements}</w:font></w:fonts>';
    const contentTypes = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '${EmbeddedDocxFonts.contentType}'
        '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
        '<Override PartName="/word/fontTable.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.fontTable+xml"/>'
        '<Override PartName="/word/settings.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.settings+xml"/>'
        '</Types>';
    const rels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
        '</Relationships>';
    const documentRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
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
