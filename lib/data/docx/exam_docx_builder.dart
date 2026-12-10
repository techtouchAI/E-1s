/// Builds the official exam paper as a Word `.docx` file without any
/// external dependency. The markup reproduces the reference file
/// `sources/exams/English_Final_Exam_2023_2024.docx`:
///
/// * A4 portrait, margins 765 (top/bottom) and 822 (left/right) twips;
/// * a borderless 3 × 2 header table (left / centre / right aligned);
/// * every question title on its own full-width line, with its mark on the
///   following right-aligned line;
/// * passage and items at 11.5 pt, instructions bold, word box centred bold;
/// * an empty paragraph with a single bottom border between questions;
/// * `Good Luck` centred bold, then the Arabic signature table.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../../domain/models/exam.dart';
import '../../domain/services/exam_layout.dart';
import 'stored_zip_writer.dart';

abstract final class ExamDocxBuilder {
  static const int pageWidth = 11906;
  static const int pageHeight = 16838;
  static const int marginTopBottom = 765;
  static const int marginLeftRight = 822;
  static const int contentWidth = pageWidth - 2 * marginLeftRight; // 10262
  static const int degreeColumn = 1984;

  static Uint8List build(ExamPaper paper, {bool withAnswers = false}) {
    final document = documentXml(paper, withAnswers: withAnswers);
    return buildStoredZip(<String, List<int>>{
      '[Content_Types].xml': utf8.encode(_contentTypes),
      '_rels/.rels': utf8.encode(_rootRels),
      'docProps/core.xml': utf8.encode(_core(paper)),
      'docProps/app.xml': utf8.encode(_app),
      'word/document.xml': utf8.encode(document),
      'word/styles.xml': utf8.encode(_styles(paper.style)),
      'word/settings.xml': utf8.encode(_settings),
      'word/_rels/document.xml.rels': utf8.encode(_documentRels),
    });
  }

  static String documentXml(ExamPaper paper, {bool withAnswers = false}) {
    final w = _Writer(paper.style);
    final b = StringBuffer()
      ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..write('<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
          'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">')
      ..write('<w:body>');
    b.write(w.headerTable(paper.header, withAnswers: withAnswers));
    // Each question is written with `keepNext` on all its paragraphs but the
    // last: Word then refuses to break a question between two pages and moves
    // the whole question down instead.
    for (final group in ExamLayout.groupedBlocks(paper, withAnswers: withAnswers)) {
      for (var i = 0; i < group.length; i++) {
        b.write(w.block(group[i], keepNext: i < group.length - 1));
      }
    }
    b.write(w.signatureTable(paper.header));
    b
      ..write('<w:sectPr><w:pgSz w:w="$pageWidth" w:h="$pageHeight"/>')
      ..write('<w:pgMar w:top="$marginTopBottom" w:right="$marginLeftRight" '
          'w:bottom="$marginTopBottom" w:left="$marginLeftRight" w:header="720" '
          'w:footer="720" w:gutter="0"/><w:cols w:space="720"/>'
          '<w:docGrid w:linePitch="360"/></w:sectPr>')
      ..write('</w:body></w:document>');
    return b.toString();
  }

  static String _core(ExamPaper paper) =>
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" '
      'xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/" '
      'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">'
      '<dc:title>${xmlEscape(paper.header.examTitle)}</dc:title>'
      '<dc:creator>1st Int</dc:creator></cp:coreProperties>';

  static String xmlEscape(String text) => text
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');

  static String _styles(ExamStyle style) {
    final font = xmlEscape(style.font.wordName);
    final size = (style.bodySizePt * 2).round();
    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        '<w:docDefaults><w:rPrDefault><w:rPr>'
        '<w:rFonts w:ascii="$font" w:hAnsi="$font" w:eastAsia="$font" w:cs="$font"/>'
        '<w:sz w:val="$size"/><w:szCs w:val="$size"/><w:lang w:val="en-US" w:bidi="ar-IQ"/>'
        '</w:rPr></w:rPrDefault><w:pPrDefault><w:pPr>'
        '<w:spacing w:after="0" w:line="240" w:lineRule="auto"/></w:pPr></w:pPrDefault>'
        '</w:docDefaults>'
        '<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/></w:style>'
        '<w:style w:type="table" w:default="1" w:styleId="TableNormal"><w:name w:val="Normal Table"/>'
        '<w:tblPr><w:tblInd w:w="0" w:type="dxa"/><w:tblCellMar><w:top w:w="0" w:type="dxa"/>'
        '<w:left w:w="108" w:type="dxa"/><w:bottom w:w="0" w:type="dxa"/>'
        '<w:right w:w="108" w:type="dxa"/></w:tblCellMar></w:tblPr></w:style>'
        '</w:styles>';
  }

