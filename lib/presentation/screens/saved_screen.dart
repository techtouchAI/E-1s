import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/local/file_exporter.dart';
import '../../domain/models/saved_exam.dart';
import '../state/app_state.dart';
import '../widgets/app_bar_title.dart';
import '../widgets/english_text.dart';
import '../widgets/exam_export.dart';
import '../widgets/snack.dart';
import '../widgets/study_mode_notice.dart';
import 'exam_composer_screen.dart';
import 'glossary_screen.dart';
import 'grade2_reference_screen.dart';
import 'lesson_screen.dart';
import 'unit_screen.dart';

/// «محفوظاتي»: saved exam papers, bookmarked lessons and saved words.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  static Future<void> exportBackup(BuildContext context) async {
    final app = AppScope.read(context);
    await runWithProgress(context, () async {
      final bytes = Uint8List.fromList(utf8.encode(app.exportBackup()));
      final stamp = DateTime.now().toIso8601String().substring(0, 10);
      final outcome = await FileExporter.save(
        bytes,
        baseName: 'English_${app.activeGrade == 2 ? '2nd_Int' : '1st_Int'}_backup_$stamp',
        format: ExportFormat.json,
        subject: app.gradeShortName,
      );
      return outcome.message;
    });
  }

  static Future<void> importBackup(BuildContext context) async {
    final app = AppScope.read(context);
    final text = await FileExporter.openText();
    if (text == null || !context.mounted) return;
    final backup = AppState.parseBackup(text);
    if (backup == null) {
      showSnack(context, 'الملف ليس نسخة احتياطية من 1st Int');
      return;
    }
    if (backup.grade != app.activeGrade) {
      showSnack(
        context,
        'هذه نسخة للصف ${backup.grade == 2 ? 'الثاني' : 'الأول'} المتوسط. اختر الصف نفسه قبل الاستعادة.',
      );
      return;
    }
    final exported = backup.exportedAt == null ? '' : '\nتاريخ النسخة: ${formatSavedTimestamp(backup.exportedAt!)}';
    final replace = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('استعادة نسخة احتياطية'),
        content: Text(
          'تحتوي النسخة على ${backup.exams.length} ورقة أسئلة'
          '${backup.plans == null ? '' : ' و${backup.plans!.edited.length} خطة معدّلة'}.$exported\n\n'
          '«دمج»: يضيف الأوراق الجديدة ويحدّث الأقدم فقط، ويبقي أوراقك الحالية.\n'
          '«استبدال»: يحذف الأوراق والخطط الحالية ويضع محتوى النسخة بدلها.',
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          OutlinedButton(onPressed: () => Navigator.pop(context, true), child: const Text('استبدال')),
          FilledButton(onPressed: () => Navigator.pop(context, false), child: const Text('دمج')),
        ],
      ),
    );
    if (replace == null || !context.mounted) return;
    final result = app.applyBackup(backup, replace: replace);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تمت الاستعادة'),
        content: Text(replace
            ? 'تم استبدال المحفوظات بـ ${result.added} ورقة من النسخة.'
            : 'جديدة: ${result.added}\nمحدّثة: ${result.updated}\nبلا تغيير: ${result.skipped}'),
        actions: <Widget>[
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('حسناً')),
        ],
      ),
    );
  }

  static Future<void> renameExam(BuildContext context, SavedExam exam) async {
    final app = AppScope.read(context);
    final controller = TextEditingController(text: exam.title);
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إعادة تسمية الورقة'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: 'اسم الورقة', hintText: exam.displayTitle),
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('حفظ')),
        ],
      ),
    );
    controller.dispose();
    if (title != null) app.renameExam(exam.id, title);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const AppBarTitle(text: 'محفوظاتي'),
          actions: <Widget>[
            PopupMenuButton<String>(
              onSelected: (v) => v == 'export' ? exportBackup(context) : importBackup(context),
              itemBuilder: (context) => const <PopupMenuEntry<String>>[
                PopupMenuItem<String>(value: 'export', child: Text('تصدير نسخة احتياطية')),
                PopupMenuItem<String>(value: 'import', child: Text('استعادة نسخة احتياطية (دمج أو استبدال)')),
              ],
            ),
          ],
          bottom: const TabBar(tabs: <Widget>[
            Tab(text: 'أوراق الأسئلة'),
            Tab(text: 'الوحدات والدروس'),
            Tab(text: 'الكلمات'),
          ]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => ExamComposerScreen.openNew(context),
          icon: const Icon(Icons.add),
          label: const Text('ورقة جديدة'),
        ),
        body: const TabBarView(children: <Widget>[_ExamsTab(), _LessonsTab(), _WordsTab()]),
      ),
    );
  }
}

/// The booklet mode has no bookmarked units, lessons or words to list.
Widget _handoutNotice(BuildContext context) => ListView(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      children: <Widget>[
        AppPage(
          maxWidth: AppLayout.readingMaxWidth,
          child: StudyModeNotice(
            onOpenReference: () => Grade2ReferenceScreen.openHandout(context),
          ),
        ),
      ],
    );

class _ExamsTab extends StatelessWidget {
  const _ExamsTab();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final exams = app.savedExams;
    if (exams.isEmpty) {
      return EmptyState(
        icon: Icons.description_outlined,
        title: 'لا توجد أوراق محفوظة',
        message: 'أنشئ ورقة أسئلة بنمط الامتحان الرسمي واحفظها هنا لتعديلها وتصديرها لاحقاً.',
        action: FilledButton.icon(
          onPressed: () => ExamComposerScreen.openNew(context),
          icon: const Icon(Icons.auto_awesome),
          label: const Text('مولّد الأسئلة'),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: 96),
      itemCount: exams.length + 1,
      itemBuilder: (context, i) => AppPage(
        maxWidth: AppLayout.readingMaxWidth,
        child: i == 0
            ? Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(
                  'أسئلتي المحفوظة: ${exams.length} ورقة • تُحفظ أوراق المولّد تلقائياً عند كل تعديل'
                  '${app.autoBackupEnabled ? ' • النسخ الاحتياطي التلقائي مفعّل' : ''}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            : _ExamTile(exam: exams[i - 1]),
      ),
    );
  }
}

class _ExamTile extends StatelessWidget {
  const _ExamTile({required this.exam});

