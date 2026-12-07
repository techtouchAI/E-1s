/// Word (.docx) rendering of a [PrintDocument]: a single embedded Arabic-capable
/// font for the whole sheet, every run marked right-to-left with an Arabic
/// bidi language, and every paragraph/section marked bidi. This keeps Arabic
/// headings and mixed Arabic/English content ordered correctly in Word.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import '../../domain/models/print_document.dart';
import '../../domain/models/question_print_settings.dart';
import 'embedded_docx_fonts.dart';
import 'stored_zip_writer.dart';

abstract final class PrintDocumentDocx {
  static final RegExp _arabic = RegExp('[\\u0600-\\u06FF]');

  static Future<Uint8List> build(PrintDocument doc, PrintOptions options) async {
    final regular = await rootBundle.load(options.font.regularAsset);
    final bold = await rootBundle.load(options.font.boldAsset);
    final faces = EmbeddedDocxFonts(
      regular: regular.buffer.asUint8List(),
      bold: bold.buffer.asUint8List(),
    );
    return buildWithFonts(doc, options, faces);
  }

  static Uint8List buildWithFonts(PrintDocument doc, PrintOptions o, EmbeddedDocxFonts faces) {
    final family = o.font.wordFamily;
    final body = (o.bodySizePt * 2).round();
    final title = (o.titleSizePt * 2).round();
    final after = o.compact ? 40 : 100;
    final line = o.compact ? 240 : 300;

    final b = StringBuffer()
      ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..write('<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
          'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><w:body>')
      ..write(_p(doc.title, size: title + 4, bold: true, center: true, after: 60, line: line, family: family));
    if (doc.subtitle.isNotEmpty) {
      b.write(_p(doc.subtitle, size: body, center: true, after: 160, line: line, family: family));
    }
    for (final section in doc.sections) {
      b.write(_p(section.heading,
          size: title, bold: true, before: 200, after: 60, line: line, shade: 'DCE8F4', family: family));
      if (section.subheading.isNotEmpty) {
        b.write(_p(section.subheading, size: body - 2, after: after, line: line, family: family));
      }
      var number = 0;
      for (final e in section.entries) {
        switch (e.kind) {
          case PrintEntryKind.subtitle:
            number = 0;
            final text = e.note.isEmpty ? e.text : '${e.text}   (${e.note})';
            b.write(_p(text, size: body, bold: true, before: 120, after: after, line: line, family: family));
          case PrintEntryKind.item:
            number++;
            b.write(_p('$number.  ${e.text}', size: body, after: o.showAnswers && e.answer.isNotEmpty ? 0 : after,
                line: line, indent: 240, family: family));
            if (o.showAnswers && e.answer.isNotEmpty) {
              b.write(_p('Answer: ${e.answer}',
                  size: body, italic: true, color: '1F4E79', after: after, line: line, indent: 600, family: family));
            }
          case PrintEntryKind.paragraph:
            b.write(_p(e.text, size: body, after: after, line: line, indent: 240, family: family));
          case PrintEntryKind.arabic:
            b.write(_p(e.text, size: body, after: after, line: line, family: family));
          case PrintEntryKind.table:
            b.write(_table(e.rows, body, family));
            b.write(_p('', size: body, after: after, line: line, family: family));
        }
      }
    }
    final margin = (o.effectiveMarginPt * 20).round();
    // Optional hairline page frame along the margins.
    final borderValue = o.frameStyle.docxBorderValue;
    final frameSpace = (o.effectiveMarginPt - SheetFrameStyle.contentInset).round().clamp(4, 64);
    final frame = borderValue == null
        ? ''
        : '<w:pgBorders w:offsetFrom="page">'
            '<w:top w:val="$borderValue" w:sz="4" w:space="$frameSpace" w:color="94A3B8"/>'
            '<w:left w:val="$borderValue" w:sz="4" w:space="$frameSpace" w:color="94A3B8"/>'
            '<w:bottom w:val="$borderValue" w:sz="4" w:space="$frameSpace" w:color="94A3B8"/>'
            '<w:right w:val="$borderValue" w:sz="4" w:space="$frameSpace" w:color="94A3B8"/>'
            '</w:pgBorders>';
    b
      ..write('<w:sectPr><w:footerReference w:type="default" r:id="rIdFooter"/>')
      ..write('<w:pgSz w:w="11906" w:h="16838"/>')
      ..write('<w:pgMar w:top="$margin" w:right="$margin" w:bottom="$margin" w:left="$margin" '
          'w:header="400" w:footer="400" w:gutter="0"/>')
      ..write('<w:bidi/>')
      ..write('$frame</w:sectPr></w:body></w:document>');
    return buildStoredZip(<String, List<int>>{
      '[Content_Types].xml': utf8.encode(_contentTypes),
      '_rels/.rels': utf8.encode(_rels),
      'word/document.xml': utf8.encode(b.toString()),
      'word/_rels/document.xml.rels': utf8.encode(_documentRels),
      'word/footer1.xml': utf8.encode(_footer(doc.footer, family)),
      'word/fontTable.xml': utf8.encode(_fontTable(family, faces)),
      'word/settings.xml': utf8.encode(_settings),
      ...faces.parts,
    });
  }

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

