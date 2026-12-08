import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/section_header.dart';
import '../../data/docx/plan_docx_builder.dart';
import '../../data/local/file_exporter.dart';
import '../../data/pdf/plan_pdf.dart';
import '../../domain/models/plan.dart';
import '../state/app_state.dart';
import '../widgets/app_bar_title.dart';
import '../widgets/english_text.dart';
import '../widgets/snack.dart';
import '../widgets/synced_text_field.dart';

Future<void> _exportDaily(BuildContext context, List<LessonPlan> plans, String baseName, ExportFormat format) {
  final state = AppScope.read(context).planState;
  final header = state.header;
  return runWithProgress(
    context,
    () async {
      final bytes = format == ExportFormat.docx
          ? await PlanDocxBuilder.daily(plans, header, sheet: state.sheet)
          : await PlanPdf.daily(plans, header, sheet: state.sheet);
      final outcome = await FileExporter.save(bytes, baseName: baseName, format: format);
      return _planExportMessage(outcome);
    },
    preparingMessage: 'Preparing the daily plan…',
    errorMessage: (error) => 'Could not export the daily plan: $error',
  );
}

String _planExportMessage(ExportOutcome outcome) => switch (outcome.kind) {
      ExportOutcomeKind.savedToFile => 'Saved: ${outcome.filePath ?? ''}',
      ExportOutcomeKind.shared => 'The file is ready to share.',
      ExportOutcomeKind.cancelled => 'Export cancelled.',
    };

void _previewCurrentPlan(BuildContext context, AppState app, LessonPlan plan) {
  PlanPreviewScreen.open(
    context,
    'Daily Plan Preview',
    () => PlanPdf.daily(<LessonPlan>[app.lessonPlan(plan.lessonId) ?? plan],
        app.planState.header, sheet: app.planState.sheet),
    'daily_plan_${plan.lessonId}',
  );
}

/// A4 print preview of plans with the current sheet settings.
class PlanPreviewScreen extends StatelessWidget {
  const PlanPreviewScreen({super.key, required this.title, required this.builder, required this.fileName});

  final String title;
  final Future<Uint8List> Function() builder;
  final String fileName;

  static Future<void> open(BuildContext context, String title, Future<Uint8List> Function() builder, String fileName) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => PlanPreviewScreen(title: title, builder: builder, fileName: fileName),
      ));

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: <Widget>[
            IconButton(
              tooltip: 'Page Settings',
              icon: const Icon(Icons.tune),
              onPressed: () => _PlansAppBar.openSheetSettings(context),
            ),
          ],
        ),
        body: PdfPreview(
          // Rebuild when the sheet settings change.
          key: ValueKey<int>(AppScope.of(context).planState.sheet.toJson().toString().hashCode),
          build: (_) => builder(),
          canChangeOrientation: false,
          canChangePageFormat: false,
          canDebug: false,
          pdfFileName: '$fileName.pdf',
        ),
      ),
    );
  }
}

/// English-only daily and annual teaching plans.
class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: _PlansAppBar(),
          body: TabBarView(children: <Widget>[_DailyTab(), _AnnualTab()]),
        ),
      ),
    );
  }
}

