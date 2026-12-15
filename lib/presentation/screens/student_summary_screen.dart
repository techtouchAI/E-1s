import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/dimens.dart';
import '../../core/utils/arabic_text.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/section_header.dart';
import '../../domain/models/exam.dart';
import '../../domain/models/print_document.dart';
import '../../domain/models/question_print_settings.dart';
import '../../domain/services/print_plans.dart';
import '../../domain/services/study_content_scope.dart';
import '../state/app_state.dart';
import '../widgets/print_document_export.dart';
import '../widgets/study_mode_notice.dart';
import '../widgets/text_scale_controls.dart';
import 'grade2_reference_screen.dart';

/// «ملخص للطالب»: pick units, question patterns and print options, then
/// print or export a revision sheet (questions with model answers, or the
/// grammar summaries only). Print options match the reference app: font
/// family, body/heading sizes, compact spacing, margin presets and a page
/// frame.
class StudentSummaryScreen extends StatefulWidget {
  const StudentSummaryScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const StudentSummaryScreen()),
      );

  @override
  State<StudentSummaryScreen> createState() => _StudentSummaryScreenState();
}

class _StudentSummaryScreenState extends State<StudentSummaryScreen> {
  QuestionPrintMode _mode = QuestionPrintMode.questionsAnswers;
  Set<int>? _units;
  final Set<ExamSource> _sources = printableSources.toSet();
  PrintOptions _options = const PrintOptions();

  final TextEditingController _bodySize =
      TextEditingController(text: '${const PrintOptions().bodySizePt.round()}');
  final TextEditingController _headingSize =
      TextEditingController(text: '${const PrintOptions().titleSizePt.round()}');

  @override
  void dispose() {
    _bodySize.dispose();
    _headingSize.dispose();
    super.dispose();
  }

  PrintOptions? get _validOptions {
    final body = parseIntegerDigits(_bodySize.text);
    final heading = parseIntegerDigits(_headingSize.text);
    if (body == null || heading == null ||
        body < PrintOptions.minSize ||
        body > PrintOptions.maxSize ||
        heading < PrintOptions.minSize ||
        heading > PrintOptions.maxSize) {
      return null;
    }
    return _options.copyWith(bodySizePt: body.toDouble(), titleSizePt: heading.toDouble());
  }

  PrintDocument _document(AppState app, PrintOptions o) {
    final available = app.studyUnits.map((unit) => unit.number).toSet();
    final units = (_units ?? app.studyUnitsOfTerm(app.activeTerm).toSet())
        .intersection(available)
        .toList()
      ..sort();
    final gradeLabel = app.activeGrade == 2 ? 'الثاني المتوسط' : 'الأول المتوسط';
    return _mode == QuestionPrintMode.summaryOnly
        ? PrintPlans.grammarSummary(
            curriculum: app.studyCurriculum,
            units: units,
            gradeLabel: gradeLabel,
          )
        : PrintPlans.studentQuestions(
            curriculum: app.studyCurriculum,
            bank: app.studyExamBank,
            units: units,
            sources: _sources,
            gradeLabel: gradeLabel,
          );
  }

