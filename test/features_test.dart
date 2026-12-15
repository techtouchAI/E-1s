import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:first_int/data/docx/exam_docx_builder.dart';
import 'package:first_int/data/docx/plan_docx_builder.dart';
import 'package:first_int/data/docx/print_document_docx.dart';
import 'package:first_int/data/local/auto_backup.dart';
import 'package:first_int/data/local/stores.dart';
import 'package:first_int/domain/models/curriculum.dart';
import 'package:first_int/domain/models/exam.dart';
import 'package:first_int/domain/models/plan.dart';
import 'package:first_int/domain/models/print_document.dart';
import 'package:first_int/domain/models/progress.dart';
import 'package:first_int/domain/models/saved_exam.dart';
import 'package:first_int/domain/models/sheet_insert.dart';
import 'package:first_int/domain/services/print_plans.dart';
import 'package:first_int/domain/services/study_content_scope.dart';
import 'package:first_int/presentation/state/app_state.dart';
import 'package:first_int/presentation/state/exam_composer.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String name) =>
    jsonDecode(File('assets/content/$name').readAsStringSync()) as Map<String, dynamic>;

String _documentXml(List<int> docx) {
  final archive = ZipDecoder().decodeBytes(docx);
  final file = archive.files.firstWhere((f) => f.name == 'word/document.xml');
  return utf8.decode(file.content as List<int>);
}

