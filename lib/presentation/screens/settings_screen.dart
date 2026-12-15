import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/section_header.dart';
import '../../data/updates/app_update_service.dart';
import '../../domain/models/progress.dart';
import '../../domain/services/study_content_scope.dart';
import '../state/app_state.dart';
import '../widgets/app_update_prompt.dart';
import '../widgets/developer_info.dart';
import '../widgets/synced_text_field.dart';
import 'saved_screen.dart';
import 'grade2_reference_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.updateService});

  final AppUpdateService? updateService;

  static Future<void> open(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _checkingForUpdates = false;

  AppUpdateService get _updateService => widget.updateService ?? AppUpdateService.instance;

  Future<void> _changeGrade(AppState app, int grade) async {
    if (grade == 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الصف الثالث المتوسط — قريبا')),
      );
      return;
    }
    if (grade == app.activeGrade) return;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تغيير الصف الدراسي'),
        content: Text(
          'سيتم فتح محتوى ${grade == 2 ? 'الصف الثاني المتوسط' : 'الصف الأول المتوسط'}. '
          'سيبقى التقدم والأوراق والخطط محفوظة بشكل مستقل لكل صف.',
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('تغيير الصف')),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    if (!app.setActiveGrade(grade)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('محتوى هذا الصف غير متاح حاليا')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم اختيار ${app.gradeName}')),
    );
  }

  Future<void> _checkForUpdates() async {
    if (_checkingForUpdates) return;
    setState(() => _checkingForUpdates = true);
    final result = await _updateService.checkForUpdate();
    if (!mounted) return;
    setState(() => _checkingForUpdates = false);

    switch (result.status) {
      case UpdateCheckStatus.updateAvailable:
        await showAppUpdatePrompt(
          context,
          update: result.update!,
          service: _updateService,
        );
        break;
      case UpdateCheckStatus.upToDate:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('التطبيق محدّث إلى أحدث إصدار.')),
        );
        break;
      case UpdateCheckStatus.noReleasePublished:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا يوجد إصدار أحدث منشور حالياً.')),
        );
        break;
      case UpdateCheckStatus.failed:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر التحقق من التحديث. تحقق من اتصال الإنترنت وحاول مجدداً.')),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.progress;
    final isSecondGrade = app.activeGrade == 2;
    final theme = Theme.of(context);
    final names = p.teacherNames.length >= 2 ? p.teacherNames : <String>[...p.teacherNames, '', ''].take(2).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xxl),
        children: <Widget>[
          AppPage(
            maxWidth: AppLayout.readingMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SectionHeader(title: 'الصف الدراسي'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    ChoiceChip(
                      label: const Text('الأول المتوسط'),
                      selected: app.activeGrade == 1,
                      onSelected: (_) => _changeGrade(app, 1),
                    ),
                    ChoiceChip(
                      label: const Text('الثاني المتوسط'),
                      selected: app.activeGrade == 2,
                      onSelected: (_) => _changeGrade(app, 2),
                    ),
                    ActionChip(
                      label: const Text('الثالث المتوسط — قريبا'),
                      onPressed: () => _changeGrade(app, 3),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('يُحفظ التقدم والأوراق والخطط بشكل مستقل لكل صف.',
                    style: theme.textTheme.bodySmall),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  title: 'الفصل الدراسي الحالي',
                  subtitle: app.termRange(app.activeTerm).isEmpty
                      ? 'لا توجد وحدات في النطاق الحالي'
                      : app.termRange(app.activeTerm),
                ),
                SegmentedButton<int>(
                  segments: const <ButtonSegment<int>>[
                    ButtonSegment<int>(value: 1, label: Text('الفصل الأول')),
                    ButtonSegment<int>(value: 2, label: Text('الفصل الثاني')),
                  ],
                  selected: <int>{app.activeTerm},
                  onSelectionChanged: (s) => app.setActiveTerm(s.first),
                ),
                const SizedBox(height: 4),
                Text('يحدّد الفصل الوحدات الافتراضية للاختبارات والبحث والملخصات.',
                    style: theme.textTheme.bodySmall),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  title: 'المحتوى الدراسي',
                  subtitle: isSecondGrade
                      ? 'يحدد مصدر الدراسة للثاني المتوسط: المنهج الكامل مع مراجعه، أو الوحدات الست مع المراجع المخصصة، أو الملزمة وحدها.'
                      : 'يُطبّق الاختيار على الوحدات والفهرست والبحث والاختبار وبنك الأسئلة والملخص والخطط اليومية والسنوية.',
                ),
                SegmentedButton<StudyMode>(
                  segments: <ButtonSegment<StudyMode>>[
                    for (final mode in StudyMode.forGrade(app.activeGrade))
                      ButtonSegment<StudyMode>(
                        value: mode,
                        icon: Icon(switch (mode) {
                          StudyMode.full => Icons.menu_book_outlined,
                          StudyMode.focused => Icons.fact_check_outlined,
                          StudyMode.handout => Icons.library_books_outlined,
                        }),
                        label: Text(mode.label),
                      ),
                  ],
                  selected: <StudyMode>{app.studyMode},
                  onSelectionChanged: (selection) => app.setStudyMode(selection.first),
                ),
                if (isSecondGrade) ...<Widget>[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      final mode = app.studyMode;
                      if (mode == StudyMode.handout) {
                        Grade2ReferenceScreen.openHandout(context);
                      } else {
                        Grade2ReferenceScreen.openForMode(
                          context,
                          includeHandout: mode == StudyMode.full,
                        );
                      }
                    },
                    icon: const Icon(Icons.chrome_reader_mode_outlined),
                    label: Text(switch (app.studyMode) {
                      StudyMode.handout => 'فتح الملزمة كاملة حسب الوحدات والصفحات',
                      StudyMode.full => 'فتح المراجع المرفقة كاملة (بما فيها الملزمة)',
                      StudyMode.focused => 'فتح الإنشاءات والقصص وقطع الكتاب كاملة',
                    }),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  switch (app.studyMode) {
                    StudyMode.full => isSecondGrade
                        ? 'كل المنهج: المادة المهيكلة للوحدات الثماني، والبحث عنها، إضافة إلى المراجع الأربعة المرفقة (الإنشاءات وStory time وقطع الكتاب والملزمة).'
                        : 'يعرض جميع الوحدات والموضوعات المتاحة في المنهج.',
                    StudyMode.focused => isSecondGrade
                        ? 'المحتوى المخصص: وحدات 1 و2 و3 و5 و6 و7 من الكتابين دون وحدتي المراجعة 4 و8، مع مراجع الإنشاءات وStory time وقطع الكتاب.'
                        : 'يعرض وحدات 1 و2 و3 و5 و6 و7، والقطع والقصص وموضوعات الكتابة المحددة في نطاق الامتحان. تبقى بقية مواد المنهج محفوظة عند الرجوع إلى «كل المنهج».',
                    StudyMode.handout =>
                      'الملزمة: الملزمة المرفقة وحدها. تُفرغ الوحدات والبحث والاختبار والمولّد والملخصات والخطط في هذا الوضع، وتُقرأ صفحات الملزمة كاملة حسب الوحدات والصفحات.',
                  },
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'المظهر'),
                SegmentedButton<ThemeMode>(
                  segments: const <ButtonSegment<ThemeMode>>[
                    ButtonSegment<ThemeMode>(value: ThemeMode.system, label: Text('تلقائي'), icon: Icon(Icons.brightness_auto)),
                    ButtonSegment<ThemeMode>(value: ThemeMode.light, label: Text('فاتح'), icon: Icon(Icons.light_mode)),
                    ButtonSegment<ThemeMode>(value: ThemeMode.dark, label: Text('داكن'), icon: Icon(Icons.dark_mode)),
                  ],
                  selected: <ThemeMode>{p.themeMode},
                  onSelectionChanged: (s) => app.setThemeMode(s.first),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('خط الواجهة', style: theme.textTheme.titleSmall),
                const SizedBox(height: 6),
                SegmentedButton<AppFont>(
                  segments: <ButtonSegment<AppFont>>[
                    for (final f in AppFont.values) ButtonSegment<AppFont>(value: f, label: Text(f.label)),
                  ],
                  selected: <AppFont>{p.appFont},
                  onSelectionChanged: (s) => app.setAppFont(s.first),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('حجم النص: ${(p.textScale * 100).round()}%', style: theme.textTheme.titleSmall),
                Slider(
                  value: p.textScale,
                  min: AppState.minTextScale,
                  max: AppState.maxTextScale,
                  divisions: 11,
                  onChanged: app.setTextScale,
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(
                  title: 'بيانات أوراق الأسئلة',
                  subtitle: 'تُطبع تلقائياً على كل ورقة جديدة',
                ),
                SyncedTextField(
                  value: p.schoolName,
                  label: 'اسم المدرسة (بالإنكليزية)',
                  onChanged: (v) => app.setExamDefaults(schoolName: v),
                ),
                const SizedBox(height: AppSpacing.sm),
                SyncedTextField(
                  value: p.academicYear,
                  label: 'السنة الدراسية',
                  onChanged: (v) => app.setExamDefaults(academicYear: v),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < names.length; i++) ...<Widget>[
                  SyncedTextField(
                    value: names[i],
                    label: 'اسم المدرس ${i + 1} (للتوقيع)',
                    english: false,
                    onChanged: (v) {
                      final next = List<String>.of(names);
                      next[i] = v;
                      app.setExamDefaults(teacherNames: next);
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'البيانات'),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.backup_outlined),
                  title: const Text('النسخ الاحتياطي التلقائي'),
                  subtitle: Text(app.backups.directory == null
                      ? 'غير متاح على هذا الجهاز'
                      : 'يحفظ نسخة عند كل تعديل على الأوراق أو الخطط، ويبقي آخر ${app.backups.maxPerKind} نسخ من كل نوع لكل صف '
                          'في مجلد «1st Int backups» داخل المستندات'),
                  value: app.autoBackupEnabled,
                  onChanged: app.backups.directory == null ? null : app.setAutoBackup,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.upload_file),
                  title: const Text('تصدير نسخة احتياطية'),
                  subtitle: const Text('أوراق الأسئلة المحفوظة وتعديلات الخطط'),
                  onTap: () => SavedScreen.exportBackup(context),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.download),
                  title: const Text('استعادة نسخة احتياطية'),
                  subtitle: const Text('دمج مع المحفوظات الحالية أو استبدالها'),
                  onTap: () => SavedScreen.importBackup(context),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.restart_alt),
                  title: const Text('إعادة ضبط التقدم'),
                  subtitle: const Text('يمسح الدروس المنجزة والمفضلة ونتائج الاختبارات لهذا الصف فقط'),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('إعادة ضبط التقدم؟'),
                        content: const Text('ستُمسح بيانات التقدم لهذا الصف فقط؛ لن تُحذف أوراق الأسئلة المحفوظة أو بيانات الصف الآخر.'),
                        actions: <Widget>[
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
                          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('إعادة الضبط')),
                        ],
                      ),
                    );
                    if (ok == true) app.resetProgress();
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'حول التطبيق'),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.system_update_alt),
                  title: const Text('التحقق من التحديثات'),
                  subtitle: const Text('التحقق من وجود تحديث وتنزيله وتثبيته من داخل التطبيق'),
                  trailing: _checkingForUpdates
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_left),
                  onTap: _checkingForUpdates ? null : _checkForUpdates,
                ),
                Text(
                  app.activeGrade == 2
                      ? '2nd Int — رفيق المدرّس والطالب لمنهج English for Iraq للصف الثاني المتوسط. '
                          'المحتوى مأخوذ من كتاب الطالب وكتاب النشاط، وأوراق الأسئلة مبنية على نمط الامتحان الرسمي للصف الثاني المتوسط.'
                      : '1st Int — رفيق المدرّس والطالب لمنهج English for Iraq للصف الأول المتوسط. '
                          'المحتوى مأخوذ من كتاب الطالب وكتاب النشاط ودليل المدرس، وأوراق الأسئلة '
                          'مبنية على نمط الامتحان الرسمي للصف الأول المتوسط.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                const DeveloperInfoPanel(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
