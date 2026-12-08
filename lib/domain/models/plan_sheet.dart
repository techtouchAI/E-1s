/// Pure geometry and column layout of the printed plan sheets.
///
/// The on-screen A4 composer paints these blocks with Flutter's canvas API and
/// the PDF export lays out the same blocks with the `pdf` package, so the
/// preview and the printed file share one source of truth for the order of the
/// sections, the table columns and the page furniture.
library;

import 'package:pdf/pdf.dart' show PdfPageFormat;

import '../../core/theme/plan_sheet_style.dart';
import '../models/plan.dart';

/// Physical A4 size in PDF points (1/72 inch).
abstract final class PlanSheetGeometry {
  static double get pageWidth => PdfPageFormat.a4.width;
  static double get pageHeight => PdfPageFormat.a4.height;
  static double get aspectRatio => pageWidth / pageHeight;
}

/// One piece of the sheet, in the order it is printed.
sealed class PlanBlock {
  const PlanBlock();
}

/// The sheet title (`DAILY TEACHING PLAN — ENGLISH`).
class PlanTitleBlock extends PlanBlock {
  const PlanTitleBlock(this.text, {this.subtitle = '', this.meta = ''});

  final String text;
  final String subtitle;

  /// The school / teacher / class line printed under the subtitle.
  final String meta;
}

/// A run of label/value rows (`Lesson`, `Learning Objectives`, …).
class PlanFieldBlock extends PlanBlock {
  const PlanFieldBlock(this.label, this.value);

  final String label;
  final String value;
}

/// The «Lesson Procedure» table.
class PlanStepsBlock extends PlanBlock {
  const PlanStepsBlock(this.steps);

  final List<PlanStep> steps;
}

/// A section heading (`Lesson Procedure`, `Notes`) printed above a block.
class PlanHeadingBlock extends PlanBlock {
  const PlanHeadingBlock(this.text);

  final String text;
}

/// One cell of a table.
class PlanCell {
  const PlanCell(
    this.text, {
    this.bold = false,
    this.align = PlanCellAlign.left,
    this.head = false,
  });

  final String text;
  final bool bold;
  final PlanCellAlign align;

  /// Whether the cell is part of a header row (tinted, bold, centred).
  final bool head;
}

/// Horizontal alignment of a table cell.
enum PlanCellAlign { left, center, right }

/// One printed row: either a header row or a body row of the table.
class PlanRow {
  PlanRow.cells(this.cells);

  final List<PlanCell> cells;

  /// Columns of the row.
  int get span => cells.length;
}

/// A generic table block with explicit column ratios.
class PlanTableBlock extends PlanBlock {
  const PlanTableBlock({
    required this.columns,
    required this.rows,
    this.widths = const <double>[],
    this.repeatHeader = true,
  });

  /// Header captions; empty for a borderless label/value table.
  final List<String> columns;
  final List<PlanRow> rows;

  /// Relative column widths (FlexColumnWidth fractions); empty means equal.
  final List<double> widths;

  /// Whether the first row repeats at the top of every continued page.
  final bool repeatHeader;
}

/// The signature lines of a daily sheet.
class PlanSignatureBlock extends PlanBlock {
  const PlanSignatureBlock(this.left, this.right);

  final String left;
  final String right;
}

/// One annual-plan row prepared for printing, across the selected columns.
class AnnualTableRow {
  const AnnualTableRow({
    required this.cells,
    this.stripe = false,
    this.unitStart = false,
  });

  final List<PlanCell> cells;

  /// Whether the row belongs to a zebra-striped unit.
  final bool stripe;

  /// Whether the row is the first of its unit (printed with the unit title).
  final bool unitStart;
}

/// Builds the annual table for the selected [columns] and [settings].
abstract final class AnnualTableLayout {
  /// Columns printed for [settings], in the guide's order.
  static List<AnnualColumn> visibleColumns(PlanSheetSettings settings) =>
      <AnnualColumn>[
        for (final column in AnnualColumn.values)
          if (settings.showsColumn(column)) column,
      ];

