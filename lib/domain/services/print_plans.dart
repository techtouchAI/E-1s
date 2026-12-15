/// Builds the printable documents of «ملخص للطالب» (questions with model
/// answers, or grammar summaries) and «حلول الكتاب (دليل المدرس)» for a unit.
library;

import '../models/curriculum.dart';
import '../models/exam.dart';
import '../models/print_document.dart';

/// Question patterns offered on the student-summary screen, in the order of
/// the official paper.
const List<ExamSource> printableSources = <ExamSource>[
  ExamSource.passage,
  ExamSource.textbook,
  ExamSource.grammar,
  ExamSource.vocabulary,
  ExamSource.spelling,
  ExamSource.punctuation,
  ExamSource.story,
  ExamSource.writing,
];

abstract final class PrintPlans {
  static String unitHeading(Unit unit) => 'الوحدة ${unit.number} — ${unit.title}';

  /// «أسئلة وأجوبة نموذجية»: the exam bank of every selected unit, grouped by
  /// question pattern in the paper's order.
  static PrintDocument studentQuestions({
    required Curriculum curriculum,
    required ExamBank bank,
    required List<int> units,
    Set<ExamSource> sources = const <ExamSource>{},
    String gradeLabel = 'الأول المتوسط',
  }) {
    final wanted = sources.isEmpty ? printableSources.toSet() : sources;
    final sections = <PrintSection>[];
    for (final unit in curriculum.units.where((u) => units.contains(u.number))) {
      final entries = <PrintEntry>[];
      for (final source in printableSources.where(wanted.contains)) {
        if (source == ExamSource.passage) {
          for (final passage in bank.passages.where((p) => p.units.contains(unit.number))) {
            entries
              ..add(PrintEntry.subtitle(passage.title.isEmpty ? 'Textbook passage' : passage.title,
                  note: source.label))
              ..addAll(passage.paragraphs.map(PrintEntry.paragraph))
              ..addAll(passage.questions.map((q) => PrintEntry.item(q.text, answer: q.answer)));
          }
          continue;
        }
        final items = bank.items.where((i) => i.source == source && i.unit == unit.number).toList();
        if (items.isEmpty) continue;
        entries
          ..add(PrintEntry.subtitle(_sourceTitle(source), note: source.label))
          ..addAll(items.map((i) => PrintEntry.item(i.text, answer: i.answer)));
      }
      if (entries.isNotEmpty) {
        sections.add(PrintSection(heading: unitHeading(unit), entries: entries));
      }
    }
    // Items that belong to every unit (unit 0), e.g. the spelling bank, are
    // printed only when at least one selected unit exists in [curriculum].
    final hasSelectedUnit = curriculum.units.any((u) => units.contains(u.number));
    final general = <PrintEntry>[];
    for (final source in printableSources.where(wanted.contains)) {
      final items = bank.items.where((i) => i.source == source && i.unit == 0).toList();
      if (items.isEmpty) continue;
      general
        ..add(PrintEntry.subtitle(_sourceTitle(source), note: source.label))
        ..addAll(items.map((i) => PrintEntry.item(i.text, answer: i.answer)));
    }
    if (general.isNotEmpty && hasSelectedUnit) {
      sections.add(PrintSection(heading: 'أسئلة عامة لكل الوحدات', entries: general));
    }
    return PrintDocument(
      title: 'أسئلة المراجعة — English for Iraq • $gradeLabel',
      subtitle: _unitsLine(units),
      sections: sections,
      footer: 'English for Iraq • $gradeLabel',
    );
  }