  /// One run, marked right-to-left with an Arabic bidi language so mixed
  /// Arabic/English content orders correctly in Word.
  static String _run(String text, {required int size, required String family,
      bool bold = false, bool italic = false, String color = '', bool underline = false}) {
    final runs = StringBuffer();
    for (var li = 0; li < text.split('\n').length; li++) {
      final line = text.split('\n')[li];
      if (li > 0) runs.write('<w:r><w:br/></w:r>');
      runs.write('<w:r><w:rPr><w:rFonts w:ascii="$family" w:hAnsi="$family" w:cs="$family"/>');
      runs.write(bold ? '<w:b/><w:bCs/>' : '');
      runs.write(italic ? '<w:i/><w:iCs/>' : '');
      runs.write(color.isEmpty ? '' : '<w:color w:val="$color"/>');
      runs.write(underline ? '<w:u w:val="single"/>' : '');
      runs.write('<w:sz w:val="$size"/><w:szCs w:val="$size"/>');
      runs.write('<w:rtl/><w:lang w:bidi="ar-IQ"/>');
      runs.write('</w:rPr><w:t xml:space="preserve">${_escape(line)}</w:t></w:r>');
    }
    return runs.toString();
  }

  static String _p(String text, {required int size, required String family,
      bool bold = false, bool italic = false, bool center = false,
      String color = '', int before = 0, int after = 60, int line = 240,
      int indent = 0, String shade = ''}) {
    final props = StringBuffer('<w:pPr><w:bidi/>');
    if (shade.isNotEmpty) props.write('<w:shd w:val="clear" w:color="auto" w:fill="$shade"/>');
    props.write('<w:spacing w:before="$before" w:after="$after" w:line="$line" w:lineRule="auto"/>');
    if (indent > 0) props.write('<w:ind w:right="$indent"/>');
    if (center) props.write('<w:jc w:val="center"/>');
    else props.write('<w:jc w:val="right"/>');
    props.write('</w:pPr>');
    return '<w:p>$props${_run(text, size: size, family: family, bold: bold, italic: italic, color: color)}</w:p>';
  }

  static String _table(List<List<String>> rows, int size, String family) {
    if (rows.isEmpty) return '';
    final columns = rows.map((r) => r.length).reduce((a, c) => a > c ? a : c);
    final width = (9000 / columns).floor();
    final b = StringBuffer()
      ..write('<w:tbl><w:tblPr><w:tblW w:type="dxa" w:w="${width * columns}"/><w:bidiVisual/>')
      ..write('<w:jc w:val="center"/><w:tblBorders>')
      ..write(<String>['top', 'left', 'bottom', 'right', 'insideH', 'insideV']
          .map((e) => '<w:$e w:val="single" w:sz="4" w:space="0" w:color="000000"/>')
          .join())
      ..write('</w:tblBorders></w:tblPr><w:tblGrid>');
    for (var c = 0; c < columns; c++) {
      b.write('<w:gridCol w:w="$width"/>');
    }
    b.write('</w:tblGrid>');
    for (var r = 0; r < rows.length; r++) {
      b.write('<w:tr>');
      for (var c = 0; c < columns; c++) {
        final text = c < rows[r].length ? rows[r][c] : '';
        b
          ..write('<w:tc><w:tcPr><w:tcW w:type="dxa" w:w="$width"/>')
          ..write(r == 0 ? '<w:shd w:val="clear" w:color="auto" w:fill="EEF3F8"/>' : '')
          ..write('</w:tcPr>')
          ..write(_p(text, size: size, family: family, bold: r == 0, center: true, after: 0))
          ..write('</w:tc>');
      }
      b.write('</w:tr>');
    }
    b.write('</w:tbl>');
    return b.toString();
  }

  static String _footer(String text, String family) =>
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      '${_p(text, size: 16, family: family, center: true, after: 0)}</w:ftr>';

  static String _fontTable(String family, EmbeddedDocxFonts faces) =>
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:fonts xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
      '<w:font w:name="$family"><w:charset w:val="00"/><w:family w:val="auto"/>'
      '${EmbeddedDocxFonts.fontTableElements}</w:font></w:fonts>';

  static const String _settings =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:settings xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      '<w:embedTrueTypeFonts/></w:settings>';

  static String get _contentTypes =>
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '${EmbeddedDocxFonts.contentType}'
      '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
      '<Override PartName="/word/fontTable.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.fontTable+xml"/>'
      '<Override PartName="/word/settings.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.settings+xml"/>'
      '<Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/>'
      '</Types>';

  static const String _rels =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
      '</Relationships>';

  static const String _documentRels =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rIdFooter" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer1.xml"/>'
      '<Relationship Id="rIdFont" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/fontTable" Target="fontTable.xml"/>'
      '<Relationship Id="rIdSettings" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/settings" Target="settings.xml"/>'
      '</Relationships>';
}