  static const String _contentTypes =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
      '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
      '<Override PartName="/word/settings.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.settings+xml"/>'
      '<Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>'
      '<Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>'
      '</Types>';

  static const String _rootRels =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
      '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/>'
      '<Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/>'
      '</Relationships>';

  static const String _documentRels =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
      '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/settings" Target="settings.xml"/>'
      '</Relationships>';

  static const String _settings =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:settings xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      '<w:defaultTabStop w:val="720"/><w:compat><w:compatSetting w:name="compatibilityMode" '
      'w:uri="http://schemas.microsoft.com/office/word" w:val="15"/></w:compat></w:settings>';

  static const String _app =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties">'
      '<Application>1st Int</Application></Properties>';
}

class _Writer {
  _Writer(this.style)
      : body = (style.bodySizePt * 2).round(),
        font = ExamDocxBuilder.xmlEscape(style.font.wordName);

  final ExamStyle style;

  /// Body size in half-points (`23` = 11.5 pt).
  final int body;
  final String font;

  int get header => body + 1;
  int get closing => body + 3;

  static const String _noBorders = '<w:tcBorders><w:top w:val="nil"/><w:left w:val="nil"/>'
      '<w:bottom w:val="nil"/><w:right w:val="nil"/><w:insideH w:val="nil"/>'
      '<w:insideV w:val="nil"/></w:tcBorders>';

  String run(
    String text, {
    bool bold = false,
    bool underline = false,
    bool italic = false,
    int? size,
    bool rtl = false,
    String color = '',
  }) {
    final sz = size ?? body;
    final props = StringBuffer()
      ..write('<w:rPr><w:rFonts w:ascii="$font" w:hAnsi="$font" w:eastAsia="$font" w:cs="$font"/>')
      ..write(bold ? '<w:b/><w:bCs/>' : '<w:b w:val="0"/>')
      ..write(italic ? '<w:i/>' : '<w:i w:val="0"/>');
    if (color.isNotEmpty) props.write('<w:color w:val="$color"/>');
    props
      ..write('<w:sz w:val="$sz"/><w:szCs w:val="$sz"/>')
      ..write(underline ? '<w:u w:val="single"/>' : '<w:u w:val="none"/>');
    if (rtl) props.write('<w:rtl/>');
    props.write('</w:rPr>');
    final content = StringBuffer();
    final lines = text.split('\n');
    for (var i = 0; i < lines.length; i++) {
      if (i > 0) content.write('<w:br/>');
      content.write('<w:t xml:space="preserve">${ExamDocxBuilder.xmlEscape(lines[i])}</w:t>');
    }
    return '<w:r>$props$content</w:r>';
  }

  /// Runs honouring `_underlined_` markup.
  String markedRuns(String text, {bool bold = false, bool italic = false, int? size, String color = ''}) {
    final b = StringBuffer();
    for (final (part, underlined) in ExamLayout.underlineRuns(text)) {
      b.write(run(part, bold: bold, italic: italic, underline: underlined, size: size, color: color));
    }
    return b.toString();
  }

  String paragraph(
    String runs, {
    String jc = '',
    int before = 0,
    int after = 0,
    bool bottomBorder = false,
    bool bidi = false,
    int indentLeft = 0,
    bool keepNext = false,
  }) {
    final p = StringBuffer('<w:p><w:pPr>');
    // `keepNext`/`keepLines` come first, in the schema order of CT_PPrBase.
    if (keepNext) p.write('<w:keepNext/><w:keepLines/>');
    if (bottomBorder) {
      p.write('<w:pBdr><w:bottom w:val="single" w:sz="8" w:space="1" w:color="000000"/></w:pBdr>');
    }
    p.write('<w:spacing w:before="$before" w:after="$after" w:line="${style.wordLine}" w:lineRule="auto"/>');
    if (indentLeft > 0) p.write('<w:ind w:left="$indentLeft"/>');
    if (bidi) p.write('<w:bidi/>');
    if (jc.isNotEmpty) p.write('<w:jc w:val="$jc"/>');
    p
      ..write('</w:pPr>')
      ..write(runs)
      ..write('</w:p>');
    return p.toString();
  }

  String cell(int width, String content) =>
      '<w:tc><w:tcPr><w:tcW w:type="dxa" w:w="$width"/><w:vAlign w:val="center"/>$_noBorders</w:tcPr>$content</w:tc>';

