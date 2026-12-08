import 'package:flutter/painting.dart';

/// Shared look of the printed plan sheets, used by the on-screen A4 pages and
/// by the PDF and Word exports so all three renderers agree.
///
/// The constants here are *presentation* values only: the plans themselves
/// stay English (labels, table headers and content), which is why the sheet is
/// composed left-to-right.
abstract final class PlanSheetStyle {
  /// Accent used for the title band and the table header row.
  static const Color band = Color(0xff154c79);

  /// Tint of the header row of the detail tables.
  static const Color headFill = Color(0xffdce8f4);

  /// Tint of the alternating (zebra) unit rows of the annual table.
  static const Color stripeFill = Color(0xfff4f8fb);

  /// Colour of table rules and frames.
  static const Color rule = Color(0xff7d97ad);

  /// Very light colour of the teacher-name watermark.
  static const Color watermark = Color(0xffe2eaf2);

  /// Body ink of the printed text.
  static const Color ink = Color(0xff141c24);

  /// Margins never go below this many points, so a picky printer keeps the
  /// frame and the footer inside the printable area.
  static const double minMargin = 16;

  /// Height reserved under the content for the page footer, in points.
  static const double footerSpace = 22;

  /// Padding inside a table cell, in points.
  static const double cellPaddingX = 4;
  static const double cellPaddingY = 3;

  /// Width share of the label column of the daily detail tables.
  static const double dailyLabelWidth = 108;

  /// Width share of the "minutes" column of the procedure table.
  static const double dailyMinutesWidth = 46;

  /// Heading sizes relative to the body size of the sheet.
  static double sheetTitleSize(double body) => body + 4;
  static double sectionTitleSize(double body) => body + 1.5;
  static double tableHeaderSize(double body) => body;
}