class _PlansAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _PlansAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + kTextTabBarHeight);

  static Future<void> openSheetSettings(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => const Directionality(
          textDirection: TextDirection.ltr,
          child: _SheetSettingsSheet(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return AppBar(
      title: const AppBarTitle(text: 'Teaching Plans'),
      actions: <Widget>[
        IconButton(
          tooltip: 'Plan Page Settings',
          icon: const Icon(Icons.tune),
          onPressed: () => openSheetSettings(context),
        ),
        PopupMenuButton<String>(
          tooltip: 'More',
          onSelected: (v) async {
            if (v != 'reset') return;
            final ok = await showDialog<bool>(
              context: context,
              builder: (context) => Directionality(
                textDirection: TextDirection.ltr,
                child: AlertDialog(
                  title: const Text('Reset all plans?'),
                  content: Text(
                    'Your edits to ${app.editedPlanCount} daily plans will be removed and the original plans restored. '
                    'School details and page settings will remain unchanged.',
                  ),
                  actions: <Widget>[
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Reset')),
                  ],
                ),
              ),
            );
            if (ok == true) {
              app.resetAllPlans();
              if (context.mounted) showSnack(context, 'All plans have been restored to their original versions.');
            }
          },
          itemBuilder: (context) => <PopupMenuEntry<String>>[
            PopupMenuItem<String>(
              value: 'reset',
              enabled: app.editedPlanCount > 0,
              child: Text('Reset all plans (${app.editedPlanCount} edited)'),
            ),
          ],
        ),
        IconButton(
          tooltip: 'Plan Details (School and Teacher)',
          icon: const Icon(Icons.badge_outlined),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (_) => const Directionality(
              textDirection: TextDirection.ltr,
              child: _HeaderSheet(),
            ),
          ),
        ),
      ],
      bottom: const TabBar(tabs: <Widget>[Tab(text: 'Daily Plan'), Tab(text: 'Annual Plan')]),
    );
  }
}

class _HeaderSheet extends StatelessWidget {
  const _HeaderSheet();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final h = app.planState.header;
    Widget field(String label, String value, PlanHeader Function(String) next) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: SyncedTextField(
            value: value,
            label: label,
            english: true,
            onChanged: (v) => app.setPlanHeader(next(v)),
          ),
        );
    return Padding(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.lg, 0, AppSpacing.lg, MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionHeader(title: 'Details printed on the plans'),
          field('School', h.school, (v) => h.copyWith(school: v)),
          field('Teacher', h.teacher, (v) => h.copyWith(teacher: v)),
          field('Class', h.className, (v) => h.copyWith(className: v)),
          field('Section', h.section, (v) => h.copyWith(section: v)),
          field('Date', h.date, (v) => h.copyWith(date: v)),
        ],
      ),
    );
  }
}

