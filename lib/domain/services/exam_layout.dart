/// One ordered list of printable blocks shared by the live preview and the
/// Word exporter, so both always show the same paper.
library;

import '../models/exam.dart';

enum LayoutBlockKind {
  /// Underlined section heading above a question (`Required textbook passage`).
  heading,

  /// Full-width question title on its own line, with its mark on the following line.
  titleRow,

  /// A passage line (regular weight).
  passage,

  /// Bold instruction such as `(Choose 5)`.
  instruction,

  /// Centred bold word box `( sun – huge – … )`.
  wordBox,

  /// Numbered item `1.  …`.
  item,

  /// Bold unnumbered line (punctuation sentences).
  plainBold,

  /// Model answer under an item (answer-key export only).
  answer,

  /// Horizontal rule between questions.
  separator,

  /// `Good Luck`.
  closing,
}

class LayoutBlock {
  const LayoutBlock(this.kind, this.text, {this.right = '', this.underline = false});

  final LayoutBlockKind kind;
  final String text;

  /// Right-aligned degree displayed on the line after the title.
  final String right;
  final bool underline;
}

abstract final class ExamLayout {
  static const String wordBoxSeparator = ' – ';

  static String itemNumber(int index) {
    final n = index + 1;
    // `1.  text` (two spaces) and `10. text` as in the reference paper.
    return n < 10 ? '$n.  ' : '$n. ';
  }

  static String titleText(int number, ExamQuestion q) {
    if (q.parts.length > 1 && q.parts.first.label.isNotEmpty) {
      return 'Q$number / ${q.parts.first.label} / ${q.title}';
    }
    return 'Q$number/ ${q.title}';
  }

  static String wordBoxText(List<String> words) =>
      '( ${words.where((w) => w.trim().isNotEmpty).join(wordBoxSeparator)} )';

  static List<LayoutBlock> blocks(ExamPaper paper, {bool withAnswers = false}) {
    final out = <LayoutBlock>[];
    for (var qi = 0; qi < paper.questions.length; qi++) {
      final q = paper.questions[qi];
      if (q.heading.trim().isNotEmpty) {
        out.add(LayoutBlock(LayoutBlockKind.heading, q.heading.trim(), underline: true));
      }
      out.add(LayoutBlock(
        LayoutBlockKind.titleRow,
        titleText(qi + 1, q),
        right: q.showDegree ? q.titleDegreeLabel : '',
        underline: q.underlineTitle,
      ));
      for (var pi = 0; pi < q.parts.length; pi++) {
        final part = q.parts[pi];
        if (pi > 0) {
          final label = part.label.isEmpty ? '' : '${part.label}/ ';
          out.add(LayoutBlock(
            LayoutBlockKind.titleRow,
            '$label${part.instruction}'.trim(),
            right: q.showDegree && part.degree > 0 ? '(${part.degree}M)' : '',
          ));
        }
        for (final line in part.passage) {
          if (line.trim().isEmpty) continue;
          out.add(LayoutBlock(LayoutBlockKind.passage, line.trim()));
        }
        if (pi == 0 && part.instruction.trim().isNotEmpty) {
          out.add(LayoutBlock(LayoutBlockKind.instruction, part.instruction.trim()));
        }
        if (part.wordBox.any((w) => w.trim().isNotEmpty)) {
          out.add(LayoutBlock(LayoutBlockKind.wordBox, wordBoxText(part.wordBox)));
        }
        final items = part.items.where((i) => i.text.trim().isNotEmpty).toList();
        for (var ii = 0; ii < items.length; ii++) {
          final item = items[ii];
          if (part.itemStyle == ItemStyle.plainBold) {
            out.add(LayoutBlock(LayoutBlockKind.plainBold, item.text.trim()));
          } else {
            out.add(LayoutBlock(LayoutBlockKind.item, '${itemNumber(ii)}${item.text.trim()}'));
          }
          if (withAnswers && item.answer.trim().isNotEmpty) {
            out.add(LayoutBlock(LayoutBlockKind.answer, item.answer.trim()));
          }
        }
      }
      if (qi < paper.questions.length - 1) {
        out.add(const LayoutBlock(LayoutBlockKind.separator, ''));
      }
    }
    if (paper.header.closingLine.trim().isNotEmpty) {
      out.add(LayoutBlock(LayoutBlockKind.closing, paper.header.closingLine.trim()));
    }
    return out;
  }

  /// The same blocks as [blocks], grouped per question: a heading, its title,
  /// every part, its items and the closing rule travel together.
  ///
  /// Paginated renderers use these groups to keep a question whole: when a
  /// group does not fit in the space left at the bottom of a page, the whole
  /// group moves to the next page instead of being cut in two.
  static List<List<LayoutBlock>> groupedBlocks(ExamPaper paper, {bool withAnswers = false}) {
    final out = <List<LayoutBlock>>[];
    var current = <LayoutBlock>[];
    for (final block in blocks(paper, withAnswers: withAnswers)) {
      if (block.kind == LayoutBlockKind.closing) {
        if (current.isNotEmpty) out.add(current);
        current = <LayoutBlock>[];
        out.add(<LayoutBlock>[block]);
        continue;
      }
      current.add(block);
      if (block.kind == LayoutBlockKind.separator) {
        out.add(current);
        current = <LayoutBlock>[];
      }
    }
    if (current.isNotEmpty) out.add(current);
    return out;
  }

  /// Splits `_word_` markup into (text, underlined) runs.
  static List<(String, bool)> underlineRuns(String text) {
    final runs = <(String, bool)>[];
    final pattern = RegExp(r'_([^_\n]+)_');
    var last = 0;
    for (final m in pattern.allMatches(text)) {
      if (m.start > last) runs.add((text.substring(last, m.start), false));
      runs.add((m.group(1)!, true));
      last = m.end;
    }
    if (last < text.length) runs.add((text.substring(last), false));
    return runs;
  }
}
