import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/section_header.dart';
import '../../data/docx/plan_docx_builder.dart';
import '../../data/local/file_exporter.dart';
import '../../data/pdf/plan_pdf.dart';
import '../../domain/models/curriculum.dart';
import '../../domain/models/plan.dart';
import '../../domain/models/plan_sheet.dart';
import '../../domain/services/plan_search.dart';
import '../../domain/services/study_content_scope.dart';
import '../state/app_state.dart';
import '../widgets/app_bar_title.dart';
import '../widgets/english_text.dart';
import '../widgets/plan_sheet_composer.dart';
import '../widgets/plan_sheet_view.dart';
import '../widgets/sheet_quick_actions.dart';
import '../widgets/snack.dart';
import '../widgets/study_mode_notice.dart';
import '../widgets/synced_text_field.dart';
import 'grade2_reference_screen.dart';
import 'lesson_screen.dart';
import 'unit_screen.dart';

/// The plans area is Arabic like the rest of the application; the *sheet* it
/// shows and exports is English, which is why only the sheet is left-to-right.

String _gradeFilePart(int grade) => grade == 2 ? '2nd_int' : '1st_int';

Future<void> _exportDaily(
  BuildContext context,
  List<LessonPlan> plans,
  String baseName,
  ExportFormat format,
) {
  final app = AppScope.read(context);
  final state = app.planState;
  final header = app.planHeader;
  return runWithProgress(
    context,
    () async {
      final bytes = format == ExportFormat.docx
          ? await PlanDocxBuilder.daily(plans, header, sheet: state.sheet)
          : await PlanPdf.daily(plans, header, sheet: state.sheet);
      final outcome = await FileExporter.save(
        bytes,
        baseName: '${_gradeFilePart(app.activeGrade)}_$baseName',
        format: format,
        subject: app.gradeShortName,
      );
      return outcome.message;
    },
    preparingMessage: 'جارٍ تجهيز الخطة اليومية…',
    errorMessage: (error) => 'تعذّر تصدير الخطة اليومية: $error',
  );
}

Future<void> _exportAnnual(BuildContext context, AnnualPlan plan, ExportFormat format) {
  final app = AppScope.read(context);
  final state = app.planState;
  final header = app.planHeader;
  return runWithProgress(
    context,
    () async {
      final bytes = format == ExportFormat.docx
          ? await PlanDocxBuilder.annual(plan, header, sheet: state.sheet)
          : await PlanPdf.annual(plan, header, sheet: state.sheet);
      final outcome = await FileExporter.save(
        bytes,
        baseName: 'annual_plan_english_${_gradeFilePart(app.activeGrade)}',
        format: format,
        subject: app.gradeShortName,
      );
      return outcome.message;
    },
    preparingMessage: 'جارٍ تجهيز الخطة السنوية…',
    errorMessage: (error) => 'تعذّر تصدير الخطة السنوية: $error',
  );
}

/// Builds the pages of the daily sheet for [plans] with the state of [app].
PlanSheetDocument _dailyDocument(AppState app, List<LessonPlan> plans) =>
    PlanSheetComposer.daily(plans, app.planHeader, app.planState.sheet);

/// Inputs key of the daily composition: every value the layout depends on.
Object _dailyInputs(AppState app, List<LessonPlan> plans) => sheetInputs(<Object?>[
      plans,
      app.planHeader,
      app.planState.sheet,
    ]);

/// Inputs key of the annual composition.
Object _annualInputs(AppState app, AnnualPlan plan) => sheetInputs(<Object?>[
      plan,
      app.planHeader,
      app.planState.sheet,
    ]);

/// The A4 preview of a plan sheet: the live, zoomable sheet with its «+»
/// controls, and the print button that sends the very same composition to the
/// printer.
class PlanPreviewScreen extends StatelessWidget {
  const PlanPreviewScreen({
    super.key,
    required this.title,
    required this.annual,
    required this.fileName,
    required this.compose,
    required this.inputs,
    required this.builder,
  });

  final String title;

  /// Which settings panel the sheet menu edits.
  final bool annual;

  /// Base name of the file offered to the printer / share sheet.
  final String fileName;

  final PlanSheetDocument Function() compose;

  /// Changes whenever the composed pages must be laid out again.
  final Object inputs;

  /// Builds the PDF of the sheet (print and share).
  final Future<Uint8List> Function() builder;

