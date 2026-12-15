import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/section_header.dart';
import '../../domain/models/curriculum.dart';
import '../../domain/services/print_plans.dart';
import '../../domain/services/study_content_scope.dart';
import '../state/app_state.dart';
import '../widgets/english_text.dart';
import '../widgets/print_document_export.dart';
import '../widgets/study_mode_notice.dart';
import '../widgets/text_scale_controls.dart';
import 'glossary_screen.dart';
import 'grade2_reference_screen.dart';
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

class UnitScreen extends StatefulWidget {
  const UnitScreen({super.key, required this.unitNumber});

  final int unitNumber;

  static Future<void> open(BuildContext context, int unit) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => UnitScreen(unitNumber: unit)),
      );

  @override
  State<UnitScreen> createState() => _UnitScreenState();
}

class _UnitScreenState extends State<UnitScreen> {
  static const Map<String, String> _objectiveLabels = <String, String>{
    'listening': 'الاستماع',
    'speaking': 'التحدث',
    'reading': 'القراءة',
    'writing': 'الكتابة',
    'mixed': 'مهارات مدمجة',
  };

  final Map<String, GlobalKey> _anchors = <String, GlobalKey>{};
  bool _showAnswers = false;
  int _reviewShown = 10;

  GlobalKey _anchor(String id) => _anchors.putIfAbsent(id, GlobalKey.new);

