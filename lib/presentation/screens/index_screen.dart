import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/section_header.dart';
import '../state/app_state.dart';
import '../widgets/app_bar_title.dart';
import '../widgets/english_text.dart';
import '../widgets/study_mode_notice.dart';
import '../widgets/text_scale_controls.dart';
import 'glossary_screen.dart';
import 'grade2_reference_screen.dart';
import 'grammar_screen.dart';
import 'lesson_screen.dart';
import 'unit_screen.dart';

/// «الفهرست»: every unit and lesson with book pages, filtered by term, plus
/// the grammar topics.
class IndexScreen extends StatefulWidget {
  const IndexScreen({super.key});

  @override
  State<IndexScreen> createState() => _IndexScreenState();
}

enum _IndexFilter { all, term1, term2, grammar }

class _IndexScreenState extends State<IndexScreen> {
  _IndexFilter _filter = _IndexFilter.all;

  static const Map<_IndexFilter, String> _labels = <_IndexFilter, String>{
    _IndexFilter.all: 'الكل',
    _IndexFilter.term1: 'الفصل الأول',
    _IndexFilter.term2: 'الفصل الثاني',
    _IndexFilter.grammar: 'القواعد',
  };

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final studyCurriculum = state.studyCurriculum;
    final theme = Theme.of(context);
    if (!state.hasStudyContent) {
      return Scaffold(
        appBar: AppBar(
          title: const AppBarTitle(text: 'الفهرست'),
          actions: const <Widget>[TextScaleControls()],
        ),
        body: ListView(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          children: <Widget>[
            AppPage(
              maxWidth: AppLayout.readingMaxWidth,
              child: StudyModeNotice(
                onOpenReference: state.activeGrade == 2
                    ? () => Grade2ReferenceScreen.openHandout(context)
                    : null,
              ),
            ),
            const EmptyState(
              icon: Icons.menu_book_outlined,
              title: 'لا توجد وحدات في هذا النطاق',
              message: 'الفهرست يعرض محتوى المنهج المهيكل؛ اختر «كل المنهج» أو «المحتوى المخصص» من الإعدادات.',
            ),
          ],
        ),
      );
    }
    final terms = <int>[
      if (_filter == _IndexFilter.all || _filter == _IndexFilter.term1) 1,
      if (_filter == _IndexFilter.all || _filter == _IndexFilter.term2) 2,
    ];
    final showGrammar = _filter == _IndexFilter.all || _filter == _IndexFilter.grammar;
    return Scaffold(
      appBar: AppBar(
        title: const AppBarTitle(text: 'الفهرست'),
        actions: <Widget>[
          const TextScaleControls(),
          IconButton(
            tooltip: 'المعجم',
            icon: const Icon(Icons.translate),
            onPressed: () => GlossaryScreen.open(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: <Widget>[
          AppPage(
            maxWidth: AppLayout.readingMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final f in _IndexFilter.values)
                        ChoiceChip(
                          label: Text(_labels[f]!),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (final term in terms) ...<Widget>[
                    SectionHeader(
                      title: term == 1 ? 'الفصل الدراسي الأول' : 'الفصل الدراسي الثاني',
                      subtitle: 'الوحدات ${state.studyUnitsOfTerm(term).join('، ')} • '
                          '${state.completedIn(state.studyUnits.where((unit) => unit.term == term))} من '
                          '${state.lessonsIn(state.studyUnits.where((unit) => unit.term == term))} محطة منجزة',
                    ),
                    for (final unit in state.studyUnits.where((unit) => unit.term == term))
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: ExpansionTile(
                            shape: const Border(),
                            leading: CircleAvatar(
                              backgroundColor: AppColors.unitAccent(unit.number, theme.brightness)
                                  .withValues(alpha: 0.15),
                              child: Text('${unit.number}',
                                  style: TextStyle(color: AppColors.unitAccent(unit.number, theme.brightness))),
                            ),
                            title: EnglishText(unit.displayTitle,
                                style: theme.textTheme.titleSmall, textAlign: TextAlign.right),
                            subtitle: Text(
                              '${unit.isReview ? 'مراجعة • ' : ''}SB ${unit.sbPages} • AB ${unit.abPages}',
                              style: theme.textTheme.bodySmall,
                            ),
                            children: <Widget>[
                              ListTile(
                                dense: true,
                                leading: const Icon(Icons.info_outline),
                                title: const Text('نظرة عامة على الوحدة'),
                                onTap: () => UnitScreen.open(context, unit.number),
                              ),
                              for (final lesson
                                  in unit.lessons.where((lesson) => state.includesStudyLesson(lesson.id)))
                                ListTile(
                                  dense: true,
                                  leading: Icon(
                                    state.isCompleted(lesson.id) ? Icons.check_circle : Icons.circle_outlined,
                                    size: 18,
                                    color: state.isCompleted(lesson.id) ? AppColors.green : null,
                                  ),
                                  title: EnglishText(lesson.displayTitle,
                                      style: theme.textTheme.bodyMedium, textAlign: TextAlign.right, maxLines: 2),
                                  trailing: Text(lesson.pagesLabel, style: theme.textTheme.labelSmall),
                                  onTap: () => LessonScreen.open(context, lesson.id),
                                ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  if (showGrammar) ...<Widget>[
                    SectionHeader(
                      title: 'القواعد',
                      subtitle: '${studyCurriculum.grammar.length} موضوعاً بشرح عربي وأمثلة',
                    ),
                    for (final topic in studyCurriculum.grammar)
                      Card(
                        child: ListTile(
                          dense: true,
                          leading: CircleAvatar(
                            radius: 14,
                            child: Text('${topic.unit}', style: theme.textTheme.labelSmall),
                          ),
                          title: EnglishText(topic.title,
                              style: theme.textTheme.titleSmall, textAlign: TextAlign.right),
                          subtitle: Text(topic.arabicTitle),
                          trailing: const Icon(Icons.chevron_left),
                          onTap: () => GrammarScreen.openTopic(context, topic),
                        ),
                      ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