  /// Opens the preview of a daily sheet.
  static Future<void> openDaily(
    BuildContext context, {
    required String title,
    required String fileName,
    required List<LessonPlan> Function(AppState app) plans,
  }) {
    final app = AppScope.read(context);
    final lessons = plans(app);
    return Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (BuildContext context) => AppScope(
        state: app,
        child: Builder(
          builder: (BuildContext context) {
            final state = AppScope.of(context);
            return PlanPreviewScreen(
              title: title,
              annual: false,
              fileName: '${_gradeFilePart(state.activeGrade)}_$fileName',
              compose: () => _dailyDocument(state, lessons),
              inputs: _dailyInputs(state, lessons),
              builder: () => PlanPdf.daily(
                lessons,
                state.planHeader,
                sheet: state.planState.sheet,
              ),
            );
          },
        ),
      ),
    ));
  }

  /// Opens the preview of the annual sheet.
  static Future<void> openAnnual(BuildContext context, {required AnnualPlan plan}) {
    final app = AppScope.read(context);
    return Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (BuildContext context) => AppScope(
        state: app,
        child: Builder(
          builder: (BuildContext context) {
            final state = AppScope.of(context);
            return PlanPreviewScreen(
              title: 'الخطة السنوية — معاينة A4',
              annual: true,
              fileName: 'annual_plan_english_${_gradeFilePart(state.activeGrade)}',
              compose: () => PlanSheetComposer.annual(
                plan,
                state.planHeader,
                state.planState.sheet,
              ),
              inputs: _annualInputs(state, plan),
              builder: () => PlanPdf.annual(
                plan,
                state.planHeader,
                sheet: state.planState.sheet,
              ),
            );
          },
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      // The paper is English: the sheet and its zoom control read left to right
      // while the application chrome above it stays Arabic (RTL).
      textDirection: TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: <Widget>[
            IconButton(
              tooltip: 'إعدادات الورقة',
              icon: const Icon(Icons.tune),
              onPressed: () => PlanSheetSettingsPanel.show(context, annual: annual),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: PlanSheetCanvas(
            compose: compose,
            inputs: inputs,
            annual: annual,
            sheetTitle: annual ? 'الخطة السنوية' : 'الخطة اليومية',
            buildPdf: builder,
            semanticLabel: 'ورقة معاينة A4',
          ),
        ),
      ),
    );
  }
}

/// Arabic daily and annual teaching plans.
class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // The plans area is Arabic even when it is opened outside the app shell
    // (tests, deep links); only the sheet inside it reads left to right.
    return const Directionality(
      textDirection: TextDirection.rtl,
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

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return AppBar(
      title: const AppBarTitle(text: 'الخطط'),
      actions: <Widget>[
        IconButton(
          tooltip: 'البحث في الخطط',
          icon: const Icon(Icons.search),
          onPressed: () => PlansSearchScreen.open(context),
        ),
        IconButton(
          tooltip: 'معاينة A4 وطباعة',
          icon: const Icon(Icons.print_outlined),
          onPressed: app.studyPlans.annual.isEmpty
              ? null
              : () => PlanPreviewScreen.openAnnual(context, plan: app.studyPlans.annual),
        ),
        IconButton(
          tooltip: 'إعدادات الورقة',
          icon: const Icon(Icons.tune),
          onPressed: () => PlanSheetSettingsPanel.show(context, annual: false),
        ),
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
        PopupMenuButton<String>(
          tooltip: 'المزيد',
          onSelected: (String value) async {
            if (value != 'reset') return;
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (BuildContext context) => AlertDialog(
                title: const Text('إعادة ضبط جميع الخطط؟'),
                content: Text(
                  'ستُحذف تعديلاتك على ${app.editedPlanCount} خطة يومية وتُستعاد الخطط الأصلية. '
                  'تبقى بيانات المدرسة وإعدادات الورقة والعناصر المُدرجة كما هي.',
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('إلغاء'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('إعادة الضبط'),
                  ),
                ],
              ),
            );
            if (confirmed != true) return;
            app.resetAllPlans();
            if (context.mounted) showSnack(context, 'أُعيدت جميع الخطط إلى نسختها الأصلية.');
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            PopupMenuItem<String>(
              value: 'reset',
              enabled: app.editedPlanCount > 0,
              child: Text('إعادة ضبط جميع الخطط (${app.editedPlanCount} معدّلة)'),
            ),
          ],
        ),
      ],
      bottom: const TabBar(
        tabs: <Widget>[Tab(text: 'الخطة اليومية'), Tab(text: 'الخطة السنوية')],
      ),
    );
  }
}

