import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:archive/archive.dart';
import 'package:first_int/data/docx/exam_docx_builder.dart';
import 'package:first_int/data/docx/plan_docx_builder.dart';
import 'package:first_int/data/pdf/exam_pdf.dart';
import 'package:first_int/data/local/stores.dart';
import 'package:first_int/domain/models/curriculum.dart';
import 'package:first_int/domain/models/exam.dart';
import 'package:first_int/domain/models/plan.dart';
import 'package:first_int/domain/models/progress.dart';
import 'package:first_int/domain/services/exam_generator.dart';
import 'package:first_int/domain/services/exam_layout.dart';
import 'package:first_int/domain/services/print_plans.dart';
import 'package:first_int/domain/services/quiz_builder.dart';
import 'package:first_int/domain/services/search_engine.dart';
import 'package:first_int/domain/services/study_content_scope.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String name) =>
    jsonDecode(File('assets/content/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  late Curriculum curriculum;
  late ExamBank bank;
  late PlanBook plans;
  late Curriculum curriculumG2;
  late ExamBank bankG2;
  late PlanBook plansG2;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    curriculum = Curriculum.fromJson(
      curriculum: _json('curriculum.json'),
      glossary: _json('glossary.json'),
      grammar: _json('grammar.json'),
    );
    bank = ExamBank.fromJson(_json('exam_bank.json'));
    plans = PlanBook.fromJson(_json('plans.json'));
    curriculumG2 = Curriculum.fromJson(
      curriculum: _json('curriculum_g2.json'),
      glossary: _json('glossary_g2.json'),
      grammar: _json('grammar_g2.json'),
    );
    bankG2 = ExamBank.fromJson(_json('exam_bank_g2.json'));
    plansG2 = PlanBook.fromJson(_json('plans_g2.json'));
    Directory('build/samples').createSync(recursive: true);
  });

  group('content', () {
    test('curriculum has the eight units of the 2021 book', () {
      expect(curriculum.units.map((u) => u.number), <int>[1, 2, 3, 4, 5, 6, 7, 8]);
      expect(curriculum.units.where((u) => u.isReview).map((u) => u.number), <int>[4, 8]);
      for (final unit in curriculum.units) {
        final lessons = unit.lessons.where((l) => l.kind == LessonKind.lesson).length;
        expect(lessons, unit.isReview ? 4 : 8, reason: unit.displayTitle);
      }
    });

    test('every lesson has a daily plan', () {
      for (final unit in curriculum.units) {
        for (final lesson in unit.lessons) {
          final plan = plans.dailyFor(lesson.id);
          expect(plan, isNotNull, reason: lesson.id);
          expect(plan!.steps.fold<int>(0, (s, step) => s + step.minutes), 45);
        }
      }
      // The annual plan is the guide's unit schedule: 8 units, one row per
      // lesson, no month grid with invented weeks.
      expect(plans.annual.units, hasLength(8));
      expect(plans.annual.lessonCount, 74);
      expect(plans.annual.periodsPerWeek, 5);
      expect(plans.annual.notes, isNotEmpty);
      for (final unit in plans.annual.units) {
        expect(unit.lessons, isNotEmpty, reason: unit.displayTitle);
        expect(unit.lessons.every((lesson) => lesson.periods >= 1), isTrue,
            reason: unit.displayTitle);
        expect(unit.lessons.every((lesson) => lesson.language.trim().isNotEmpty), isTrue,
            reason: unit.displayTitle);
      }
    });

    test('full and focused content modes filter study tools without mutating source assets', () {
      final focusedCurriculum = StudyContentScope.curriculum(curriculum, fullContent: false);
      final focusedBank = StudyContentScope.examBank(bank, fullContent: false);
      final focusedPlans = StudyContentScope.plans(plans, curriculum, fullContent: false);

      expect(StudyContentScope.curriculum(curriculum, fullContent: true), same(curriculum));
      expect(StudyContentScope.examBank(bank, fullContent: true), same(bank));
      expect(StudyContentScope.plans(plans, curriculum, fullContent: true), same(plans));
      expect(focusedCurriculum.units.map((unit) => unit.number), <int>[1, 2, 3, 5, 6, 7]);
      expect(focusedCurriculum.grammar.every((topic) => StudyContentScope.unitNumbers.contains(topic.unit)), isTrue);
      expect(focusedCurriculum.glossary.every((term) => StudyContentScope.unitNumbers.contains(term.unit)), isTrue);
      expect(focusedBank.passages, hasLength(6));
      expect(focusedBank.passages.every((passage) => passage.units.every(StudyContentScope.unitNumbers.contains)), isTrue);
      expect(focusedBank.items.where((item) => item.source == ExamSource.writing), hasLength(6));
      expect(focusedBank.items.where((item) => item.source == ExamSource.writing).every((item) => item.tag == 'examRequired'), isTrue);
      expect(focusedBank.items.where((item) => item.unit != 0).every((item) => StudyContentScope.unitNumbers.contains(item.unit)), isTrue);
      expect(focusedPlans.daily, hasLength(18));
      expect(focusedPlans.annual.lessonCount, 18);
      final focusedUnit1 = focusedCurriculum.unit(1)!;
      expect(focusedUnit1.lessons.map((lesson) => lesson.id), <String>['u1l8', 'u1st']);
      expect(focusedCurriculum.units.every((unit) =>
          unit.lessons.every((lesson) => StudyContentScope.includesLesson(unit, lesson, fullContent: false))), isTrue);
      // Explicit study modes: the booklet mode has no structured content at
      // all, while «المحتوى المخصص» keeps the focused scope.
      final handoutCurriculum1 = StudyContentScope.curriculum(curriculum, fullContent: false, mode: StudyMode.handout);
      expect(handoutCurriculum1.units, isEmpty);
      expect(handoutCurriculum1.glossary, isEmpty);
      expect(handoutCurriculum1.grammar, isEmpty);
      expect(handoutCurriculum1.title, curriculum.title);
      expect(StudyContentScope.examBank(bank, fullContent: false, mode: StudyMode.handout).items, isEmpty);
      expect(StudyContentScope.examBank(bank, fullContent: false, mode: StudyMode.handout).templates, isEmpty);
      expect(StudyContentScope.examBank(bank, fullContent: false, mode: StudyMode.handout).passages, isEmpty);
      final handoutPlans1 = StudyContentScope.plans(plans, curriculum, fullContent: false, mode: StudyMode.handout);
      expect(handoutPlans1.daily, isEmpty);
      expect(handoutPlans1.annual.isEmpty, isTrue);
      expect(StudyContentScope.units(curriculum, fullContent: false, mode: StudyMode.focused),
          hasLength(6));
      expect(StudyContentScope.units(curriculum, fullContent: true), hasLength(8));
      expect(StudyContentScope.includesUnit(4, fullContent: false), isFalse);
      expect(StudyContentScope.includesUnit(4, fullContent: true), isTrue);
      expect(StudyContentScope.includesUnit(4, fullContent: false, mode: StudyMode.handout), isFalse);
      expect(StudyContentScope.includesUnit(1, fullContent: false, mode: StudyMode.handout), isFalse);
      expect(focusedPlans.daily.every((plan) =>
          StudyContentScope.unitNumbers.contains(plan.unit) &&
          (plan.lessonId.endsWith('st') ||
              (StudyContentScope.lessonNumbers[plan.unit] ?? <int>{})
                  .any((number) => plan.lessonId.endsWith('l$number')))), isTrue);

      final focusedSummary = PrintPlans.studentQuestions(
        curriculum: focusedCurriculum,
        bank: focusedBank,
        units: const <int>[1, 4, 5],
      );
      expect(focusedSummary.sections.map((section) => section.heading), contains(contains('الوحدة 1')));
      expect(focusedSummary.sections.map((section) => section.heading), contains(contains('الوحدة 5')));
      expect(focusedSummary.sections.every((section) => !section.heading.contains('الوحدة 4')), isTrue);
      final focusedQuiz = QuizBuilder.build(
        curriculum: focusedCurriculum,
        bank: focusedBank,
        units: const <int>[],
        count: 30,
        random: Random(18),
      );
      expect(focusedQuiz, isNotEmpty);
      expect(focusedQuiz.every((question) =>
          question.unit == 0 || StudyContentScope.unitNumbers.contains(question.unit)), isTrue);

      // Filtering is a view only: toggling back restores access to the full
      // curriculum and all eight units remain in the original source object.
      expect(curriculum.units, hasLength(8));
      expect(StudyContentScope.curriculum(curriculum, fullContent: true).units, hasLength(8));
    });

    test('glossary has Arabic meanings', () {
      expect(curriculum.glossary.length, greaterThan(500));
      expect(curriculum.glossary.every((t) => t.arabic.isNotEmpty), isTrue);
    });

    test('search finds lessons and words', () {
      final engine = CurriculumSearchEngine(curriculum);
      expect(engine.search('flamingo'), isNotEmpty);
      expect(engine.search('chopsticks'), isNotEmpty);
    });

    test('quiz builder produces questions', () {
      final questions = QuizBuilder.build(curriculum: curriculum, bank: bank, units: const <int>[1], count: 10, random: Random(1));
      expect(questions, isNotEmpty);
    });

    test('required reading and story questions are available in quizzes', () {
      final questions = QuizBuilder.build(
        curriculum: curriculum,
        bank: bank,
        units: const <int>[1],
        count: 10,
        kinds: const <QuizKind>{QuizKind.reading, QuizKind.story},
        random: Random(4),
      );
      expect(questions, hasLength(10));
      expect(questions.map((question) => question.kind).toSet(),
          containsAll(<QuizKind>{QuizKind.reading, QuizKind.story}));
      expect(questions.every((question) => question.unit == 1), isTrue);
      expect(questions.every((question) => question.options.length >= 3), isTrue);
    });

    test('required reading questions appear in unit review questions', () {
      final questions = PrintPlans.reviewQuestions(bank, 1);
      expect(questions.any((question) => question.source == ExamSource.passage), isTrue);
      expect(questions.where((question) => question.source == ExamSource.passage), hasLength(6));
    });
  });

  group('second-grade content', () {
    test('curriculum and plans parse all eight units and 80 content entries', () {
      expect(curriculumG2.units.map((unit) => unit.number), <int>[1, 2, 3, 4, 5, 6, 7, 8]);
      expect(curriculumG2.units.where((unit) => unit.isReview).map((unit) => unit.number), <int>[4, 8]);
      expect(curriculumG2.unit(4)!.abPages, '58–61');
      expect(curriculumG2.unit(8)!.abPages, '120–123');
      expect(curriculumG2.units.fold<int>(0, (total, unit) => total + unit.lessons.length), 80);
      expect(plansG2.daily, hasLength(80));
      expect(plansG2.annual.lessonCount, 80);
      expect(plansG2.annual.source, contains('periods are estimates'));
      const extraSbPages = <int, String>{
        1: '99',
        3: '99',
        5: '108',
        6: '108',
        7: '109',
      };
      const extraAbPages = <int, String>{
        1: '62',
        2: '63',
        3: '64',
        4: '65',
        5: '124',
        6: '125',
        7: '126',
        8: '127',
      };
      for (final unit in curriculumG2.units) {
        final extra = unit.lessons.singleWhere((lesson) => lesson.kind == LessonKind.extra);
        expect(extra.sb, extraSbPages[unit.number] ?? '', reason: unit.displayTitle);
        expect(extra.ab, extraAbPages[unit.number], reason: unit.displayTitle);
      }
      expect(curriculumG2.grammar, hasLength(31));
      expect(curriculumG2.grammar.map((topic) => topic.id), containsAll(<String>[
        'g2-u3-descriptions',
        'g2-u5-active-past',
        'g2-u6-good-at',
      ]));
      for (final unit in curriculumG2.units) {
        expect(unit.lessons.where((lesson) => lesson.kind == LessonKind.lesson),
            hasLength(unit.isReview ? 4 : 8), reason: unit.displayTitle);
        for (final lesson in unit.lessons) {
          final plan = plansG2.dailyFor(lesson.id);
          expect(plan, isNotNull, reason: lesson.id);
          expect(plan!.totalMinutes, 45, reason: lesson.id);
        }
      }
      expect(CurriculumSearchEngine(curriculumG2).search('zoologist'), isNotEmpty);
    });

    test('focused study tools follow the second-grade sample-paper units', () {
      const scope = <int>[1, 2, 3, 5, 6, 7];
      final focusedCurriculum = StudyContentScope.curriculum(
        curriculumG2,
        fullContent: false,
        grade: 2,
      );
      final focusedBank = StudyContentScope.examBank(bankG2, fullContent: false, grade: 2);
      final fullBank = StudyContentScope.examBank(bankG2, fullContent: true, grade: 2);
      final focusedPlans = StudyContentScope.plans(
        plansG2,
        curriculumG2,
        fullContent: false,
        grade: 2,
      );
      expect(focusedCurriculum.units.map((unit) => unit.number), scope);
      expect(focusedCurriculum.units.every((unit) => unit.lessons.every((lesson) =>
          StudyContentScope.includesLesson(unit, lesson, fullContent: false, grade: 2))), isTrue);
      expect(curriculumG2.glossary, hasLength(319));
      expect(focusedCurriculum.glossary, hasLength(287));
      expect(focusedCurriculum.glossary.every((term) => scope.contains(term.unit)), isTrue);
      expect(curriculumG2.grammar, hasLength(31));
      expect(focusedCurriculum.grammar, hasLength(31));
      expect(focusedCurriculum.grammar.every((topic) => scope.contains(topic.unit)), isTrue);
      expect(focusedBank.passages, hasLength(4));
      expect(focusedBank.items, hasLength(103));
      expect(focusedBank.items.map((item) => item.id).toSet(),
          fullBank.items.map((item) => item.id).toSet());
      expect(focusedBank.passages.map((passage) => passage.id).toSet(),
          fullBank.passages.map((passage) => passage.id).toSet());
      expect(focusedBank.items.where((item) => item.unit != 0).every((item) => scope.contains(item.unit)), isTrue);
      expect(focusedBank.items.where((item) => item.source == ExamSource.writing), hasLength(2));
      expect(focusedPlans.daily, hasLength(70));
      expect(focusedPlans.annual.lessonCount, 70);
      expect(StudyContentScope.curriculum(curriculumG2, fullContent: true, grade: 2), same(curriculumG2));
      expect(curriculumG2.units, hasLength(8));
      // The booklet mode of the 2nd grade exposes no structured content.
      final handoutCurriculum = StudyContentScope.curriculum(
        curriculumG2,
        fullContent: false,
        grade: 2,
        mode: StudyMode.handout,
      );
      expect(handoutCurriculum.units, isEmpty);
      expect(handoutCurriculum.glossary, isEmpty);
      expect(handoutCurriculum.grammar, isEmpty);
      expect(handoutCurriculum.title, curriculumG2.title);
      final handoutBank = StudyContentScope.examBank(
        bankG2,
        fullContent: false,
        grade: 2,
        mode: StudyMode.handout,
      );
      expect(handoutBank.items, isEmpty);
      expect(handoutBank.passages, isEmpty);
      expect(handoutBank.templates, isEmpty);
      final handoutPlans = StudyContentScope.plans(
        plansG2,
        curriculumG2,
        fullContent: false,
        grade: 2,
        mode: StudyMode.handout,
      );
      expect(handoutPlans.daily, isEmpty);
      expect(handoutPlans.annual.isEmpty, isTrue);
      expect(handoutPlans.annual.periodsPerWeek, 5);
      final handoutUnit = StudyContentScope.scopedUnit(
        curriculumG2.unit(1)!,
        fullContent: false,
        grade: 2,
        mode: StudyMode.handout,
      );
      expect(handoutUnit.lessons, isEmpty);
      expect(
        StudyContentScope.includesLesson(curriculumG2.unit(1)!, curriculumG2.unit(1)!.lessons.first,
            fullContent: false, grade: 2, mode: StudyMode.handout),
        isFalse,
      );
      // unitNumbersFor is explicit per mode.
      expect(StudyContentScope.unitNumbersFor(2, mode: StudyMode.full), isEmpty);
      expect(StudyContentScope.unitNumbersFor(2, mode: StudyMode.handout), isEmpty);
      expect(StudyContentScope.unitNumbersFor(2, mode: StudyMode.focused), <int>{1, 2, 3, 5, 6, 7});
      expect(StudyContentScope.unitNumbersFor(1, mode: StudyMode.focused), StudyContentScope.unitNumbers);
    });

    test('second-grade exam generator follows the supplied seven-question layout', () {
      final template = bankG2.templates.single;
      expect(template.id, 'g2-final-2024-second-attempt');
      expect(template.paper.totalDegree, 70);
      expect(template.paper.questions, hasLength(7));
      expect(template.paper.header.gradeLine, 'Second class');
      expect(template.paper.header.roleLine, '2nd attempt');
      expect(template.paper.questions.map((question) => question.parts.first.items.length),
          <int>[6, 6, 7, 6, 6, 6, 2]);
      for (final units in <List<int>>[
        <int>[1],
        <int>[1, 2, 3, 4],
        <int>[5, 6, 7, 8],
        <int>[1, 2, 3, 5, 6, 7],
      ]) {
        final paper = ExamGenerator.generate(
          layout: template.paper,
          bank: bankG2,
          units: units,
          random: Random(22),
        );
        expect(paper.totalDegree, 70);
        expect(paper.questions.map((question) => question.parts.first.items.length),
            <int>[6, 6, 7, 6, 6, 6, 2]);
        expect(paper.questions[3].parts.first.wordBox, hasLength(6));
        expect(paper.questions.first.parts.first.passageTitle, isNot(contains('Adam')));
        final ids = paper.questions
            .expand((question) => question.parts)
            .expand((part) => part.items)
            .map((item) => item.bankId)
            .where((id) => id.isNotEmpty)
            .toList();
        expect(ids.toSet(), hasLength(ids.length), reason: 'selected units: $units');
      }
      final fullContentPaper = ExamGenerator.generate(
        layout: template.paper,
        bank: bankG2,
        units: const <int>[1],
        random: Random(23),
        fullContent: true,
      );
      final fullContentWriting = fullContentPaper.questions.last.parts.first.items;
      expect(fullContentWriting, hasLength(2));
      expect(
        fullContentWriting.map((item) => item.bankId).toSet(),
        <String>{'g2w-001', 'g2w-002'},
      );

      final focusedBank = StudyContentScope.examBank(bankG2, fullContent: false, grade: 2);
      final focusedPaper = ExamGenerator.generate(
        layout: template.paper,
        bank: focusedBank,
        units: const <int>[1],
        random: Random(24),
      );
      expect(focusedPaper.questions.map((question) => question.parts.first.items.length),
          <int>[6, 6, 7, 6, 6, 6, 2]);
      final focusedItems = focusedPaper.questions
          .expand((question) => question.parts)
          .expand((part) => part.items)
          .toList(growable: false);
      final focusedIds = focusedItems.map((item) => item.bankId).where((id) => id.isNotEmpty).toSet();
      for (final item in focusedItems) {
        if (item.bankId.isEmpty || item.bankId.startsWith('g2-pa-')) continue;
        final sourceItem = focusedBank.items.firstWhere((candidate) => candidate.id == item.bankId);
        expect(sourceItem.unit == 0 || const <int>{1, 2, 3, 5, 6, 7}.contains(sourceItem.unit), isTrue);
      }
      for (final source in <ExamSource>[
        ExamSource.textbook,
        ExamSource.grammar,
        ExamSource.vocabulary,
        ExamSource.story,
      ]) {
        final unitOne = focusedBank.items.where((item) => item.source == source && item.unit == 1);
        expect(
          focusedIds,
          containsAll(unitOne.map((item) => item.id)),
          reason: '$source keeps unit 1 first',
        );
        final otherUnits = focusedBank.items.where((item) => item.source == source && item.unit != 1);
        expect(
          focusedIds.intersection(otherUnits.map((item) => item.id).toSet()),
          isNotEmpty,
          reason: '$source fills the official section from the remaining focused grade pool',
        );
      }
    });
  });

  group('exam', () {
    test('official template preserves the 2023–2024 layout and marks', () {
      final template = bank.template('final')!;
      final paper = template.paper;
      expect(paper.questions, hasLength(7));
      expect(paper.totalDegree, 70);
      expect(paper.questions.map((q) => q.parts.first.items.length).toList(), <int>[6, 6, 11, 5, 5, 6, 2]);
      expect(paper.questions[4].parts.map((p) => p.degree).toList(), <int>[5, 5]);
    });

    test('generator keeps the layout and fills from the chosen units', () {
      final layout = bank.template('final')!.paper;
      for (final units in <List<int>>[
        <int>[1, 2, 3, 4],
        <int>[5, 6, 7, 8],
        <int>[1, 2, 3, 4, 5, 6, 7, 8],
      ]) {
        final paper = ExamGenerator.generate(layout: layout, bank: bank, units: units, random: Random(7));
        expect(paper.totalDegree, 70);
        for (var qi = 0; qi < layout.questions.length; qi++) {
          for (var pi = 0; pi < layout.questions[qi].parts.length; pi++) {
            expect(
              paper.questions[qi].parts[pi].items.length,
              layout.questions[qi].parts[pi].items.length,
              reason: 'Q${qi + 1} part $pi for $units',
            );
          }
        }
        final ids = paper.questions
            .expand((q) => q.parts)
            .expand((p) => p.items)
            .map((i) => i.bankId)
            .where((id) => id.isNotEmpty)
            .toList();
        expect(ids.toSet().length, ids.length, reason: 'no duplicates');
      }
    });

    test('full-content mode admits unscoped writing topics while focused mode stays in scope', () {
      final writingLayout = bank.template('final')!.paper.copyWith(
        questions: <ExamQuestion>[bank.template('final')!.paper.questions.last],
      );
      final focusedBank = StudyContentScope.examBank(bank, fullContent: false);
      final focused = ExamGenerator.generate(
        layout: writingLayout,
        bank: focusedBank,
        units: const <int>[],
        random: Random(2),
      );
      expect(focused.questions.single.parts.single.items, isNotEmpty);
      for (final item in focused.questions.single.parts.single.items) {
        expect(focusedBank.items.firstWhere((candidate) => candidate.id == item.bankId).tag, 'examRequired');
      }

      final fullWritingIds = <String>{};
      for (var seed = 0; seed < 64; seed++) {
        final full = ExamGenerator.generate(
          layout: writingLayout,
          bank: bank,
          units: const <int>[],
          random: Random(seed),
          fullContent: true,
        );
        fullWritingIds.addAll(full.questions.single.parts.single.items.map((item) => item.bankId));
      }
      expect(fullWritingIds, isNotEmpty);
      expect(fullWritingIds.any((id) => bank.items
          .any((item) => item.id == id && item.tag != 'examRequired')), isTrue);
    });

    test('generated exams use only prescribed passages and writing topics', () {
      final layout = bank.template('final')!.paper;
      for (final units in <List<int>>[
        <int>[1, 2, 3, 4],
        <int>[5, 6, 7, 8],
        <int>[1],
        <int>[4],
        <int>[8],
      ]) {
        final paper = ExamGenerator.generate(
          layout: layout,
          bank: bank,
          units: units,
          random: Random(9),
        );
        final passagePart = paper.questions.first.parts.first;
        final selectedPassage = bank.passages.firstWhere(
          (passage) => passage.id == passagePart.passageId,
        );
        final scopedPassages = bank.passages
            .where((passage) => passage.units.every(units.contains))
            .toList();
        final allowedPassages = scopedPassages.isEmpty ? bank.passages : scopedPassages;
        expect(
          allowedPassages.any((passage) => passage.id == selectedPassage.id),
          isTrue,
          reason: 'Q1 must use the curated syllabus pool for $units',
        );
        expect(passagePart.passageTitle, isNot('Adam\'s lunch'));

        final writing = paper.questions.last.parts.first.items;
        final selectedWriting = bank.items
            .where((item) => item.source == ExamSource.writing &&
                item.tag == 'examRequired' && units.contains(item.unit))
            .toList();
        final allowedWriting = selectedWriting.length >= writing.length
            ? selectedWriting
            : bank.items.where((item) => item.source == ExamSource.writing &&
                item.tag == 'examRequired').toList();
        for (final item in writing) {
          final bankItem = bank.items.firstWhere((candidate) => candidate.id == item.bankId);
          expect(bankItem.tag, 'examRequired');
          expect(allowedWriting.any((candidate) => candidate.id == item.bankId), isTrue);
        }
        for (final item in paper.questions[5].parts.first.items) {
          final bankItem = bank.items.firstWhere((candidate) => candidate.id == item.bankId);
          expect(bankItem.source, ExamSource.story);
          expect(const <int>{1, 2, 3, 5, 6, 7}, contains(bankItem.unit));
        }
      }
    });

    test('all eligible passage questions can be selected across generated exams', () {
      final layout = bank.template('final')!.paper;
      final passageOnly = layout.copyWith(questions: <ExamQuestion>[layout.questions.first]);
      for (final unit in <int>[2, 5, 6]) {
        final source = bank.passages.singleWhere((passage) => passage.units.contains(unit));
        final seen = <String>{};
        for (var seed = 0; seed < 128; seed++) {
          final generated = ExamGenerator.generate(
            layout: passageOnly,
            bank: bank,
            units: <int>[unit],
            random: Random(seed),
          );
          final items = generated.questions.single.parts.single.items;
          expect(items, hasLength(6));
          seen.addAll(items.map((item) => item.bankId));
        }
        expect(seen, containsAll(source.questions.map((question) => question.id)), reason: 'unit $unit');
      }
    });

    test('layout and docx export', () {
      final paper = ExamGenerator.generate(
        layout: bank.template('final')!.paper,
        bank: bank,
        units: const <int>[1, 2, 3, 4, 5, 6, 7, 8],
        random: Random(3),
      );
      expect(ExamLayout.blocks(paper, withAnswers: true), isNotEmpty);
      // Questions are paginated as whole groups: every question keeps its
      // title, parts and closing rule together so none is split by a page.
      final groups = ExamLayout.groupedBlocks(paper, withAnswers: true);
      final closing = paper.header.closingLine.trim().isEmpty ? 0 : 1;
      expect(groups, hasLength(paper.questions.length + closing));
      for (final group in groups) {
        expect(group, isNotEmpty);
      }
      // A question group ends with its own rule (except the last question,
      // which ends with the closing line).
      expect(groups.first.last.kind, LayoutBlockKind.separator);
      final last = groups.last;
      expect(
        last.map((block) => block.kind),
        closing == 1 ? <LayoutBlockKind>[LayoutBlockKind.closing] : contains(LayoutBlockKind.item),
      );
      for (final answers in <bool>[false, true]) {
        final bytes = ExamDocxBuilder.build(paper, withAnswers: answers);
        final archive = ZipDecoder().decodeBytes(bytes);
        final names = archive.files.map((f) => f.name).toSet();
        expect(names, containsAll(<String>['[Content_Types].xml', 'word/document.xml', 'word/styles.xml']));
        final xml = utf8.decode(archive.findFile('word/document.xml')!.content as List<int>);
        expect(xml, contains('Good Luck'));
        // Word keeps each question on one page: every paragraph but the last
        // of a question carries `keepNext`.
        expect(xml, contains('<w:keepNext/>'));
        File('build/samples/exam${answers ? '_answers' : ''}.docx').writeAsBytesSync(bytes);
      }
    });

    test('pdf export paginates whole questions', () async {
      final paper = ExamGenerator.generate(
        layout: bank.template('final')!.paper,
        bank: bank,
        units: const <int>[1, 2, 3, 4, 5, 6, 7, 8],
        random: Random(3),
      );
      final spacing = paper.style.copyWith(lineSpacing: 1.5, itemSpacingPt: 6, questionSpacingPt: 12);
      final bytes = await ExamPdf.build(paper.copyWith(style: spacing), withAnswers: true);
      expect(utf8.decode(bytes.take(4).toList()), '%PDF');
      // The seven questions no longer fit on one sheet, so the paginator has
      // to decide where each question starts — and it never cuts one in two.
      final pdf = latin1.decode(bytes);
      expect(RegExp(r'/Type\s*/Page[^s]').allMatches(pdf).length, greaterThan(1));
      File('build/samples/exam_spaced.pdf').writeAsBytesSync(bytes);
    });

    test('plan docx export', () async {
      final daily = await PlanDocxBuilder.daily(plans.daily.take(3).toList(), const PlanHeader(school: 'Test'));
      final annual = await PlanDocxBuilder.annual(plans.annual, const PlanHeader());
      for (final bytes in <List<int>>[daily, annual]) {
        expect(ZipDecoder().decodeBytes(bytes).findFile('word/document.xml'), isNotNull);
      }
      File('build/samples/daily_plans.docx').writeAsBytesSync(daily);
      File('build/samples/annual_plan.docx').writeAsBytesSync(annual);
    });

    test('xml escaping', () {
      expect(ExamDocxBuilder.xmlEscape('a < b & "c"'), isNot(contains('<')));
    });
  });

  group('stores', () {
    test('progress round-trips through the key/value store', () async {
      final kv = MemoryKeyValueStore();
      final store = ProgressStore(kv);
      final progress = store.read().copyWith(completedLessons: <String>{'u1l1'});
      await store.write(progress);
      expect(ProgressStore(kv).read().completedLessons, contains('u1l1'));
      expect(StudyProgress.decode(null).completedLessons, isEmpty);
    });
  });
}
