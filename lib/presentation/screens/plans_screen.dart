import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/section_header.dart';
import '../../data/docx/plan_docx_builder.dart';
import '../../data/local/file_exporter.dart';
import '../../data/pdf/plan_pdf.dart';
import '../../domain/models/plan.dart';
import '../state/app_state.dart';
import '../widgets/english_text.dart';
import '../widgets/snack.dart';
import '../widgets/synced_text_field.dart';

Future<void> _exportDaily(BuildContext context, List<LessonPlan> plans, String baseName, ExportFormat format) {
  final header = AppScope.read(context).planState.header;
  return runWithProgress(context, () async {
    final bytes = format == ExportFormat.docx
        ? PlanDocxBuilder.daily(plans, header)
        : await PlanPdf.daily(plans, header);
    final outcome = await FileExporter.save(bytes, baseName: baseName, format: format);
    return outcome.message;
  });
}

/// «الخطط»: Arabic daily lesson plans and the annual plan.
class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: _PlansAppBar(),
        body: TabBarView(children: <Widget>[_DailyTab(), _AnnualTab()]),
      ),
    );
  }
}

class _PlansAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _PlansAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + kTextTabBarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('الخطط'),
      actions: <Widget>[
        IconButton(
          tooltip: 'بيانات الخطة (المدرسة والمدرس)',
          icon: const Icon(Icons.badge_outlined),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (_) => const _HeaderSheet(),
          ),
        ),
      ],
      bottom: const TabBar(tabs: <Widget>[Tab(text: 'الخطة اليومية'), Tab(text: 'الخطة السنوية')]),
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
            english: false,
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
          const SectionHeader(title: 'بيانات تُطبع على الخطط'),
          field('المدرسة', h.school, (v) => h.copyWith(school: v)),
          field('اسم المدرس', h.teacher, (v) => h.copyWith(teacher: v)),
          field('الصف', h.className, (v) => h.copyWith(className: v)),
          field('الشعبة', h.section, (v) => h.copyWith(section: v)),
          field('التاريخ', h.date, (v) => h.copyWith(date: v)),
        ],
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
                const EmptyState(icon: Icons.event_note, title: 'لا توجد خطط', message: 'لا توجد خطط لهذه الوحدة.')
              else ...<Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text('${plans.length} خطة يومية للوحدة $_unit', style: theme.textTheme.titleSmall),
                    ),
                    PopupMenuButton<ExportFormat>(
                      tooltip: 'تصدير خطط الوحدة',
                      icon: const Icon(Icons.ios_share),
                      onSelected: (f) => _exportDaily(context, plans, 'daily_plans_unit_$_unit', f),
                      itemBuilder: (context) => const <PopupMenuEntry<ExportFormat>>[
                        PopupMenuItem<ExportFormat>(value: ExportFormat.docx, child: Text('خطط الوحدة — Word')),
                        PopupMenuItem<ExportFormat>(value: ExportFormat.pdf, child: Text('خطط الوحدة — PDF')),
                      ],
                    ),
                  ],
                ),
                for (final lesson in lessons)
                  Card(
                    margin: const EdgeInsets.only(bottom: 6),
                    child: ListTile(
                      leading: Icon(app.isPlanEdited(lesson.id) ? Icons.edit_note : Icons.event_note_outlined),
                      title: EnglishText(lesson.displayTitle, textAlign: TextAlign.right, maxLines: 2,
                          style: theme.textTheme.titleSmall),
                      subtitle: Text(
                        '${lesson.pagesLabel}${app.isPlanEdited(lesson.id) ? ' • معدّلة' : ''}',
                        textDirection: TextDirection.rtl,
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
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('لا توجد خطة لهذا الدرس')));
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
        {bool english = false}) {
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
              english ? EnglishText(v) : Text('• $v', style: theme.textTheme.bodyMedium),
          ],
        ),
      );
    }

    Widget textOrField(String title, String value, LessonPlan Function(String) apply) {
      if (_editing) {
        return section(
          title,
          SyncedTextField(value: value, maxLines: 6, english: false, onChanged: (v) => app.savePlan(apply(v))),
        );
      }
      if (value.trim().isEmpty) return const SizedBox.shrink();
      return section(title, Text(value, style: theme.textTheme.bodyMedium));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('الخطة اليومية'),
        actions: <Widget>[
          IconButton(
            tooltip: _editing ? 'إنهاء التعديل' : 'تعديل الخطة',
            icon: Icon(_editing ? Icons.check : Icons.edit_outlined),
            onPressed: () => setState(() => _editing = !_editing),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'docx':
                  _exportDaily(context, <LessonPlan>[plan], 'daily_plan_${plan.lessonId}', ExportFormat.docx);
                case 'pdf':
                  _exportDaily(context, <LessonPlan>[plan], 'daily_plan_${plan.lessonId}', ExportFormat.pdf);
                case 'reset':
                  app.resetPlan(plan.lessonId);
              }
            },
            itemBuilder: (context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(value: 'docx', child: Text('تصدير Word')),
              const PopupMenuItem<String>(value: 'pdf', child: Text('تصدير PDF')),
              if (app.isPlanEdited(plan.lessonId))
                const PopupMenuItem<String>(value: 'reset', child: Text('استعادة الخطة الأصلية')),
            ],
          ),
        ],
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
                Text('الوحدة ${plan.unit}${plan.pages.isEmpty ? '' : ' • ${plan.pages}'} • ${plan.totalMinutes} دقيقة',
                    style: theme.textTheme.bodySmall),
                const SizedBox(height: AppSpacing.lg),
                listOrField('الأهداف السلوكية', plan.objectives, (v) => plan.copyWith(objectives: v)),
                listOrField('المفردات', plan.vocabulary, (v) => plan.copyWith(vocabulary: v), english: true),
                listOrField('التراكيب اللغوية', plan.structures, (v) => plan.copyWith(structures: v), english: true),
                listOrField('الوسائل التعليمية', plan.aids, (v) => plan.copyWith(aids: v)),
                section(
                  'خطوات سير الدرس',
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
                                              label: 'الخطوة',
                                              english: false,
                                              onChanged: (v) => app.savePlan(plan.copyWith(
                                                  steps: _replace(plan.steps, i, plan.steps[i].copyWith(title: v)))),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          SizedBox(
                                            width: 80,
                                            child: SyncedTextField(
                                              value: '${plan.steps[i].minutes}',
                                              label: 'دقائق',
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
                                        label: 'الإجراءات',
                                        english: false,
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
                                          Expanded(child: Text(plan.steps[i].title, style: theme.textTheme.titleSmall)),
                                          if (plan.steps[i].minutes > 0)
                                            Chip(
                                              visualDensity: VisualDensity.compact,
                                              label: Text('${plan.steps[i].minutes} د'),
                                            ),
                                        ],
                                      ),
                                      Text(plan.steps[i].text, style: theme.textTheme.bodyMedium),
                                    ],
                                  ),
                          ),
                        ),
                    ],
                  ),
                ),
                textOrField('التقويم', plan.assessment, (v) => plan.copyWith(assessment: v)),
                textOrField('الواجب البيتي', plan.homework, (v) => plan.copyWith(homework: v)),
                textOrField('ملاحظات', plan.notes, (v) => plan.copyWith(notes: v)),
              ],
            ),
          ),
        ],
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
      return const EmptyState(icon: Icons.calendar_month, title: 'لا توجد خطة سنوية', message: '');
    }
    Future<void> export(ExportFormat format) => runWithProgress(context, () async {
          final header = app.planState.header;
          final bytes = format == ExportFormat.docx
              ? PlanDocxBuilder.annual(months, header, app.plans.annualNotes)
              : await PlanPdf.annual(months, header, app.plans.annualNotes);
          final outcome = await FileExporter.save(bytes, baseName: 'annual_plan_english_1st_int', format: format);
          return outcome.message;
        });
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
                  FilledButton.tonalIcon(
                    onPressed: () => export(ExportFormat.docx),
                    icon: const Icon(Icons.description_outlined),
                    label: const Text('تصدير Word'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => export(ExportFormat.pdf),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('تصدير PDF'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              for (final term in const <int>[1, 2]) ...<Widget>[
                SectionHeader(title: term == 1 ? 'الفصل الدراسي الأول' : 'الفصل الدراسي الثاني'),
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
                                    child: Text('الأسبوع ${w + 1}', style: theme.textTheme.labelMedium),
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
