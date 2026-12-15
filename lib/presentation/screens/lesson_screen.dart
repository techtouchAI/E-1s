import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/empty_state.dart';
import '../../domain/models/curriculum.dart';
import '../../domain/services/study_content_scope.dart';
import '../state/app_state.dart';
import '../widgets/english_text.dart';
import '../widgets/study_mode_notice.dart';
import 'grade2_reference_screen.dart';
import 'plans_screen.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.lessonId});

  final String lessonId;

  static Future<void> open(BuildContext context, String lessonId) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => LessonScreen(lessonId: lessonId)),
      );

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  bool _showAnswers = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = AppScope.read(context);
      // Only a lesson of the current study scope is remembered as the last
      // opened lesson.
      if (state.studyLesson(widget.lessonId) != null) state.openedLesson(widget.lessonId);
    });
  }

  static const Map<String, (IconData, String)> _kinds = <String, (IconData, String)>{
    'dialogue': (Icons.forum_outlined, 'حوار'),
    'reading': (Icons.chrome_reader_mode_outlined, 'قراءة'),
    'grammar': (Icons.rule, 'قواعد'),
    'vocabulary': (Icons.translate, 'مفردات'),
    'exercise': (Icons.edit_note, 'تمرين'),
    'listening': (Icons.headphones_outlined, 'استماع'),
    'pronunciation': (Icons.record_voice_over_outlined, 'لفظ'),
    'writing': (Icons.draw_outlined, 'كتابة'),
    'tip': (Icons.lightbulb_outline, 'ملاحظة'),
    'text': (Icons.notes, 'نص'),
  };

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final found = state.studyLesson(widget.lessonId);
    if (found == null) {
      final exists = state.findLesson(widget.lessonId) != null;
      final handout = state.studyMode == StudyMode.handout && state.activeGrade == 2;
      return Scaffold(
        appBar: AppBar(title: const Text('الدرس')),
        body: ListView(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          children: <Widget>[
            if (exists) ...<Widget>[
              AppPage(
                maxWidth: AppLayout.readingMaxWidth,
                child: StudyModeNotice(
                  onOpenReference: state.activeGrade == 2
                      ? () => handout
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
                title: 'الدرس خارج نطاق المحتوى الحالي',
                message: handout
                    ? 'وضع «الملزمة» لا يعرض دروس المنهج المهيكل.'
                    : 'هذا الدرس ليس ضمن نطاق «${state.studyMode.label}».',
                action: FilledButton.tonalIcon(
                  onPressed: handout
                      ? () => Grade2ReferenceScreen.openHandout(context)
                      : () => state.setStudyMode(StudyMode.full),
                  icon: Icon(handout ? Icons.library_books_outlined : Icons.menu_book_outlined),
                  label: Text(handout ? 'فتح الملزمة' : 'عرض «كل المنهج»'),
                ),
              ),
            ] else
              const EmptyState(
                icon: Icons.search_off,
                title: 'الدرس غير موجود',
                message: 'لا يوجد درس بهذا المعرّف في منهج الصف الحالي.',
              ),
          ],
        ),
      );
    }
    final unit = found.unit;
    final lesson = found.lesson;
    final index = unit.lessons.indexOf(lesson);
    final prev = index > 0 ? unit.lessons[index - 1] : null;
    final next = index < unit.lessons.length - 1 ? unit.lessons[index + 1] : null;
    final hasAnswers = lesson.sections.any((s) => s.answers.isNotEmpty);
    final answerNotes = lesson.sections
        .where((section) => section.answers.isNotEmpty && section.answerNote.isNotEmpty)
        .map((section) => section.answerNote)
        .toSet();
    final hasUnlabelledAnswers = lesson.sections.any(
      (section) => section.answers.isNotEmpty && section.answerNote.isEmpty,
    );
    final answerSubtitle = <String>[
      if (hasUnlabelledAnswers) 'من دليل المدرس وكتاب الطالب',
      ...answerNotes,
    ].join(' • ');
    final plan = state.lessonPlan(lesson.id);

    return Scaffold(
      appBar: AppBar(
        title: Text('الوحدة ${unit.number}'),
        actions: <Widget>[
          if (plan != null)
            IconButton(
              tooltip: 'الخطة اليومية',
              icon: const Icon(Icons.event_note_outlined),
              onPressed: () => DailyPlanScreen.open(context, lesson.id),
            ),
          IconButton(
            tooltip: state.isBookmarked(lesson.id) ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
            icon: Icon(state.isBookmarked(lesson.id) ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () => state.toggleBookmark(lesson.id),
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
                EnglishText(lesson.displayTitle, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    Chip(label: Text(lesson.kind.label), visualDensity: VisualDensity.compact),
                    if (lesson.sb.isNotEmpty)
                      Chip(label: Text('كتاب الطالب ص ${lesson.sb}'), visualDensity: VisualDensity.compact),
                    if (lesson.ab.isNotEmpty)
                      Chip(label: Text('كتاب النشاط ص ${lesson.ab}'), visualDensity: VisualDensity.compact),
                    if (lesson.tracks.isNotEmpty)
                      Chip(
                        label: Text('المسارات الصوتية ${lesson.tracks.join('، ')}'),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                if (lesson.summary.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  Text(lesson.summary, style: theme.textTheme.bodyLarge),
                ],
                if (lesson.objectives.isNotEmpty || lesson.language.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (lesson.objectives.isNotEmpty) ...<Widget>[
                            Text('أهداف الدرس', style: theme.textTheme.titleSmall),
                            for (final o in lesson.objectives) Text('• $o', style: theme.textTheme.bodyMedium),
                          ],
                          if (lesson.language.isNotEmpty) ...<Widget>[
                            const SizedBox(height: AppSpacing.sm),
                            Text('اللغة المستهدفة', style: theme.textTheme.titleSmall),
                            EnglishText(lesson.language, style: theme.textTheme.bodyMedium),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
                if (lesson.vocabulary.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  Text('المفردات الجديدة', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[
                      for (final word in lesson.vocabulary) _WordChip(word: word),
                    ],
                  ),
                ],
                if (hasAnswers)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('إظهار الأجوبة النموذجية'),
                    subtitle: Text(answerSubtitle),
                    value: _showAnswers,
                    onChanged: (v) => setState(() => _showAnswers = v),
                  ),
                const SizedBox(height: AppSpacing.sm),
                for (final section in lesson.sections) _SectionCard(
                  section: section,
                  kind: _kinds[section.kind] ?? _kinds['text']!,
                  showAnswers: _showAnswers,
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.tonalIcon(
                  onPressed: () => state.toggleCompleted(lesson.id),
                  icon: Icon(state.isCompleted(lesson.id) ? Icons.check_circle : Icons.check_circle_outline),
                  label: Text(state.isCompleted(lesson.id) ? 'تم إنجاز الدرس' : 'تحديد كمنجَز'),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    if (prev != null)
                      Expanded(child: _NavButton(lesson: prev, forward: false)),
                    if (prev != null && next != null) const SizedBox(width: AppSpacing.sm),
                    if (next != null)
                      Expanded(child: _NavButton(lesson: next, forward: true)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({required this.word});

  final String word;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final key = word.toLowerCase();
    final match = state.studyCurriculum.glossary.where((t) => t.word.toLowerCase() == key);
    final arabic = match.isEmpty ? '' : match.first.arabic;
    return Tooltip(
      message: arabic,
      child: Chip(
        visualDensity: VisualDensity.compact,
        label: Text(arabic.isEmpty ? word : '$word — $arabic'),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.lesson, required this.forward});

  final Lesson lesson;
  final bool forward;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () => Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => LessonScreen(lessonId: lesson.id)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: <Widget>[
            Text(forward ? 'التالي' : 'السابق', style: Theme.of(context).textTheme.labelMedium),
            EnglishText(lesson.displayTitle, maxLines: 1, textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section, required this.kind, required this.showAnswers});

  final LessonSection section;
  final (IconData, String) kind;
  final bool showAnswers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isGrammar = section.kind == 'grammar';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Card(
        color: isGrammar ? theme.colorScheme.tertiaryContainer.withValues(alpha: 0.45) : null,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(kind.$1, size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: 6),
                  Text(kind.$2, style: theme.textTheme.labelMedium),
                  const Spacer(),
                  if (section.ref.isNotEmpty)
                    Text(section.ref, style: theme.textTheme.labelSmall, textDirection: TextDirection.ltr),
                ],
              ),
              if (section.title.isNotEmpty) ...<Widget>[
                const SizedBox(height: 6),
                EnglishText(section.title, style: theme.textTheme.titleSmall),
              ],
              if (section.body.isNotEmpty) ...<Widget>[
                const SizedBox(height: 6),
                EnglishText(section.body, style: theme.textTheme.bodyMedium, selectable: true),
              ],
              if (section.items.isNotEmpty) ...<Widget>[
                const SizedBox(height: 6),
                for (var i = 0; i < section.items.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: EnglishText(
                      section.kind == 'dialogue' || section.kind == 'vocabulary'
                          ? section.items[i]
                          : '${i + 1}. ${section.items[i]}',
                      style: theme.textTheme.bodyMedium,
                      selectable: true,
                    ),
                  ),
              ],
              if (showAnswers && section.answers.isNotEmpty) ...<Widget>[
                const Divider(height: AppSpacing.lg),
                Text('الأجوبة', style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.secondary)),
                const SizedBox(height: 4),
                for (final answer in section.answers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: EnglishText(answer,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.secondary)),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