  /// Relative widths of [columns]; the language column takes the slack.
  static List<double> columnWidths(List<AnnualColumn> columns) => <double>[
        for (final column in columns)
          switch (column) {
            AnnualColumn.index => 0.5,
            AnnualColumn.unit => 1.1,
            AnnualColumn.lesson => 0.6,
            AnnualColumn.focus => 1.0,
            AnnualColumn.language => 2.2,
            AnnualColumn.pages => 0.9,
            AnnualColumn.periods => 0.7,
            AnnualColumn.week => 0.7,
          },
      ];

  /// Header captions of [columns].
  static List<String> headers(List<AnnualColumn> columns) =>
      <String>[for (final column in columns) column.label];

  /// Every printed row of [plan], striped unit by unit.
  ///
  /// The week of each row is derived from the periods of the rows above it
  /// (cumulative periods ÷ periods per week), counted again in each term, so
  /// the printed table has no unexplained blanks; a week the teacher typed by
  /// hand always wins.
  static List<AnnualTableRow> rows(AnnualPlan plan, List<AnnualColumn> columns) {
    final out = <AnnualTableRow>[];
    final perWeek = plan.periodsPerWeek;
    var index = 0;
    var stripe = false;
    var term = 0;
    var periodsInTerm = 0;
    var week = 1;
    for (final unit in plan.units) {
      if (unit.lessons.isEmpty) continue;
      if (unit.term != term) {
        term = unit.term;
        periodsInTerm = 0;
        week = 1;
      }
      for (var i = 0; i < unit.lessons.length; i++) {
        final lesson = unit.lessons[i];
        index++;
        if (perWeek > 0) week = periodsInTerm ~/ perWeek + 1;
        out.add(AnnualTableRow(
          stripe: stripe,
          unitStart: i == 0,
          cells: <PlanCell>[
            for (final column in columns)
              _cellFor(
                column,
                unit,
                lesson,
                index,
                i == 0,
                week: week,
              ),
          ],
        ));
        periodsInTerm += lesson.periods;
      }
      stripe = !stripe;
    }
    return out;
  }

  static PlanCell _cellFor(
    AnnualColumn column,
    AnnualUnit unit,
    AnnualLesson lesson,
    int index,
    bool unitStart, {
    required int week,
  }) {
    switch (column) {
      case AnnualColumn.index:
        return PlanCell('$index', align: PlanCellAlign.center);
      case AnnualColumn.unit:
        // Every row names its unit: the first row carries the full title, the
        // rest repeat the number, so no cell of the table is ever printed
        // blank and a row still makes sense when the page is photocopied.
        if (unitStart) return PlanCell(unit.displayTitle, bold: true);
        return PlanCell(unit.number <= 0 ? unit.title : 'Unit ${unit.number}');
      case AnnualColumn.lesson:
        return PlanCell(lesson.label, bold: true, align: PlanCellAlign.center);
      case AnnualColumn.focus:
        return PlanCell(lesson.topicArea.label);
      case AnnualColumn.language:
        return PlanCell(lesson.language);
      case AnnualColumn.pages:
        return PlanCell(lesson.pagesLabel, align: PlanCellAlign.center);
      case AnnualColumn.periods:
        return PlanCell(lesson.periods <= 0 ? '' : '${lesson.periods}',
            align: PlanCellAlign.center);
      case AnnualColumn.week:
        final declared = lesson.week.trim();
        return PlanCell(
          declared.isNotEmpty ? declared : '$week',
          align: PlanCellAlign.center,
        );
    }
  }

  /// `Term 1 · 4 units · 22 lessons · 26 periods · 6 weeks`.
  static String termSummary(AnnualPlan plan, int term) {
    final units = plan.unitsInTerm(term);
    return 'Term $term · ${units.length} units · ${termLessons(plan, term)} lessons · '
        '${termPeriods(plan, term)} periods · ${plan.weeksInTerm(term)} weeks';
  }

  static int termLessons(AnnualPlan plan, int term) =>
      plan.unitsInTerm(term).fold<int>(0, (sum, unit) => sum + unit.lessons.length);

  static int termPeriods(AnnualPlan plan, int term) => plan.periodsInTerm(term);

