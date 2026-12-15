import 'dart:convert';
import 'dart:io';

import 'package:first_int/domain/models/curriculum.dart';
import 'package:first_int/domain/models/plan.dart';
import 'package:first_int/domain/services/plan_search.dart';
import 'package:first_int/domain/services/study_content_scope.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String name) =>
    jsonDecode(File('assets/content/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  late Curriculum curriculum;
  late PlanBook plans;
  late Curriculum curriculumG2;
  late PlanBook plansG2;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    curriculum = Curriculum.fromJson(
      curriculum: _json('curriculum.json'),
      glossary: _json('glossary.json'),
      grammar: _json('grammar.json'),
    );
    plans = PlanBook.fromJson(_json('plans.json'));
    curriculumG2 = Curriculum.fromJson(
      curriculum: _json('curriculum_g2.json'),
      glossary: _json('glossary_g2.json'),
      grammar: _json('grammar_g2.json'),
    );
    plansG2 = PlanBook.fromJson(_json('plans_g2.json'));
  });

  PlanSearchEngine engine(
    Curriculum curriculum,
    PlanBook source, {
    required bool fullContent,
    required int grade,
    StudyMode? mode,
  }) {
    final scoped = StudyContentScope.plans(
      source,
      curriculum,
      fullContent: fullContent,
      grade: grade,
      mode: mode,
    );
    return PlanSearchEngine(annual: scoped.annual, daily: scoped.daily);
  }

  group('plans search — 2nd grade', () {
    test('focused scope searches its own annual rows and daily plans', () {
      final focused = engine(curriculumG2, plansG2, fullContent: false, grade: 2);
      final stonehenge = focused.search('Stonehenge');
      expect(stonehenge.map((hit) => hit.kind), <PlanSearchKind>[
        PlanSearchKind.lesson,
        PlanSearchKind.plan,
        PlanSearchKind.plan,
      ]);
      expect(stonehenge.first.title, 'Camping at Stonehenge');
      expect(stonehenge.first.lessonId, 'u2st');
      expect(stonehenge.first.badge, 'Unit 2 • S • Skills');
      expect(stonehenge[1].lessonId, 'u2st');
      expect(stonehenge[2].lessonId, 'u2x');

      expect(focused.search('Stonehenge', kind: PlanSearchKind.lesson), hasLength(1));
      expect(focused.search('Stonehenge', kind: PlanSearchKind.plan), hasLength(2));
      expect(focused.search('Stonehenge', kind: PlanSearchKind.unit), isEmpty);

      final zoologist = focused.search('zoologist');
      expect(zoologist, hasLength(1));
      expect(zoologist.single.kind, PlanSearchKind.plan);
      expect(zoologist.single.badge, 'الوحدة 6 • الأهداف');
      expect(zoologist.single.lessonId, 'u6l6');
      expect(zoologist.single.field, 'الأهداف');

      final headline = focused.search('headline');
      expect(headline.map((hit) => hit.kind), <PlanSearchKind>[
        PlanSearchKind.lesson,
        PlanSearchKind.plan,
      ]);
      expect(headline.first.title, 'World problems');
      expect(headline.first.badge, 'Unit 7 • 1 • Grammar');

      // Unit 4 is outside the focused scope: its objectives and vocabulary are
      // not matched.
      expect(focused.search('gist and detail'), isEmpty);
      expect(focused.search('final copy'), isEmpty);
      expect(focused.search('Unit 4').where((hit) => hit.kind == PlanSearchKind.unit), isEmpty);
      expect(focused.search('Unit 8').where((hit) => hit.kind == PlanSearchKind.unit), isEmpty);
      expect(focused.search('Unit 8').where((hit) => hit.kind == PlanSearchKind.plan), isNotEmpty);

      final unitTwo = focused.search('Unit 2');
      expect(unitTwo.first.kind, PlanSearchKind.unit);
      expect(unitTwo.first.title, 'Unit 2 · Healthy lifestyle');
      expect(unitTwo.first.snippet, '11 lessons · 20 periods');
      expect(unitTwo.first.badge, 'الفصل الأول');
      expect(unitTwo.where((hit) => hit.kind == PlanSearchKind.plan), isNotEmpty);
      expect(unitTwo.where((hit) => hit.kind == PlanSearchKind.unit), hasLength(1));

      final apostrophe = focused.search('possessive apostrophe');
      expect(apostrophe.map((hit) => hit.kind), <PlanSearchKind>[
        PlanSearchKind.lesson,
        PlanSearchKind.plan,
      ]);
      expect(apostrophe.last.field, 'الأهداف');
    });

    test('full scope also reaches the review units', () {
      final full = engine(curriculumG2, plansG2, fullContent: true, grade: 2);
      final gist = full.search('gist and detail');
      expect(gist, hasLength(2));
      expect(gist.first.lessonId, 'u4l1');
      expect(gist.last.badge, 'الوحدة 4 • الأهداف');
      final finalCopy = full.search('final copy');
      expect(finalCopy, hasLength(2));
      expect(finalCopy.first.lessonId, 'u8l4');
      expect(full.search('headline'), hasLength(3));
      expect(full.search('Stonehenge'), hasLength(3));
      final unitEight = full.search('Unit 8');
      expect(unitEight.first.kind, PlanSearchKind.unit);
      expect(unitEight.first.title, 'Unit 8 · Review');
      expect(unitEight.first.snippet, '5 lessons · 10 periods');
      expect(unitEight.first.badge, 'الفصل الثاني');
      final unitFour = full.search('Unit 4');
      expect(unitFour.first.kind, PlanSearchKind.unit);
      expect(unitFour.first.title, 'Unit 4 · Review');
    });

    test('booklet mode has no plans to search', () {
      final focused = engine(curriculumG2, plansG2, fullContent: false, grade: 2);
      final handout = engine(
        curriculumG2,
        plansG2,
        fullContent: false,
        grade: 2,
        mode: StudyMode.handout,
      );
      for (final query in const <String>[
        'Stonehenge',
        'zoologist',
        'Unit 2',
        'Round up',
        'possessive apostrophe',
      ]) {
        expect(focused.search(query), isNotEmpty, reason: 'focused keeps $query');
        expect(handout.search(query), isEmpty, reason: 'handout has no $query');
      }
    });
  });

  group('plans search — 1st grade', () {
    test('focused scope keeps the required story and passage sessions only', () {
      final focused = engine(curriculum, plans, fullContent: false, grade: 1);
      final roundUp = focused.search('Round up');
      expect(roundUp, hasLength(6));
      expect(roundUp.every((hit) => hit.kind == PlanSearchKind.plan), isTrue);
      expect(roundUp.every((hit) => hit.lessonId.endsWith('st')), isTrue);
      expect(roundUp.first.badge, 'الوحدة 1 • الخطوات');

      final australia = focused.search('A letter from Australia');
      expect(australia.map((hit) => hit.kind), <PlanSearchKind>[
        PlanSearchKind.lesson,
        PlanSearchKind.plan,
      ]);
      expect(australia.first.lessonId, 'u1l8');
      expect(australia.first.badge, 'Unit 1 • 8 • Vocabulary');
      expect(australia.last.title, 'Unit 1 – Lesson 8: A letter from Australia');
      expect(australia.last.badge, 'الوحدة 1 • العنوان');

      final camping = focused.search('camping');
      expect(camping, hasLength(1));
      expect(camping.single.lessonId, 'u3st');
      expect(camping.single.badge, 'الوحدة 3 • المفردات');

      // Lessons outside the verified passage/writing/story sessions are not
      // searched in the focused scope.
      expect(focused.search('flamingos'), isEmpty);
      expect(focused.search('Unit 1 – Lesson 3'), isEmpty);
      final storyTime = focused.search('Story time');
      expect(storyTime, hasLength(6));
      expect(storyTime.every((hit) => hit.kind == PlanSearchKind.plan), isTrue);
      final unitTwo = focused.search('Unit 2');
      expect(unitTwo.first.kind, PlanSearchKind.unit);
      expect(unitTwo.first.title, 'Unit 2 · Dates and seasons');
      expect(unitTwo.first.snippet, '3 lessons · 5 periods');
    });

    test('full scope reaches every daily plan and the review units', () {
      final full = engine(curriculum, plans, fullContent: true, grade: 1);
      final roundUp = full.search('Round up');
      expect(roundUp, hasLength(19));
      expect(roundUp.take(6).every((hit) => hit.kind == PlanSearchKind.lesson), isTrue);
      expect(full.search('Story time'), hasLength(6));
      final flamingos = full.search('flamingos');
      expect(flamingos, hasLength(3));
      expect(flamingos.first.lessonId, 'u1l3');
      expect(flamingos.where((hit) => hit.kind == PlanSearchKind.plan), hasLength(2));
      final camping = full.search('camping');
      expect(camping, hasLength(3));
      expect(camping.every((hit) => hit.kind == PlanSearchKind.plan), isTrue);
      final unitTwo = full.search('Unit 2');
      expect(unitTwo.first.kind, PlanSearchKind.unit);
      expect(unitTwo.first.snippet, '10 lessons · 18 periods');
      expect(unitTwo.where((hit) => hit.kind == PlanSearchKind.plan), isNotEmpty);
      // «Review» unit rows are in the full annual plan.
      final unitFour = full.search('Unit 4');
      expect(unitFour.first.kind, PlanSearchKind.unit);
      expect(unitFour.first.title, 'Unit 4 · Review');
      expect(unitFour.where((hit) => hit.kind == PlanSearchKind.lesson), isNotEmpty);
    });

    test('empty and unknown queries return nothing; limit caps results', () {
      final full = engine(curriculumG2, plansG2, fullContent: true, grade: 2);
      expect(full.search('   '), isEmpty);
      expect(full.search('كلمة لا وجود لها إطلاقاً'), isEmpty);
      expect(full.search('Unit', limit: 5), hasLength(5));
      expect(full.search('Unit'), isNotEmpty);
    });
  });
}