void main() {
  late Curriculum curriculum;
  late ExamBank bank;
  late PlanBook plans;

  AppState newApp([KeyValueStore? kv]) => AppState(
        curriculum: curriculum,
        examBank: bank,
        plans: plans,
        storage: kv ?? MemoryKeyValueStore(),
      );

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    curriculum = Curriculum.fromJson(
      curriculum: _json('curriculum.json'),
      glossary: _json('glossary.json'),
      grammar: _json('grammar.json'),
    );
    bank = ExamBank.fromJson(_json('exam_bank.json'));
    plans = PlanBook.fromJson(_json('plans.json'));
    Directory('build/samples').createSync(recursive: true);
  });

  group('term and bookmarks', () {
    test('progress keeps term, unit bookmarks and auto-backup flag', () {
      const progress = StudyProgress(
        activeTerm: 2,
        bookmarkedUnits: <int>{3, 6},
        autoBackup: true,
        fullContent: false,
      );
      final back = StudyProgress.fromJson(jsonDecode(jsonEncode(progress.toJson())) as Map<String, dynamic>);
      expect(back.activeTerm, 2);
      expect(back.bookmarkedUnits, <int>{3, 6});
      expect(back.autoBackup, isTrue);
      expect(back.fullContent, isFalse);
      expect(StudyProgress.fromJson(const <String, dynamic>{}).activeTerm, 1);
      expect(StudyProgress.fromJson(const <String, dynamic>{}).fullContent, isTrue);
    });

    test('active term selects units 1–4 or 5–8', () {
      final app = newApp();
      expect(app.termUnitNumbers, <int>[1, 2, 3, 4]);
      app.setActiveTerm(2);
      expect(app.termUnitNumbers, <int>[5, 6, 7, 8]);
      expect(app.termRange(2), 'الوحدات 5 – 8');
      app.toggleUnitBookmark(6);
      expect(app.isUnitBookmarked(6), isTrue);
      app.toggleUnitBookmark(6);
      expect(app.isUnitBookmarked(6), isFalse);
    });

    test('content mode updates study tools while preserving the full curriculum', () {
      final app = newApp();
      app.setFullContent(false);
      expect(app.fullContent, isFalse);
      expect(app.studyUnits.map((unit) => unit.number), <int>[1, 2, 3, 5, 6, 7]);
      expect(app.studyPlans.daily, hasLength(18));
      expect(app.studyPlans.annual.lessonCount, 18);
      expect(app.lessonPlan('u1l1'), isNull);
      expect(app.lessonPlan('u1l8'), isNotNull);
      expect(app.curriculum.units, hasLength(8));

      // «المحتوى المخصص» filters each unit's lessons too (passages, writing,
      // stories only).
      expect(app.studyUnits.first.lessons.map((lesson) => lesson.id), <String>['u1l8', 'u1st']);
      expect(app.totalLessons, 18);
      expect(app.termUnitNumbers, <int>[1, 2, 3]);
      expect(app.studyExamBank.items.where((item) => item.source == ExamSource.writing), hasLength(6));
      expect(app.studyCurriculum.glossary.where((term) => term.unit == 1), isNotEmpty);
      expect(app.studyCurriculum.glossary.any((term) => term.unit == 4), isFalse);
      expect(app.termGrammar.every((topic) => const <int>{1, 2, 3}.contains(topic.unit)), isTrue);

      app.setFullContent(true);
      expect(app.studyUnits, hasLength(8));
      expect(app.studyUnits.first.lessons, hasLength(11));
      expect(app.totalLessons, 74);
      expect(app.studyPlans.daily, hasLength(74));
      expect(app.studyPlans.annual.lessonCount, 74);
      expect(app.lessonPlan('u1l1'), isNotNull);
    });

    test('text scale steps are clamped', () {
      final app = newApp();
      for (var i = 0; i < 20; i++) {
        app.adjustTextScale(0.08);
      }
      expect(app.textScale, AppState.maxTextScale);
      for (var i = 0; i < 20; i++) {
        app.adjustTextScale(-0.08);
      }
      expect(app.textScale, AppState.minTextScale);
    });

    test('default text scale is the previous minimum and the floor is lowered', () {
      final app = newApp();
      // Opens at the compact size (the old floor) so the app reads smaller by default.
      expect(app.textScale, 0.85);
      // The minimum is widened so the user can shrink the text further.
      expect(AppState.minTextScale, 0.70);
      expect(AppState.maxTextScale, 1.4);
    });

    test('persisted text scale is clamped to the widened range', () {
      final tooLow = StudyProgress.fromJson(const <String, dynamic>{'textScale': 0.5});
      expect(tooLow.textScale, AppState.minTextScale);
      final tooHigh = StudyProgress.fromJson(const <String, dynamic>{'textScale': 2.0});
      expect(tooHigh.textScale, AppState.maxTextScale);
      final inRange = StudyProgress.fromJson(const <String, dynamic>{'textScale': 0.75});
      expect(inRange.textScale, 0.75);
      final missing = StudyProgress.fromJson(const <String, dynamic>{});
      expect(missing.textScale, 0.85);
    });
  });

  group('saved papers', () {
    test('composer autosaves from the first edit and bumps the revision', () async {
      final app = newApp();
      final composer = ExamComposer.fromTemplate(app, bank.template('final')!, units: <int>[1, 2]);
      expect(composer.revision, 0);
      composer.generate();
      await composer.flush();
      expect(app.savedExams, hasLength(1));
      expect(composer.revision, 1);
      expect(composer.lastSavedAt, isNotNull);
      composer.updateStyle(composer.paper.style.copyWith(lineSpacing: 1.5));
      await composer.flush();
      expect(app.savedExams, hasLength(1));
      expect(app.savedExams.first.revision, 2);
      expect(app.savedExams.first.paper.style.lineSpacing, 1.5);
      composer.dispose();
    });

    test('backup merge keeps newer copies, replace swaps everything', () {
      final app = newApp();
      final t0 = DateTime(2026, 1, 1);
      final paper = bank.template('final')!.paper;
      SavedExam exam(String id, DateTime at, [String title = '']) =>
          SavedExam(id: id, title: title, createdAt: t0, updatedAt: at, paper: paper);
      app
        ..upsertExam(exam('a', t0, 'old A'))
        ..upsertExam(exam('b', t0.add(const Duration(days: 5)), 'local B'));

      final other = newApp()
        ..upsertExam(exam('a', t0.add(const Duration(days: 1)), 'new A'))
        ..upsertExam(exam('b', t0, 'stale B'))
        ..upsertExam(exam('c', t0, 'C'));
      final backup = AppState.parseBackup(other.exportBackup());
      expect(backup, isNotNull);
      expect(backup!.exams, hasLength(3));

      final merged = app.applyBackup(backup, replace: false);
      expect((merged.added, merged.updated, merged.skipped), (1, 1, 1));
      expect(app.savedExam('a')!.title, 'new A');
      expect(app.savedExam('b')!.title, 'local B');

      final replaced = newApp()..upsertExam(exam('z', t0));
      final result = replaced.applyBackup(backup, replace: true);
      expect(result.added, 3);
      expect(replaced.savedExam('z'), isNull);

      expect(AppState.parseBackup('{"app":"other"}'), isNull);
      expect(AppState.parseBackup('not json'), isNull);
    });

    test('rename and saved timestamp format', () {
      final app = newApp();
      final paper = bank.template('final')!.paper;
      app.upsertExam(SavedExam(id: 'x', title: '', createdAt: DateTime(2026), updatedAt: DateTime(2026), paper: paper));
      expect(app.savedExam('x')!.displayTitle, contains(paper.header.examTitle));
      app.renameExam('x', '  Mid-year  ');
      expect(app.savedExam('x')!.displayTitle, 'Mid-year');
      expect(formatSavedTimestamp(DateTime(2026, 3, 7, 9, 5)), '2026/03/07 • 09:05');
    });
  });

  group('exam spacing', () {
    test('style spacing round-trips and is clamped', () {
      const style = ExamStyle(lineSpacing: 1.5, itemSpacingPt: 6, questionSpacingPt: 12);
      final back = ExamStyle.fromJson(jsonDecode(jsonEncode(style.toJson())) as Map<String, dynamic>);
      expect(back.lineSpacing, 1.5);
      expect(back.itemSpacingPt, 6);
      expect(back.questionSpacingPt, 12);
      expect(back.isCompactSpacing, isFalse);
      expect(back.compactSpacing().isCompactSpacing, isTrue);
      final clamped = ExamStyle.fromJson(const <String, dynamic>{'lineSpacing': 9, 'itemSpacingPt': -3});
      expect(clamped.lineSpacing, ExamStyle.maxLineSpacing);
      expect(clamped.itemSpacingPt, 0);
      expect(ExamStyle.fromJson(const <String, dynamic>{}).isCompactSpacing, isTrue);
    });

    test('docx uses the chosen line spacing', () {
      final paper = bank.template('final')!.paper;
      final compact = _documentXml(ExamDocxBuilder.build(paper));
      expect(compact, contains('w:line="240"'));
      final airy = paper.copyWith(style: paper.style.copyWith(lineSpacing: 1.5, itemSpacingPt: 6));
      final bytes = ExamDocxBuilder.build(airy);
      expect(_documentXml(bytes), contains('w:line="360"'));
      File('build/samples/exam_spaced.docx').writeAsBytesSync(bytes);
    });
  });

  group('plans', () {
    test('legacy Arabic plan edits fall back to the English guide-aligned copy', () {
      final app = newApp();
      final original = plans.daily.first;
      final legacy = original.copyWith(
        objectives: const <String>['أن يطبق الطالب أهداف الدرس.'],
        steps: <PlanStep>[
          original.steps.first.copyWith(title: 'التمهيد', text: 'تحية الطلاب وشرح موضوع الدرس.'),
        ],
      );
      app.savePlan(legacy);
      final visible = app.lessonPlan(original.lessonId)!;
      expect(visible.objectives, original.objectives);
      expect(visible.steps.first.title, original.steps.first.title);
      expect(visible.steps.first.text, original.steps.first.text);
      expect(visible.steps, hasLength(original.steps.length));
      expect(app.isPlanEdited(original.lessonId), isTrue);
    });

    test('sheet settings round-trip and hide sections in Word', () async {
      const sheet = PlanSheetSettings(
        fontSizePt: 12,
        showHomework: false,
        showSignatures: false,
        frameStyle: SheetFrameStyle.doubleLine,
        inserts: <SheetInsert>[
          SheetInsert(id: 's1', kind: SheetInsertKind.shape, shape: SheetShape.arrowRight),
        ],
      );
      final back = PlanSheetSettings.fromJson(jsonDecode(jsonEncode(sheet.toJson())) as Map<String, dynamic>);
      expect(back.fontSizePt, 12);
      expect(back.showHomework, isFalse);
      expect(back.frameStyle, SheetFrameStyle.doubleLine);
      expect(back.inserts.single.shape, SheetShape.arrowRight);
      expect(PlanSheetSettings.fromJson(const <String, dynamic>{'fontSizePt': 40}).fontSizePt,
          PlanSheetSettings.maxFontSize);

      final daily = plans.daily.take(2).toList();
      final full = _documentXml(await PlanDocxBuilder.daily(daily, const PlanHeader()));
      // The sheet now labels the sections the same way the preview does.
      expect(full, contains('Learning Objectives'));
      expect(full, contains('Lesson Procedure'));
      // Word runs escape the apostrophe, so the signature captions are
      // matched in their escaped form.
      expect(full, contains('Teacher&apos;s signature'));
      expect(full, contains('Supervisor&apos;s signature'));
      expect(full, contains('DAILY TEACHING PLAN'));
      expect(full, isNot(contains('Elements added to the sheet')));
      final bytes = await PlanDocxBuilder.daily(daily, const PlanHeader(), sheet: sheet);
      final trimmed = _documentXml(bytes);
      int count(String xml, String word) => RegExp(RegExp.escape(word)).allMatches(xml).length;
      // A sheet keeps the vocabulary of both lessons unless it is hidden.
      expect(count(trimmed, 'Key Vocabulary'), count(full, 'Key Vocabulary'));
      expect(count(trimmed, 'Homework'), count(full, 'Homework') - daily.length);
      expect(trimmed, isNot(contains('Supervisor&apos;s signature')));
      // The inserted elements cannot be pinned in Word, so they are listed.
      expect(trimmed, contains('Elements added to the sheet'));
      // The frame is a page border in the chosen style.
      expect(trimmed, contains('w:pgBorders'));
      expect(trimmed, contains('w:val="double"'));
      File('build/samples/daily_plans_sheet.docx').writeAsBytesSync(bytes);
    });

    test('plan state keeps sheet settings; reset all keeps header', () {
      final app = newApp();
      app
        ..setPlanHeader(const PlanHeader(school: 'S'))
        ..setPlanSheet(const PlanSheetSettings(watermark: true));
      final plan = plans.daily.first;
      app.savePlan(plan.copyWith(homework: 'edited'));
      expect(app.editedPlanCount, 1);
      app.resetAllPlans();
      expect(app.editedPlanCount, 0);
      expect(app.planState.header.school, 'S');
      expect(app.planState.sheet.watermark, isTrue);
      final restored = StudyPlanState.fromJson(
          jsonDecode(StudyPlanStore.encode(app.planState)) as Map<String, dynamic>);
      expect(restored.sheet.watermark, isTrue);
    });

    test('plan Word export is English and uses left-to-right layout', () async {
      final daily = plans.daily.take(1).toList();
      final xml = _documentXml(await PlanDocxBuilder.daily(daily, const PlanHeader()));
      expect(xml, contains('DAILY TEACHING PLAN'));
      expect(xml, contains('Learning Objectives'));
      expect(xml, contains('w:ascii="Arimo"'));
      expect(xml, contains('<w:lang w:val="en-US"/>'));
      expect(xml, isNot(contains('<w:bidi/>')));
      expect(xml, isNot(contains('<w:rtl/>')));
    });

    test('annual Word export prints the guide schedule on two terms', () async {
      final xml = _documentXml(await PlanDocxBuilder.annual(plans.annual, const PlanHeader()));
      expect(xml, contains('ANNUAL TEACHING PLAN'));
      // The table is the guide's schedule: a header row, both terms and the
      // periods column, with the header repeated on continuation pages.
      expect(xml, contains('Language focus'));
      expect(xml, contains('Periods'));
      expect(xml, contains('Term 1'));
      expect(xml, contains('Term 2'));
      expect(xml, contains('<w:tblHeader/>'));
      expect(xml, contains('w:w="11906" w:h="16838"'));
    });
  });

  group('auto backup', () {
    test('keeps only the newest snapshots per kind', () async {
      final dir = Directory.systemTemp.createTempSync('first_int_backup');
      var t = DateTime(2026, 5, 1, 8);
      final service = AutoBackupService(
        directory: dir,
        enabled: true,
        maxPerKind: 3,
        clock: () => t = t.add(const Duration(seconds: 1)),
      );
      for (var i = 0; i < 6; i++) {
        await service.snapshot(AutoBackupService.examsKind, '{"n":$i}');
      }
      await service.snapshot(AutoBackupService.plansKind, '{}');
      final exams = await service.list(AutoBackupService.examsKind);
      expect(exams, hasLength(3));
      expect(exams.first.readAsStringSync(), '{"n":5}');
      expect(await service.list(AutoBackupService.plansKind), hasLength(1));

      final off = AutoBackupService(directory: dir);
      await off.snapshot('other', '{}');
      expect(await off.list('other'), isEmpty);
      dir.deleteSync(recursive: true);
    });
  });

  group('print documents', () {
    test('student summary follows the paper order and exports to Word', () async {
      final doc = PrintPlans.studentQuestions(curriculum: curriculum, bank: bank, units: <int>[1, 2]);
      // Units 1 and 2, then the items shared by every unit (spelling).
      expect(doc.sections.map((s) => s.heading), hasLength(3));
      expect(doc.sections.last.heading, 'أسئلة عامة لكل الوحدات');
      expect(doc.itemCount, greaterThan(20));
      final noAnswers = _documentXml(await PrintDocumentDocx.build(doc, const PrintOptions(showAnswers: false)));
      expect(noAnswers, isNot(contains('Answer:')));
      final bytes = await PrintDocumentDocx.build(doc, const PrintOptions(compact: true, bodySizePt: 12));
      final xml = _documentXml(bytes);
      expect(xml, contains('Answer:'));
      expect(xml, contains('w:sz w:val="24"'));
      File('build/samples/student_summary_units_1-2.docx').writeAsBytesSync(bytes);

      final grammarOnly = PrintPlans.studentQuestions(
          curriculum: curriculum, bank: bank, units: <int>[1], sources: <ExamSource>{ExamSource.grammar});
      expect(grammarOnly.itemCount, greaterThan(0));
      expect(grammarOnly.itemCount, lessThan(doc.itemCount));

      // The unit-0 general section is printed only when a selected unit exists
      // in the curriculum: a focused summary for the excluded unit 4 has no
      // unit section and no orphan general section.
      final focused = StudyContentScope.curriculum(curriculum, fullContent: false);
      final focusedBank = StudyContentScope.examBank(bank, fullContent: false);
      final orphan = PrintPlans.studentQuestions(
          curriculum: focused, bank: focusedBank, units: <int>[4]);
      expect(orphan.isEmpty, isTrue);
      final focusedOne = PrintPlans.studentQuestions(
          curriculum: focused, bank: focusedBank, units: <int>[1]);
      expect(focusedOne.sections.map((section) => section.heading),
          contains(contains('الوحدة 1')));
      expect(focusedOne.sections.last.heading, 'أسئلة عامة لكل الوحدات');
    });

    test('grammar summary and textbook solutions', () async {
      final grammar = PrintPlans.grammarSummary(curriculum: curriculum, units: <int>[1, 2, 3]);
      expect(grammar.isEmpty, isFalse);
      File('build/samples/grammar_summary.docx')
          .writeAsBytesSync(await PrintDocumentDocx.build(grammar, const PrintOptions()));

      var total = 0;
      for (final unit in curriculum.units) {
        final solutions = PrintPlans.unitSolutions(unit);
        total += solutions.itemCount;
      }
      expect(total, greaterThan(50));
      final unit1 = PrintPlans.unitSolutions(curriculum.unit(1)!);
      File('build/samples/unit_1_solutions.docx')
          .writeAsBytesSync(await PrintDocumentDocx.build(unit1, const PrintOptions()));
      expect(PrintPlans.reviewQuestions(bank, 1), isNotEmpty);
    });
  });
}
