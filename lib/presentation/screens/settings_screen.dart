import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/section_header.dart';
import '../../domain/models/progress.dart';
import '../state/app_state.dart';
import '../widgets/developer_info.dart';
import '../widgets/synced_text_field.dart';
import 'saved_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.progress;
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
                  min: 0.85,
                  max: 1.4,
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
                  title: const Text('استيراد نسخة احتياطية'),
                  onTap: () => SavedScreen.importBackup(context),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.restart_alt),
                  title: const Text('إعادة ضبط التقدم'),
                  subtitle: const Text('يمسح الدروس المنجزة والمفضلة ونتائج الاختبارات'),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('إعادة ضبط التقدم؟'),
                        content: const Text('لن تُحذف أوراق الأسئلة المحفوظة.'),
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
                Text(
                  '1st Int — رفيق المدرّس والطالب لمنهج English for Iraq للصف الأول المتوسط. '
                  'المحتوى مأخوذ من كتاب الطالب وكتاب النشاط ودليل المدرس، وأوراق الأسئلة '
                  'مبنية على نمط الامتحان الوزاري للصف الأول المتوسط.',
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
