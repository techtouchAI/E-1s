import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/dimens.dart';
import '../../core/utils/arabic_text.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/section_header.dart';
import '../../domain/models/curriculum.dart';
import '../state/app_state.dart';
import '../widgets/text_scale_controls.dart';
import 'curriculum_intro_screen.dart';
import 'exam_composer_screen.dart';
import 'glossary_screen.dart';
import 'grammar_screen.dart';
import 'settings_screen.dart';
import 'grade2_reference_screen.dart';
import 'student_summary_screen.dart';
import 'unit_screen.dart';

/// Home screen, matching the reference app's design and order:
/// app bar → hero banner (term switch, reading progress, teacher) →
/// teacher & exam quick actions → resume card → units of the active term →
/// grammar & quizzes quick strip → supporting references.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final termUnits = state.termUnits;
    final resumeUnit = state.resumeUnit;

    return Scaffold(
      appBar: AppBar(
        title: Text(state.gradeShortName),
        actions: <Widget>[
          const TextScaleControls(),
          IconButton(
            key: const ValueKey<String>('home-settings-button'),
            tooltip: 'الإعدادات وبيانات المدرس',
            onPressed: () => SettingsScreen.open(context),
            icon: const Icon(Icons.settings_outlined),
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
                const SizedBox(height: AppSpacing.sm),
                _HeroBanner(state: state),
                const SizedBox(height: AppSpacing.lg),

                // Hide bank-driven tools when the selected second-grade source is a PDF reference set.
                SectionHeader(
                  title: state.usesGrade2References ? 'محتوى الدراسة' : 'أدوات المدرس والامتحانات',
                  subtitle: state.usesGrade2References
                      ? 'المراجع المرفقة فقط، دون عرض موضوعات المنهج الأخرى.'
                      : 'تصدير أسئلة Word رسمية (.docx) وملخص للطالب (PDF)',
                  accent: scheme.secondary,
                ),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final wide = constraints.maxWidth >= 680;
                    final composerCard = _ToolActionCard(
                      cardKey: const ValueKey<String>('open-exam-composer'),
                      icon: Icons.description_outlined,
                      title: 'توليد أسئلة امتحان رسمي (Word)',
                      subtitle:
                          'بنمط الامتحان الرسمي (٧٠ درجة) بصيغة .docx قابلة للتعديل',
                      accent: scheme.primary,
                      onTap: () => ExamComposerScreen.openNew(context),
                    );
                    final printCard = _ToolActionCard(
                      cardKey: const ValueKey<String>('open-student-summary'),
                      icon: Icons.print_outlined,
                      title: 'ملخص للطالب (PDF)',
                      subtitle:
                          'أسئلة وأجوبة أو قواعد فقط — لوحدة أو عدة وحدات على ورق A4',
                      accent: scheme.secondary,
                      onTap: () => StudentSummaryScreen.open(context),
                    );
                    final savedCard = _ToolActionCard(
                      cardKey: const ValueKey<String>('open-saved-exams'),
                      icon: Icons.inventory_2_outlined,
                      title: 'أسئلتي المحفوظة',
                      subtitle:
                          'كل ورقة أسئلة تنشئها تُحفظ هنا تلقائياً مع كل تعديل',
                      accent: scheme.tertiary,
                      onTap: () => state.selectNav(3),
                    );
                    final planCard = _ToolActionCard(
                      cardKey: const ValueKey<String>('open-plans'),
                      icon: Icons.calendar_month_outlined,
                      title: 'Daily and Annual Plans',
                      subtitle: 'English teaching plans formatted for A4 printing',
                      accent: scheme.tertiary,
                      onTap: () => state.selectNav(5),
                    );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (!state.usesGrade2References && wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(child: composerCard),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(child: printCard),
                            ],
                          )
                        else if (!state.usesGrade2References) ...<Widget>[
                          composerCard,
                          const SizedBox(height: AppSpacing.sm),
                          printCard,
                        ],
                        if (!state.usesGrade2References) ...<Widget>[
                          SizedBox(height: wide ? AppSpacing.md : AppSpacing.sm),
                          planCard,
                          SizedBox(height: wide ? AppSpacing.md : AppSpacing.sm),
                          savedCard,
                        ],
                      ],
                    );
                  },
                ),

                if (resumeUnit != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xl),
                  _ResumeCard(unit: resumeUnit),
                ],

                if (state.usesGrade2References) ...<Widget>[
                  const SizedBox(height: AppSpacing.xl),
                  SectionHeader(
                    title: state.grade2ContentMode == 2 ? 'ملزمة الثاني المتوسط' : 'المحتوى المخصص للثاني المتوسط',
                    subtitle: state.grade2ContentMode == 2
                        ? 'الملزمة كاملة، مرتبة بحسب الوحدات والصفحات.'
                        : 'الإنشاءات وStory time وقطع الكتاب فقط، بالنص المستخرج كاملاً.',
                  ),
                  OutlinedButton.icon(
                    onPressed: () => Grade2ReferenceScreen.open(
                      context,
                      document: state.grade2ContentMode == 2 ? 'handout' : null,
                      bookletOnly: state.grade2ContentMode == 2,
                    ),
                    icon: const Icon(Icons.chrome_reader_mode_outlined),
                    label: const Text('فتح المحتوى الدراسي'),
                  ),
                ],
                if (!state.usesGrade2References) ...<Widget>[
                // Units of active term
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(
                  title: 'وحدات ${state.termTitle}',
                  subtitle:
                      '${toArabicDigits(termUnits.length)} وحدات متكاملة (الدروس والمراجعة)',
                  accent: scheme.primary,
                ),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final cols = constraints.maxWidth >= 900 ? 2 : 1;
                    if (cols == 1) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (final unit in termUnits) ...<Widget>[
                            _UnitSummaryTile(unit: unit),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                        ],
                      );
                    }
                    final rows = <Widget>[];
                    for (var i = 0; i < termUnits.length; i += 2) {
                      rows.add(
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(child: _UnitSummaryTile(unit: termUnits[i])),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: i + 1 < termUnits.length
                                    ? _UnitSummaryTile(unit: termUnits[i + 1])
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return Column(children: rows);
                  },
                ),

                // Grammar quick strip
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(
                  title: 'ملخصات القواعد (${state.termTitle})',
                  subtitle: 'مراجعة سريعة للضوابط النحوية والأمثلة المقررة',
                  accent: AppColors.resolveAccent('gold', theme.brightness),
                ),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final topic in state.termGrammar)
                      ActionChip(
                        avatar: const Icon(Icons.auto_stories_outlined, size: 17),
                        label: Text(topic.arabicTitle),
                        onPressed: () => GrammarScreen.openTopic(context, topic),
                      ),
                  ],
                ),

                // Reference cards: Glossary, Curriculum intro, Quiz
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(
                  title: 'المراجع المساندة',
                  subtitle: 'معجم المفردات، مقدمة المنهج وتوزيع الدرجات، والاختبارات',
                  accent: AppColors.resolveAccent('green', theme.brightness),
                ),
                _ReferenceCard(
                  icon: Icons.translate_rounded,
                  title: 'معجم المفردات (${state.termTitle})',
                  subtitle:
                      'شرح المفردات اللغوية الواردة في الكتاب مرتبة بوضوح',
                  onTap: () => GlossaryScreen.open(context),
                ),
                const SizedBox(height: AppSpacing.sm),
                _ReferenceCard(
                  icon: Icons.menu_book_outlined,
                  title: 'مقدمة المنهج وتوزيع الدرجات',
                  subtitle: 'الوحدات والدرجات الرسمية للفصل الدراسي',
                  onTap: () => CurriculumIntroScreen.open(context),
                ),
                const SizedBox(height: AppSpacing.sm),
                _ReferenceCard(
                  icon: Icons.quiz_outlined,
                  title: 'اختبر نفسك',
                  subtitle: 'أسئلة تفاعلية لكل وحدة لقياس التقدم',
                  onTap: () => state.selectNav(4),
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

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final teacher = state.progress.teacherName.trim();
    final school = state.progress.schoolName.trim();
    final done = state.completedIn(state.termUnits);
    final total = state.lessonsIn(state.termUnits);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            scheme.primaryContainer.withValues(alpha: 0.72),
            scheme.secondaryContainer.withValues(alpha: 0.55),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              SegmentedButton<int>(
                segments: const <ButtonSegment<int>>[
                  ButtonSegment<int>(value: 1, label: Text('الفصل الأول')),
                  ButtonSegment<int>(value: 2, label: Text('الفصل الثاني')),
                ],
                selected: <int>{state.activeTerm},
                onSelectionChanged: (Set<int> next) {
                  if (next.isNotEmpty) {
                    state.setActiveTerm(next.first);
                  }
                },
              ),
              Text(
                'أنجزت ${toArabicDigits(done)} من ${toArabicDigits(total)} محطة',
                style: theme.textTheme.labelMedium,
              ),
            ],
          ),
          if (teacher.isNotEmpty || school.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(
              <String>[
                if (teacher.isNotEmpty) 'الأستاذ: $teacher',
                if (school.isNotEmpty) school,
              ].join(' • '),
              style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary),
            ),
          ],
        ],
      ),
    );
  }
}

