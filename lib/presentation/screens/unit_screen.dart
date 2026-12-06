import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/section_header.dart';
import '../../domain/models/curriculum.dart';
import '../state/app_state.dart';
import '../widgets/english_text.dart';
import 'glossary_screen.dart';
import 'grammar_screen.dart';
import 'lesson_screen.dart';

class UnitCard extends StatelessWidget {
  const UnitCard({super.key, required this.unit});

  final Unit unit;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final accent = AppColors.unitAccent(unit.number, theme.brightness);
    final progress = state.unitProgress(unit);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        onTap: () => UnitScreen.open(context, unit.number),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Text('${unit.number}',
                    style: theme.textTheme.headlineMedium?.copyWith(color: accent)),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    EnglishText(unit.displayTitle,
                        style: theme.textTheme.titleMedium, textAlign: TextAlign.right),
                    Text(
                      <String>[
                        if (unit.isReview) 'وحدة مراجعة',
                        '${unit.lessons.length} محطة',
                        if (unit.sbPages.isNotEmpty) 'SB ${unit.sbPages}',
                      ].join(' • '),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 5,
                        color: accent,
                        backgroundColor: theme.colorScheme.outlineVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.chevron_left),
            ],
          ),
        ),
      ),
    );
  }
}

class UnitScreen extends StatelessWidget {
  const UnitScreen({super.key, required this.unitNumber});

  final int unitNumber;

  static Future<void> open(BuildContext context, int unit) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => UnitScreen(unitNumber: unit)),
      );

  static const Map<String, String> _objectiveLabels = <String, String>{
    'listening': 'الاستماع',
    'speaking': 'التحدث',
    'reading': 'القراءة',
    'writing': 'الكتابة',
    'mixed': 'مهارات مدمجة',
  };

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final unit = state.curriculum.unit(unitNumber);
    if (unit == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('الوحدة غير موجودة')));
    }
    final grammar = state.curriculum.grammarFor(unit.number);
    final words = state.curriculum.glossaryFor(unit.number);

    Widget chips(String title, List<String> values) => values.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    for (final v in values)
                      Chip(
                        label: EnglishText(v, style: theme.textTheme.bodySmall),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              ],
            ),
          );

    return Scaffold(
      appBar: AppBar(title: Text('الوحدة ${unit.number}')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: <Widget>[
          AppPage(
            maxWidth: AppLayout.readingMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                EnglishText(unit.displayTitle,
                    style: theme.textTheme.headlineMedium, textAlign: TextAlign.right),
                Text(
                  <String>[
                    'الفصل ${unit.term == 1 ? 'الأول' : 'الثاني'}',
                    if (unit.sbPages.isNotEmpty) 'كتاب الطالب ص ${unit.sbPages}',
                    if (unit.abPages.isNotEmpty) 'كتاب النشاط ص ${unit.abPages}',
                  ].join(' • '),
                  style: theme.textTheme.bodySmall,
                ),
                if (unit.overview.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  Text(unit.overview, style: theme.textTheme.bodyLarge),
                ],
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'محطات الوحدة'),
                for (final lesson in unit.lessons)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Card(
                      child: ListTile(
                        leading: Icon(
                          state.isCompleted(lesson.id) ? Icons.check_circle : _icon(lesson.kind),
                          color: state.isCompleted(lesson.id) ? AppColors.green : theme.colorScheme.primary,
                        ),
                        title: EnglishText(lesson.displayTitle,
                            style: theme.textTheme.titleSmall, textAlign: TextAlign.right, maxLines: 2),
                        subtitle: Text(lesson.pagesLabel, textDirection: TextDirection.ltr,
                            textAlign: TextAlign.right),
                        trailing: state.isBookmarked(lesson.id) ? const Icon(Icons.bookmark, size: 18) : null,
                        onTap: () => LessonScreen.open(context, lesson.id),
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'محتوى الوحدة'),
                chips('المجالات المعجمية', unit.lexicalAreas),
                chips('الوظائف اللغوية', unit.communicative),
                chips('القواعد', unit.grammar),
                chips('المهارات', unit.skills),
                chips('اللفظ', unit.pronunciation),
                if (unit.objectives.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  const SectionHeader(title: 'أهداف الوحدة (دليل المدرس)'),
                  for (final entry in unit.objectives.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(_objectiveLabels[entry.key] ?? entry.key, style: theme.textTheme.titleSmall),
                          EnglishText(entry.value, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                ],
                if (grammar.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  const SectionHeader(title: 'قواعد الوحدة'),
                  for (final topic in grammar)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.rule),
                        title: EnglishText(topic.title, style: theme.textTheme.titleSmall, textAlign: TextAlign.right),
                        subtitle: Text(topic.arabicTitle),
                        onTap: () => GrammarScreen.openTopic(context, topic),
                      ),
                    ),
                ],
                if (words.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  SectionHeader(
                    title: 'مفردات الوحدة',
                    subtitle: '${words.length} كلمة',
                    trailing: TextButton(
                      onPressed: () => GlossaryScreen.open(context, unit: unit.number),
                      child: const Text('عرض الكل'),
                    ),
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[
                      for (final w in words.take(24))
                        Chip(
                          label: Text('${w.word} — ${w.arabic}'),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static IconData _icon(LessonKind kind) {
    switch (kind) {
      case LessonKind.lesson:
        return Icons.play_lesson_outlined;
      case LessonKind.roundUp:
        return Icons.replay_circle_filled_outlined;
      case LessonKind.story:
        return Icons.auto_stories_outlined;
      case LessonKind.project:
        return Icons.construction_outlined;
      case LessonKind.extra:
        return Icons.extension_outlined;
    }
  }
}