  final SavedExam exam;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.read(context);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: const Icon(Icons.description_outlined),
        title: Text(exam.displayTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${exam.unitsLabel} • ${exam.paper.totalDegree} درجة\n'
          'النسخة ${exam.revision} • آخر حفظ تلقائي: ${formatSavedTimestamp(exam.updatedAt)}',
        ),
        isThreeLine: true,
        onTap: () => ExamComposerScreen.openSaved(context, exam),
        trailing: PopupMenuButton<String>(
          onSelected: (v) async {
            switch (v) {
              case 'open':
                await ExamComposerScreen.openSaved(context, exam);
              case 'rename':
                await SavedScreen.renameExam(context, exam);
              case 'duplicate':
                app.duplicateExam(exam);
                if (context.mounted) showSnack(context, 'تم إنشاء نسخة من الورقة');
              case 'delete':
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('حذف الورقة؟'),
                    content: Text(exam.displayTitle),
                    actions: <Widget>[
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
                      FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف')),
                    ],
                  ),
                );
                if (ok == true) app.deleteExam(exam.id);
              default:
                final action = ExamExportAction.values.firstWhere((a) => a.name == v);
                if (context.mounted) await runExamExport(context, exam.paper, action);
            }
          },
          itemBuilder: (context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(value: 'open', child: Text('فتح وتعديل')),
            const PopupMenuDivider(),
            for (final a in ExamExportAction.values)
              PopupMenuItem<String>(value: a.name, child: Text(a.label)),
            const PopupMenuDivider(),
            const PopupMenuItem<String>(value: 'duplicate', child: Text('نسخ الورقة')),
            const PopupMenuItem<String>(value: 'rename', child: Text('إعادة تسمية')),
            const PopupMenuItem<String>(value: 'delete', child: Text('حذف')),
          ],
        ),
      ),
    );
  }
}

class _LessonsTab extends StatelessWidget {
  const _LessonsTab();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    if (!app.hasStudyContent) return _handoutNotice(context);
    // Bookmarks are kept per grade; only the ones inside the current study
    // scope are listed (a focused scope or the booklet mode hides the rest).
    final scopedUnits = app.studyUnits;
    final lessons = <({String id, String title, int unit})>[
      for (final unit in scopedUnits)
        for (final lesson in unit.lessons)
          if (app.isBookmarked(lesson.id)) (id: lesson.id, title: lesson.displayTitle, unit: unit.number),
    ];
    final units = scopedUnits.where((u) => app.isUnitBookmarked(u.number)).toList();
    if (lessons.isEmpty && units.isEmpty) {
      return const EmptyState(
        icon: Icons.bookmark_border,
        title: 'لا توجد وحدات أو دروس مفضلة',
        message: 'اضغط على أيقونة الإشارة المرجعية في أي وحدة أو درس لإضافته هنا.',
      );
    }
    return ListView(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: 96),
      children: <Widget>[
        for (final u in units)
          AppPage(
            maxWidth: AppLayout.readingMaxWidth,
            child: Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ListTile(
                leading: const Icon(Icons.collections_bookmark_outlined),
                title: EnglishText(u.displayTitle, textAlign: TextAlign.right),
                subtitle: Text('${AppState.termName(u.term)} • ${(app.unitProgress(u) * 100).round()}٪ منجز'),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'إزالة',
                  onPressed: () => app.toggleUnitBookmark(u.number),
                ),
                onTap: () => UnitScreen.open(context, u.number),
              ),
            ),
          ),
        for (final l in lessons)
          AppPage(
            maxWidth: AppLayout.readingMaxWidth,
            child: Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ListTile(
                leading: const Icon(Icons.bookmark),
                title: EnglishText(l.title, textAlign: TextAlign.right),
                subtitle: Text('الوحدة ${l.unit}'),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'إزالة',
                  onPressed: () => app.toggleBookmark(l.id),
                ),
                onTap: () => LessonScreen.open(context, l.id),
              ),
            ),
          ),
      ],
    );
  }
}

class _WordsTab extends StatelessWidget {
  const _WordsTab();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    if (!app.hasStudyContent) return _handoutNotice(context);
    final words = app.studyCurriculum.glossary.where((t) => app.isWordBookmarked(t.word)).toList();
    if (words.isEmpty) {
      return EmptyState(
        icon: Icons.star_border,
        title: 'لا توجد كلمات محفوظة',
        message: 'احفظ الكلمات الصعبة من المعجم لمراجعتها هنا.',
        action: OutlinedButton(
          onPressed: () => GlossaryScreen.open(context),
          child: const Text('فتح المعجم'),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: 96),
      children: <Widget>[
        for (final t in words)
          AppPage(
            maxWidth: AppLayout.readingMaxWidth,
            child: Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                title: Text(t.arabic),
                leading: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(t.word, style: const TextStyle(fontFamily: 'Arimo', fontWeight: FontWeight.w700)),
                ),
                subtitle: Text('الوحدة ${t.reference}'),
                trailing: IconButton(
                  icon: const Icon(Icons.star),
                  onPressed: () => app.toggleWordBookmark(t.word),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
