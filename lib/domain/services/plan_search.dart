/// Searches the annual teaching plan and the daily plans of one study scope.
library;

import '../models/plan.dart';
import 'search_engine.dart';

enum PlanSearchKind {
  unit('وحدة'),
  lesson('درس'),
  plan('خطة');

  const PlanSearchKind(this.label);

  final String label;
}

class PlanSearchHit {
  const PlanSearchHit({
    required this.kind,
    required this.title,
    required this.snippet,
    required this.badge,
    required this.unit,
    this.lessonId = '',
    this.field = '',
  });

  final PlanSearchKind kind;
  final String title;
  final String snippet;
  final String badge;
  final int unit;

  /// Lesson of the daily plan (`u1l8`), or of the annual row; empty for units.
  final String lessonId;

  /// Arabic name of the matched daily-plan section (e.g. «الأهداف»); empty for
  /// units and annual lesson rows.
  final String field;
}

/// Matches the same forgiving way as [CurriculumSearchEngine]: normalised
/// text and every query token present in the candidate.
class PlanSearchEngine {
  PlanSearchEngine({required AnnualPlan annual, required List<LessonPlan> daily})
      : _annual = annual,
        _daily = daily;

  final AnnualPlan _annual;
  final List<LessonPlan> _daily;

  /// Daily-plan sections in match order, with their Arabic names.
  static List<(String, String)> _fields(LessonPlan plan) => <(String, String)>[
        ('العنوان', plan.title),
        ('الأهداف', plan.objectives.join('\n')),
        ('المفردات', plan.vocabulary.join(', ')),
        ('التراكيب', plan.structures.join(' • ')),
        ('الخطوات', plan.steps.map((step) => '${step.title}: ${step.text}').join('\n')),
        ('التقويم', plan.assessment),
        ('الواجب', plan.homework),
        ('ملاحظات', plan.notes),
        ('الوسائل', plan.aids.join('; ')),
      ];

  List<PlanSearchHit> search(String rawQuery, {PlanSearchKind? kind, int limit = 80}) {
    final query = normalizeForSearch(rawQuery);
    if (query.isEmpty) return const <PlanSearchHit>[];
    final tokens = query.split(' ');
    bool matches(String candidate) {
      final norm = normalizeForSearch(candidate);
      return tokens.every(norm.contains);
    }

    bool want(PlanSearchKind k) => kind == null || kind == k;
    final hits = <PlanSearchHit>[];
    void add(PlanSearchHit hit) {
      if (hits.length < limit) hits.add(hit);
    }

    for (final AnnualUnit unit in _annual.units) {
      if (want(PlanSearchKind.unit) &&
          matches('الوحدة ${unit.number} ${unit.displayTitle}')) {
        add(PlanSearchHit(
          kind: PlanSearchKind.unit,
          title: unit.displayTitle,
          snippet: '${unit.lessons.length} lessons · ${unit.periods} periods',
          badge: 'الفصل ${unit.term == 1 ? 'الأول' : 'الثاني'}',
          unit: unit.number,
        ));
      }
      if (!want(PlanSearchKind.lesson)) continue;
      for (final AnnualLesson lesson in unit.lessons) {
        if (lesson.lessonId.isEmpty) continue;
        final area = lesson.topicArea.label;
        if (!matches('${lesson.title} ${lesson.language} $area ${lesson.notes}')) continue;
        add(PlanSearchHit(
          kind: PlanSearchKind.lesson,
          title: lesson.title,
          snippet: CurriculumSearchEngine.snippet(
            lesson.language.trim().isNotEmpty ? lesson.language : lesson.pagesLabel,
          ),
          badge: 'Unit ${unit.number} • ${lesson.label.isEmpty ? '—' : lesson.label} • $area',
          unit: unit.number,
          lessonId: lesson.lessonId,
        ));
      }
    }
    if (want(PlanSearchKind.plan)) {
      for (final LessonPlan plan in _daily) {
        for (final (String label, String text) in _fields(plan)) {
          if (text.trim().isEmpty || !matches(text)) continue;
          add(PlanSearchHit(
            kind: PlanSearchKind.plan,
            title: plan.title,
            snippet: CurriculumSearchEngine.snippet(text),
            badge: 'الوحدة ${plan.unit} • $label',
            unit: plan.unit,
            lessonId: plan.lessonId,
            field: label,
          ));
          break;
        }
      }
    }
    return hits;
  }
}
