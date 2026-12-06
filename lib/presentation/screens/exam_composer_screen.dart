import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../../core/widgets/section_header.dart';
import '../../domain/models/exam.dart';
import '../../domain/models/saved_exam.dart';
import '../state/app_state.dart';
import '../state/exam_composer.dart';
import '../widgets/exam_export.dart';
import '../widgets/exam_paper_preview.dart';
import '../widgets/snack.dart';
import '../widgets/synced_text_field.dart';

/// «مولّد الأسئلة»: builds a paper in the official ministerial layout, lets
/// the teacher edit every line, previews it live and exports Word/PDF.
class ExamComposerScreen extends StatefulWidget {
  const ExamComposerScreen({super.key, required this.composer});

  final ExamComposer composer;

  /// Starts a new paper (offers to restore an unsaved draft first).
  static Future<void> openNew(BuildContext context) async {
    final app = AppScope.read(context);
    ExamComposer? composer;
    final draft = ExamComposer.fromDraft(app);
    if (draft != null) {
      final restore = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('مسودة سابقة'),
          content: const Text('لديك ورقة أسئلة من إصدار سابق لم تُحفظ في «أسئلتي المحفوظة». هل تريد متابعتها؟'),
          actions: <Widget>[
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('ورقة جديدة')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('متابعة المسودة')),
          ],
        ),
      );
      if (restore == null) return;
      if (restore) composer = draft;
    }
    if (!context.mounted) return;
    if (composer == null) {
      final templates = app.examBank.templates;
      if (templates.isEmpty) {
        showSnack(context, 'لا توجد قوالب أسئلة');
        return;
      }
      final template = templates.length == 1
          ? templates.first
          : await showDialog<ExamTemplate>(
              context: context,
              builder: (context) => SimpleDialog(
                title: const Text('اختر نموذج الورقة'),
                children: <Widget>[
                  for (final t in templates)
                    SimpleDialogOption(
                      onPressed: () => Navigator.pop(context, t),
                      child: ListTile(
                        title: Text(t.label),
                        subtitle: Text(t.description),
                        trailing: Text('${t.paper.totalDegree} درجة'),
                      ),
                    ),
                ],
              ),
            );
      if (template == null || !context.mounted) return;
      composer = ExamComposer.fromTemplate(app, template);
      composer.generate();
    }
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ExamComposerScreen(composer: composer!),
    ));
  }

  static Future<void> openSaved(BuildContext context, SavedExam exam) {
    final composer = ExamComposer.fromSaved(AppScope.read(context), exam);
    return Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ExamComposerScreen(composer: composer),
    ));
  }

  @override
  State<ExamComposerScreen> createState() => _ExamComposerScreenState();
}

class _ExamComposerScreenState extends State<ExamComposerScreen> {
  ExamComposer get c => widget.composer;
  bool _previewAnswers = false;

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  double _zoom = 1;