  String _baseName(AppState app) {
    final units = (_units ?? const <int>{}).toList()..sort();
    final part = units.isEmpty ? 'term' : 'units_${units.join('-')}';
    final grade = app.activeGrade == 2 ? '2nd_Int' : '1st_Int';
    return _mode == QuestionPrintMode.summaryOnly
        ? 'English_${grade}_grammar_$part'
        : 'English_${grade}_review_$part';
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final availableUnits = app.studyUnits;
    final availableNumbers = availableUnits.map((unit) => unit.number).toSet();
    final selectedUnits = (_units ??= app.studyUnitsOfTerm(app.activeTerm).toSet())
        .intersection(availableNumbers);
    final options = _validOptions ?? const PrintOptions();
    final doc = _document(app, options);
    final isQuestions = _mode == QuestionPrintMode.questionsAnswers;

    Future<void> run(PrintDocumentAction action) => runPrintDocumentAction(
          context,
          document: doc,
          options: options,
          baseName: _baseName(app),
          action: action,
          subject: app.gradeShortName,
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('ملخص للطالب (PDF A4)'),
        actions: const <Widget>[TextScaleControls()],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: <Widget>[
          AppPage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                StudyModeNotice(
                  onOpenReference: app.activeGrade == 2
                      ? () => app.studyMode == StudyMode.handout
                          ? Grade2ReferenceScreen.openHandout(context)
                          : Grade2ReferenceScreen.openForMode(
                              context,
                              includeHandout: app.studyMode == StudyMode.full,
                            )
                      : null,
                ),
                SegmentedButton<QuestionPrintMode>(
                  segments: const <ButtonSegment<QuestionPrintMode>>[
                    ButtonSegment<QuestionPrintMode>(
                      value: QuestionPrintMode.questionsAnswers,
                      icon: Icon(Icons.quiz_outlined),
                      label: Text('أسئلة وأجوبة'),
                    ),
                    ButtonSegment<QuestionPrintMode>(
                      value: QuestionPrintMode.summaryOnly,
                      icon: Icon(Icons.rule),
                      label: Text('ملخص القواعد فقط'),
                    ),
                  ],
                  selected: <QuestionPrintMode>{_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    border: Border.all(color: scheme.secondary.withValues(alpha: 0.28)),
                  ),
                  child: Text(
                    isQuestions
                        ? 'اختر وحدة أو أكثر وأنماط الأسئلة الرسمية لطباعة بنك الأسئلة وفق النمط الرسمي بتنسيق A4 جاهز للطباعة أو الحفظ بصيغة PDF.'
                        : 'اختر وحدة أو أكثر لطباعة ملخص القواعد فقط (القواعد والأمثلة) بدون أسئلة، بتنسيق A4 جاهز للطباعة أو الحفظ بصيغة PDF. كل موضوع يظهر بخط سميك.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(
                  title: 'الوحدات',
                  subtitle: 'تم تحديد ${selectedUnits.length} من ${availableUnits.length}',
                  trailing: Wrap(
                    spacing: 4,
                    children: <Widget>[
                      for (final term in const <int>[1, 2])
                        ActionChip(
                          label: Text(AppState.termName(term)),
                          onPressed: () =>
                              setState(() => _units = app.studyUnitsOfTerm(term).toSet()),
                        ),
                      ActionChip(
                        label: const Text('الكل'),
                        onPressed: () =>
                            setState(() => _units = availableNumbers),
                      ),
                    ],
                  ),
                ),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final unit in availableUnits)
                      FilterChip(
                        label: Text('Unit ${unit.number}: ${unit.title}'),
                        selected: selectedUnits.contains(unit.number),
                        onSelected: (v) => setState(() {
                          v ? selectedUnits.add(unit.number) : selectedUnits.remove(unit.number);
                          _units = selectedUnits;
                        }),
                      ),
                  ],
                ),
                if (isQuestions) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeader(title: 'أنماط الأسئلة', subtitle: 'بترتيب أسئلة الورقة الرسمية'),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final source in printableSources)
                        FilterChip(
                          label: Text(source.label),
                          selected: _sources.contains(source),
                          onSelected: (v) => setState(() {
                            v ? _sources.add(source) : _sources.remove(source);
                          }),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  title: isQuestions ? 'إعدادات الخط والأجوبة النموذجية' : 'إعدادات الخط والتباعد',
                  accent: scheme.primary,
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (isQuestions)
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('تضمين الأجوبة النموذجية تحت كل سؤال'),
                            value: _options.showAnswers,
                            onChanged: (v) => setState(() => _options = _options.copyWith(showAnswers: v)),
                          ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('تقليل التباعد بين الأسطر'),
                          subtitle: const Text('لملخص أقصر بعدد صفحات أقل'),
                          value: _options.compact,
                          onChanged: (v) => setState(() => _options = _options.copyWith(compact: v)),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        DropdownButtonFormField<QuestionPrintFont>(
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'نوع الخط'),
                          initialValue: _options.font,
                          items: <DropdownMenuItem<QuestionPrintFont>>[
                            for (final f in QuestionPrintFont.values)
                              DropdownMenuItem<QuestionPrintFont>(
                                value: f,
                                child: Text(
                                  f.label,
                                  style: TextStyle(fontFamily: f.family),
                                ),
                              ),
                          ],
                          onChanged: (QuestionPrintFont? f) {
                            if (f != null) setState(() => _options = _options.copyWith(font: f));
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: TextField(
                                controller: _bodySize,
                                keyboardType: TextInputType.number,
                                textDirection: TextDirection.ltr,
                                inputFormatters: <TextInputFormatter>[
                                  FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩]')),
                                ],
                                decoration: const InputDecoration(labelText: 'حجم خط النص (٩–٢٤)'),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: TextField(
                                controller: _headingSize,
                                keyboardType: TextInputType.number,
                                textDirection: TextDirection.ltr,
                                inputFormatters: <TextInputFormatter>[
                                  FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩]')),
                                ],
                                decoration: const InputDecoration(labelText: 'حجم العناوين (٩–٢٤)'),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ],
                        ),
                        if (!isQuestions) ...<Widget>[
                          const SizedBox(height: AppSpacing.md),
                          Text('هوامش الصفحة', style: theme.textTheme.titleSmall),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: <Widget>[
                              for (final preset in SheetMarginPreset.values)
                                ChoiceChip(
                                  label: Text(preset.label),
                                  selected: _options.marginPreset == preset,
                                  onSelected: (v) =>
                                      setState(() => _options = _options.copyWith(marginPreset: preset)),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text('إطار الصفحة', style: theme.textTheme.titleSmall),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: <Widget>[
                              for (final style in SheetFrameStyle.values)
                                ChoiceChip(
                                  label: Text(style.label),
                                  selected: _options.frameStyle == style,
                                  onSelected: (v) =>
                                      setState(() => _options = _options.copyWith(frameStyle: style)),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  doc.isEmpty
                      ? !app.hasStudyContent
                          ? 'لا يوجد محتوى مهيكل في وضع «الملزمة»؛ الملزمة المرفقة هي مصدر الدراسة.'
                          : 'لا يوجد محتوى بهذه الاختيارات'
                      : 'سيحتوي الملخص على ${doc.sections.length} وحدة'
                          '${isQuestions ? ' و${doc.itemCount} سؤالاً' : ''}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: doc.isEmpty ? null : () => run(PrintDocumentAction.print),
                      icon: const Icon(Icons.print_outlined),
                      label: const Text('طباعة / معاينة'),
                    ),
                    OutlinedButton.icon(
                      onPressed: doc.isEmpty ? null : () => run(PrintDocumentAction.pdf),
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: const Text('تصدير PDF'),
                    ),
                    OutlinedButton.icon(
                      onPressed: doc.isEmpty ? null : () => run(PrintDocumentAction.docx),
                      icon: const Icon(Icons.description_outlined),
                      label: const Text('تصدير Word'),
                    ),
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
