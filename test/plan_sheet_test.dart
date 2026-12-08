import 'dart:convert';
import 'dart:io';

import 'package:first_int/domain/models/plan.dart';
import 'package:first_int/domain/models/plan_sheet.dart';
import 'package:first_int/domain/models/sheet_insert.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String name) =>
    jsonDecode(File('assets/content/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  late PlanBook plans;

  setUpAll(() => plans = PlanBook.fromJson(_json('plans.json')));

  group('annual plan follows the guide', () {
    test('every lesson of the curriculum is scheduled once, in order', () {
      final scheduled = <String>[
        for (final unit in plans.annual.units)
          for (final lesson in unit.lessons) lesson.lessonId,
      ];
      expect(scheduled.toSet(), hasLength(scheduled.length));
      expect(scheduled, hasLength(74));
      expect(plans.annual.units.map((u) => u.number), <int>[1, 2, 3, 4, 5, 6, 7, 8]);
      expect(plans.annual.unitsInTerm(1).map((u) => u.number), <int>[1, 2, 3, 4]);
      expect(plans.annual.unitsInTerm(2).map((u) => u.number), <int>[5, 6, 7, 8]);
    });

    test('rows state the language focus, the pages and the periods', () {
      for (final unit in plans.annual.units) {
        for (final lesson in unit.lessons) {
          expect(lesson.title.trim(), isNotEmpty);
          expect(lesson.label.trim(), isNotEmpty);
          expect(lesson.language.trim(), isNotEmpty);
          expect(lesson.pagesLabel.trim(), isNotEmpty);
          expect(lesson.periods, greaterThanOrEqualTo(1));
          // The stored week stays empty: the sheet counts it from the periods.
          expect(lesson.week, isEmpty, reason: 'the week is counted, not stored');
        }
      }
      // Two periods per lesson, one for the round up and the story.
      final unit1 = plans.annual.units.first.lessons;
      expect(unit1.first.periods, 2);
      expect(unit1.firstWhere((l) => l.label == 'R').periods, 1);
      expect(unit1.firstWhere((l) => l.label == 'S').periods, 1);
    });

    test('the totals add up and the weeks are computed, not invented', () {
      const periodsPerWeek = 5;
      final periods = plans.annual.periodCount;
      expect(plans.annual.periodsPerWeek, periodsPerWeek);
      expect(periods, greaterThan(0));
      expect(plans.annual.totalWeeks, (periods / periodsPerWeek).ceil());
      expect(
        plans.annual.weeksInTerm(1) + plans.annual.weeksInTerm(2),
        plans.annual.totalWeeks,
      );
    });

    test('the week column is counted from the periods, term by term', () {
      final columns = <AnnualColumn>[AnnualColumn.unit, AnnualColumn.periods, AnnualColumn.week];
      final rows = AnnualTableLayout.rows(plans.annual, columns);
      // Unit 1: two periods a lesson, five a week — periods 1-5 are week 1,
      // so the fourth lesson (periods 7-8) is the first of week 2.
      expect(rows[0].cells[2].text, '1');
      expect(rows[2].cells[2].text, '1');
      expect(rows[3].cells[2].text, '2');
      // The second term restarts at week 1 with Unit 5.
      final unit5 = rows.firstWhere((row) => row.cells[0].text.startsWith('Unit 5'));
      expect(unit5.cells[2].text, '1');
      // A week typed by the teacher always wins over the counted one.
      final typed = AnnualPlan(
        terms: <int, List<AnnualUnit>>{
          1: <AnnualUnit>[
            AnnualUnit(
              id: 'u1',
              number: 1,
              title: 'Unit',
              term: 1,
              lessons: const <AnnualLesson>[
                AnnualLesson(lessonId: 'a', label: '1', title: 'A', periods: 2, week: 'W3'),
              ],
            ),
          ],
        },
      );
      expect(AnnualTableLayout.rows(typed, columns).single.cells[2].text, 'W3');
    });

    test('the table prints a row per lesson with a header', () {
      final columns = AnnualTableLayout.visibleColumns(const PlanSheetSettings());
      expect(columns, contains(AnnualColumn.periods));
      expect(columns, contains(AnnualColumn.week));
      // Defaults hide the row number and the topic-area tag.
      expect(columns, isNot(contains(AnnualColumn.rowNumber)));
      final rows = AnnualTableLayout.rows(plans.annual, columns);
      expect(rows, hasLength(74));
      for (final row in rows) {
        expect(row.cells, hasLength(columns.length));
        for (var i = 0; i < columns.length; i++) {
          // No column is printed blank: the week is counted from the periods
          // (five a week, restarted each term) and a typed week wins.
          expect(row.cells[i].text.trim(), isNotEmpty,
              reason: '${columns[i].label} of ${row.cells.first.text}');
        }
      }
    });
  });

  group('sheet settings', () {
    test('frames replace the old page-frame flag', () {
      final legacy = PlanSheetSettings.fromJson(const <String, dynamic>{'pageFrame': true});
      expect(legacy.frameStyle, SheetFrameStyle.solid);
      expect(PlanSheetSettings.fromJson(const <String, dynamic>{})
          .frameStyle, SheetFrameStyle.none);
      final round = PlanSheetSettings.fromJson(
          jsonDecode(jsonEncode(const PlanSheetSettings(frameStyle: SheetFrameStyle.dashed).toJson()))
              as Map<String, dynamic>);
      expect(round.frameStyle, SheetFrameStyle.dashed);
    });

    test('the annual columns keep a lesson column when migrated', () {
      expect(AnnualColumn.migrate(<String>['unit', 'periods']),
          <String>{'unit', 'periods', 'lesson'});
      expect(AnnualColumn.migrate(<String>['gone']), AnnualColumn.defaultIds);
    });

    test('inserts are clamped, placed and removed', () {
      const settings = PlanSheetSettings();
      final withInsert = settings.withInsert(
        const SheetInsert(id: 'a', kind: SheetInsertKind.shape, shape: SheetShape.ellipse),
      );
      expect(withInsert.inserts, hasLength(1));
      final placed = withInsert.withPlacedInsert('a', 1, 40, 60, 300, 90);
      final insert = placed.inserts.single;
      expect(insert.isPositioned, isTrue);
      expect(insert.page, 1);
      expect(insert.widthPt, 300);
      expect(placed.removeInsert('a').inserts, isEmpty);
      expect(placed.withInsertShape('a', SheetShape.ellipse).inserts.single.shape, SheetShape.ellipse);
      // Clamped to the offered range.
      expect(const SheetInsert(id: 'b', kind: SheetInsertKind.shape).resizedTo(9999).widthPt,
          SheetInsert.maxWidthPt);
    });

    test('margins never squeeze the frame off the page', () {
      expect(
        const PlanSheetSettings(marginPreset: SheetMarginPreset.tight).resolveMargin(28),
        greaterThanOrEqualTo(SheetFrameStyle.contentInset + 4),
      );
      expect(const PlanSheetSettings().resolveMargin(28), 28);
      expect(const PlanSheetSettings(marginPreset: SheetMarginPreset.normal).resolveMargin(28), 44);
    });
  });

  group('blocks', () {
    test('the daily sheet prints the lesson, its procedure and the signatures', () {
      final blocks = dailyBlocks(
        plans.daily.first,
        const PlanHeader(school: 'Al Noor', teacher: 'Kinan'),
        const PlanSheetSettings(),
      );
      expect(blocks.first, isA<PlanTitleBlock>());
      expect(blocks.whereType<PlanStepsBlock>(), hasLength(1));
      expect(blocks.whereType<PlanSignatureBlock>(), hasLength(1));
      final title = blocks.first as PlanTitleBlock;
      expect(title.meta, contains('Al Noor'));
      expect(title.meta, contains('Kinan'));
      // Every field keeps its label so the printed sheet is self-describing.
      final labels = blocks.whereType<PlanFieldBlock>().map((b) => b.label).toList();
      expect(labels, contains('Learning Objectives'));
      expect(labels, contains('Key Vocabulary'));
    });

    test('hidden sections drop out of the daily sheet', () {
      final blocks = dailyBlocks(
        plans.daily.first,
        const PlanHeader(),
        const PlanSheetSettings(
          showVocabulary: false,
          showHomework: false,
          showSignatures: false,
          showTeacherLine: false,
        ),
      );
      final labels = blocks.whereType<PlanFieldBlock>().map((b) => b.label).toList();
      expect(labels, isNot(contains('Key Vocabulary')));
      expect(labels, isNot(contains('Homework')));
      expect(blocks.whereType<PlanSignatureBlock>(), isEmpty);
      expect((blocks.first as PlanTitleBlock).meta, isEmpty);
    });

    test('the annual sheet has one table per term plus the totals', () {
      final blocks = annualBlocks(
        plans.annual,
        const PlanSheetSettings(),
        header: const PlanHeader(),
      );
      expect(blocks.first, isA<PlanTitleBlock>());
      expect(blocks.whereType<PlanTableBlock>(), hasLength(2));
      final labels = blocks.whereType<PlanFieldBlock>().map((b) => b.label).toList();
      expect(labels, contains('Notes'));
      for (final table in blocks.whereType<PlanTableBlock>()) {
        expect(table.columns, contains('Periods'));
        // The header row stays a plain list of captions on the block; it is the
        // renderer that tints and repeats it. Body rows never print blank.
        expect(table.rows, isNotEmpty);
        expect(table.rows.first.cells.every((cell) => cell.text.trim().isNotEmpty), isTrue);
      }
    });

    test('a legacy month plan still opens as a unit table', () {
      final legacy = AnnualPlan.fromJson(<dynamic>[
        <String, dynamic>{
          'month': 'October',
          'term': 1,
          'weeks': <String>['Unit 1: L1 The holidays', 'L2 Richard in Iraq'],
        },
      ]);
      expect(legacy.units, hasLength(1));
      expect(legacy.units.single.lessons, hasLength(2));
      expect(legacy.units.single.number, 1);
    });
  });
}