  Future<void> _rename() async {
    final controller = TextEditingController(text: c.title);
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إعادة تسمية الورقة'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'اسم الورقة',
            helperText: 'اتركه فارغاً لاستعمال عنوان الامتحان والوحدات',
          ),
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('حفظ')),
        ],
      ),
    );
    controller.dispose();
    if (title == null) return;
    await c.saveAs(title);
    if (mounted) showSnack(context, 'تم حفظ الورقة في «أسئلتي المحفوظة»');
  }

  void _openFullScreen() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _FullScreenPreview(paper: c.paper, withAnswers: _previewAnswers),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final wide = MediaQuery.sizeOf(context).width >= AppLayout.wideBreakpoint;
        final editor = _Editor(composer: c);
        final preview = ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: <Widget>[
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: <Widget>[
                Text('معاينة ورقة A4 • المجموع الكلي: ${c.paper.totalDegree} درجة',
                    style: Theme.of(context).textTheme.titleSmall),
                IconButton(
                  tooltip: 'تصغير',
                  icon: const Icon(Icons.zoom_out),
                  onPressed: _zoom <= 0.61 ? null : () => setState(() => _zoom = (_zoom - 0.2).clamp(0.6, 2.4)),
                ),
                Text('${(_zoom * 100).round()}٪'),
                IconButton(
                  tooltip: 'تكبير',
                  icon: const Icon(Icons.zoom_in),
                  onPressed: _zoom >= 2.39 ? null : () => setState(() => _zoom = (_zoom + 0.2).clamp(0.6, 2.4)),
                ),
                IconButton(
                  tooltip: 'ملء العرض',
                  icon: const Icon(Icons.fit_screen_outlined),
                  onPressed: _zoom == 1 ? null : () => setState(() => _zoom = 1),
                ),
                IconButton(
                  tooltip: 'عرض بكامل الشاشة',
                  icon: const Icon(Icons.fullscreen),
                  onPressed: _openFullScreen,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text('الأجوبة'),
                    Switch(value: _previewAnswers, onChanged: (v) => setState(() => _previewAnswers = v)),
                  ],
                ),
              ],
            ),
            ExamPaperPreview(paper: c.paper, withAnswers: _previewAnswers, zoom: _zoom),
          ],
        );
        final actions = <Widget>[
          IconButton(
            tooltip: 'تراجع',
            icon: const Icon(Icons.undo),
            onPressed: c.canUndo ? c.undo : null,
          ),
          IconButton(
            tooltip: 'إعادة',
            icon: const Icon(Icons.redo),
            onPressed: c.canRedo ? c.redo : null,
          ),
          IconButton(
            tooltip: 'إعادة تسمية الورقة',
            icon: const Icon(Icons.drive_file_rename_outline),
            onPressed: _rename,
          ),
          PopupMenuButton<ExamExportAction>(
            tooltip: 'تصدير',
            icon: const Icon(Icons.ios_share),
            onSelected: (action) => runExamExport(context, c.paper, action),
            itemBuilder: (context) => <PopupMenuEntry<ExamExportAction>>[
              for (final a in ExamExportAction.values)
                PopupMenuItem<ExamExportAction>(
                  value: a,
                  child: ListTile(leading: Icon(a.icon), title: Text(a.label), dense: true),
                ),
            ],
          ),
        ];
        final title = Text(c.isSaved && c.title.isNotEmpty ? c.title : 'مولّد الأسئلة',
            overflow: TextOverflow.ellipsis);
        if (wide) {
          return Scaffold(
            appBar: AppBar(title: title, actions: actions),
            body: Row(
              children: <Widget>[
                Expanded(flex: 5, child: editor),
                const VerticalDivider(width: 1),
                Expanded(
                  flex: 5,
                  child: ColoredBox(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: preview,
                  ),
                ),
              ],
            ),
          );
        }
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: title,
              actions: actions,
              bottom: const TabBar(tabs: <Widget>[
                Tab(icon: Icon(Icons.edit_note), text: 'تحرير'),
                Tab(icon: Icon(Icons.visibility_outlined), text: 'معاينة'),
              ]),
            ),
            body: TabBarView(
              children: <Widget>[
                editor,
                ColoredBox(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: preview,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Editor extends StatelessWidget {
  const _Editor({required this.composer});

  final ExamComposer composer;

  @override
  Widget build(BuildContext context) {
    final c = composer;
    final paper = c.paper;
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xxl),
      children: <Widget>[
        _AutosaveBanner(composer: c),
        const SizedBox(height: AppSpacing.sm),
        // ---------------------------------------------------------------- units
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SectionHeader(
                  title: 'التوليد الذكي للامتحان',
                  subtitle: 'ولّد نسخة امتحانية متوازنة ومتجددة من بنك الأسئلة بضغطة واحدة، بترتيب الأسئلة الوزارية ودرجاتها',
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    ActionChip(
                      label: const Text('الفصل الأول (1–4)'),
                      onPressed: () => c.setUnits(const <int>[1, 2, 3, 4]),
                    ),
                    ActionChip(
                      label: const Text('الفصل الثاني (5–8)'),
                      onPressed: () => c.setUnits(const <int>[5, 6, 7, 8]),
                    ),
                    ActionChip(
                      label: const Text('المنهج كاملاً'),
                      onPressed: () => c.setUnits(const <int>[]),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    for (final u in app.curriculum.units)
                      FilterChip(
                        label: Text('Unit ${u.number}'),
                        selected: paper.units.contains(u.number),
                        onSelected: (v) {
                          final units = List<int>.of(paper.units);
                          v ? units.add(u.number) : units.remove(u.number);
                          c.setUnits(units);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  paper.units.isEmpty ? 'تشمل الورقة كل الوحدات' : 'الوحدات المختارة: ${(List<int>.of(paper.units)..sort()).join('، ')}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: c.generate,
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('توليد ورقة جديدة'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    if (app.examBank.templates.length > 1)
                      PopupMenuButton<ExamTemplate>(
                        tooltip: 'تغيير النموذج',
                        icon: const Icon(Icons.dashboard_customize_outlined),
                        onSelected: (t) {
                          c.applyTemplate(t);
                          c.generate();
                        },
                        itemBuilder: (context) => <PopupMenuEntry<ExamTemplate>>[
                          for (final t in app.examBank.templates)
                            PopupMenuItem<ExamTemplate>(value: t, child: Text(t.label)),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _HeaderEditor(composer: c),
        const SizedBox(height: AppSpacing.md),
        _StyleEditor(composer: c),
        const SizedBox(height: AppSpacing.md),
        for (var qi = 0; qi < paper.questions.length; qi++) ...<Widget>[
          _QuestionEditor(composer: c, qi: qi),
          const SizedBox(height: AppSpacing.md),
        ],
        OutlinedButton.icon(
          onPressed: c.addCustomQuestion,
          icon: const Icon(Icons.add),
          label: const Text('إضافة سؤال يدوي'),
        ),
      ],
    );
  }
}

class _HeaderEditor extends StatelessWidget {
  const _HeaderEditor({required this.composer});

  final ExamComposer composer;

  @override
  Widget build(BuildContext context) {
    final h = composer.paper.header;
    void set(ExamHeader next) => composer.updateHeader(next);
    final names = List<String>.of(h.teacherNames);
    Widget field(String label, String value, ValueChanged<String> onChanged, {bool english = true}) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: SyncedTextField(
            value: value,
            label: label,
            english: english,
            onChanged: onChanged,
          ),
        );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        leading: const Icon(Icons.badge_outlined),
        title: const Text('رأس الورقة والتوقيع'),
        subtitle: Text('${h.examTitle} ${h.academicYear} • ${h.roleLine}', textDirection: TextDirection.ltr,
            textAlign: TextAlign.right, maxLines: 1, overflow: TextOverflow.ellipsis),
        childrenPadding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        children: <Widget>[
          field('المدرسة', h.schoolLabel, (v) => set(h.copyWith(schoolLabel: v))),
          field('التاريخ', h.dateLabel, (v) => set(h.copyWith(dateLabel: v))),
          field('عنوان الامتحان', h.examTitle, (v) => set(h.copyWith(examTitle: v))),
          field('السنة الدراسية', h.academicYear, (v) => set(h.copyWith(academicYear: v))),
          field('الصف', h.gradeLine, (v) => set(h.copyWith(gradeLine: v))),
          field('الدور', h.roleLine, (v) => set(h.copyWith(roleLine: v))),
          field('الوقت (اختياري)', h.timeLine, (v) => set(h.copyWith(timeLine: v))),
          field('العبارة الختامية', h.closingLine, (v) => set(h.copyWith(closingLine: v))),
          field('عنوان التوقيع', h.teacherTitle, (v) => set(h.copyWith(teacherTitle: v)), english: false),
          for (var i = 0; i < names.length; i++)
            Row(
              children: <Widget>[
                Expanded(
                  child: field('اسم المدرس ${i + 1}', names[i], (v) {
                    final next = List<String>.of(names);
                    next[i] = v;
                    set(h.copyWith(teacherNames: next));
                  }, english: false),
                ),
                IconButton(
                  tooltip: 'حذف',
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: names.length <= 1
                      ? null
                      : () => set(h.copyWith(teacherNames: List<String>.of(names)..removeAt(i))),
                ),
              ],
            ),
          if (names.length < 3)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => set(h.copyWith(teacherNames: <String>[...names, ''])),
                icon: const Icon(Icons.person_add_alt),
                label: const Text('إضافة مدرس'),
              ),
            ),
        ],
      ),
    );
  }
}

class _StyleEditor extends StatelessWidget {
  const _StyleEditor({required this.composer});

  final ExamComposer composer;

  @override
  Widget build(BuildContext context) {
    final style = composer.paper.style;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.text_fields),
                const SizedBox(width: AppSpacing.sm),
                const Text('الخط'),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SegmentedButton<ExamFont>(
                    segments: <ButtonSegment<ExamFont>>[
                      for (final f in ExamFont.values)
                        ButtonSegment<ExamFont>(value: f, label: Text(f.label)),
                    ],
                    selected: <ExamFont>{style.font},
                    onSelectionChanged: (s) => composer.updateStyle(style.copyWith(font: s.first)),
                  ),
                ),
              ],
            ),
            Row(
              children: <Widget>[
                Text('حجم الخط: ${style.bodySizePt.toStringAsFixed(1)}'),
                Expanded(
                  child: Slider(
                    value: style.bodySizePt,
                    min: 10,
                    max: 14,
                    divisions: 8,
                    label: style.bodySizePt.toStringAsFixed(1),
                    onChanged: (v) => composer.updateStyle(style.copyWith(bodySizePt: v)),
                  ),
                ),
              ],
            ),
            const Divider(),
            Text('تباعد الأسئلة والفقرات', style: Theme.of(context).textTheme.titleSmall),
            _spacingSlider(
              label: 'تباعد الأسطر: ${style.lineSpacing.toStringAsFixed(2)}',
              value: style.lineSpacing,
              min: ExamStyle.minLineSpacing,
              max: ExamStyle.maxLineSpacing,
              divisions: 8,
              onChanged: (v) => composer.updateStyle(style.copyWith(lineSpacing: v)),
            ),
            _spacingSlider(
              label: 'المسافة بين الفقرات: ${style.itemSpacingPt.round()} نقطة',
              value: style.itemSpacingPt,
              min: 0,
              max: ExamStyle.maxItemSpacing,
              divisions: 12,
              onChanged: (v) => composer.updateStyle(style.copyWith(itemSpacingPt: v)),
            ),
            _spacingSlider(
              label: 'المسافة بين الأسئلة: ${style.questionSpacingPt.round()} نقطة',
              value: style.questionSpacingPt,
              min: 0,
              max: ExamStyle.maxQuestionSpacing,
              divisions: 12,
              onChanged: (v) => composer.updateStyle(style.copyWith(questionSpacingPt: v)),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: style.isCompactSpacing ? null : () => composer.updateStyle(style.compactSpacing()),
                icon: const Icon(Icons.compress),
                label: const Text('استعادة التباعد المضغوط (مثل الورقة الوزارية)'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _spacingSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) =>
      Row(
        children: <Widget>[
          SizedBox(width: 190, child: Text(label)),
          Expanded(
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      );
}

/// «تم حفظ آخر تعديل تلقائياً في أسئلتي المحفوظة».
class _AutosaveBanner extends StatelessWidget {
  const _AutosaveBanner({required this.composer});

  final ExamComposer composer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final saved = composer.lastSavedAt;
    final text = saved == null
        ? 'تُحفظ الورقة تلقائياً في «أسئلتي المحفوظة» عند أول تعديل'
        : 'تم حفظ آخر تعديل تلقائياً في «أسئلتي المحفوظة» • '
            '${formatSavedTimestamp(saved)} • النسخة ${composer.revision}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        children: <Widget>[
          Icon(saved == null ? Icons.cloud_queue : Icons.cloud_done_outlined, size: 18),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}

/// Pinch-to-zoom A4 preview on its own page.
class _FullScreenPreview extends StatelessWidget {
  const _FullScreenPreview({required this.paper, required this.withAnswers});

  final ExamPaper paper;
  final bool withAnswers;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      appBar: AppBar(title: Text('معاينة ورقة A4 • ${paper.totalDegree} درجة')),
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      body: InteractiveViewer(
        constrained: false,
        minScale: 0.5,
        maxScale: 5,
        boundaryMargin: const EdgeInsets.all(240),
        child: SizedBox(
          width: width,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ExamPaperPreview(paper: paper, withAnswers: withAnswers),
          ),
        ),
      ),
    );
  }
}