  /// «ملخص القواعد فقط»: every grammar topic of the selected units.
  static PrintDocument grammarSummary({
    required Curriculum curriculum,
    required List<int> units,
    String gradeLabel = 'الأول المتوسط',
  }) {
    final sections = <PrintSection>[];
    for (final unit in curriculum.units.where((u) => units.contains(u.number))) {
      final topics = curriculum.grammarFor(unit.number);
      if (topics.isEmpty) continue;
      final entries = <PrintEntry>[];
      for (final t in topics) {
        entries.add(PrintEntry.subtitle(t.title, note: t.arabicTitle));
        if (t.explanation.isNotEmpty) entries.add(PrintEntry.arabic(t.explanation));
        entries.addAll(t.rules.map((r) => PrintEntry.paragraph('• $r')));
        if (t.table.length > 1) entries.add(PrintEntry.table(t.table));
        if (t.examples.isNotEmpty) {
          entries.addAll(t.examples.map((e) => PrintEntry.paragraph('e.g. $e')));
        }
        entries.addAll(t.tips.map((tip) => PrintEntry.arabic('◂ $tip')));
      }
      sections.add(PrintSection(heading: unitHeading(unit), entries: entries));
    }
    return PrintDocument(
      title: 'ملخص القواعد — English for Iraq • $gradeLabel',
      subtitle: _unitsLine(units),
      sections: sections,
      footer: 'English for Iraq • $gradeLabel',
    );
  }

  /// «حلول الكتاب (دليل المدرس)»: every exercise of the unit that has
  /// answers, lesson by lesson with its book reference.
  static PrintDocument unitSolutions(Unit unit, {String gradeLabel = 'الأول المتوسط'}) {
    final sections = <PrintSection>[];
    for (final lesson in unit.lessons) {
      final entries = <PrintEntry>[];
      for (final section in lesson.sections.where((s) => s.answers.isNotEmpty)) {
        entries.add(PrintEntry.subtitle(section.title, note: section.ref));
        if (section.items.length == section.answers.length) {
          for (var i = 0; i < section.items.length; i++) {
            entries.add(PrintEntry.item(section.items[i], answer: section.answers[i]));
          }
        } else {
          if (section.items.isNotEmpty) {
            entries.add(PrintEntry.paragraph(section.items.join('   •   ')));
          }
          entries.addAll(section.answers.map((a) => PrintEntry.item(a)));
        }
      }
      if (entries.isNotEmpty) {
        sections.add(PrintSection(
          heading: lesson.displayTitle,
          subheading: lesson.pagesLabel,
          entries: entries,
        ));
      }
    }
    return PrintDocument(
      title: gradeLabel == 'الثاني المتوسط'
          ? 'محتوى الكتاب — ${unitHeading(unit)}'
          : 'حلول الكتاب (دليل المدرس) — ${unitHeading(unit)}',
      subtitle: gradeLabel == 'الثاني المتوسط'
          ? 'محتوى من كتاب الطالب وكتاب النشاط'
          : 'الأجوبة من دليل المدرس وكتاب الطالب وكتاب النشاط',
      sections: sections,
      footer: 'English for Iraq • $gradeLabel',
    );
  }

  /// Review questions shown on the unit screen («أسئلة المراجعة والاختبار
  /// الذاتي»): textbook, grammar, vocabulary, required reading and story items
  /// of [unit], read from a bank that is already filtered to the study scope.
  /// In «الملزمة» the bank is empty, so the result is empty.
  static List<BankItem> reviewQuestions(ExamBank bank, int unit) => <BankItem>[
        ...bank.items.where((i) =>
            i.unit == unit &&
            (i.source == ExamSource.textbook ||
                i.source == ExamSource.grammar ||
                i.source == ExamSource.vocabulary ||
                i.source == ExamSource.story)),
        ...bank.passages
            .where((passage) => passage.units.contains(unit))
            .expand((passage) => passage.questions),
      ];

  static String _unitsLine(List<int> units) {
    final sorted = List<int>.of(units)..sort();
    return sorted.isEmpty ? '' : 'الوحدات: ${sorted.join('، ')}';
  }

  static String _sourceTitle(ExamSource source) {
    switch (source) {
      case ExamSource.textbook:
        return 'Answer these questions from your textbook.';
      case ExamSource.grammar:
        return 'Grammar: do as required.';
      case ExamSource.vocabulary:
        return 'Vocabulary: complete with the correct word.';
      case ExamSource.spelling:
        return 'Spelling: write the missing word.';
      case ExamSource.punctuation:
        return 'Punctuation: rewrite using capital letters and punctuation marks.';
      case ExamSource.story:
        return 'Story time: answer the questions.';
      case ExamSource.writing:
        return 'Writing: write a paragraph.';
      case ExamSource.passage:
        return 'Required textbook passage';
      case ExamSource.custom:
        return '';
    }
  }
}