  String table(List<int> widths, List<List<String>> rows) {
    final b = StringBuffer()
      ..write('<w:tbl><w:tblPr><w:tblW w:type="dxa" w:w="${widths.reduce((a, c) => a + c)}"/>')
      ..write('<w:jc w:val="center"/><w:tblLayout w:type="fixed"/>')
      ..write('<w:tblLook w:firstColumn="1" w:firstRow="1" w:lastColumn="0" w:lastRow="0" '
          'w:noHBand="0" w:noVBand="1" w:val="04A0"/></w:tblPr><w:tblGrid>');
    for (final width in widths) {
      b.write('<w:gridCol w:w="$width"/>');
    }
    b.write('</w:tblGrid>');
    for (final row in rows) {
      b.write('<w:tr>');
      for (var i = 0; i < row.length; i++) {
        b.write(cell(widths[i], row[i]));
      }
      b.write('</w:tr>');
    }
    b.write('</w:tbl>');
    return b.toString();
  }

  String headerTable(ExamHeader h, {required bool withAnswers}) {
    const side = 3061;
    const centre = ExamDocxBuilder.contentWidth - 2 * side;
    String cellText(String text, String jc) => paragraph(
          text.isEmpty ? '' : run(text, bold: true, size: header),
          jc: jc,
        );
    final title = withAnswers ? '${h.examTitle} — Answer Key' : h.examTitle;
    final centreText = [title, h.academicYear].where((t) => t.trim().isNotEmpty).join('\n');
    final roleText = [h.roleLine, h.timeLine].where((t) => t.trim().isNotEmpty).join('\n');
    return table(
      const <int>[side, centre, side],
      <List<String>>[
        <String>[cellText(h.schoolLabel, 'left'), cellText(centreText, 'center'), cellText(h.gradeLine, 'right')],
        <String>[cellText(h.dateLabel, 'left'), cellText('', 'center'), cellText(roleText, 'right')],
      ],
    );
  }

  /// [keepNext] glues this paragraph to the following one, so Word keeps a
  /// whole question on the same page.
  String block(LayoutBlock block, {bool keepNext = false}) {
    switch (block.kind) {
      case LayoutBlockKind.heading:
        return paragraph(
          markedRuns(block.text, bold: true, size: header).replaceAll(
              '<w:u w:val="none"/>', '<w:u w:val="single"/>'),
          before: 80,
          after: 100,
          keepNext: keepNext,
        );
      case LayoutBlockKind.titleRow:
        final title = block.underline
            ? markedRuns(block.text, bold: true).replaceAll('<w:u w:val="none"/>', '<w:u w:val="single"/>')
            : markedRuns(block.text, bold: true);
        return paragraph(title, jc: 'left', after: 20, keepNext: keepNext || block.right.isNotEmpty) +
            (block.right.isEmpty
                ? ''
                : paragraph(run(block.right, bold: true), jc: 'right', after: 60, keepNext: keepNext));
      case LayoutBlockKind.passage:
        return paragraph(markedRuns(block.text), jc: 'both', after: 40, keepNext: keepNext);
      case LayoutBlockKind.instruction:
        return paragraph(markedRuns(block.text, bold: true), before: 40, after: 40, keepNext: keepNext);
      case LayoutBlockKind.wordBox:
        return paragraph(run(block.text, bold: true), jc: 'center', after: 60, keepNext: keepNext);
      case LayoutBlockKind.item:
        return paragraph(markedRuns(block.text), after: 30 + style.itemExtraTwips, keepNext: keepNext);
      case LayoutBlockKind.plainBold:
        return paragraph(markedRuns(block.text, bold: true),
            before: 20, after: 60 + style.itemExtraTwips, keepNext: keepNext);
      case LayoutBlockKind.answer:
        return paragraph(
          markedRuns('Answer: ${block.text}', italic: true, color: '1F4E79'),
          after: 40,
          indentLeft: 360,
          keepNext: keepNext,
        );
      case LayoutBlockKind.separator:
        return paragraph(
          '',
          before: 60 + style.questionExtraTwips ~/ 2,
          after: 80 + style.questionExtraTwips ~/ 2,
          bottomBorder: true,
          keepNext: keepNext,
        );
      case LayoutBlockKind.closing:
        return paragraph(run(block.text, bold: true, size: closing),
            jc: 'center', before: 60, after: 160, keepNext: keepNext);
    }
  }

  String signatureTable(ExamHeader h) {
    final names = h.teacherNames.isEmpty ? const <String>[''] : h.teacherNames;
    if (h.teacherTitle.trim().isEmpty && names.every((n) => n.trim().isEmpty)) return '';
    final width = ExamDocxBuilder.contentWidth ~/ names.length;
    final widths = List<int>.filled(names.length, width);
    String arabic(String text) => paragraph(
          text.trim().isEmpty ? '' : run(text.trim(), bold: true, size: header, rtl: true),
          jc: 'center',
          after: 40,
          bidi: true,
        );
    return table(widths, <List<String>>[
      names.map((_) => arabic(h.teacherTitle)).toList(),
      names.map(arabic).toList(),
    ]);
  }
}