class _SheetSettingsSheet extends StatelessWidget {
  const _SheetSettingsSheet();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final sheet = app.planState.sheet;
    void update(PlanSheetSettings next) => app.setPlanSheet(next);
    Widget flag(String label, bool value, PlanSheetSettings Function(bool) next) => SwitchListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          value: value,
          onChanged: (v) => update(next(v)),
        );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SectionHeader(
              title: 'Plan Page Settings',
              subtitle: 'Applied to the preview and Word/PDF exports',
            ),
            Row(
              children: <Widget>[
                SizedBox(width: 120, child: Text('Font size: ${sheet.fontSizePt.toStringAsFixed(1)} pt')),
                Expanded(
                  child: Slider(
                    value: sheet.fontSizePt,
                    min: PlanSheetSettings.minFontSize,
                    max: PlanSheetSettings.maxFontSize,
                    divisions: 10,
                    onChanged: (v) => update(sheet.copyWith(fontSizePt: v)),
                  ),
                ),
              ],
            ),
            const Divider(),
            Text('Daily Plan Sections', style: Theme.of(context).textTheme.titleSmall),
            flag('Vocabulary', sheet.showVocabulary, (v) => sheet.copyWith(showVocabulary: v)),
            flag('Target Language', sheet.showStructures, (v) => sheet.copyWith(showStructures: v)),
            flag('Teaching Aids', sheet.showAids, (v) => sheet.copyWith(showAids: v)),
            flag('Assessment', sheet.showAssessment, (v) => sheet.copyWith(showAssessment: v)),
            flag('Homework', sheet.showHomework, (v) => sheet.copyWith(showHomework: v)),
            flag('Notes', sheet.showNotes, (v) => sheet.copyWith(showNotes: v)),
            flag('Signature Line', sheet.showSignatures, (v) => sheet.copyWith(showSignatures: v)),
            const Divider(),
            flag('Page Border', sheet.pageFrame, (v) => sheet.copyWith(pageFrame: v)),
            flag('Teacher-name watermark (PDF and print)', sheet.watermark, (v) => sheet.copyWith(watermark: v)),
            TextButton.icon(
              onPressed: () => update(const PlanSheetSettings()),
              icon: const Icon(Icons.restart_alt),
              label: const Text('Restore Default Settings'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyTab extends StatefulWidget {
  const _DailyTab();

  @override
  State<_DailyTab> createState() => _DailyTabState();
}

class _DailyTabState extends State<_DailyTab> {
  int _unit = 1;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final unit = app.curriculum.unit(_unit);
    final lessons = unit?.lessons.where((l) => app.lessonPlan(l.id) != null).toList() ?? const [];
    final plans = lessons.map((l) => app.lessonPlan(l.id)!).toList();
    return ListView(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xxl),
      children: <Widget>[
        AppPage(
          maxWidth: AppLayout.readingMaxWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    for (final u in app.curriculum.units) ...<Widget>[
                      ChoiceChip(
                        label: Text('Unit ${u.number}'),
                        selected: _unit == u.number,
                        onSelected: (_) => setState(() => _unit = u.number),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (plans.isEmpty)
                const EmptyState(icon: Icons.event_note, title: 'No Plans', message: 'There are no plans for this unit.')
              else ...<Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text('${plans.length} daily plans for Unit $_unit', style: theme.textTheme.titleSmall),
                    ),
                    IconButton(
                      tooltip: 'Preview and print unit plans (A4)',
                      icon: const Icon(Icons.print_outlined),
                      onPressed: () => PlanPreviewScreen.open(
                        context,
                        'Unit $_unit Plans',
                        () => PlanPdf.daily(plans, app.planState.header, sheet: app.planState.sheet),
                        'daily_plans_unit_$_unit',
                      ),
                    ),
                    PopupMenuButton<ExportFormat>(
                      tooltip: 'Export Unit Plans',
                      icon: const Icon(Icons.ios_share),
                      onSelected: (f) => _exportDaily(context, plans, 'daily_plans_unit_$_unit', f),
                      itemBuilder: (context) => const <PopupMenuEntry<ExportFormat>>[
                        PopupMenuItem<ExportFormat>(value: ExportFormat.docx, child: Text('Unit Plans — Word')),
                        PopupMenuItem<ExportFormat>(value: ExportFormat.pdf, child: Text('Unit Plans — PDF')),
                      ],
                    ),
                  ],
                ),
                for (final lesson in lessons)
                  Card(
                    margin: const EdgeInsets.only(bottom: 6),
                    child: ListTile(
                      leading: Icon(app.isPlanEdited(lesson.id) ? Icons.edit_note : Icons.event_note_outlined),
                      title: EnglishText(lesson.displayTitle, textAlign: TextAlign.left, maxLines: 2,
                          style: theme.textTheme.titleSmall),
                      subtitle: Text(
                        '${lesson.pagesLabel}${app.isPlanEdited(lesson.id) ? ' • Edited' : ''}',
                        textDirection: TextDirection.ltr,
                      ),
                      trailing: const Icon(Icons.chevron_left),
                      onTap: () => DailyPlanScreen.open(context, lesson.id),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class DailyPlanScreen extends StatefulWidget {
  const DailyPlanScreen({super.key, required this.lessonId});

  final String lessonId;

  static Future<void> open(BuildContext context, String lessonId) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => DailyPlanScreen(lessonId: lessonId)),
      );

  @override
  State<DailyPlanScreen> createState() => _DailyPlanScreenState();
}

class _DailyPlanScreenState extends State<DailyPlanScreen> {
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final plan = app.lessonPlan(widget.lessonId);
    if (plan == null) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('No plan is available for this lesson.')),
        ),
      );
    }
    String lines(List<String> v) => v.join('\n');
    List<String> split(String v) => v.split('\n').where((l) => l.trim().isNotEmpty).toList();

    Widget section(String title, Widget child) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(title, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
              const SizedBox(height: 4),
              child,
            ],
          ),
        );

    Widget listOrField(String title, List<String> value, LessonPlan Function(List<String>) apply,
        {bool english = true}) {
      if (_editing) {
        return section(
          title,
          SyncedTextField(
            value: lines(value),
            maxLines: 8,
            english: english,
            onChanged: (v) => app.savePlan(apply(split(v))),
          ),
        );
      }
      if (value.isEmpty) return const SizedBox.shrink();
      return section(
        title,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final v in value)
              EnglishText('• $v', style: theme.textTheme.bodyMedium),
          ],
        ),
      );
    }

    Widget textOrField(String title, String value, LessonPlan Function(String) apply) {
      if (_editing) {
        return section(
          title,
          SyncedTextField(value: value, maxLines: 6, english: true, onChanged: (v) => app.savePlan(apply(v))),
        );
      }
      if (value.trim().isEmpty) return const SizedBox.shrink();
      return section(title, EnglishText(value, style: theme.textTheme.bodyMedium));
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
      appBar: AppBar(
        title: const Text('Daily Plan'),
        actions: <Widget>[
          IconButton(
            tooltip: _editing ? 'Finish Editing' : 'Edit Plan',
            icon: Icon(_editing ? Icons.check : Icons.edit_outlined),
            onPressed: () => setState(() => _editing = !_editing),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'preview':
                  _previewCurrentPlan(context, app, plan);
                case 'docx':
                  _exportDaily(context, <LessonPlan>[plan], 'daily_plan_${plan.lessonId}', ExportFormat.docx);
                case 'pdf':
                  _exportDaily(context, <LessonPlan>[plan], 'daily_plan_${plan.lessonId}', ExportFormat.pdf);
                case 'reset':
                  app.resetPlan(plan.lessonId);
              }
            },
            itemBuilder: (context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(value: 'preview', child: Text('Preview A4 / Print')),
              const PopupMenuItem<String>(value: 'docx', child: Text('Export Word')),
              const PopupMenuItem<String>(value: 'pdf', child: Text('Export PDF')),
              if (app.isPlanEdited(plan.lessonId))
                const PopupMenuItem<String>(value: 'reset', child: Text('Restore Original Plan')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _previewCurrentPlan(context, app, plan),
        icon: const Icon(Icons.visibility_outlined),
        label: const Text('Preview A4'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xxl),
        children: <Widget>[
          AppPage(
            maxWidth: AppLayout.readingMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                EnglishText(plan.title, style: theme.textTheme.headlineMedium),
                Text('Unit ${plan.unit}${plan.pages.isEmpty ? '' : ' • ${plan.pages}'} • ${plan.totalMinutes} minutes',
                    style: theme.textTheme.bodySmall, textDirection: TextDirection.ltr),
                const SizedBox(height: AppSpacing.lg),
                listOrField('Learning Objectives', plan.objectives, (v) => plan.copyWith(objectives: v)),
                listOrField('Vocabulary', plan.vocabulary, (v) => plan.copyWith(vocabulary: v), english: true),
                listOrField('Target Language', plan.structures, (v) => plan.copyWith(structures: v), english: true),
                listOrField('Teaching Aids', plan.aids, (v) => plan.copyWith(aids: v)),
                section(
                  'Lesson Procedure',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (var i = 0; i < plan.steps.length; i++)
                        Card(
                          margin: const EdgeInsets.only(bottom: 6),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: _editing
                                ? Column(
                                    children: <Widget>[
                                      Row(
                                        children: <Widget>[
                                          Expanded(
                                            child: SyncedTextField(
                                              value: plan.steps[i].title,
                                              label: 'Stage',
                                              english: true,
                                              onChanged: (v) => app.savePlan(plan.copyWith(
                                                  steps: _replace(plan.steps, i, plan.steps[i].copyWith(title: v)))),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          SizedBox(
                                            width: 80,
                                            child: SyncedTextField(
                                              value: '${plan.steps[i].minutes}',
                                              label: 'Minutes',
                                              keyboardType: TextInputType.number,
                                              onChanged: (v) {
                                                final n = int.tryParse(v.trim());
                                                if (n != null) {
                                                  app.savePlan(plan.copyWith(
                                                      steps: _replace(plan.steps, i, plan.steps[i].copyWith(minutes: n))));
                                                }
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      SyncedTextField(
                                        value: plan.steps[i].text,
                                        label: 'Teaching Procedures',
                                        english: true,
                                        maxLines: 8,
                                        onChanged: (v) => app.savePlan(plan.copyWith(
                                            steps: _replace(plan.steps, i, plan.steps[i].copyWith(text: v)))),
                                      ),
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      Row(
                                        children: <Widget>[
                                          Expanded(child: EnglishText(plan.steps[i].title, style: theme.textTheme.titleSmall)),
                                          if (plan.steps[i].minutes > 0)
                                            Chip(
                                              visualDensity: VisualDensity.compact,
                                              label: Text('${plan.steps[i].minutes} min'),
                                            ),
                                        ],
                                      ),
                                      EnglishText(plan.steps[i].text, style: theme.textTheme.bodyMedium),
                                    ],
                                  ),
                          ),
                        ),
                    ],
                  ),
                ),
                textOrField('Assessment', plan.assessment, (v) => plan.copyWith(assessment: v)),
                textOrField('Homework', plan.homework, (v) => plan.copyWith(homework: v)),
                textOrField('Notes', plan.notes, (v) => plan.copyWith(notes: v)),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  static List<PlanStep> _replace(List<PlanStep> steps, int i, PlanStep step) =>
      List<PlanStep>.of(steps)..[i] = step;
}

class _AnnualTab extends StatelessWidget {
  const _AnnualTab();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final months = app.plans.annual;
    if (months.isEmpty) {
      return const EmptyState(icon: Icons.calendar_month, title: 'No Annual Plan', message: '');
    }
    Future<void> export(ExportFormat format) => runWithProgress(
          context,
          () async {
            final header = app.planState.header;
            final sheet = app.planState.sheet;
            final bytes = format == ExportFormat.docx
                ? await PlanDocxBuilder.annual(months, header, app.plans.annualNotes, sheet: sheet)
                : await PlanPdf.annual(months, header, app.plans.annualNotes, sheet: sheet);
            final outcome = await FileExporter.save(
              bytes,
              baseName: 'annual_plan_english_1st_int',
              format: format,
            );
            return _planExportMessage(outcome);
          },
          preparingMessage: 'Preparing the annual plan…',
          errorMessage: (error) => 'Could not export the annual plan: $error',
        );
    return ListView(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xxl),
      children: <Widget>[
        AppPage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: () => PlanPreviewScreen.open(
                      context,
                      'Annual Plan Preview',
                      () => PlanPdf.annual(months, app.planState.header, app.plans.annualNotes,
                          sheet: app.planState.sheet),
                      'annual_plan_english_1st_int',
                    ),
                    icon: const Icon(Icons.print_outlined),
                    label: const Text('Preview A4 / Print'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => export(ExportFormat.docx),
                    icon: const Icon(Icons.description_outlined),
                    label: const Text('Export Word'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => export(ExportFormat.pdf),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('Export PDF'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              for (final term in const <int>[1, 2]) ...<Widget>[
                SectionHeader(title: term == 1 ? 'Term 1' : 'Term 2'),
                for (final m in months.where((m) => m.term == term))
                  Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(m.month, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          for (var w = 0; w < m.weeks.length; w++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  SizedBox(
                                    width: 78,
                                    child: Text('Week ${w + 1}', style: theme.textTheme.labelMedium),
                                  ),
                                  Expanded(child: Text(m.weeks[w], style: theme.textTheme.bodyMedium)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
              ],
              for (final note in app.plans.annualNotes)
                Text('• $note', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
