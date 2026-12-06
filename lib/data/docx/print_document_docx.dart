/// Word (.docx) rendering of a [PrintDocument]: Arabic headings right-to-left,
/// English items left-to-right, model answers in blue italics.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../../domain/models/print_document.dart';
import 'exam_docx_builder.dart';
import 'stored_zip_writer.dart';

abstract final class PrintDocumentDocx {
  static const String _latin = 'Times New Roman';
  static const String _arabicFont = 'Arial';
  static final RegExp _arabic = RegExp('[\u0600-\u06FF]');

  static Uint8List build(PrintDocument doc, PrintOptions options) {
    return buildStoredZip(<String, List<int>>{
      '[Content_Types].xml': utf8.encode(_contentTypes),
      '_rels/.rels': utf8.encode(_rels),
      'word/document.xml': utf8.encode(documentXml(doc, options)),
      'word/_rels/document.xml.rels': utf8.encode(_documentRels),
      'word/footer1.xml': utf8.encode(_footer(doc.footer)),
    });
  }

  static String documentXml(PrintDocument doc, PrintOptions o) {
    final body = (o.bodySizePt * 2).round();
    final title = (o.titleSizePt * 2).round();
    final after = o.compact ? 20 : 80;
    final line = o.compact ? 240 : 276;
    final b = StringBuffer()
      ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..write('<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
          'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><w:body>')
      ..write(_p(doc.title, size: title + 4, bold: true, center: true, after: 60, line: line));
    if (doc.subtitle.isNotEmpty) {
      b.write(_p(doc.subtitle, size: body, center: true, after: 160, line: line));
    }
    for (final section in doc.sections) {
      b.write(_p(section.heading,
          size: title, bold: true, before: 200, after: 60, line: line, shade: 'DCE8F4'));
      if (section.subheading.isNotEmpty) {
        b.write(_p(section.subheading, size: body - 2, after: after, line: line));
      }
      var number = 0;
      for (final e in section.entries) {
        switch (e.kind) {
          case PrintEntryKind.subtitle:
            number = 0;
            final text = e.note.isEmpty ? e.text : '${e.text}   (${e.note})';
            b.write(_p(text, size: body, bold: true, before: 120, after: after, line: line));
          case PrintEntryKind.item:
            number++;
            b.write(_p('$number.  ${e.text}', size: body, after: o.showAnswers && e.answer.isNotEmpty ? 0 : after,
                line: line, indent: 240));
            if (o.showAnswers && e.answer.isNotEmpty) {
              b.write(_p('Answer: ${e.answer}',
                  size: body, italic: true, color: '1F4E79', after: after, line: line, indent: 600));
            }
          case PrintEntryKind.paragraph:
            b.write(_p(e.text, size: body, after: after, line: line, indent: 240));
          case PrintEntryKind.arabic:
            b.write(_p(e.text, size: body, after: after, line: line));
          case PrintEntryKind.table:
            b.write(_table(e.rows, body));
            b.write(_p('', size: body, after: after, line: line));
        }
      }
    }
    final margin = (o.marginPt * 20).round();
    b
      ..write('<w:sectPr><w:footerReference w:type="default" r:id="rIdFooter"/>')
      ..write('<w:pgSz w:w="11906" w:h="16838"/>')
      ..write('<w:pgMar w:top="$margin" w:right="$margin" w:bottom="$margin" w:left="$margin" '
          'w:header="400" w:footer="400" w:gutter="0"/></w:sectPr></w:body></w:document>');
    return b.toString();
  }

  static String _runs(String text, {required int size, bool bold = false, bool italic = false, String color = ''}) {
    final b = StringBuffer();
    final lines = text.split('\n');
    final pattern = RegExp('([\u0600-\u06FF][\u0600-\u06FF\\s\\d،؛؟:.()\\-–◂]*)|([^\u0600-\u06FF]+)');
    for (var li = 0; li < lines.length; li++) {
      if (li > 0) b.write('<w:r><w:br/></w:r>');
      for (final m in pattern.allMatches(lines[li])) {
        final piece = m.group(0)!;
        final rtl = _arabic.hasMatch(piece);
        final font = rtl ? _arabicFont : _latin;
        b
          ..write('<w:r><w:rPr><w:rFonts w:ascii="$font" w:hAnsi="$font" w:cs="$_arabicFont"/>')
          ..write(bold ? '<w:b/><w:bCs/>' : '')
          ..write(italic ? '<w:i/><w:iCs/>' : '')
          ..write(color.isEmpty ? '' : '<w:color w:val="$color"/>')
          ..write('<w:sz w:val="$size"/><w:szCs w:val="$size"/>')
          ..write(rtl ? '<w:rtl/>' : '')
          ..write('</w:rPr><w:t xml:space="preserve">${ExamDocxBuilder.xmlEscape(piece)}</w:t></w:r>');
      }
    }
    return b.toString();
  }

  static String _p(
    String text, {
    required int size,
    bool bold = false,
    bool italic = false,
    bool center = false,
    String color = '',
    int before = 0,
    int after = 60,
    int line = 240,
    int indent = 0,
    String shade = '',
  }) {
    final rtl = _arabic.hasMatch(text) && !RegExp(r'^[A-Za-z0-9]').hasMatch(text.trim());
    final props = StringBuffer('<w:pPr>');
    if (shade.isNotEmpty) props.write('<w:shd w:val="clear" w:color="auto" w:fill="$shade"/>');
    props.write('<w:spacing w:before="$before" w:after="$after" w:line="$line" w:lineRule="auto"/>');
    if (indent > 0) props.write(rtl ? '<w:ind w:right="$indent"/>' : '<w:ind w:left="$indent"/>');
    if (rtl) props.write('<w:bidi/>');
    if (center) props.write('<w:jc w:val="center"/>');
    props.write('</w:pPr>');
    return '<w:p>$props${_runs(text, size: size, bold: bold, italic: italic, color: color)}</w:p>';
  }

  static String _table(List<List<String>> rows, int size) {
    if (rows.isEmpty) return '';
    final columns = rows.map((r) => r.length).reduce((a, c) => a > c ? a : c);
    final width = (9000 / columns).floor();
    final b = StringBuffer()
      ..write('<w:tbl><w:tblPr><w:tblW w:type="dxa" w:w="${width * columns}"/><w:jc w:val="center"/><w:tblBorders>')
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
          ..write(_p(text, size: size, bold: r == 0, center: true, after: 0))
          ..write('</w:tc>');
      }
      b.write('</w:tr>');
    }
    b.write('</w:tbl>');
    return b.toString();
  }

  static String _footer(String text) =>
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      '${_p(text, size: 16, center: true, after: 0)}</w:ftr>';

  static const String _contentTypes = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
      '<Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/>'
      '</Types>';

  static const String _rels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
      '</Relationships>';

  static const String _documentRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rIdFooter" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer1.xml"/>'
      '</Relationships>';
}