  /// The footer note of the annual sheet.
  static String footNote(AnnualPlan plan) =>
      '${plan.periodCount} teaching periods in ${plan.totalWeeks} weeks '
      'at ${plan.periodsPerWeek} periods a week.';
}

/// The furniture line printed under a sheet title.
String planMeta(PlanHeader header, PlanSheetSettings settings) {
  if (!settings.showTeacherLine) return '';
  return <String>[
    if (header.school.trim().isNotEmpty) header.school.trim(),
    if (header.teacher.trim().isNotEmpty) header.teacher.trim(),
    if (header.className.trim().isNotEmpty) header.classLine,
    if (header.date.trim().isNotEmpty) header.date.trim(),
  ].join('  •  ');
}

/// Splits [plan] into the printable blocks of the annual sheet: one table per
/// term, with the term summary as its heading.
List<PlanBlock> annualBlocks(
  AnnualPlan plan,
  PlanSheetSettings settings, {
  required PlanHeader header,
  String title = 'ANNUAL TEACHING PLAN — ENGLISH',
}) {
  final columns = AnnualTableLayout.visibleColumns(settings);
  final meta = planMeta(header, settings);
  if (plan.isEmpty) {
    return <PlanBlock>[
      PlanTitleBlock(title, meta: meta),
      const PlanFieldBlock('', 'The annual plan is not available in this content build.'),
    ];
  }
  final blocks = <PlanBlock>[PlanTitleBlock(title, meta: meta)];
  for (final term in const <int>[1, 2]) {
    final units = plan.unitsInTerm(term);
    if (units.isEmpty) continue;
    blocks.add(PlanHeadingBlock(AnnualTableLayout.termSummary(plan, term)));
    blocks.add(PlanTableBlock(
      columns: AnnualTableLayout.headers(columns),
      rows: <PlanRow>[
        for (final row in AnnualTableLayout.rows(plan, columns))
          PlanRow.cells(row.cells),
      ],
      widths: AnnualTableLayout.columnWidths(columns),
    ));
    blocks.add(PlanFieldBlock('Term $term total',
        '${AnnualTableLayout.termPeriods(plan, term)} periods · '
        '${AnnualTableLayout.termLessons(plan, term)} lessons'));
  }
  blocks.add(PlanFieldBlock('Notes', <String>[
    AnnualTableLayout.footNote(plan),
    if (plan.source.trim().isNotEmpty) plan.source.trim(),
    ...plan.notes,
  ].join('\n')));
  return blocks;
}

/// Splits one daily plan into the printable blocks of its A4 sheet.
List<PlanBlock> dailyBlocks(
  LessonPlan plan,
  PlanHeader header,
  PlanSheetSettings settings, {
  String title = 'DAILY TEACHING PLAN — ENGLISH',
}) {
  final meta = planMeta(header, settings);
  final fields = <PlanBlock>[];
  void field(String label, String value) {
    if (value.trim().isNotEmpty) fields.add(PlanFieldBlock(label, value.trim()));
  }

  final pages = plan.pages.trim();
  field('Lesson', '${plan.title}${pages.isEmpty ? '' : '   ($pages)'}');
  field('Learning Objectives', _bullets(plan.objectives));
  if (settings.showVocabulary) field('Key Vocabulary', plan.vocabulary.join('  •  '));
  if (settings.showStructures) field('Target Language', plan.structures.join('\n'));
  if (settings.showAids) field('Teaching Aids', plan.aids.join('  •  '));
  if (settings.showAssessment) field('Assessment', plan.assessment);
  if (settings.showHomework) field('Homework', plan.homework);
  if (settings.showNotes) field('Notes', plan.notes);

  return <PlanBlock>[
    PlanTitleBlock(title, meta: meta),
    ...fields,
    if (plan.steps.isNotEmpty) PlanHeadingBlock('Lesson Procedure'),
    if (plan.steps.isNotEmpty) PlanStepsBlock(plan.steps),
    if (settings.showSignatures)
      const PlanSignatureBlock("Teacher's signature", "Supervisor's signature"),
  ];
}

String _bullets(List<String> lines) =>
    lines.where((line) => line.trim().isNotEmpty).map((line) => '• ${line.trim()}').join('\n');
