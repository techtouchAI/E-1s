import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/section_header.dart';
import '../../domain/models/exam.dart';
import '../../domain/models/print_document.dart';
import '../../domain/services/print_plans.dart';
import '../state/app_state.dart';
import '../widgets/print_document_export.dart';
import '../widgets/text_scale_controls.dart';

enum SummaryMode { questions, grammar }

/// «ملخص للطالب»: pick units, question patterns and print options, then
/// print or export a revision sheet (questions with model answers, or the
/// grammar summaries only).
class StudentSummaryScreen extends StatefulWidget {
  const StudentSummaryScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const StudentSummaryScreen()),
      );

  @override
  State<StudentSummaryScreen> createState() => _StudentSummaryScreenState();
}

class _StudentSummaryScreenState extends State<StudentSummaryScreen> {
  SummaryMode _mode = SummaryMode.questions;
  Set<int>? _units;
  final Set<ExamSource> _sources = printableSources.toSet();
  PrintOptions _options = const PrintOptions();

  PrintDocument _document(AppState app) {
    final units = (_units ?? app.termUnitNumbers.toSet()).toList()..sort();
    return _mode == SummaryMode.grammar
        ? PrintPlans.grammarSummary(curriculum: app.curriculum, units: units)
        : PrintPlans.studentQuestions(
            curriculum: app.curriculum,
            bank: app.examBank,
            units: units,
            sources: _sources,
          );
  }

  String _baseName() {
    final units = (_units ?? const <int>{}).toList()..sort();
    final part = units.isEmpty ? 'term' : 'units_${units.join('-')}';
    return _mode == SummaryMode.grammar ? 'English_1st_Int_grammar_$part' : 'English_1st_Int_review_$part';
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final units = _units ??= app.termUnitNumbers.toSet();
    final doc = _document(app);

    Future<void> run(PrintDocumentAction action) => runPrintDocumentAction(
          context,
          document: doc,
          options: _options,
          baseName: _baseName(),
          action: action,
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('ملخص للطالب'),
        actions: const <Widget>[TextScaleControls()],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: <Widget>[
          AppPage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SectionHeader(
                  title: 'نوع الملخص',
                  subtitle: 'أسئلة وأجوبة نموذجية من بنك الأسئلة، أو ملخص القواعد فقط',
                ),
                SegmentedButton<SummaryMode>(
                  segments: const <ButtonSegment<SummaryMode>>[
                    ButtonSegment<SummaryMode>(
                      value: SummaryMode.questions,
                      icon: Icon(Icons.quiz_outlined),
                      label: Text('أسئلة وأجوبة'),
                    ),
                    ButtonSegment<SummaryMode>(
                      value: SummaryMode.grammar,
                      icon: Icon(Icons.rule),
                      label: Text('ملخص القواعد فقط'),
                    ),
                  ],
                  selected: <SummaryMode>{_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  title: 'الوحدات',
                  subtitle: 'تم تحديد ${units.length} من ${app.curriculum.units.length}',
                  trailing: Wrap(
                    spacing: 4,
                    children: <Widget>[
                      for (final term in const <int>[1, 2])
                        ActionChip(
                          label: Text(AppState.termName(term)),
                          onPressed: () => setState(
                              () => _units = app.unitsOfTerm(term).map((u) => u.number).toSet()),
                        ),
                      ActionChip(
                        label: const Text('الكل'),
                        onPressed: () =>
                            setState(() => _units = app.curriculum.units.map((u) => u.number).toSet()),
                      ),
                    ],
                  ),
                ),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final unit in app.curriculum.units)
                      FilterChip(
                        label: Text('Unit ${unit.number}: ${unit.title}'),
                        selected: units.contains(unit.number),
                        onSelected: (v) => setState(() {
                          v ? units.add(unit.number) : units.remove(unit.number);
                        }),
                      ),
                  ],
                ),
                if (_mode == SummaryMode.questions) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeader(title: 'أنماط الأسئلة', subtitle: 'بترتيب أسئلة الورقة الوزارية'),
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
                const SectionHeader(title: 'خيارات الطباعة'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: <Widget>[
                        if (_mode == SummaryMode.questions)
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('إظهار الأجوبة النموذجية'),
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
                        _slider(
                          'حجم خط المتن: ${_options.bodySizePt.round()}',
                          _options.bodySizePt,
                          PrintOptions.minSize,
                          18,
                          (v) => setState(() => _options = _options.copyWith(bodySizePt: v)),
                        ),
                        _slider(
                          'حجم خط العناوين: ${_options.titleSizePt.round()}',
                          _options.titleSizePt,
                          10,
                          PrintOptions.maxSize,
                          (v) => setState(() => _options = _options.copyWith(titleSizePt: v)),
                        ),
                        _slider(
                          'هوامش الصفحة: ${_options.marginPt.round()} نقطة',
                          _options.marginPt,
                          18,
                          72,
                          (v) => setState(() => _options = _options.copyWith(marginPt: v)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  doc.isEmpty
                      ? 'لا يوجد محتوى بهذه الاختيارات'
                      : 'سيحتوي الملخص على ${doc.sections.length} وحدة'
                          '${_mode == SummaryMode.questions ? ' و${doc.itemCount} سؤالاً' : ''}',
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

  Widget _slider(String label, double value, double min, double max, ValueChanged<double> onChanged) => Row(
        children: <Widget>[
          SizedBox(width: 170, child: Text(label)),
          Expanded(
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: (max - min).round(),
              onChanged: onChanged,
            ),
          ),
        ],
      );
}