  void _jump(String id) {
    final ctx = _anchors[id]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 350), alignment: 0.02);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final unit = state.studyCurriculum.unit(widget.unitNumber);
    if (unit == null) {
      final exists = state.curriculum.unit(widget.unitNumber) != null;
      final action = exists
          ? FilledButton.tonalIcon(
              onPressed: state.studyMode == StudyMode.handout && state.activeGrade == 2
                  ? () => Grade2ReferenceScreen.openHandout(context)
                  : () => state.setStudyMode(StudyMode.full),
              icon: Icon(state.studyMode == StudyMode.handout && state.activeGrade == 2
                  ? Icons.library_books_outlined
                  : Icons.menu_book_outlined),
              label: Text(state.studyMode == StudyMode.handout && state.activeGrade == 2
                  ? 'فتح الملزمة'
                  : 'عرض «كل المنهج»'),
            )
          : null;
      return Scaffold(
        appBar: AppBar(title: Text('الوحدة ${widget.unitNumber}')),
        body: ListView(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          children: <Widget>[
            if (exists) ...<Widget>[
              AppPage(
                maxWidth: AppLayout.readingMaxWidth,
                child: StudyModeNotice(
                  onOpenReference: state.activeGrade == 2
                      ? () => state.studyMode == StudyMode.handout
                          ? Grade2ReferenceScreen.openHandout(context)
                          : Grade2ReferenceScreen.openForMode(
                              context,
                              includeHandout: state.studyMode == StudyMode.full,
                            )
                      : null,
                ),
              ),
              EmptyState(
                icon: Icons.filter_alt_off_outlined,
                title: 'الوحدة خارج نطاق المحتوى الحالي',
                message: state.studyMode == StudyMode.handout
                    ? 'وضع «الملزمة» لا يعرض وحدات المنهج المهيكل.'
                    : 'الوحدة ${widget.unitNumber} ليست ضمن نطاق «${state.studyMode.label}».',
                action: action,
              ),
            ] else
              const EmptyState(
                icon: Icons.menu_book_outlined,
                title: 'الوحدة غير موجودة',
                message: 'لا توجد وحدة بهذا الرقم في منهج الصف الحالي.',
              ),
          ],
        ),
      );
    }
    final grammar = state.studyCurriculum.grammarFor(unit.number);
    final words = state.studyCurriculum.glossaryFor(unit.number);
    final review = PrintPlans.reviewQuestions(state.studyExamBank, unit.number);
    final gradeLabel = state.activeGrade == 2 ? 'الثاني المتوسط' : 'الأول المتوسط';
    final solutions = PrintPlans.unitSolutions(unit, gradeLabel: gradeLabel);
    final bookmarked = state.isUnitBookmarked(unit.number);

    final sections = <(String, String)>[
      ('lessons', 'محطات الوحدة'),
      ('content', 'محتوى الوحدة'),
      if (unit.objectives.isNotEmpty) ('objectives', 'الأهداف'),
      if (grammar.isNotEmpty) ('grammar', 'القواعد'),
      if (words.isNotEmpty) ('words', 'المفردات'),
      if (review.isNotEmpty) ('review', 'أسئلة المراجعة'),
    ];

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
      appBar: AppBar(
        title: Text('الوحدة ${unit.number}'),
        actions: <Widget>[
          const TextScaleControls(),
          IconButton(
            tooltip: bookmarked ? 'إزالة من المفضلة' : 'إضافة الوحدة إلى المفضلة',
            icon: Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () => state.toggleUnitBookmark(unit.number),
          ),
          if (solutions.isNotEmpty)
            PrintDocumentMenu(
              tooltip: state.activeGrade == 2 ? 'محتوى الكتاب: طباعة وتصدير' : 'حلول الكتاب (دليل المدرس): طباعة وتصدير',
              icon: Icons.task_alt,
              documentBuilder: () => solutions,
              baseName: 'English_${state.activeGrade == 2 ? '2nd' : '1st'}_Int_unit_${unit.number}_solutions',
              subject: state.gradeShortName,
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
                EnglishText(unit.displayTitle,
                    style: theme.textTheme.headlineMedium, textAlign: TextAlign.right),
                Text(
                  <String>[
                    AppState.termName(unit.term),
                    if (unit.sbPages.isNotEmpty) 'كتاب الطالب ص ${unit.sbPages}',
                    if (unit.abPages.isNotEmpty) 'كتاب النشاط ص ${unit.abPages}',
                    '${(state.unitProgress(unit) * 100).round()}٪ منجز',
                  ].join(' • '),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: <Widget>[
                      for (final section in sections)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: ActionChip(
                            label: Text(section.$2),
                            onPressed: () => _jump(section.$1),
                          ),
                        ),
                    ],
                  ),
                ),
                if (unit.overview.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  Text(unit.overview, style: theme.textTheme.bodyLarge),
                ],
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  key: _anchor('lessons'),
                  title: 'محطات الوحدة',
                  subtitle: state.studyMode == StudyMode.full
                      ? '${unit.lessons.where((l) => state.isCompleted(l.id)).length} من ${unit.lessons.length} منجزة'
                      : '${unit.lessons.where((l) => state.isCompleted(l.id)).length} من ${unit.lessons.length} منجزة في نطاق «${state.studyMode.label}»',
                ),
                for (final lesson in unit.lessons)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Card(
                      child: ListTile(
                        leading: Icon(
                          state.isCompleted(lesson.id) ? Icons.check_circle : UnitScreenIcons.forKind(lesson.kind),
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
                if (solutions.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Card(
                    color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.4),
                    child: ListTile(
                      leading: const Icon(Icons.task_alt),
                      title: Text(state.activeGrade == 2 ? 'محتوى الكتاب' : 'حلول الكتاب (دليل المدرس)'),
                      subtitle: Text('${solutions.itemCount} إجابة من ${solutions.sections.length} محطة — طباعة أو تصدير PDF و Word'),
                      trailing: PrintDocumentMenu(
                        documentBuilder: () => solutions,
                        baseName:
                            'English_${state.activeGrade == 2 ? '2nd' : '1st'}_Int_unit_${unit.number}_solutions',
                        subject: state.gradeShortName,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(key: _anchor('content'), title: 'محتوى الوحدة'),
                chips('المجالات المعجمية', unit.lexicalAreas),
                chips('الوظائف اللغوية', unit.communicative),
                chips('القواعد', unit.grammar),
                chips('المهارات', unit.skills),
                chips('اللفظ', unit.pronunciation),
                if (unit.objectives.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  SectionHeader(
                    key: _anchor('objectives'),
                    title: state.activeGrade == 2 ? 'أهداف الوحدة' : 'أهداف الوحدة (دليل المدرس)',
                  ),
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
                  SectionHeader(key: _anchor('grammar'), title: 'قواعد الوحدة'),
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
                    key: _anchor('words'),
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
                if (review.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(
                    key: _anchor('review'),
                    title: 'أسئلة المراجعة والاختبار الذاتي',
                    subtitle: '${review.length} سؤالاً من بنك الأسئلة',
                    trailing: TextButton.icon(
                      onPressed: () => setState(() => _showAnswers = !_showAnswers),
                      icon: Icon(_showAnswers ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      label: Text(_showAnswers ? 'إخفاء الأجوبة' : 'إظهار الأجوبة'),
                    ),
                  ),
                  for (var i = 0; i < review.length && i < _reviewShown; i++)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(review[i].source.label, style: theme.textTheme.labelSmall),
                            EnglishText('${i + 1}. ${review[i].text}', style: theme.textTheme.bodyLarge),
                            if (_showAnswers && review[i].answer.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 4),
                              EnglishText(
                                review[i].answer,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  if (review.length > _reviewShown)
                    TextButton(
                      onPressed: () => setState(() => _reviewShown += 10),
                      child: Text('عرض المزيد (${review.length - _reviewShown} متبقٍ)'),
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

abstract final class UnitScreenIcons {
  static IconData forKind(LessonKind kind) {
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
