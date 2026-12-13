/// Fills an official exam layout from the selected units, then completes any
/// short section from the supplied grade-scoped bank when necessary.
library;

import 'dart:math';

import '../models/exam.dart';

abstract final class ExamGenerator {
  /// Returns a copy of [layout] whose bank-driven parts are refilled.
  ///
  /// The number of items in every part of [layout] is preserved (the official
  /// paper prints six items when the student chooses five, eleven when the
  /// student chooses ten …). Picks are spread across units so that a single
  /// unit never dominates a question; grammar items are spread across grammar
  /// points instead. Parts whose source is [ExamSource.custom] stay as they are.
  static ExamPaper generate({
    required ExamPaper layout,
    required ExamBank bank,
    required List<int> units,
    Random? random,
    bool fullContent = false,
  }) {
    final rnd = random ?? Random();
    final used = <String>{};
    final questions = <ExamQuestion>[];
    for (final question in layout.questions) {
      final parts = <ExamPart>[];
      for (final part in question.parts) {
        parts.add(_fillPart(part, bank, units, rnd, used, fullContent: fullContent));
      }
      questions.add(question.copyWith(parts: parts));
    }
    return layout.copyWith(units: List<int>.of(units), questions: questions);
  }

  static ExamPart _fillPart(
    ExamPart part,
    ExamBank bank,
    List<int> units,
    Random rnd,
    Set<String> used, {
    required bool fullContent,
  }) {
    final count = part.items.isEmpty ? _defaultCount(part.source) : part.items.length;
    switch (part.source) {
      case ExamSource.custom:
        return part;
      case ExamSource.passage:
        final selectedPassages = bank.passagesFor(units: units);
        // Review-only units have no row in the supplied syllabus image. If
        // selected alone, fill from the approved syllabus pool, never from an
        // obsolete generic passage embedded in the template.
        final passages = selectedPassages.isEmpty
            ? bank.passagesFor()
            : selectedPassages;
        if (passages.isEmpty) return part;
        final passage = passages[rnd.nextInt(passages.length)];
        final questions = List<BankItem>.of(passage.questions)..shuffle(rnd);
        final take = min(count, questions.length);
        return part.copyWith(
          passageId: passage.id,
          passageTitle: passage.title,
          passage: passage.paragraphs,
          items: questions
              .take(take)
              .map((q) => q.toExamItem())
              .toList(growable: false),
        );
      case ExamSource.vocabulary:
        final picks = pickBalanced(
          bank.itemsFor(ExamSource.vocabulary, units: units),
          count,
          rnd,
          used,
          distinctBy: (item) => item.word.toLowerCase(),
        );
        if (picks.length < count) {
          final selectedWords = picks.map((item) => item.word.toLowerCase()).toSet();
          final remaining = bank
              .itemsFor(ExamSource.vocabulary)
              .where((item) => !selectedWords.contains(item.word.toLowerCase()))
              .toList(growable: false);
          picks.addAll(pickBalanced(
            remaining,
            count - picks.length,
            rnd,
            used,
            distinctBy: (item) => item.word.toLowerCase(),
          ));
        }
        if (picks.isEmpty) return part;
        final words = picks.map((p) => p.word).toList()..shuffle(rnd);
        return part.copyWith(
          wordBox: words,
          items: picks.map((p) => p.toExamItem()).toList(growable: false),
        );
      case ExamSource.textbook:
      case ExamSource.grammar:
      case ExamSource.spelling:
      case ExamSource.punctuation:
      case ExamSource.story:
        final selectedItems = bank.itemsFor(part.source, units: units);
        final picks = pickBalanced(selectedItems, count, rnd, used);
        if (picks.length < count) {
          // A single selected unit may not contain enough questions to fill
          // the official layout. Complete the paper from the active bank
          // (already filtered to the grade's focused scope, when applicable).
          picks.addAll(pickBalanced(
            bank.itemsFor(part.source),
            count - picks.length,
            rnd,
            used,
          ));
        }
        if (picks.isEmpty) return part;
        return part.copyWith(
          items: picks.map((p) => p.toExamItem()).toList(growable: false),
        );
      case ExamSource.writing:
        final sourceItems = bank.itemsFor(part.source);
        final eligible = fullContent
            ? sourceItems
            : sourceItems.where((item) => item.tag == 'examRequired').toList(growable: false);
        final selected = eligible
            .where((item) => units.isEmpty || item.unit == 0 || units.contains(item.unit))
            .toList(growable: false);
        var picks = pickBalanced(selected, count, rnd, used);
        if (picks.length < count && !fullContent) {
          // In focused mode, fill any shortfall only from the verified
          // syllabus topics, never from other writing activities.
          picks = <BankItem>[
            ...picks,
            ...pickBalanced(eligible, count - picks.length, rnd, used),
          ];
        }
        if (picks.isEmpty) return part;
        return part.copyWith(
          items: picks.map((p) => p.toExamItem()).toList(growable: false),
        );
    }
  }

  static int _defaultCount(ExamSource source) {
    switch (source) {
      case ExamSource.grammar:
        return 11;
      case ExamSource.vocabulary:
      case ExamSource.spelling:
        return 5;
      case ExamSource.punctuation:
        return 1;
      case ExamSource.writing:
        return 2;
      default:
        return 6;
    }
  }

  /// Picks up to [count] items round-robin across groups (units by default),
  /// skipping ids already in [used] and duplicates by [distinctBy].
  static List<BankItem> pickBalanced(
    List<BankItem> candidates,
    int count,
    Random rnd,
    Set<String> used, {
    String Function(BankItem item)? groupBy,
    String Function(BankItem item)? distinctBy,
  }) {
    final String Function(BankItem item) key =
        groupBy ?? ((BankItem item) => 'u${item.unit}');
    final groups = <String, List<BankItem>>{};
    for (final item in candidates) {
      if (used.contains(item.id)) continue;
      groups.putIfAbsent(key(item), () => <BankItem>[]).add(item);
    }
    for (final list in groups.values) {
      list.shuffle(rnd);
    }
    final order = groups.keys.toList()..shuffle(rnd);
    final picks = <BankItem>[];
    final seen = <String>{};
    var progressed = true;
    while (picks.length < count && progressed) {
      progressed = false;
      for (final group in order) {
        if (picks.length >= count) break;
        final list = groups[group]!;
        while (list.isNotEmpty) {
          final item = list.removeLast();
          final distinct = distinctBy?.call(item);
          if (distinct != null && !seen.add(distinct)) continue;
          picks.add(item);
          used.add(item.id);
          progressed = true;
          break;
        }
      }
    }
    return picks;
  }
}
