/// Filters the curriculum-backed study tools to the selected content scope.
library;

import '../models/curriculum.dart';
import '../models/exam.dart';
import '../models/plan.dart';

/// The study-content choice of the active grade.
///
/// * [full] — «كل المنهج»: the complete bundled content (all 8 units) plus
///   every supplied 2nd-grade reference, including the handout.
/// * [focused] — «المحتوى المخصص»: the verified study scope. For the 2nd
///   grade it is the six teaching units seen in the supplied sample paper
///   (1, 2, 3, 5, 6, 7) with all their records; for the 1st grade it is the
///   exam scope of the syllabus image (units 1, 2, 3, 5, 6, 7 and their
///   required passage, writing and story sessions).
/// * [handout] — «الملزمة» (2nd grade only): the supplied English booklet.
///   The structured curriculum tools expose no unit, template, bank item,
///   plan or lesson in this mode; only the booklet pages are read in
///   `Grade2ReferenceScreen`.
enum StudyMode {
  full('كل المنهج'),
  focused('المحتوى المخصص'),
  handout('الملزمة');

  const StudyMode(this.label);

  /// Arabic name of the mode as shown in the settings and notices.
  final String label;

  /// Modes a grade offers, in the order of the settings selector.
  static List<StudyMode> forGrade(int grade) => grade == 2
      ? const <StudyMode>[StudyMode.full, StudyMode.focused, StudyMode.handout]
      : const <StudyMode>[StudyMode.full, StudyMode.focused];

  /// Mode of a grade from the persisted [fullContent] / [grade2ContentMode]
  /// flags. A 1st-grade install never has the booklet mode; a 2nd-grade
  /// install understands the legacy `fullContent` flag.
  static StudyMode resolve({required int grade, required bool fullContent, required int grade2ContentMode}) {
    if (grade != 2) return fullContent ? StudyMode.full : StudyMode.focused;
    if (grade2ContentMode <= 0) return StudyMode.full;
    if (grade2ContentMode == 1) return StudyMode.focused;
    return StudyMode.handout;
  }
}

abstract final class StudyContentScope {
  /// The 1st-grade exam scope excludes its review units 4 and 8.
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

  /// The focused («المحتوى المخصص») unit set of a grade. The 2nd-grade set
  /// matches the teaching-unit metadata inferred from the one supplied
  /// second-attempt sample paper and excludes review units 4 and 8. It is a
  /// study focus, not a complete official syllabus: the sample does not provide
  /// a lesson-by-lesson scope, so every entry in a selected unit stays visible.
  /// The booklet mode («الملزمة») has no structured units; the full mode keeps
  /// every unit (see [includesUnit]).
  static Set<int> unitNumbersFor(int grade, {StudyMode mode = StudyMode.focused}) => switch (mode) {
        StudyMode.full => const <int>{},
        StudyMode.focused => grade == 2 ? _grade2UnitNumbers : unitNumbers,
        StudyMode.handout => const <int>{},
      };

  static const Set<int> _grade2UnitNumbers = <int>{1, 2, 3, 5, 6, 7};

  /// The stored 2nd-grade mode when the caller uses the older named
  /// parameters: `fullContent: false` alone means the focused scope.
  static StudyMode _resolve(int grade, bool fullContent, int? grade2ContentMode, StudyMode? mode) =>
      mode ??
      StudyMode.resolve(
        grade: grade,
        fullContent: fullContent,
        grade2ContentMode: grade2ContentMode ?? (fullContent ? 0 : 1),
      );

  static bool includesUnit(
    int unit, {
    required bool fullContent,
    int grade = 1,
    int? grade2ContentMode,
    StudyMode? mode,
  }) {
    final resolved = _resolve(grade, fullContent, grade2ContentMode, mode);
    if (resolved == StudyMode.full) return true;
    return unitNumbersFor(grade, mode: resolved).contains(unit);
  }

  static bool includesLesson(
    Unit unit,
    Lesson lesson, {
    required bool fullContent,
    int grade = 1,
    int? grade2ContentMode,
    StudyMode? mode,
  }) {
    final resolved = _resolve(grade, fullContent, grade2ContentMode, mode);
    if (resolved == StudyMode.full) return true;
    if (resolved == StudyMode.handout) return false;
    if (!unitNumbersFor(grade, mode: resolved).contains(unit.number)) return false;
    if (grade == 2) return true;
    return lesson.kind == LessonKind.story ||
        (lesson.kind == LessonKind.lesson &&
            (lessonNumbers[unit.number]?.contains(lesson.number) ?? false));
  }

