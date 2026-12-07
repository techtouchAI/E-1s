/// Typography and page-furniture settings for printing the student summary
/// (questions with model answers, or the grammar summary only). Mirrors the
/// reference app's print settings so the options match.
library;

/// A printable font family. Each variant bundles a regular and a bold face
/// that support both Arabic and Latin text, so a single font renders the
/// whole sheet without per-script font switching.
enum QuestionPrintFont {
  plex(
    'IBMPlexSansArabic',
    'IBM Plex Sans Arabic (واضح وحديث)',
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Bold.ttf',
  ),
  amiri(
    'Amiri',
    'Amiri (نسخ مطبعي كلاسيكي)',
    'assets/fonts/Amiri-Regular.ttf',
    'assets/fonts/Amiri-Bold.ttf',
  ),
  cairo(
    'Cairo',
    'Cairo (عصري متوازن)',
    'assets/fonts/Cairo-Regular.ttf',
    'assets/fonts/Cairo-Bold.ttf',
  ),
  tajawal(
    'Tajawal',
    'Tajawal (مريح للقراءة)',
    'assets/fonts/Tajawal-Regular.ttf',
    'assets/fonts/Tajawal-Bold.ttf',
  ),
  almarai(
    'Almarai',
    'Almarai (مختصر أنيق)',
    'assets/fonts/Almarai-Regular.ttf',
    'assets/fonts/Almarai-Bold.ttf',
  ),
  kufi(
    'NotoKufiArabic',
    'Noto Kufi Arabic (كوفي هندسي)',
    'assets/fonts/NotoKufiArabic-Regular.ttf',
    'assets/fonts/NotoKufiArabic-Bold.ttf',
  );

  const QuestionPrintFont(
    this.family,
    this.label,
    this.regularAsset,
    this.boldAsset,
  );

  final String family;
  final String label;
  final String regularAsset;
  final String boldAsset;

  /// The embedded font's OpenType family name used by Word, which may differ
  /// from Flutter's local family alias.
  String get wordFamily => switch (this) {
        QuestionPrintFont.plex => 'IBM Plex Sans Arabic',
        QuestionPrintFont.kufi => 'Noto Kufi Arabic',
        _ => family,
      };
}

/// Visual style of the hairline page frame drawn along the margins of the
/// summary sheet.
enum SheetFrameStyle {
  /// No frame (the classic sheet).
  none('بدون'),

  /// One continuous hairline.
  solid('مستمر'),

  /// Dashed hairline.
  dashed('متقطع'),

  /// Two parallel hairlines.
  doubleLine('مزدوج');

  const SheetFrameStyle(this.label);

  /// Short Arabic name shown on the frame chips.
  final String label;

  /// Clearance between the content box and the frame, in points.
  static const double contentInset = 16;

  /// `w:pgBorders` value for the Word export; null when no frame.
  String? get docxBorderValue => switch (this) {
        SheetFrameStyle.none => null,
        SheetFrameStyle.solid => 'single',
        SheetFrameStyle.dashed => 'dashed',
        SheetFrameStyle.doubleLine => 'double',
      };
}

/// Page-margin size offered for the student summary sheet.
enum SheetMarginPreset {
  auto('تلقائي'),
  normal('عادي'),
  tight('ضيق'),
  moderate('معتدل');

  const SheetMarginPreset(this.label);

  /// Short Arabic name shown on the margin chips.
  final String label;

  /// The margin in PDF points for this preset, keeping [current] when the
  /// preset is [auto].
  double resolve({required double current}) => switch (this) {
        SheetMarginPreset.auto => current,
        SheetMarginPreset.normal => 44,
        SheetMarginPreset.tight => 16,
        SheetMarginPreset.moderate => 36,
      };
}

/// What the student-summary printer produces.
enum QuestionPrintMode {
  /// Official-style questions with model answers underneath each question.
  questionsAnswers,

  /// Grammar summary only (rules, examples) without any questions.
  summaryOnly;

  /// Short Arabic label shown in the mode selector.
  String get label => switch (this) {
        QuestionPrintMode.questionsAnswers => 'أسئلة وأجوبة',
        QuestionPrintMode.summaryOnly => 'ملخص فقط',
      };
}
