import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/section_header.dart';
import '../../domain/services/quiz_builder.dart';
import '../../domain/services/study_content_scope.dart';
import '../state/app_state.dart';
import '../widgets/app_bar_title.dart';
import '../widgets/english_text.dart';
import '../widgets/study_mode_notice.dart';
import 'grade2_reference_screen.dart';

/// «الاختبار»: short self-check quizzes built from the glossary and the
/// question bank.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Set<int> _units = <int>{};
  final Set<QuizKind> _kinds = QuizKind.values.toSet();
  int _count = 10;

  List<QuizQuestion>? _questions;
  int _index = 0;
  int? _selected;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    // Default to the selected content's units in the current term.
    final app = AppScope.read(context);
    _units.addAll(app.studyUnitsOfTerm(app.activeTerm));
  }

  /// Best-score key of the selected units and study mode. «كل المنهج» keeps
  /// the original keys (`all`, `u1-2`) so earlier results still match; the
  /// other modes are prefixed with the mode name.
  String _keyFor(StudyMode mode) {
    final units = _units.toList()..sort();
    final body = units.isEmpty ? 'all' : 'u${units.join('-')}';
    return mode == StudyMode.full ? body : '${mode.name}:$body';
  }

  String get _key => _keyFor(AppScope.read(context).studyMode);

  static String _resultLabel(String key) {
    var body = key;
    var scope = '';
    final separator = key.indexOf(':');
    if (separator >= 0) {
      scope = key.substring(0, separator);
      body = key.substring(separator + 1);
    }
    final base = body == 'all' || body.isEmpty
        ? 'كل الوحدات'
        : 'الوحدات ${body.substring(1).replaceAll('-', '، ')}';
    if (scope == StudyMode.focused.name) return '$base • المحتوى المخصص';
    if (scope == StudyMode.handout.name) return '$base • الملزمة';
    return base;
  }

  void _start() {
    final state = AppScope.read(context);
    final questions = QuizBuilder.build(
      curriculum: state.studyCurriculum,
      bank: state.studyExamBank,
      units: _units.toList(),
      count: _count,
      kinds: _kinds,
    );
    setState(() {
      _questions = questions;
      _index = 0;
      _selected = null;
      _score = 0;
    });
  }

  void _answer(int option) {
    if (_selected != null) return;
    setState(() {
      _selected = option;
      if (option == _questions![_index].correct) _score++;
    });
  }

  void _next() {
    final questions = _questions!;
    if (_index + 1 >= questions.length) {
      AppScope.read(context).recordQuiz(_key, (_score * 100 / questions.length).round());
      setState(() => _index = questions.length);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final questions = _questions;
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const AppBarTitle(text: 'الاختبار'),
        leading: questions == null
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'إنهاء',
                onPressed: () => setState(() => _questions = null),
              ),
      ),
      body: questions == null
          ? state.hasStudyContent
              ? _setup(context)
              : ListView(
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
                      icon: Icons.quiz_outlined,
                      title: 'الاختبار غير متاح في هذا النطاق',
                      message: 'الاختبار التفاعلي يبني أسئلته من المنهج المهيكل؛ اختر «كل المنهج» أو «المحتوى المخصص» من الإعدادات.',
                    ),
                  ],
                )
          : questions.isEmpty
              ? EmptyState(
                  icon: Icons.quiz_outlined,
                  title: 'لا توجد أسئلة كافية',
                  message: 'اختر وحدات أو أنواعاً أخرى.',
                  action: FilledButton(
                    onPressed: () => setState(() => _questions = null),
                    child: const Text('رجوع'),
                  ),
                )
              : _index >= questions.length
                  ? _result(context, questions)
                  : _question(context, questions),
    );
  }

  Widget _setup(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: <Widget>[
        AppPage(
          maxWidth: AppLayout.readingMaxWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SectionHeader(title: 'اختبر نفسك', subtitle: 'أسئلة اختيار من متعدد مع التصحيح الفوري'),
              Text('الوحدات', style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  ChoiceChip(
                    label: const Text('كل الوحدات'),
                    selected: _units.isEmpty,
                    onSelected: (_) => setState(_units.clear),
                  ),
                  for (final term in const <int>[1, 2])
                    ChoiceChip(
                      label: Text(AppState.termName(term)),
                      selected: _units.length == state.studyUnitsOfTerm(term).length &&
                          state.studyUnitsOfTerm(term).every((u) => _units.contains(u)),
                      onSelected: (_) => setState(() => _units
                        ..clear()
                        ..addAll(state.studyUnitsOfTerm(term))),
                    ),
                  for (final u in state.studyUnits)
                    FilterChip(
                      label: Text('Unit ${u.number}'),
                      selected: _units.contains(u.number),
                      onSelected: (v) => setState(() => v ? _units.add(u.number) : _units.remove(u.number)),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('أنواع الأسئلة', style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (final k in QuizKind.values)
                    FilterChip(
                      label: Text(k.label),
                      selected: _kinds.contains(k),
                      onSelected: (v) => setState(() {
                        if (v) {
                          _kinds.add(k);
                        } else if (_kinds.length > 1) {
                          _kinds.remove(k);
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('عدد الأسئلة: $_count', style: theme.textTheme.titleSmall),
              Slider(
                value: _count.toDouble(),
                min: 5,
                max: 30,
                divisions: 5,
                label: '$_count',
                onChanged: (v) => setState(() => _count = v.round()),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: _start,
                icon: const Icon(Icons.play_arrow),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Text('ابدأ الاختبار'),
                ),
              ),
              if (state.progress.quizBest.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(title: 'أفضل النتائج'),
                for (final e in state.progress.quizBest.entries)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.emoji_events_outlined),
                    title: Text(_resultLabel(e.key)),
                    trailing: Text('${e.value}%', style: theme.textTheme.titleSmall),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _question(BuildContext context, List<QuizQuestion> questions) {
    final theme = Theme.of(context);
    final q = questions[_index];
    final english = q.kind != QuizKind.english;
    String promptLabel() {
      switch (q.kind) {
        case QuizKind.meaning:
          return 'ما معنى الكلمة؟';
        case QuizKind.english:
          return 'ما الكلمة الإنكليزية المناسبة؟';
        case QuizKind.vocabulary:
          return 'اختر الكلمة المناسبة للفراغ:';
        case QuizKind.grammar:
          return 'اختر الإجابة الصحيحة:';
        case QuizKind.reading:
          return 'أجب عن سؤال القطعة:';
        case QuizKind.story:
          return 'أجب عن سؤال القصة:';
      }
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: <Widget>[
        AppPage(
          maxWidth: AppLayout.readingMaxWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LinearProgressIndicator(value: (_index + 1) / questions.length),
              const SizedBox(height: AppSpacing.sm),
              Text('السؤال ${_index + 1} من ${questions.length} • ${q.kind.label} • Unit ${q.unit}',
                  style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.lg),
              Text(promptLabel(), style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: english
                      ? EnglishText(q.prompt, style: theme.textTheme.titleLarge, textAlign: TextAlign.center)
                      : Text(q.prompt, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              for (var i = 0; i < q.options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _OptionTile(
                    text: q.options[i],
                    english: q.kind != QuizKind.meaning,
                    state: _selected == null
                        ? _OptionState.idle
                        : i == q.correct
                            ? _OptionState.correct
                            : i == _selected
                                ? _OptionState.wrong
                                : _OptionState.idle,
                    onTap: () => _answer(i),
                  ),
                ),
              if (_selected != null) ...<Widget>[
                if (q.explanation.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(q.explanation, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
                  ),
                FilledButton(
                  onPressed: _next,
                  child: Text(_index + 1 >= questions.length ? 'عرض النتيجة' : 'التالي'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _result(BuildContext context, List<QuizQuestion> questions) {
    final theme = Theme.of(context);
    final percent = (_score * 100 / questions.length).round();
    return EmptyState(
      icon: percent >= 50 ? Icons.emoji_events : Icons.school_outlined,
      title: 'نتيجتك $_score من ${questions.length} ($percent%)',
      message: percent >= 90
          ? 'ممتاز! أداء رائع.'
          : percent >= 70
              ? 'جيد جداً، واصل التدريب.'
              : percent >= 50
                  ? 'جيد، راجع الأخطاء وحاول مرة أخرى.'
                  : 'راجع دروس الوحدة ثم أعد المحاولة.',
      action: Wrap(
        spacing: AppSpacing.sm,
        children: <Widget>[
          FilledButton(onPressed: _start, child: const Text('اختبار جديد')),
          OutlinedButton(
            onPressed: () => setState(() => _questions = null),
            child: Text('الإعدادات', style: theme.textTheme.labelLarge),
          ),
        ],
      ),
    );
  }
}

enum _OptionState { idle, correct, wrong }

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.text, required this.english, required this.state, required this.onTap});

  final String text;
  final bool english;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (state) {
      _OptionState.correct => AppColors.green,
      _OptionState.wrong => theme.colorScheme.error,
      _OptionState.idle => theme.colorScheme.outlineVariant,
    };
    return Material(
      color: state == _OptionState.idle ? theme.colorScheme.surface : color.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        side: BorderSide(color: color, width: state == _OptionState.idle ? 1 : 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: english
              ? EnglishText(text, style: theme.textTheme.bodyLarge, textAlign: TextAlign.center)
              : Text(text, style: theme.textTheme.bodyLarge, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
