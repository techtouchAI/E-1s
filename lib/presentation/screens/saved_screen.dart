import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/local/file_exporter.dart';
import '../../domain/models/saved_exam.dart';
import '../state/app_state.dart';
import '../widgets/english_text.dart';
import '../widgets/exam_export.dart';
import '../widgets/snack.dart';
import 'exam_composer_screen.dart';
import 'glossary_screen.dart';
import 'lesson_screen.dart';

/// «محفوظاتي»: saved exam papers, bookmarked lessons and saved words.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  static Future<void> exportBackup(BuildContext context) async {
    final app = AppScope.read(context);
    await runWithProgress(context, () async {
      final bytes = Uint8List.fromList(utf8.encode(app.exportBackup()));
      final stamp = DateTime.now().toIso8601String().substring(0, 10);
      final outcome = await FileExporter.save(bytes,
          baseName: 'first_int_backup_$stamp', format: ExportFormat.json);
      return outcome.message;
    });
  }

  static Future<void> importBackup(BuildContext context) async {
    final app = AppScope.read(context);
    final text = await FileExporter.openText();
    if (text == null || !context.mounted) return;
    final count = app.importBackup(text);
    showSnack(context, count < 0 ? 'الملف ليس نسخة احتياطية من 1st Int' : 'تم الاستيراد: $count ورقة جديدة');
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('محفوظاتي'),
          actions: <Widget>[
            PopupMenuButton<String>(
              onSelected: (v) => v == 'export' ? exportBackup(context) : importBackup(context),
              itemBuilder: (context) => const <PopupMenuEntry<String>>[
                PopupMenuItem<String>(value: 'export', child: Text('تصدير نسخة احتياطية')),
                PopupMenuItem<String>(value: 'import', child: Text('استيراد نسخة احتياطية')),
              ],
            ),
          ],
          bottom: const TabBar(tabs: <Widget>[
            Tab(text: 'أوراق الأسئلة'),
            Tab(text: 'الدروس'),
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
        message: 'أنشئ ورقة أسئلة بنمط الامتحان الوزاري واحفظها هنا لتعديلها وتصديرها لاحقاً.',
        action: FilledButton.icon(
          onPressed: () => ExamComposerScreen.openNew(context),
          icon: const Icon(Icons.auto_awesome),
          label: const Text('مولّد الأسئلة'),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: 96),
      itemCount: exams.length,
      itemBuilder: (context, i) => AppPage(
        maxWidth: AppLayout.readingMaxWidth,
        child: _ExamTile(exam: exams[i]),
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
    final updated = exam.updatedAt;
    final date = '${updated.year}/${updated.month}/${updated.day}';
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: const Icon(Icons.description_outlined),
        title: Text(exam.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text('${exam.unitsLabel} • ${exam.paper.totalDegree} درجة • $date'),
        onTap: () => ExamComposerScreen.openSaved(context, exam),
        trailing: PopupMenuButton<String>(
          onSelected: (v) async {
            switch (v) {
              case 'duplicate':
                app.duplicateExam(exam);
              case 'delete':
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('حذف الورقة؟'),
                    content: Text(exam.title),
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
            for (final a in ExamExportAction.values)
              PopupMenuItem<String>(value: a.name, child: Text(a.label)),
            const PopupMenuDivider(),
            const PopupMenuItem<String>(value: 'duplicate', child: Text('نسخ الورقة')),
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
    final lessons = <({String id, String title, int unit})>[
      for (final unit in app.curriculum.units)
        for (final lesson in unit.lessons)
          if (app.isBookmarked(lesson.id)) (id: lesson.id, title: lesson.displayTitle, unit: unit.number),
    ];
    if (lessons.isEmpty) {
      return const EmptyState(
        icon: Icons.bookmark_border,
        title: 'لا توجد دروس مفضلة',
        message: 'اضغط على أيقونة الإشارة المرجعية في أي درس لإضافته هنا.',
      );
    }
    return ListView(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: 96),
      children: <Widget>[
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
    final words = app.curriculum.glossary.where((t) => app.isWordBookmarked(t.word)).toList();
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