class _QuestionEditor extends StatelessWidget {
  const _QuestionEditor({required this.composer, required this.qi});

  final ExamComposer composer;
  final int qi;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = composer.paper.questions[qi];
    final count = composer.paper.questions.length;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        initiallyExpanded: false,
        leading: CircleAvatar(child: Text('Q${qi + 1}')),
        title: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(q.title, style: theme.textTheme.titleSmall?.copyWith(fontFamily: 'Arimo'),
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        subtitle: Text('${q.degree} درجة • ${q.parts.fold<int>(0, (s, p) => s + p.items.length)} فقرة'),
        childrenPadding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: SyncedTextField(
                  value: q.title,
                  label: 'عنوان السؤال',
                  onChanged: (v) => composer.updateQuestion(qi, q.copyWith(title: v)),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: 84,
                child: SyncedTextField(
                  value: '${q.degree}',
                  label: 'الدرجة',
                  keyboardType: TextInputType.number,
                  onChanged: (v) {
                    final n = int.tryParse(v.trim());
                    if (n != null) composer.updateQuestion(qi, q.copyWith(degree: n));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SyncedTextField(
            value: q.heading,
            label: 'عنوان فوق السؤال (اختياري)',
            onChanged: (v) => composer.updateQuestion(qi, q.copyWith(heading: v)),
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('إظهار الدرجة'),
                  value: q.showDegree,
                  onChanged: (v) => composer.updateQuestion(qi, q.copyWith(showDegree: v ?? true)),
                ),
              ),
              IconButton(
                tooltip: 'تحريك للأعلى',
                icon: const Icon(Icons.arrow_upward),
                onPressed: qi == 0 ? null : () => composer.moveQuestion(qi, qi - 1),
              ),
              IconButton(
                tooltip: 'تحريك للأسفل',
                icon: const Icon(Icons.arrow_downward),
                onPressed: qi == count - 1 ? null : () => composer.moveQuestion(qi, qi + 1),
              ),
              IconButton(
                tooltip: 'حذف السؤال',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => composer.removeQuestion(qi),
              ),
            ],
          ),
          for (var pi = 0; pi < q.parts.length; pi++) _PartEditor(composer: composer, qi: qi, pi: pi),
        ],
      ),
    );
  }
}

