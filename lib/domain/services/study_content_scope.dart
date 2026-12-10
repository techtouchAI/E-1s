/// Filters the curriculum-backed study tools to the verified syllabus scope.
library;

import '../models/curriculum.dart';
import '../models/exam.dart';
import '../models/plan.dart';

abstract final class StudyContentScope {
  /// The scope image specifies relevant passage, writing and story lessons in
  /// these six units; Units 4 and 8 are review-only and are not listed.
  static const Set<int> unitNumbers = <int>{1, 2, 3, 5, 6, 7};

  /// Lessons with explicitly required passage or writing assignments, keyed
  /// by unit. Story-time lessons are included separately by their lesson kind.
  static const Map<int, Set<int>> lessonNumbers = <int, Set<int>>{
    1: <int>{8},
    2: <int>{6, 8},
    3: <int>{6, 8},
    5: <int>{2, 5, 6},
    6: <int>{1, 2},
    7: <int>{4, 8},
  };

  static bool includesUnit(int unit, {required bool fullContent}) =>
      fullContent || unitNumbers.contains(unit);

  static bool includesLesson(Unit unit, Lesson lesson, {required bool fullContent}) {
    if (fullContent) return true;
    if (!unitNumbers.contains(unit.number)) return false;
    return lesson.kind == LessonKind.story ||
        (lesson.kind == LessonKind.lesson &&
            (lessonNumbers[unit.number]?.contains(lesson.number) ?? false));
  }

  static List<Unit> units(Curriculum curriculum, {required bool fullContent}) =>
      curriculum.units
          .where((unit) => includesUnit(unit.number, fullContent: fullContent))
          .toList(growable: false);

  /// Builds a study-tool view without mutating or discarding the full source
  /// content. In focused mode, vocabulary and grammar are limited to the
  /// selected syllabus units, and the explicitly curated story/writing banks
  /// remain limited to the verified items.
  static Curriculum curriculum(Curriculum source, {required bool fullContent}) {
    if (fullContent) return source;
    return Curriculum(
      title: source.title,
      subtitle: source.subtitle,
      edition: source.edition,
      units: units(source, fullContent: false),
      glossary: source.glossary.where((term) => unitNumbers.contains(term.unit)).toList(growable: false),
      grammar: source.grammar.where((topic) => unitNumbers.contains(topic.unit)).toList(growable: false),
    );
  }

  static ExamBank examBank(ExamBank source, {required bool fullContent}) {
    if (fullContent) return source;
    return ExamBank(
      templates: source.templates,
      passages: source.passages
          .where((passage) => passage.units.isNotEmpty && passage.units.every(unitNumbers.contains))
          .toList(growable: false),
      items: source.items.where((item) {
        if (item.unit != 0 && !unitNumbers.contains(item.unit)) return false;
        if (item.source == ExamSource.writing) return item.tag == 'examRequired';
        return true;
      }).toList(growable: false),
    );
  }

  static PlanBook plans(
    PlanBook source,
    Curriculum curriculum, {
    required bool fullContent,
  }) {
    if (fullContent) return source;
    final allowedLessonIds = <String>{
      for (final unit in curriculum.units)
        for (final lesson in unit.lessons)
          if (includesLesson(unit, lesson, fullContent: false)) lesson.id,
    };
    final daily = source.daily
        .where((plan) => allowedLessonIds.contains(plan.lessonId))
        .toList(growable: false);
    final terms = <int, List<AnnualUnit>>{};
    for (final term in const <int>[1, 2]) {
      final units = <AnnualUnit>[];
      for (final unit in source.annual.unitsInTerm(term)) {
        if (!unitNumbers.contains(unit.number)) continue;
        final lessons = unit.lessons
            .where((lesson) => allowedLessonIds.contains(lesson.lessonId))
            .toList(growable: false);
        if (lessons.isEmpty) continue;
        units.add(AnnualUnit(
          id: unit.id,
          number: unit.number,
          title: unit.title,
          term: unit.term,
          lessons: lessons,
          isReview: unit.isReview,
          sbPages: unit.sbPages,
          abPages: unit.abPages,
        ));
      }
      terms[term] = units;
    }
    return PlanBook(
      daily: daily,
      annual: AnnualPlan(
        terms: terms,
        periodsPerWeek: source.annual.periodsPerWeek,
        notes: source.annual.notes,
        source: source.annual.source,
      ),
    );
  }
}
