/// English-only Word exports of the daily and annual teaching plans.
///
/// The tables follow the same block model as the PDF and the A4 preview
/// ([dailyBlocks] / [annualBlocks]), so the three renders show the same
/// sections and columns. Column widths are Word twips (1/20 pt), derived from
/// the A4 content width so a table never overflows the printable area.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import '../../core/theme/plan_sheet_style.dart';
import '../../domain/models/plan.dart';
import '../../domain/models/plan_sheet.dart';
import '../../domain/models/sheet_insert.dart';
import 'embedded_docx_fonts.dart';
import 'stored_zip_writer.dart';

abstract final class PlanDocxBuilder {
  static const String _fontFamily = 'Arimo';

  /// A4 portrait page size in twips.
  static const int _pageWidth = 11906;
  static const int _pageHeight = 16838;

  /// Page margin in twips: the sheet margin of the settings, or the classic
  /// 28 pt when the margin preset keeps the renderer's own value.
  static int _marginFor(PlanSheetSettings sheet) =>
      (sheet.resolveMargin(28) * 20).round();

  static Future<Uint8List> daily(
    List<LessonPlan> plans,
    PlanHeader header, {
    PlanSheetSettings sheet = const PlanSheetSettings(),
  }) async {
    final faces = await _loadFaces();
    final b = StringBuffer();
    for (var i = 0; i < plans.length; i++) {
      if (i > 0) b.write('<w:p><w:r><w:br w:type="page"/></w:r></w:p>');
      b.write(_blocks(dailyBlocks(plans[i], header, sheet), sheet));
      b.write(_insertsNote(sheet.inserts, sheet));
    }
    return _package(b.toString(), sheet: sheet, faces: faces);
  }

  static Future<Uint8List> annual(
    AnnualPlan plan,
    PlanHeader header, {
    PlanSheetSettings sheet = const PlanSheetSettings(),
  }) async {
    final faces = await _loadFaces();
    final body = _blocks(annualBlocks(plan, sheet, header: header), sheet) +
        _insertsNote(sheet.inserts, sheet);
    return _package(body, sheet: sheet, faces: faces);
  }

  /// Renders every block of the sheet into WordprocessingML.
  static String _blocks(List<PlanBlock> blocks, PlanSheetSettings sheet) {
    final b = StringBuffer();
    var firstTitle = true;
    for (final block in blocks) {
      switch (block) {
        case PlanTitleBlock(:final text, :final subtitle, :final meta):
          if (!firstTitle) b.write('<w:p><w:r><w:br w:type="page"/></w:r></w:p>');
          firstTitle = false;
          b.write(_band(text, subtitle, meta, sheet));
        case PlanHeadingBlock(:final text):
          b.write(_p(text,
              bold: true,
              size: sheet.headingHalfPoints,
              before: 120,
              after: 40,
              line: _line(sheet)));
        case PlanFieldBlock(:final label, :final value):
          if (label.trim().isEmpty) {
            b.write(_p(value, size: sheet.bodyHalfPoints, after: 60, line: _line(sheet)));
          } else {
            b.write(_table(
              <List<String>>[
                <String>[label, value],
              ],
              _widths(<double>[108, 1], sheet),
              headerColumn: true,
              sheet: sheet,
            ));
            b.write(_p('', size: 20, after: 40, line: _line(sheet)));
          }
        case PlanStepsBlock(:final steps):
          b.write(_table(
            <List<String>>[
              <String>['Stage', 'Minutes', 'Teaching and Learning Procedures'],
              for (final step in steps)
                <String>[step.title, step.minutes > 0 ? '${step.minutes}' : '', step.text],
            ],
            _widths(<double>[108, 46, 1], sheet),
            headerRows: 1,
            sheet: sheet,
          ));
        case PlanTableBlock(:final columns, :final rows, :final widths):
          if (columns.isEmpty) break;
          b.write(_table(
            <List<String>>[
              columns,
              for (final row in rows) <String>[for (final cell in row.cells) cell.text],
            ],
            _widths(
              widths.length == columns.length ? widths : List<double>.filled(columns.length, 1),
              sheet,
            ),
            headerRows: 1,
            sheet: sheet,
          ));
        case PlanSignatureBlock(:final left, :final right):
          b.write(_p(
            '$left: ____________________        $right: ____________________',
            size: sheet.bodyHalfPoints,
            before: 240,
            line: _line(sheet),
          ));
      }
    }
    return b.toString();
  }