class _PartEditor extends StatelessWidget {
  const _PartEditor({required this.composer, required this.qi, required this.pi});

  final ExamComposer composer;
  final int qi;
  final int pi;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final part = composer.paper.questions[qi].parts[pi];
    final fromBank = part.source != ExamSource.custom;
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Chip(
                visualDensity: VisualDensity.compact,
                label: Text('${part.label.isEmpty ? '' : '${part.label} • '}${part.source.label}'),
              ),
              const Spacer(),
              if (fromBank)
                TextButton.icon(
                  onPressed: () => composer.regeneratePart(qi, pi),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('توليد هذا الجزء'),
                ),
            ],
          ),
          SyncedTextField(
            value: part.instruction,
            label: pi == 0 ? 'التعليمة (مثل: (Choose 5))' : 'نص الجزء',
            onChanged: (v) => composer.updatePart(qi, pi, part.copyWith(instruction: v)),
          ),
          if (part.source == ExamSource.passage || part.hasPassage) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            SyncedTextField(
              value: part.passage.join('\n'),
              label: 'نص القطعة',
              maxLines: 8,
              onChanged: (v) => composer.updatePart(qi, pi, part.copyWith(passage: v.split('\n'))),
            ),
          ],
          if (part.source == ExamSource.vocabulary || part.wordBox.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            SyncedTextField(
              value: part.wordBox.join(' – '),
              label: 'صندوق الكلمات (افصل بـ – )',
              onChanged: (v) => composer.updatePart(
                qi,
                pi,
                part.copyWith(
                  wordBox: v.split(RegExp(r'\s*[–\-,،]\s*')).where((w) => w.trim().isNotEmpty).toList(),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          for (var ii = 0; ii < part.items.length; ii++)
            _ItemEditor(composer: composer, qi: qi, pi: pi, ii: ii, canReplace: fromBank),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => composer.addItem(qi, pi),
              icon: const Icon(Icons.add),
              label: const Text('إضافة فقرة'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemEditor extends StatelessWidget {
  const _ItemEditor({
    required this.composer,
    required this.qi,
    required this.pi,
    required this.ii,
    required this.canReplace,
  });

  final ExamComposer composer;
  final int qi;
  final int pi;
  final int ii;
  final bool canReplace;

  @override
  Widget build(BuildContext context) {
    final part = composer.paper.questions[qi].parts[pi];
    final item = part.items[ii];
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: SizedBox(width: 26, child: Text('${ii + 1}.', textAlign: TextAlign.center)),
          ),
          Expanded(
            child: Column(
              children: <Widget>[
                SyncedTextField(
                  value: item.text,
                  label: 'الفقرة',
                  maxLines: 3,
                  onChanged: (v) => composer.updateItem(qi, pi, ii, item.copyWith(text: v)),
                ),
                const SizedBox(height: 4),
                SyncedTextField(
                  value: item.answer,
                  label: 'الجواب',
                  dense: true,
                  onChanged: (v) => composer.updateItem(qi, pi, ii, item.copyWith(answer: v)),
                ),
              ],
            ),
          ),
          Column(
            children: <Widget>[
              if (canReplace)
                IconButton(
                  tooltip: 'استبدال من البنك',
                  icon: const Icon(Icons.swap_horiz),
                  onPressed: () {
                    if (!composer.replaceItem(qi, pi, ii)) {
                      showSnack(context, 'لا توجد فقرات بديلة في البنك لهذه الوحدات');
                    }
                  },
                ),
              PopupMenuButton<String>(
                tooltip: 'المزيد',
                onSelected: (v) {
                  switch (v) {
                    case 'up':
                      composer.moveItem(qi, pi, ii, ii - 1);
                    case 'down':
                      composer.moveItem(qi, pi, ii, ii + 1);
                    case 'pick':
                      _pick(context);
                    case 'delete':
                      composer.removeItem(qi, pi, ii);
                  }
                },
                itemBuilder: (context) => <PopupMenuEntry<String>>[
                  if (canReplace) const PopupMenuItem<String>(value: 'pick', child: Text('اختيار من البنك…')),
                  if (ii > 0) const PopupMenuItem<String>(value: 'up', child: Text('تحريك للأعلى')),
                  if (ii < part.items.length - 1)
                    const PopupMenuItem<String>(value: 'down', child: Text('تحريك للأسفل')),
                  const PopupMenuItem<String>(value: 'delete', child: Text('حذف')),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final options = composer.alternativesFor(qi, pi);
    if (options.isEmpty) {
      showSnack(context, 'لا توجد فقرات بديلة في البنك لهذه الوحدات');
      return;
    }
    final picked = await showModalBottomSheet<BankItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _BankPicker(options: options),
    );
    if (picked != null) composer.replaceItem(qi, pi, ii, withItem: picked);
  }
}


/// «بنك الأسئلة»: searchable, unit-filtered list of replacement items.
class _BankPicker extends StatefulWidget {
  const _BankPicker({required this.options});

  final List<BankItem> options;

  @override
  State<_BankPicker> createState() => _BankPickerState();
}

class _BankPickerState extends State<_BankPicker> {
  String _query = '';
  int? _unit;

  @override
  Widget build(BuildContext context) {
    final units = widget.options.map((o) => o.unit).toSet().toList()..sort();
    final q = _query.trim().toLowerCase();
    final visible = widget.options.where((o) {
      if (_unit != null && o.unit != _unit) return false;
      if (q.isEmpty) return true;
      return o.text.toLowerCase().contains(q) ||
          o.answer.toLowerCase().contains(q) ||
          o.tag.toLowerCase().contains(q);
    }).toList(growable: false);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      builder: (context, controller) => Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'ابحث في بنك الأسئلة…',
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
              children: <Widget>[
                ChoiceChip(
                  label: Text('الكل (${widget.options.length})'),
                  selected: _unit == null,
                  onSelected: (_) => setState(() => _unit = null),
                ),
                for (final u in units) ...<Widget>[
                  const SizedBox(width: 6),
                  ChoiceChip(
                    label: Text(u == 0 ? 'عام' : 'Unit $u'),
                    selected: _unit == u,
                    onSelected: (_) => setState(() => _unit = u),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? const Center(child: Text('لا توجد فقرات مطابقة'))
                : ListView.builder(
                    controller: controller,
                    itemCount: visible.length,
                    itemBuilder: (context, i) {
                      final o = visible[i];
                      return ListTile(
                        title: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(o.text, style: const TextStyle(fontFamily: 'Arimo')),
                        ),
                        subtitle: Text(<String>[
                          if (o.unit > 0) 'Unit ${o.unit}',
                          if (o.tag.isNotEmpty) o.tag,
                          if (o.answer.isNotEmpty) 'الجواب: ${o.answer}',
                        ].join(' • ')),
                        onTap: () => Navigator.pop(context, o),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
