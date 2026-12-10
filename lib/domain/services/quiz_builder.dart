import 'dart:math';

import '../models/curriculum.dart';
import '../models/exam.dart';

enum QuizKind {
  meaning('معنى الكلمة'),
  english('الكلمة الإنكليزية'),
  vocabulary('أكمل الفراغ'),
  grammar('القواعد'),
  reading('قطع الكتاب'),
  story('القصص المطلوبة');

  const QuizKind(this.label);

  final String label;
}

class QuizQuestion {
  const QuizQuestion({
    required this.kind,
    required this.prompt,
    required this.options,
    required this.correct,
    required this.unit,
    this.explanation = '',
  });

  final QuizKind kind;
  final String prompt;
  final List<String> options;
  final int correct;
  final int unit;
  final String explanation;

  /// Whether the prompt is English (rendered LTR).
  bool get englishPrompt => kind != QuizKind.english;
}

abstract final class QuizBuilder {
  static final RegExp _choice = RegExp(r'\(\s*([^()]+?)\s+-\s+([^()]+?)\s*\)');

  static List<QuizQuestion> build({
    required Curriculum curriculum,
    required ExamBank bank,
    required List<int> units,
    int count = 10,
    Set<QuizKind> kinds = const <QuizKind>{
      QuizKind.meaning,
      QuizKind.english,
      QuizKind.vocabulary,
      QuizKind.grammar,
      QuizKind.reading,
      QuizKind.story,
    },
    Random? random,
  }) {
    final rnd = random ?? Random();
    bool inUnits(int unit) => units.isEmpty || unit == 0 || units.contains(unit);
    final words = curriculum.glossary
        .where((t) => t.testable && t.arabic.isNotEmpty && inUnits(t.unit))
        .toList()
      ..shuffle(rnd);
    final allWords = curriculum.glossary.where((t) => t.arabic.isNotEmpty).toList();
    final pools = <QuizKind, List<QuizQuestion>>{
      for (final kind in kinds) kind: <QuizQuestion>[],
    };

    List<String> distractors(String correct, Iterable<String> pool) {
      final options = pool.where((o) => o != correct).toSet().toList()..shuffle(rnd);
      return options.take(3).toList();
    }

    QuizQuestion? make(QuizKind kind, String prompt, String answer,
        Iterable<String> pool, int unit, String explanation) {
      final wrong = distractors(answer, pool);
      if (wrong.length < 2) return null;
      final options = <String>[answer, ...wrong]..shuffle(rnd);
      return QuizQuestion(
        kind: kind,
        prompt: prompt,
        options: options,
        correct: options.indexOf(answer),
        unit: unit,
        explanation: explanation,
      );
    }

    if (kinds.contains(QuizKind.meaning)) {
      for (final term in words.take(count * 2)) {
        final sameUnit = allWords.where((t) => t.unit == term.unit).map((t) => t.arabic);
        final q = make(
          QuizKind.meaning,
          term.word,
          term.arabic,
          sameUnit.length >= 4 ? sameUnit : allWords.map((t) => t.arabic),
          term.unit,
          '${term.word} = ${term.arabic}',
        );
        if (q != null) pools[QuizKind.meaning]!.add(q);
      }
    }
    if (kinds.contains(QuizKind.english)) {
      for (final term in words.reversed.take(count * 2)) {
        final sameUnit = allWords.where((t) => t.unit == term.unit).map((t) => t.word);
        final q = make(
          QuizKind.english,
          term.arabic,
          term.word,
          sameUnit.length >= 4 ? sameUnit : allWords.map((t) => t.word),
          term.unit,
          '${term.arabic} = ${term.word}',
        );
        if (q != null) pools[QuizKind.english]!.add(q);
      }
    }
    if (kinds.contains(QuizKind.vocabulary)) {
      final vocab = bank.itemsFor(ExamSource.vocabulary, units: units).toList()..shuffle(rnd);
      final pool = bank.itemsFor(ExamSource.vocabulary).map((i) => i.word).where((w) => w.isNotEmpty);
      for (final item in vocab.take(count * 2)) {
        if (item.word.isEmpty) continue;
        final q = make(QuizKind.vocabulary, item.text, item.word, pool, item.unit,
            item.answer.isEmpty ? item.word : item.answer);
        if (q != null) pools[QuizKind.vocabulary]!.add(q);
      }
    }
    if (kinds.contains(QuizKind.grammar)) {
      final grammar = bank.itemsFor(ExamSource.grammar, units: units).toList()..shuffle(rnd);
      for (final item in grammar) {
        final match = _choice.firstMatch(item.text);
        if (match == null) continue;
        final a = match.group(1)!.trim();
        final b = match.group(2)!.trim();
        final answer = item.answer.trim();
        if (answer != a && answer != b) continue;
        final prompt = item.text.replaceFirst(_choice, '').trim();
        final options = <String>[a, b]..shuffle(rnd);
        pools[QuizKind.grammar]!.add(QuizQuestion(
          kind: QuizKind.grammar,
          prompt: prompt,
          options: options,
          correct: options.indexOf(answer),
          unit: item.unit,
          explanation: item.tag,
        ));
        if (pools[QuizKind.grammar]!.length >= count) break;
      }
    }

    if (kinds.contains(QuizKind.reading)) {
      final passages = bank.passagesFor(units: units);
      final questions = passages.expand((passage) => passage.questions).toList()
        ..shuffle(rnd);
      final answers = questions.map((question) => question.answer);
      for (final question in questions.take(count * 2)) {
        final q = make(QuizKind.reading, question.text, question.answer, answers,
            question.unit, question.answer);
        if (q != null) pools[QuizKind.reading]!.add(q);
      }
    }
    if (kinds.contains(QuizKind.story)) {
      final stories = bank.itemsFor(ExamSource.story, units: units).toList()
        ..shuffle(rnd);
      for (final item in stories.take(count * 2)) {
        final sameStory = stories
            .where((candidate) => candidate.unit == item.unit)
            .map((candidate) => candidate.answer);
        final q = make(QuizKind.story, item.text, item.answer, sameStory,
            item.unit, item.answer);
        if (q != null) pools[QuizKind.story]!.add(q);
      }
    }

    // Interleave the kinds so a quiz feels varied.
    final result = <QuizQuestion>[];
    final active = pools.values.where((p) => p.isNotEmpty).toList();
    var index = 0;
    while (result.length < count && active.any((p) => index < p.length)) {
      for (final pool in active) {
        if (index < pool.length && result.length < count) result.add(pool[index]);
      }
      index++;
    }
    result.shuffle(rnd);
    return result;
  }
}