  /// The title band of the sheet: bold centred title with the school / teacher
  /// line under it.
  static String _band(String title, String subtitle, String meta, PlanSheetSettings sheet) {
    final line = _line(sheet);
    final b = StringBuffer()
      ..write(_p(title,
          bold: true,
          size: sheet.headingHalfPoints + 4,
          jc: 'center',
          after: 30,
          line: line));
    if (subtitle.trim().isNotEmpty) {
      b.write(_p(subtitle, size: sheet.bodyHalfPoints, jc: 'center', after: 30, line: line));
    }
    if (meta.trim().isNotEmpty) {
      b.write(_p(meta, size: sheet.bodyHalfPoints, jc: 'center', after: 60, line: line));
    }
    return b.toString();
  }

  static Future<EmbeddedDocxFonts> _loadFaces() async {
    final regular = await rootBundle.load('assets/fonts/Arimo-Regular.ttf');
    final bold = await rootBundle.load('assets/fonts/Arimo-Bold.ttf');
    return EmbeddedDocxFonts(
      regular: regular.buffer.asUint8List(),
      bold: bold.buffer.asUint8List(),
    );
  }

  /// Twip widths of the table columns: the label columns keep their points,
  /// the flex column takes what remains of the content width.
  static List<int> _widths(List<double> ratios, PlanSheetSettings sheet) {
    final content = _pageWidth - 2 * _marginFor(sheet);
    final fixed = ratios.where((ratio) => ratio > 10).fold<double>(0, (sum, ratio) => sum + ratio);
    final flex = ratios.where((ratio) => ratio <= 10).fold<double>(0, (sum, ratio) => sum + ratio);
    if (flex <= 0) {
      final total = fixed <= 0 ? 1.0 : fixed;
      return <int>[for (final ratio in ratios) (content * ratio / total).round()];
    }
    final remaining = content - fixed * 20;
    return <int>[
      for (final ratio in ratios)
        ratio > 10 ? (ratio * 20).round() : (remaining * ratio / flex).round(),
    ];
  }

