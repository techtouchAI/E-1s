import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/section_header.dart';
import '../state/app_state.dart';
import '../widgets/app_emblem.dart';
import '../widgets/text_scale_controls.dart';
import 'curriculum_intro_screen.dart';
import 'exam_composer_screen.dart';
import 'glossary_screen.dart';
import 'grammar_screen.dart';
import 'lesson_screen.dart';
import 'settings_screen.dart';
import 'student_summary_screen.dart';
import 'unit_screen.dart';

/// Home, in the same order as the reference app:
/// app bar → welcome card (term, progress, teacher) → teacher tools →
/// continue studying → units of the active term → grammar strip →
/// supporting references.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final last = state.progress.lastLessonId.isEmpty ? null : state.findLesson(state.progress.lastLessonId);
    final termUnits = state.termUnits;
    final done = state.completedIn(termUnits);
    final total = state.lessonsIn(termUnits);
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 720;
    final teacher = state.progress.teacherName.trim();
    final school = state.progress.schoolName.trim();
    final grammar = state.curriculum.grammar
        .where((g) => termUnits.any((u) => u.number == g.unit))
        .toList(growable: false);

    final tools = <(IconData, String, String, VoidCallback)>[
      (Icons.auto_awesome, 'مولّد الأسئلة', 'ورقة امتحان بنمط الوزاري', () => ExamComposerScreen.openNew(context)),
      (Icons.summarize_outlined, 'ملخص للطالب', 'أسئلة وأجوبة أو قواعد للطباعة', () => StudentSummaryScreen.open(context)),
      (Icons.calendar_month_outlined, 'الخطط', 'اليومية والسنوية', () => state.selectNav(5)),
      (
        Icons.folder_special_outlined,
        'أسئلتي المحفوظة',
        '${state.savedExams.length} ورقة محفوظة',
        () => state.selectNav(3),
      ),
    ];

    final references = <(IconData, String, String, VoidCallback)>[
      (Icons.translate, 'المعجم', '${state.curriculum.glossary.length} كلمة بالعربي', () => GlossaryScreen.open(context)),
      (Icons.menu_book_outlined, 'مقدمة المنهج وتوزيع الدرجات', 'الوحدات والدرجات الوزارية',
          () => CurriculumIntroScreen.open(context)),
      (Icons.quiz_outlined, 'اختبر نفسك', 'أسئلة تفاعلية لكل وحدة', () => state.selectNav(4)),
      (Icons.bookmarks_outlined, 'المفضلة', 'الدروس والوحدات والكلمات', () => state.selectNav(3)),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.sm,
        title: const Row(
          children: <Widget>[
            AppEmblem(size: 32),
            SizedBox(width: AppSpacing.sm),
            Text('1st Int'),
          ],
        ),
        actions: <Widget>[
          const TextScaleControls(),
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => SettingsScreen.open(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: <Widget>[
          AppPage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // ------------------------------------------------ welcome card
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: <Color>[AppColors.navy, Color(0xFF0E3557)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const AppEmblem(size: 56),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(teacher.isEmpty ? 'أهلاً بك' : 'أهلاً، $teacher',
                                    style: theme.textTheme.titleLarge?.copyWith(color: Colors.white)),
                                Text(
                                  school.isEmpty
                                      ? 'اللغة الإنكليزية — الأول المتوسط'
                                      : '$school • اللغة الإنكليزية — الأول المتوسط',
                                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SegmentedButton<int>(
                        style: SegmentedButton.styleFrom(
                          foregroundColor: Colors.white,
                          selectedForegroundColor: AppColors.navy,
                          selectedBackgroundColor: AppColors.gold,
                          side: const BorderSide(color: Colors.white38),
                        ),
                        segments: const <ButtonSegment<int>>[
                          ButtonSegment<int>(value: 1, label: Text('الفصل الأول')),
                          ButtonSegment<int>(value: 2, label: Text('الفصل الثاني')),
                        ],
                        selected: <int>{state.activeTerm},
                        onSelectionChanged: (s) => state.setActiveTerm(s.first),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: total == 0 ? 0 : done / total,
                          minHeight: 7,
                          color: AppColors.gold,
                          backgroundColor: Colors.white24,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('${state.termTitle}: أنجزت $done من $total محطة • ${state.termRange(state.activeTerm)}',
                          style: theme.textTheme.labelMedium?.copyWith(color: Colors.white)),
                    ],
                  ),
                ),
                // ------------------------------------------------ teacher tools
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'أدوات المدرس'),
                GridView.count(
                  crossAxisCount: wide ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  childAspectRatio: wide ? 1.5 : 1.25,
                  children: <Widget>[for (final t in tools) _ToolCard(tool: t, large: true)],
                ),
                // ------------------------------------------------ continue
                if (last != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeader(title: 'متابعة الدراسة'),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.play_circle_outline),
                      title: const Text('تابع من حيث توقفت'),
                      subtitle: Text('Unit ${last.unit.number} • ${last.lesson.displayTitle}',
                          textDirection: TextDirection.ltr, textAlign: TextAlign.right),
                      trailing: const Icon(Icons.chevron_left),
                      onTap: () => LessonScreen.open(context, last.lesson.id),
                    ),
                  ),
                ],
                // ------------------------------------------------ term units
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  title: 'وحدات ${state.termTitle}',
                  subtitle: state.termRange(state.activeTerm),
                  trailing: TextButton(
                    onPressed: () => state.setActiveTerm(state.activeTerm == 1 ? 2 : 1),
                    child: Text('عرض ${AppState.termName(state.activeTerm == 1 ? 2 : 1)}'),
                  ),
                ),
                if (wide)
                  LayoutBuilder(
                    builder: (context, constraints) => Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: <Widget>[
                        for (final unit in termUnits)
                          SizedBox(
                            width: (constraints.maxWidth - AppSpacing.sm) / 2,
                            child: UnitCard(unit: unit),
                          ),
                      ],
                    ),
                  )
                else
                  for (final unit in termUnits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: UnitCard(unit: unit),
                    ),
                // ------------------------------------------------ grammar strip
                if (grammar.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(
                    title: 'ملخصات القواعد',
                    subtitle: '${grammar.length} موضوعاً في ${state.termTitle}',
                    trailing: TextButton(
                      onPressed: () => GrammarScreen.open(context),
                      child: const Text('عرض الكل'),
                    ),
                  ),
                  SizedBox(
                    height: 92,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: grammar.length,
                      separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (context, i) {
                        final topic = grammar[i];
                        return SizedBox(
                          width: 210,
                          child: Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(AppRadii.lg),
                              onTap: () => GrammarScreen.openTopic(context, topic),
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Text(topic.arabicTitle,
                                        style: theme.textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                                    Text('Unit ${topic.unit} • ${topic.title}',
                                        style: theme.textTheme.bodySmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textDirection: TextDirection.ltr),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                // ------------------------------------------------ references
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'مراجع مساندة'),
                GridView.count(
                  crossAxisCount: wide ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  childAspectRatio: wide ? 2.4 : 1.9,
                  children: <Widget>[for (final r in references) _ToolCard(tool: r)],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({required this.tool, this.large = false});

  final (IconData, String, String, VoidCallback) tool;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = Icon(tool.$1, color: theme.colorScheme.primary, size: large ? 34 : 24);
    final texts = <Widget>[
      Text(tool.$2,
          style: large ? theme.textTheme.titleMedium : theme.textTheme.titleSmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis),
      Text(tool.$3, style: theme.textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
    ];
    return Card(
      color: large ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35) : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        onTap: tool.$4,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: large
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[icon, const SizedBox(height: AppSpacing.sm), ...texts],
                )
              : Row(
                  children: <Widget>[
                    icon,
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: texts,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
