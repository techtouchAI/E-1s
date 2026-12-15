import 'dart:convert';
import 'dart:io';

import 'package:first_int/data/local/content_loader.dart';
import 'package:first_int/data/local/stores.dart';
import 'package:first_int/domain/models/curriculum.dart';
import 'package:first_int/domain/models/exam.dart';
import 'package:first_int/domain/models/plan.dart';
import 'package:first_int/domain/models/progress.dart';
import 'package:first_int/domain/models/saved_exam.dart';
import 'package:first_int/domain/services/search_engine.dart';
import 'package:first_int/domain/services/study_content_scope.dart';
import 'package:first_int/presentation/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String name) =>
    jsonDecode(File('assets/content/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  late GradeContent grade1;
  late GradeContent grade2;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    grade1 = GradeContent(
      curriculum: Curriculum.fromJson(
        curriculum: _json('curriculum.json'),
        glossary: _json('glossary.json'),
        grammar: _json('grammar.json'),
      ),
      examBank: ExamBank.fromJson(_json('exam_bank.json')),
      plans: PlanBook.fromJson(_json('plans.json')),
    );
    grade2 = GradeContent(
      curriculum: Curriculum.fromJson(
        curriculum: _json('curriculum_g2.json'),
        glossary: _json('glossary_g2.json'),
        grammar: _json('grammar_g2.json'),
      ),
      examBank: ExamBank.fromJson(_json('exam_bank_g2.json')),
      plans: PlanBook.fromJson(_json('plans_g2.json')),
    );
  });

  AppState newApp(KeyValueStore storage) => AppState(
        curriculum: grade1.curriculum,
        examBank: grade1.examBank,
        plans: grade1.plans,
        grade2: grade2,
        storage: storage,
      );

  group('persisted grade selection', () {
    test('switches active content and rejects the coming-soon grade', () {
      final app = newApp(MemoryKeyValueStore());
      expect(app.activeGrade, 1);
      expect(app.curriculum, same(grade1.curriculum));
      expect(app.setActiveGrade(2), isTrue);
      expect(app.activeGrade, 2);
      expect(app.curriculum, same(grade2.curriculum));
      expect(app.examBank.templates.single.id, 'g2-final-2024-second-attempt');
      expect(app.plans.daily, hasLength(80));
      expect(app.gradeShortName, '2nd Int');
      expect(app.setActiveGrade(3), isFalse);
      expect(app.activeGrade, 2);
      app.dispose();
    });

    test('persists the selected grade and onboarding confirmation', () async {
      final storage = MemoryKeyValueStore();
      final firstRun = newApp(storage);
      expect(firstRun.needsOnboarding, isTrue);
      expect(firstRun.setActiveGrade(2), isTrue);
      firstRun.completeOnboarding();
      await Future<void>.delayed(Duration.zero);
      firstRun.dispose();

      final restored = newApp(storage);
      expect(restored.activeGrade, 2);
      expect(restored.needsOnboarding, isFalse);
      expect(restored.curriculum.units, hasLength(8));
      expect(restored.progress.gradeSelectionDone, isTrue);
      restored.dispose();
    });

    test('keeps study progress separate for each grade', () {
      final app = newApp(MemoryKeyValueStore());
      app
        ..toggleCompleted('u1l1')
        ..setActiveTerm(2)
        ..setFullContent(false)
        ..toggleUnitBookmark(1);

      expect(app.setActiveGrade(2), isTrue);
      expect(app.progress.completedLessons, isEmpty);
      expect(app.progress.activeTerm, 1);
      expect(app.progress.fullContent, isTrue);
      expect(app.progress.bookmarkedUnits, isEmpty);

      app
        ..toggleCompleted('u2l1')
        ..setActiveTerm(2)
        ..setFullContent(false)
        ..toggleUnitBookmark(6);
      expect(app.setActiveGrade(1), isTrue);
      expect(app.progress.completedLessons, <String>{'u1l1'});
      expect(app.progress.activeTerm, 2);
      expect(app.progress.fullContent, isFalse);
      expect(app.progress.bookmarkedUnits, <int>{1});

      expect(app.setActiveGrade(2), isTrue);
      expect(app.progress.completedLessons, <String>{'u2l1'});
      expect(app.progress.activeTerm, 2);
      expect(app.progress.fullContent, isFalse);
      expect(app.progress.bookmarkedUnits, <int>{6});
      // Booklet mode («الملزمة») is distinct from the focused scope: the
      // structured study tools expose nothing and only the handout remains.
      expect(app.studyMode, StudyMode.focused);
      app.setGrade2ContentMode(2);
      expect(app.grade2ContentMode, 2);
      expect(app.fullContent, isFalse);
      expect(app.studyMode, StudyMode.handout);
      expect(app.hasStudyContent, isFalse);
      expect(app.studyUnits, isEmpty);
      expect(app.termUnits, isEmpty);
      expect(app.studyCurriculum.units, isEmpty);
      expect(app.studyCurriculum.glossary, isEmpty);
      expect(app.studyCurriculum.grammar, isEmpty);
      expect(app.studyExamBank.items, isEmpty);
      expect(app.studyExamBank.passages, isEmpty);
      expect(app.studyExamBank.templates, isEmpty);
      expect(app.studyPlans.daily, isEmpty);
      expect(app.studyPlans.annual.isEmpty, isTrue);
      expect(app.lessonPlan('u2l1'), isNull);
      expect(app.includesStudyLesson('u2l1'), isFalse);
      expect(app.searchEngine.search('school'), isEmpty);
      expect(app.totalLessons, 0);
      // The raw sources stay intact for when another scope is selected.
      expect(app.curriculum.units, hasLength(8));
      expect(app.examBank.templates, hasLength(1));
      expect(app.plans.daily, hasLength(80));
      // The focused scope of the same grade keeps its six units.
      app.setGrade2ContentMode(1);
      expect(app.studyMode, StudyMode.focused);
      expect(app.hasStudyContent, isTrue);
      expect(app.studyUnits.map((u) => u.number), <int>[1, 2, 3, 5, 6, 7]);
      expect(app.termUnits.every((u) => u.term == 2), isTrue);
      expect(app.studyExamBank.items, hasLength(103));
      expect(app.studyPlans.daily, hasLength(70));
      expect(app.lessonPlan('u2l1'), isNotNull);
      // Back to the booklet mode for the stored-data check below.
      app.setGrade2ContentMode(2);
      final savedMode = app.progress.toJson()['gradeStates'] as Map<String, dynamic>;
      expect((savedMode['2'] as Map<String, dynamic>)['grade2ContentMode'], 2);
      expect(app.setActiveGrade(1), isTrue);
      expect(app.grade2ContentMode, 0);
      expect(app.setActiveGrade(2), isTrue);
      expect(app.grade2ContentMode, 2);
      expect(app.studyMode, StudyMode.handout);
      app.dispose();
    });

    test('study mode helpers keep the stored flags and grade choices consistent', () {
      final app = newApp(MemoryKeyValueStore());
      expect(app.studyMode, StudyMode.full);
      expect(app.supportsHandout, isFalse);
      expect(StudyMode.forGrade(1), <StudyMode>[StudyMode.full, StudyMode.focused]);
      expect(StudyMode.forGrade(2), <StudyMode>[StudyMode.full, StudyMode.focused, StudyMode.handout]);
      app.setStudyMode(StudyMode.handout);
      expect(app.studyMode, StudyMode.full, reason: 'the 1st grade has no booklet mode');
      app.setStudyMode(StudyMode.focused);
      expect(app.studyMode, StudyMode.focused);
      expect(app.progress.fullContent, isFalse);
      app.setStudyMode(StudyMode.full);
      expect(app.studyMode, StudyMode.full);
      expect(app.progress.fullContent, isTrue);

      expect(app.setActiveGrade(2), isTrue);
      expect(app.supportsHandout, isTrue);
      expect(app.studyMode, StudyMode.full);
      app.setStudyMode(StudyMode.handout);
      expect(app.studyMode, StudyMode.handout);
      expect(app.progress.grade2ContentMode, 2);
      expect(app.progress.fullContent, isFalse);
      app.setStudyMode(StudyMode.focused);
      expect(app.studyMode, StudyMode.focused);
      expect(app.progress.grade2ContentMode, 1);
      expect(app.progress.fullContent, isFalse);
      // The legacy flag maps to the two original 2nd-grade choices only.
      app.setFullContent(true);
      expect(app.progress.grade2ContentMode, 0);
      expect(app.studyMode, StudyMode.full);
      app.setFullContent(false);
      expect(app.progress.grade2ContentMode, 1);
      expect(app.studyMode, StudyMode.focused);
      // A persisted 2nd-grade install without grade2ContentMode falls back to
      // the legacy fullContent flag.
      final legacy = StudyProgress.fromJson(const <String, dynamic>{
        'activeGrade': 2,
        'fullContent': false,
      });
      expect(legacy.grade2ContentMode, 1);
      expect(StudyMode.resolve(grade: 2, fullContent: false, grade2ContentMode: legacy.grade2ContentMode),
          StudyMode.focused);
      app.dispose();
    });

    test('focused scope keeps only its sessions in units, bank, plans and search', () {
      final app = newApp(MemoryKeyValueStore());
      expect(app.setActiveGrade(2), isTrue);
      app.setStudyMode(StudyMode.focused);
      final unit1 = app.studyUnits.firstWhere((unit) => unit.number == 1);
      expect(unit1.lessons, hasLength(12));
      expect(app.studyPlans.annual.lessonCount, 70);
      expect(app.searchEngine.search('Stonehenge').first.kind, SearchKind.lesson);
      expect(app.searchEngine.search('Stonehenge').first.lessonId, 'u2st');
      expect(app.searchEngine.search('Stonehenge').every((hit) => hit.unit == 2 || hit.unit == 7), isTrue);
      // Every annual lesson of the focused plan exists as a daily plan and as
      // a curriculum lesson.
      final annualIds = app.studyPlans.annual.units
          .expand((unit) => unit.lessons)
          .map((lesson) => lesson.lessonId)
          .toSet();
      expect(annualIds, hasLength(70));
      for (final id in annualIds) {
        expect(app.lessonPlan(id), isNotNull, reason: id);
      }

      expect(app.setActiveGrade(1), isTrue);
      app.setStudyMode(StudyMode.focused);
      final focusedUnit1 = app.studyUnits.firstWhere((unit) => unit.number == 1);
      expect(focusedUnit1.lessons.map((lesson) => lesson.id), <String>['u1l8', 'u1st']);
      expect(app.studyUnits.map((unit) => unit.number), <int>[1, 2, 3, 5, 6, 7]);
      expect(app.totalLessons, 18);
      expect(app.studyUnits.first.lessons.every((l) => app.includesStudyLesson(l.id)), isTrue);
      expect(app.isUnitRead(1), isFalse);
      app.toggleCompleted('u1l1'); // outside the focused scope
      expect(app.isUnitRead(1), isFalse);
      app.toggleCompleted('u1l8');
      expect(app.isUnitRead(1), isTrue);
      expect(app.unitProgress(focusedUnit1), 0.5);
      expect(app.studyExamBank.items.where((item) => item.source == ExamSource.writing), hasLength(6));
      expect(app.studyExamBank.passages, hasLength(6));
      expect(app.studyPlans.annual.lessonCount, 18);
      expect(app.searchEngine.search('flamingos').where((hit) => hit.kind != SearchKind.grammar), isEmpty);
      expect(app.searchEngine.search('flamingos'), isNotEmpty, reason: 'the grammar topic stays');
      app.dispose();
    });

    test('keeps saved exams and plan headers in grade-specific stores', () async {
      final app = newApp(MemoryKeyValueStore());
      final now = DateTime.utc(2026, 12, 12);
      app
        ..upsertExam(SavedExam(
          id: 'grade1-paper',
          title: 'Grade 1',
          createdAt: now,
          updatedAt: now,
          paper: grade1.examBank.templates.first.paper,
        ))
        ..setPlanHeader(const PlanHeader(school: 'Grade 1 School'));
      await Future<void>.delayed(Duration.zero);

      expect(app.setActiveGrade(2), isTrue);
      expect(app.savedExams, isEmpty);
      expect(app.planState.header.school, isEmpty);
      app
        ..upsertExam(SavedExam(
          id: 'grade2-paper',
          title: 'Grade 2',
          createdAt: now,
          updatedAt: now,
          paper: grade2.examBank.templates.first.paper,
        ))
        ..setPlanHeader(const PlanHeader(school: 'Grade 2 School'));
      await Future<void>.delayed(Duration.zero);

      expect(app.setActiveGrade(1), isTrue);
      expect(app.savedExams.map((exam) => exam.id), <String>['grade1-paper']);
      expect(app.planState.header.school, 'Grade 1 School');
      expect(app.setActiveGrade(2), isTrue);
      expect(app.savedExams.map((exam) => exam.id), <String>['grade2-paper']);
      expect(app.planState.header.school, 'Grade 2 School');
      app.dispose();
    });

    test('marks backups with a grade and refuses cross-grade restore', () {
      final app = newApp(MemoryKeyValueStore());
      expect(app.setActiveGrade(2), isTrue);
      final backup = AppState.parseBackup(app.exportBackup());
      expect(backup, isNotNull);
      expect(backup!.grade, 2);

      expect(app.setActiveGrade(1), isTrue);
      final result = app.applyBackup(backup, replace: true);
      expect(result.changedNothing, isTrue);
      expect(app.activeGrade, 1);
      app.dispose();
    });
  });
}