class _ToolActionCard extends StatelessWidget {
  const _ToolActionCard({
    required this.cardKey,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final Key cardKey;
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      key: cardKey,
      color: scheme.surface,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(color: accent.withValues(alpha: 0.45)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResumeCard extends StatelessWidget {
  const _ResumeCard({required this.unit});

  final Unit unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => UnitScreen.open(context, unit.number),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.play_circle_outline, size: 30, color: scheme.primary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('متابعة الدراسة', style: theme.textTheme.labelMedium),
                    Text(unit.displayTitle, style: theme.textTheme.titleMedium),
                    Text(
                      'SB ${unit.sbPages} • AB ${unit.abPages} • ${unit.lessons.length} درس',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitSummaryTile extends StatelessWidget {
  const _UnitSummaryTile({required this.unit});

  final Unit unit;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = AppColors.unitAccent(unit.number, theme.brightness);
    final isRead = state.isUnitRead(unit.number);

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey<String>('unit-card-${unit.number}'),
        onTap: () => UnitScreen.open(context, unit.number),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Text(
                  toArabicDigits(unit.number),
                  style: theme.textTheme.titleMedium?.copyWith(color: accent),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            unit.displayTitle,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        if (isRead)
                          Icon(
                            Icons.check_circle,
                            size: 17,
                            color: AppColors.resolveAccent('green', theme.brightness),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'SB ${unit.sbPages} • AB ${unit.abPages}',
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      'الفصل ${unit.term} • ${(state.unitProgress(unit) * 100).round()}٪ منجز',
                      style: theme.textTheme.labelMedium?.copyWith(color: accent),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReferenceCard extends StatelessWidget {
  const _ReferenceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(AppRadii.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: <Widget>[
              Icon(icon, color: scheme.secondary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: theme.textTheme.titleSmall),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