  static String _escape(String value) {
    final safe = StringBuffer();
    for (final rune in value.runes) {
      if (rune < 32 && rune != 9 && rune != 10 && rune != 13) {
        safe.writeCharCode(0x2400 + rune);
      } else if (rune == 0xfffe || rune == 0xffff) {
        safe.write('\uFFFD');
      } else {
        safe.writeCharCode(rune);
      }
    }
    return safe.toString()
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  /// A left-to-right English run using the embedded Latin font.
  static String _runs(String text, {bool bold = false, int? size}) {
    final sz = size ?? 21;
    final b = StringBuffer();
    final lines = text.split('\n');
    for (var li = 0; li < lines.length; li++) {
      if (li > 0) b.write('<w:r><w:br/></w:r>');
      b
        ..write('<w:r><w:rPr><w:rFonts w:ascii="$_fontFamily" w:hAnsi="$_fontFamily" w:cs="$_fontFamily"/>')
        ..write(bold ? '<w:b/><w:bCs/>' : '')
        ..write('<w:sz w:val="$sz"/><w:szCs w:val="$sz"/>')
        ..write('<w:lang w:val="en-US"/>')
        ..write('</w:rPr><w:t xml:space="preserve">${_escape(lines[li])}</w:t></w:r>');
    }
    return b.toString();
  }

  /// Word cannot place a picture at absolute page coordinates with the
  /// embedded-font writer, so the inserted elements are listed on the sheet
  /// instead of being dropped silently.
  static String _insertsNote(List<SheetInsert> inserts, PlanSheetSettings sheet) {
    final valid = inserts.where((SheetInsert insert) => insert.isValid).toList(growable: false);
    if (valid.isEmpty) return '';
    final counted = <String, int>{};
    for (final SheetInsert insert in valid) {
      counted.update(insert.englishLabel, (int value) => value + 1, ifAbsent: () => 1);
    }
    final summary = <String>[
      for (final MapEntry<String, int> entry in counted.entries)
        entry.value == 1 ? entry.key : '${entry.key} ×${entry.value}',
    ].join(', ');
    return _p(
      'Elements added to the sheet: $summary. '
      'The PDF keeps them where they were placed on the page.',
      size: sheet.bodyHalfPoints - 1,
      before: 60,
      line: _line(sheet),
    );
  }

  static String _p(
    String text, {
    bool bold = false,
    int? size,
    String jc = 'left',
    int before = 0,
    int after = 40,
    int line = 240,
  }) {
    final align = jc == 'center' ? '<w:jc w:val="center"/>' : (jc == 'left' ? '<w:jc w:val="left"/>' : '');
    return '<w:p><w:pPr><w:spacing w:before="$before" w:after="$after" '
        'w:line="$line" w:lineRule="auto"/>$align</w:pPr>'
        '${_runs(text, bold: bold, size: size)}</w:p>';
  }

  /// Word line spacing for the sheet settings: 240 twips (single) plus the
  /// extra points, `w:line` being in 240ths of a line under `auto`.
  static int _line(PlanSheetSettings sheet) =>
      240 + (sheet.lineSpacingPt * 20 * 240 / (sheet.fontSizePt * 1.2)).round();

  /// Vertical padding of a table row, in twips.
  static int _rowPadding(PlanSheetSettings sheet) =>
      ((PlanSheetStyle.cellPaddingY + sheet.rowSpacingPt / 2) * 20).round();

  static String _table(
    List<List<String>> rows,
    List<int> widths, {
    int headerRows = 0,
    bool headerColumn = false,
    required PlanSheetSettings sheet,
  }) {
    final total = widths.fold<int>(0, (sum, width) => sum + width);
    final b = StringBuffer()
      ..write('<w:tbl><w:tblPr><w:tblW w:type="dxa" w:w="$total"/>')
      ..write('<w:jc w:val="center"/><w:tblLayout w:type="fixed"/><w:tblBorders>')
      ..write(<String>['top', 'left', 'bottom', 'right', 'insideH', 'insideV']
          .map((e) => '<w:$e w:val="single" w:sz="6" w:space="0" w:color="7D97AD"/>')
          .join())
      ..write('</w:tblBorders><w:tblCellMar><w:left w:w="80" w:type="dxa"/>'
          '<w:right w:w="80" w:type="dxa"/></w:tblCellMar></w:tblPr><w:tblGrid>');
    for (final w in widths) {
      b.write('<w:gridCol w:w="$w"/>');
    }
    b.write('</w:tblGrid>');
    for (var r = 0; r < rows.length; r++) {
      // The header row repeats on every printed page.
      b.write(r < headerRows ? '<w:tr><w:trPr><w:tblHeader/></w:trPr>' : '<w:tr>');
      for (var c = 0; c < rows[r].length && c < widths.length; c++) {
        final head = r < headerRows || (headerColumn && c == 0);
        b
          ..write('<w:tc><w:tcPr><w:tcW w:type="dxa" w:w="${widths[c]}"/>')
          ..write(head ? '<w:shd w:val="clear" w:color="auto" w:fill="DCE8F4"/>' : '')
          ..write('<w:vAlign w:val="${headerRows > 0 ? 'center' : 'top'}"/></w:tcPr>')
          ..write(_p(rows[r][c],
              bold: head,
              size: sheet.bodyHalfPoints,
              jc: head && !headerColumn ? 'center' : 'left',
              after: _rowPadding(sheet),
              line: _line(sheet)))
          ..write('</w:tc>');
      }
      b.write('</w:tr>');
    }
    b.write('</w:tbl>');
    return b.toString();
  }

  static Uint8List _package(
    String body, {
    required PlanSheetSettings sheet,
    required EmbeddedDocxFonts faces,
  }) {
    final margin = _marginFor(sheet);
    final borderValue = sheet.frameStyle.docxBorderValue;
    final border = 'w:val="$borderValue" w:sz="8" w:space="18" w:color="7D97AD"';
    final pageBorders = borderValue == null
        ? ''
        : '<w:pgBorders w:offsetFrom="text"><w:top $border/><w:left $border/>'
            '<w:bottom $border/><w:right $border/></w:pgBorders>';
    final document = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        '<w:body>$body<w:sectPr><w:pgSz w:w="$_pageWidth" w:h="$_pageHeight"/>'
        '<w:pgMar w:top="$margin" w:right="$margin" w:bottom="$margin" w:left="$margin" '
        'w:header="567" w:footer="567" w:gutter="0"/>'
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
      // The embedded fonts and their relationship part.
      ...faces.parts,
    });
  }
}
