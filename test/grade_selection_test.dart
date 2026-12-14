import 'dart:convert';
import 'dart:io';

import 'package:first_int/data/local/content_loader.dart';
import 'package:first_int/data/local/stores.dart';
import 'package:first_int/domain/models/curriculum.dart';
import 'package:first_int/domain/models/exam.dart';
import 'package:first_int/domain/models/plan.dart';
import 'package:first_int/domain/models/saved_exam.dart';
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
      app.setGrade2ContentMode(2);
      expect(app.grade2ContentMode, 2);
      expect(app.fullContent, isFalse);
      // Grade-2 custom/booklet modes keep the curriculum tools available, but
      // scoped (review units 4 and 8 are excluded) — same as the filtered
      // content scope.
      expect(app.studyUnits.map((u) => u.number), containsAll(<int>[1, 2, 3, 5, 6, 7]));
      expect(app.studyUnits.map((u) => u.number), isNot(contains(4)));
      expect(app.studyUnits.map((u) => u.number), isNot(contains(8)));
      expect(app.termUnits, isNotEmpty);
      expect(app.termUnits.every((u) => u.term == 2), isTrue);
      expect(app.studyExamBank.items, isNotEmpty);
      expect(app.studyPlans.daily, isNotEmpty);
      final savedMode = app.progress.toJson()['gradeStates'] as Map<String, dynamic>;
      expect((savedMode['2'] as Map<String, dynamic>)['grade2ContentMode'], 2);
      expect(app.setActiveGrade(1), isTrue);
      expect(app.grade2ContentMode, 0);
      expect(app.setActiveGrade(2), isTrue);
      expect(app.grade2ContentMode, 2);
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