/// The data printed on every sheet: school, teacher, class and date.
class _HeaderSheet extends StatelessWidget {
  const _HeaderSheet();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final header = app.planHeader;
    Widget field(String label, String value, PlanHeader Function(String) next) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: SyncedTextField(
            value: value,
            label: label,
            english: true,
            onChanged: (String value) => app.setPlanHeader(next(value)),
          ),
        );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionHeader(
            title: 'البيانات المطبوعة على الخطط',
            subtitle: 'تُكتب وتُطبع بالإنجليزية، كما هو مطلوب في الورقة',
          ),
          field('المدرسة (School)', header.school, (String v) => header.copyWith(school: v)),
          field('المدرس (Teacher)', header.teacher, (String v) => header.copyWith(teacher: v)),
          field('الصف (Class)', header.className, (String v) => header.copyWith(className: v)),
          field('الشعبة (Section)', header.section, (String v) => header.copyWith(section: v)),
          field('التاريخ (Date)', header.date, (String v) => header.copyWith(date: v)),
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
    final studyUnits = app.studyUnits;
    final selectedUnit = studyUnits.any((unit) => unit.number == _unit)
        ? _unit
        : (studyUnits.isEmpty ? -1 : studyUnits.first.number);
    final Unit? unit = app.studyCurriculum.unit(selectedUnit);
    final List<Lesson> lessons = unit == null
        ? const <Lesson>[]
        : <Lesson>[
            for (final Lesson lesson in unit.lessons)
              if (app.includesStudyLesson(lesson.id) && app.lessonPlan(lesson.id) != null) lesson,
          ];
    if (!app.hasStudyContent) {
      return ListView(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        children: <Widget>[
          AppPage(
            maxWidth: AppLayout.readingMaxWidth,
            child: StudyModeNotice(
              onOpenReference: app.activeGrade == 2
                  ? () => Grade2ReferenceScreen.openHandout(context)
                  : null,
            ),
          ),
          const EmptyState(
            icon: Icons.event_note,
            title: 'لا توجد خطط في هذا النطاق',
            message: 'الخطط اليومية والسنوية تعرض محتوى المنهج المهيكل؛ اختر «كل المنهج» أو «المحتوى المخصص» من الإعدادات.',
          ),
        ],
      );
    }
    final plans = <LessonPlan>[for (final Lesson lesson in lessons) app.lessonPlan(lesson.id)!];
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
                    for (final Unit u in studyUnits) ...<Widget>[
                      ChoiceChip(
                        label: Text('الوحدة ${u.number}'),
                        selected: selectedUnit == u.number,
                        onSelected: (_) => setState(() => _unit = u.number),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (plans.isEmpty)
                const EmptyState(
                  icon: Icons.event_note,
                  title: 'لا توجد خطط',
                  message: 'لا توجد خطط يومية لهذه الوحدة في هذا الإصدار من المحتوى.',
                )
              else ...<Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${plans.length} خطة يومية للوحدة $selectedUnit',
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    IconButton(
                      tooltip: 'معاينة وطباعة خطط الوحدة (A4)',
                      icon: const Icon(Icons.print_outlined),
                      onPressed: () => PlanPreviewScreen.openDaily(
                        context,
                        title: 'خطة الوحدة $selectedUnit — معاينة A4',
                        fileName: 'daily_plans_unit_$selectedUnit',
                        plans: (AppState app) => plans,
                      ),
                    ),
                    PopupMenuButton<ExportFormat>(
                      tooltip: 'تصدير خطط الوحدة',
                      icon: const Icon(Icons.ios_share),
                      onSelected: (ExportFormat format) =>
                          _exportDaily(context, plans, 'daily_plans_unit_$selectedUnit', format),
                      itemBuilder: (BuildContext context) => const <PopupMenuEntry<ExportFormat>>[
                        PopupMenuItem<ExportFormat>(
                          value: ExportFormat.docx,
                          child: Text('خطط الوحدة — Word'),
                        ),
                        PopupMenuItem<ExportFormat>(
                          value: ExportFormat.pdf,
                          child: Text('خطط الوحدة — PDF'),
                        ),
                      ],
                    ),
                  ],
                ),
                for (final Lesson lesson in lessons)
                  Card(
                    margin: const EdgeInsets.only(bottom: 6),
                    child: ListTile(
                      leading: Icon(
                        app.isPlanEdited(lesson.id) ? Icons.edit_note : Icons.event_note_outlined,
                      ),
                      title: EnglishText(
                        lesson.displayTitle,
                        style: theme.textTheme.titleSmall,
                        maxLines: 2,
                      ),
                      subtitle: Text(
                        '${lesson.pagesLabel}${app.isPlanEdited(lesson.id) ? ' • معدّلة' : ''}',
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

/// One daily plan: the live sheet on top, the editable English content below.
class DailyPlanScreen extends StatefulWidget {
  const DailyPlanScreen({super.key, required this.lessonId});

  final String lessonId;

  static Future<void> open(BuildContext context, String lessonId) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => DailyPlanScreen(lessonId: lessonId)));

  @override
  State<DailyPlanScreen> createState() => _DailyPlanScreenState();
}

class _DailyPlanScreenState extends State<DailyPlanScreen> {
  bool _editing = false;

  static List<String> _lines(String value) => value
      .split('\n')
      .map((String line) => line.trim())
      .where((String line) => line.isNotEmpty)
      .toList(growable: false);

  static List<PlanStep> _replaceStep(List<PlanStep> steps, int index, PlanStep step) =>
      List<PlanStep>.of(steps)..[index] = step;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final plan = app.lessonPlan(widget.lessonId);
    if (plan == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('لا توجد خطة متاحة لهذا الدرس.')),
      );
    }

    Widget section(String title, Widget child) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SectionHeader(title: title),
              child,
            ],
          ),
        );

    Widget listOrField(
      String title,
      List<String> values,
      LessonPlan Function(List<String>) apply, {
      bool english = true,
    }) =>
        section(
          title,
          _editing
              ? SyncedTextField(
                  value: values.join('\n'),
                  label: title,
                  english: english,
                  maxLines: 8,
                  onChanged: (String value) => app.savePlan(apply(_lines(value))),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (values.isEmpty)
                      Text('—', style: theme.textTheme.bodyMedium)
                    else
                      for (final String value in values)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: EnglishText('• $value', style: theme.textTheme.bodyMedium),
                        ),
                  ],
                ),
        );

    Widget textOrField(String title, String value, LessonPlan Function(String) apply) => section(
          title,
          _editing
              ? SyncedTextField(
                  value: value,
                  label: title,
                  english: true,
                  maxLines: 6,
                  onChanged: (String next) => app.savePlan(apply(next)),
                )
              : EnglishText(
                  value.trim().isEmpty ? '—' : value,
                  style: theme.textTheme.bodyMedium,
                ),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(plan.title, style: theme.textTheme.titleSmall, textDirection: TextDirection.ltr),
        actions: <Widget>[
          IconButton(
            tooltip: _editing ? 'حفظ وعرض الورقة' : 'تحرير محتوى الخطة',
            icon: Icon(_editing ? Icons.done : Icons.edit_outlined),
            onPressed: () => setState(() => _editing = !_editing),
          ),
          IconButton(
            tooltip: 'معاينة A4 وطباعة',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => PlanPreviewScreen.openDaily(
              context,
              title: plan.title,
              fileName: 'daily_plan_${plan.lessonId}',
              plans: (AppState app) => <LessonPlan>[app.lessonPlan(plan.lessonId) ?? plan],
            ),
          ),
          PopupMenuButton<ExportFormat>(
            tooltip: 'تصدير',
            icon: const Icon(Icons.ios_share),
            onSelected: (ExportFormat format) => _exportDaily(
              context,
              <LessonPlan>[plan],
              'daily_plan_${plan.lessonId}',
              format,
            ),
            itemBuilder: (BuildContext context) => const <PopupMenuEntry<ExportFormat>>[
              PopupMenuItem<ExportFormat>(value: ExportFormat.docx, child: Text('Word (.docx)')),
              PopupMenuItem<ExportFormat>(value: ExportFormat.pdf, child: Text('PDF')),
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
                SizedBox(
                  height: 520,
                  child: PlanSheetCanvas(
                    compose: () => _dailyDocument(app, <LessonPlan>[plan]),
                    inputs: _dailyInputs(app, <LessonPlan>[plan]),
                    annual: false,
                    sheetTitle: 'ورقة ${plan.title}',
                    buildPdf: () => PlanPdf.daily(
                      <LessonPlan>[plan],
                      app.planHeader,
                      sheet: app.planState.sheet,
                    ),
                    semanticLabel: 'ورقة الخطة اليومية',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                listOrField(
                  'الأهداف التعليمية',
                  plan.objectives,
                  (List<String> v) => plan.copyWith(objectives: v),
                ),
                listOrField(
                  'المفردات',
                  plan.vocabulary,
                  (List<String> v) => plan.copyWith(vocabulary: v),
                ),
                listOrField(
                  'التراكيب اللغوية',
                  plan.structures,
                  (List<String> v) => plan.copyWith(structures: v),
                ),
                listOrField(
                  'الوسائل التعليمية',
                  plan.aids,
                  (List<String> v) => plan.copyWith(aids: v),
                ),
                section(
                  'إجراءات الدرس',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (var index = 0; index < plan.steps.length; index++)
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
                                              value: plan.steps[index].title,
                                              label: 'المرحلة',
                                              onChanged: (String value) => app.savePlan(
                                                plan.copyWith(
                                                  steps: _replaceStep(
                                                    plan.steps,
                                                    index,
                                                    plan.steps[index].copyWith(title: value),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          SizedBox(
                                            width: 88,
                                            child: SyncedTextField(
                                              value: '${plan.steps[index].minutes}',
                                              label: 'الدقائق',
                                              english: false,
                                              keyboardType: TextInputType.number,
                                              onChanged: (String value) {
                                                final int? minutes = int.tryParse(value.trim());
                                                if (minutes == null) return;
                                                app.savePlan(plan.copyWith(
                                                  steps: _replaceStep(
                                                    plan.steps,
                                                    index,
                                                    plan.steps[index].copyWith(minutes: minutes),
                                                  ),
                                                ));
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      SyncedTextField(
                                        value: plan.steps[index].text,
                                        label: 'الإجراءات',
                                        maxLines: 8,
                                        onChanged: (String value) => app.savePlan(
                                          plan.copyWith(
                                            steps: _replaceStep(
                                              plan.steps,
                                              index,
                                              plan.steps[index].copyWith(text: value),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      Row(
                                        children: <Widget>[
                                          Expanded(
                                            child: EnglishText(
                                              plan.steps[index].title,
                                              style: theme.textTheme.titleSmall,
                                            ),
                                          ),
                                          if (plan.steps[index].minutes > 0)
                                            Chip(
                                              visualDensity: VisualDensity.compact,
                                              label: Text('${plan.steps[index].minutes} د'),
                                            ),
                                        ],
                                      ),
                                      EnglishText(
                                        plan.steps[index].text,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                    ],
                  ),
                ),
                textOrField('التقويم', plan.assessment, (String v) => plan.copyWith(assessment: v)),
                textOrField('الواجب', plan.homework, (String v) => plan.copyWith(homework: v)),
                textOrField('ملاحظات', plan.notes, (String v) => plan.copyWith(notes: v)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnnualTab extends StatefulWidget {
  const _AnnualTab();

  @override
  State<_AnnualTab> createState() => _AnnualTabState();
}

class _AnnualTabState extends State<_AnnualTab> {
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final annual = app.studyPlans.annual;
    if (annual.isEmpty) {
      if (!app.hasStudyContent) {
        return ListView(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          children: <Widget>[
            AppPage(
              maxWidth: AppLayout.readingMaxWidth,
              child: StudyModeNotice(
                onOpenReference: app.activeGrade == 2
                    ? () => Grade2ReferenceScreen.openHandout(context)
                    : null,
              ),
            ),
            const EmptyState(
              icon: Icons.calendar_month,
              title: 'لا توجد خطة سنوية في هذا النطاق',
              message: 'الخطة السنوية تعرض محتوى المنهج المهيكل؛ اختر «كل المنهج» أو «المحتوى المخصص» من الإعدادات.',
            ),
          ],
        );
      }
      return const EmptyState(
        icon: Icons.calendar_month,
        title: 'لا توجد خطة سنوية',
        message: 'لا توجد خطة سنوية في هذا الإصدار من المحتوى.',
      );
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= AppLayout.railBreakpoint;
        final Widget summary = SingleChildScrollView(
          child: _AnnualSummary(
            annual: annual,
            onExport: (ExportFormat format) => _exportAnnual(context, annual, format),
          ),
        );
        final Widget surface = PlanSheetCanvas(
          compose: () => PlanSheetComposer.annual(
            annual,
            app.planHeader,
            app.planState.sheet,
          ),
          inputs: _annualInputs(app, annual),
          annual: true,
          sheetTitle: 'الخطة السنوية',
          buildPdf: () => PlanPdf.annual(
            annual,
            app.planHeader,
            sheet: app.planState.sheet,
          ),
          semanticLabel: 'ورقة الخطة السنوية',
        );
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xxl,
          ),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SizedBox(width: 340, child: summary),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: surface),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: summary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Expanded(child: surface),
                  ],
                ),
        );
      },
    );
  }
}

/// The figures of the annual plan: units, lessons, periods and weeks per term.
class _AnnualSummary extends StatelessWidget {
  const _AnnualSummary({required this.annual, required this.onExport});

  final AnnualPlan annual;

  /// Exports the annual sheet as Word or PDF from the summary card.
  final ValueChanged<ExportFormat> onExport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionHeader(
          title: 'الخطة السنوية',
          subtitle: 'جدول الدليل: ${annual.lessonCount} درساً · '
              '${annual.periodCount} حصة · ${annual.totalWeeks} أسبوعاً بواقع '
              '${annual.periodsPerWeek} حصص أسبوعياً',
        ),
        Row(
          children: <Widget>[
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => onExport(ExportFormat.pdf),
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: const Text('تصدير PDF'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => onExport(ExportFormat.docx),
                icon: const Icon(Icons.description_outlined, size: 18),
                label: const Text('تصدير Word'),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final int term in const <int>[1, 2])
          if (annual.unitsInTerm(term).isNotEmpty)
            Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      AnnualTableLayout.termSummary(annual, term),
                      style: theme.textTheme.titleSmall,
                      textDirection: TextDirection.ltr,
                    ),
                    Text(
                      'الفصل $term: ${annual.unitsInTerm(term).length} وحدات · '
                      '${AnnualTableLayout.termLessons(annual, term)} درساً · '
                      '${AnnualTableLayout.termPeriods(annual, term)} حصة · '
                      '${annual.weeksInTerm(term)} أسبوعاً',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final AnnualUnit unit in annual.unitsInTerm(term))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: EnglishText(
                          '${unit.displayTitle}  ·  ${unit.lessons.length} lessons  ·  '
                          '${unit.periods} periods',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        for (final String note in annual.notes)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: EnglishText('• $note', style: theme.textTheme.bodySmall),
          ),
      ],
    );
  }
}


/// «البحث في الخطط»: searches the annual schedule and the daily plans of the
/// current study scope (grade and content mode) by unit, annual lesson or
/// daily-plan section.
class PlansSearchScreen extends StatefulWidget {
  const PlansSearchScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const PlansSearchScreen()),
      );

  @override
  State<PlansSearchScreen> createState() => _PlansSearchScreenState();
}

class _PlansSearchScreenState extends State<PlansSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  PlanSearchKind? _kind;

  static const List<String> _suggestionsGrade1 = <String>[
    'A letter from Australia',
    'camping',
    'Round up',
    'Story time',
  ];

  static const List<String> _suggestionsGrade2 = <String>[
    'Stonehenge',
    'zoologist',
    'headline',
    'possessive apostrophe',
    'Round up',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _suggest(String text) => setState(() => _controller.text = text);

  void _open(PlanSearchHit hit) {
    final app = AppScope.read(context);
    switch (hit.kind) {
      case PlanSearchKind.unit:
        UnitScreen.open(context, hit.unit);
      case PlanSearchKind.lesson:
      case PlanSearchKind.plan:
        if (hit.lessonId.isEmpty) {
          showSnack(context, 'لا توجد خطة يومية مرتبطة بهذا السجل');
          return;
        }
        if (app.lessonPlan(hit.lessonId) != null) {
          DailyPlanScreen.open(context, hit.lessonId);
        } else if (app.studyLesson(hit.lessonId) != null) {
          LessonScreen.open(context, hit.lessonId);
        } else {
          showSnack(context, 'الخطة خارج نطاق المحتوى الحالي');
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    if (!app.hasStudyContent) {
      return Scaffold(
        appBar: AppBar(title: const Text('البحث في الخطط')),
        body: ListView(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          children: <Widget>[
            AppPage(
              maxWidth: AppLayout.readingMaxWidth,
              child: StudyModeNotice(
                onOpenReference: app.activeGrade == 2
                    ? () => Grade2ReferenceScreen.openHandout(context)
                    : null,
              ),
            ),
            const EmptyState(
              icon: Icons.manage_search,
              title: 'البحث في الخطط غير متاح في هذا النطاق',
              message: 'الخطة السنوية والخطط اليومية فارغة في وضع «الملزمة»؛ اختر «كل المنهج» أو «المحتوى المخصص» من الإعدادات.',
            ),
          ],
        ),
      );
    }
    final engine = PlanSearchEngine(annual: app.studyPlans.annual, daily: app.studyPlans.daily);
    final hits = engine.search(_controller.text, kind: _kind);
    final query = _controller.text.trim();
    final suggestions = app.activeGrade == 2 ? _suggestionsGrade2 : _suggestionsGrade1;
    return Scaffold(
      appBar: AppBar(
        title: const Text('البحث في الخطط'),
        actions: <Widget>[
          if (app.activeGrade == 2)
            IconButton(
              tooltip: 'فتح المراجع المرفقة',
              icon: const Icon(Icons.chrome_reader_mode_outlined),
              onPressed: () => Grade2ReferenceScreen.openForMode(
                context,
                includeHandout: app.studyMode == StudyMode.full,
              ),
            ),
        ],
      ),
      body: Column(
        children: <Widget>[
          AppPage(
            maxWidth: AppLayout.readingMaxWidth,
            child: Column(
              children: <Widget>[
                TextField(
                  controller: _controller,
                  autofocus: false,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'ابحث في الخطة السنوية واليومية…',
                    suffixIcon: _controller.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(_controller.clear),
                          ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      ChoiceChip(
                        label: const Text('الكل'),
                        selected: _kind == null,
                        onSelected: (_) => setState(() => _kind = null),
                      ),
                      for (final k in PlanSearchKind.values) ...<Widget>[
                        const SizedBox(width: 6),
                        ChoiceChip(
                          label: Text(k.label),
                          selected: _kind == k,
                          onSelected: (_) => setState(() => _kind = k),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    'النطاق: ${app.studyMode.label} • ${app.gradeName}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: query.isEmpty
                      ? const SizedBox.shrink()
                      : Text('${hits.length} نتيجة', style: theme.textTheme.labelLarge),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
          Expanded(
            child: query.isEmpty
                ? ListView(
                    children: <Widget>[
                      EmptyState(
                        icon: Icons.manage_search,
                        title: 'ابحث في الخطط',
                        message: 'ابحث بعنوان وحدة أو درس في الخطة السنوية، أو بكلمة من عنوان خطة يومية '
                            'أو أهدافها أو مفرداتها أو خطواتها.',
                        action: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 6,
                          runSpacing: 6,
                          children: <Widget>[
                            for (final s in suggestions)
                              ActionChip(label: Text(s), onPressed: () => _suggest(s)),
                          ],
                        ),
                      ),
                    ],
                  )
                : hits.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off,
                        title: 'لا توجد نتائج',
                        message: 'جرّب كلمة أقصر أو أزل المرشّح، أو بدّل نطاق المحتوى من الإعدادات.',
                      )
                    : ListView.builder(
                        itemCount: hits.length,
                        itemBuilder: (context, i) {
                          final hit = hits[i];
                          return AppPage(
                            maxWidth: AppLayout.readingMaxWidth,
                            child: Card(
                              margin: const EdgeInsets.only(bottom: 6),
                              child: ListTile(
                                leading: CircleAvatar(
                                  radius: 18,
                                  child: Icon(
                                    switch (hit.kind) {
                                      PlanSearchKind.unit => Icons.menu_book_outlined,
                                      PlanSearchKind.lesson => Icons.event_note_outlined,
                                      PlanSearchKind.plan => Icons.description_outlined,
                                    },
                                    size: 19,
                                  ),
                                ),
                                title: EnglishText(hit.title,
                                    style: theme.textTheme.titleSmall, textAlign: TextAlign.right, maxLines: 2),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    if (hit.snippet.isNotEmpty)
                                      EnglishText(hit.snippet, style: theme.textTheme.bodySmall, maxLines: 2),
                                    Text('${hit.kind.label} • ${hit.badge}', style: theme.textTheme.labelSmall),
                                  ],
                                ),
                                onTap: () => _open(hit),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