  /// A copy of [unit] that keeps only the lessons of the selected scope.
  static Unit scopedUnit(
    Unit unit, {
    required bool fullContent,
    int grade = 1,
    int? grade2ContentMode,
    StudyMode? mode,
  }) {
    final resolved = _resolve(grade, fullContent, grade2ContentMode, mode);
    if (resolved == StudyMode.full) return unit;
    final lessons = resolved == StudyMode.handout
        ? const <Lesson>[]
        : unit.lessons
            .where((lesson) =>
                includesLesson(unit, lesson, fullContent: false, grade: grade, mode: resolved))
            .toList(growable: false);
    if (lessons.length == unit.lessons.length) return unit;
    return Unit(
      id: unit.id,
      number: unit.number,
      title: unit.title,
      isReview: unit.isReview,
      term: unit.term,
      sbPages: unit.sbPages,
      abPages: unit.abPages,
      lexicalAreas: unit.lexicalAreas,
      communicative: unit.communicative,
      skills: unit.skills,
      grammar: unit.grammar,
      pronunciation: unit.pronunciation,
      objectives: unit.objectives,
      overview: unit.overview,
      lessons: lessons,
    );
  }

  static List<Unit> units(
    Curriculum curriculum, {
    required bool fullContent,
    int grade = 1,
    int? grade2ContentMode,
    StudyMode? mode,
  }) {
    final resolved = _resolve(grade, fullContent, grade2ContentMode, mode);
    if (resolved == StudyMode.full) return curriculum.units.toList(growable: false);
    final scoped = unitNumbersFor(grade, mode: resolved);
    return <Unit>[
      for (final unit in curriculum.units)
        if (scoped.contains(unit.number))
          scopedUnit(unit, fullContent: false, grade: grade, mode: resolved),
    ];
  }

  /// Builds a study-tool view without mutating or discarding the full source
  /// content. In focused mode, vocabulary and grammar are limited to the
  /// selected syllabus units, and the explicitly curated story/writing banks
  /// remain limited to the verified items. In booklet mode the study tools
  /// expose no structured content.
  static Curriculum curriculum(
    Curriculum source, {
    required bool fullContent,
    int grade = 1,
    int? grade2ContentMode,
    StudyMode? mode,
  }) {
    final resolved = _resolve(grade, fullContent, grade2ContentMode, mode);
    if (resolved == StudyMode.full) return source;
    if (resolved == StudyMode.handout) {
      return Curriculum(
        title: source.title,
        subtitle: source.subtitle,
        edition: source.edition,
        units: const <Unit>[],
        glossary: const <GlossaryTerm>[],
        grammar: const <GrammarTopic>[],
      );
    }
    final scoped = unitNumbersFor(grade, mode: resolved);
    return Curriculum(
      title: source.title,
      subtitle: source.subtitle,
      edition: source.edition,
      units: units(source, fullContent: false, grade: grade, mode: resolved),
      glossary: source.glossary.where((term) => scoped.contains(term.unit)).toList(growable: false),
      grammar: source.grammar.where((topic) => scoped.contains(topic.unit)).toList(growable: false),
    );
  }

  static ExamBank examBank(
    ExamBank source, {
    required bool fullContent,
    int grade = 1,
    int? grade2ContentMode,
    StudyMode? mode,
  }) {
    final resolved = _resolve(grade, fullContent, grade2ContentMode, mode);
    if (resolved == StudyMode.full) return source;
    // No template, passage or item drives an exam or quiz in booklet mode.
    if (resolved == StudyMode.handout) return ExamBank.empty;
    final scoped = unitNumbersFor(grade, mode: resolved);
    return ExamBank(
      templates: source.templates,
      passages: source.passages
          .where((passage) => passage.units.isNotEmpty && passage.units.every(scoped.contains))
          .toList(growable: false),
      items: source.items.where((item) {
        if (item.unit != 0 && !scoped.contains(item.unit)) return false;
        if (item.source == ExamSource.writing) return item.tag == 'examRequired';
        return true;
      }).toList(growable: false),
    );
  }

  static PlanBook plans(
    PlanBook source,
    Curriculum curriculum, {
    required bool fullContent,
    int grade = 1,
    int? grade2ContentMode,
    StudyMode? mode,
  }) {
    final resolved = _resolve(grade, fullContent, grade2ContentMode, mode);
    if (resolved == StudyMode.full) return source;
    if (resolved == StudyMode.handout) {
      return PlanBook(
        daily: const <LessonPlan>[],
        annual: AnnualPlan(
          periodsPerWeek: source.annual.periodsPerWeek,
          source: source.annual.source,
        ),
      );
    }
    final scoped = unitNumbersFor(grade, mode: resolved);
    final allowedLessonIds = <String>{
      for (final unit in curriculum.units)
        for (final lesson in unit.lessons)
          if (includesLesson(unit, lesson, fullContent: false, grade: grade, mode: resolved)) lesson.id,
    };
    final daily = source.daily
        .where((plan) => allowedLessonIds.contains(plan.lessonId))
        .toList(growable: false);
    final terms = <int, List<AnnualUnit>>{};
    for (final term in const <int>[1, 2]) {
      final units = <AnnualUnit>[];
      for (final unit in source.annual.unitsInTerm(term)) {
        if (!scoped.contains(unit.number)) continue;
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
