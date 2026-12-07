/// A printable study sheet shared by «ملخص للطالب» and «حلول الكتاب (دليل
/// المدرس)». One model, two renderers: Word (`PrintDocumentDocx`) and PDF
/// (`PrintDocumentPdf`), so the preview counts and both files always agree.
library;

import 'question_print_settings.dart';

enum PrintEntryKind {
  /// Numbered question / exercise item (English, LTR).
  item,

  /// Plain English paragraph (passage, rule, example).
  paragraph,

  /// Arabic note (explanations, tips) — right-to-left.
  arabic,

  /// Bold English sub-title (e.g. an exercise instruction).
  subtitle,

  /// Simple table; the first row is the header.
  table,
}

class PrintEntry {
  const PrintEntry(
    this.kind,
    this.text, {
    this.answer = '',
    this.note = '',
    this.rows = const <List<String>>[],
  });

  const PrintEntry.item(String text, {String answer = '', String note = ''})
      : this(PrintEntryKind.item, text, answer: answer, note: note);

  const PrintEntry.paragraph(String text) : this(PrintEntryKind.paragraph, text);

  const PrintEntry.arabic(String text) : this(PrintEntryKind.arabic, text);

  const PrintEntry.subtitle(String text, {String note = ''})
      : this(PrintEntryKind.subtitle, text, note: note);

  const PrintEntry.table(List<List<String>> rows) : this(PrintEntryKind.table, '', rows: rows);

  final PrintEntryKind kind;
  final String text;

  /// Model answer printed under an item when answers are shown.
  final String answer;

  /// Small reference such as `SB 5 · A` or `Unit 3`.
  final String note;
  final List<List<String>> rows;
}

class PrintSection {
  const PrintSection({required this.heading, this.subheading = '', required this.entries});

  /// Usually Arabic (`الوحدة 3 — Sport`), rendered right-to-left.
  final String heading;
  final String subheading;
  final List<PrintEntry> entries;

  int get itemCount => entries.where((e) => e.kind == PrintEntryKind.item).length;
}

/// Typography and toggles chosen on the print screen.
class PrintOptions {
  const PrintOptions({
    this.showAnswers = true,
    this.compact = false,
    this.bodySizePt = 12,
    this.titleSizePt = 15,
    this.marginPt = 36,
    this.font = QuestionPrintFont.plex,
    this.marginPreset = SheetMarginPreset.auto,
    this.frameStyle = SheetFrameStyle.none,
  });

  static const double minSize = 9;
  static const double maxSize = 24;

  final bool showAnswers;

  /// «تقليل التباعد بين الأسطر».
  final bool compact;
  final double bodySizePt;
  final double titleSizePt;

  /// Page margin on every side, in points.
  final double marginPt;

  /// The single font family used for the whole sheet (Arabic + Latin).
  final QuestionPrintFont font;

  /// Selected margin preset (summary sheet furniture).
  final SheetMarginPreset marginPreset;

  /// Optional hairline frame drawn along the page margins (summary only).
  final SheetFrameStyle frameStyle;

  double get lineGap => compact ? 1.5 : 4;
  double get entryGap => compact ? 3 : 8;

  /// Resolves the effective margin in points for the PDF renderer.
  double get effectiveMarginPt => marginPreset.resolve(current: marginPt);

  PrintOptions copyWith({
    bool? showAnswers,
    bool? compact,
    double? bodySizePt,
    double? titleSizePt,
    double? marginPt,
    QuestionPrintFont? font,
    SheetMarginPreset? marginPreset,
    SheetFrameStyle? frameStyle,
  }) =>
      PrintOptions(
        showAnswers: showAnswers ?? this.showAnswers,
        compact: compact ?? this.compact,
        bodySizePt: bodySizePt ?? this.bodySizePt,
        titleSizePt: titleSizePt ?? this.titleSizePt,
        marginPt: marginPt ?? this.marginPt,
        font: font ?? this.font,
        marginPreset: marginPreset ?? this.marginPreset,
        frameStyle: frameStyle ?? this.frameStyle,
      );
}

class PrintDocument {
  const PrintDocument({
    required this.title,
    this.subtitle = '',
    required this.sections,
    this.footer = '1st Int — English for Iraq • الأول المتوسط',
  });

  final String title;
  final String subtitle;
  final List<PrintSection> sections;
  final String footer;

  bool get isEmpty => sections.every((s) => s.entries.isEmpty);
  bool get isNotEmpty => !isEmpty;
  int get itemCount => sections.fold<int>(0, (n, s) => n + s.itemCount);
  int get entryCount => sections.fold<int>(0, (n, s) => n + s.entries.length);
}
