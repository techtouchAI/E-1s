/// English daily and annual teaching plans bundled in `assets/content/plans.json`.
library;

List<String> _ls(Object? v) => v is List
    ? v.whereType<String>().toList(growable: false)
    : const <String>[];

String _s(Object? v) => v is String ? v : '';

class PlanStep {
  const PlanStep({required this.title, required this.minutes, required this.text});

  factory PlanStep.fromJson(Map<String, dynamic> json) => PlanStep(
        title: _s(json['title']),
        minutes: (json['minutes'] as num?)?.toInt() ?? 0,
        text: _s(json['text']),
      );

  final String title;
  final int minutes;
  final String text;

  PlanStep copyWith({String? title, int? minutes, String? text}) => PlanStep(
        title: title ?? this.title,
        minutes: minutes ?? this.minutes,
        text: text ?? this.text,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title': title,
        'minutes': minutes,
        'text': text,
      };
}

/// One daily plan, keyed by the curriculum lesson id (e.g. `u1l3`).
class LessonPlan {
  const LessonPlan({
    required this.lessonId,
    required this.unit,
    required this.title,
    this.pages = '',
    this.objectives = const <String>[],
    this.vocabulary = const <String>[],
    this.structures = const <String>[],
    this.aids = const <String>[],
    this.steps = const <PlanStep>[],
    this.assessment = '',
    this.homework = '',
    this.notes = '',
  });

  factory LessonPlan.fromJson(Map<String, dynamic> json) => LessonPlan(
        lessonId: _s(json['lessonId']),
        unit: (json['unit'] as num?)?.toInt() ?? 0,
        title: _s(json['title']),
        pages: _s(json['pages']),
        objectives: _ls(json['objectives']),
        vocabulary: _ls(json['vocabulary']),
        structures: _ls(json['structures']),
        aids: _ls(json['aids']),
        steps: json['steps'] is List
            ? (json['steps'] as List)
                .whereType<Map<String, dynamic>>()
                .map(PlanStep.fromJson)
                .toList(growable: false)
            : const <PlanStep>[],
        assessment: _s(json['assessment']),
        homework: _s(json['homework']),
        notes: _s(json['notes']),
      );

  final String lessonId;
  final int unit;

  /// English lesson title as printed in the book.
  final String title;
  final String pages;

  /// Learning outcomes for the lesson.
  final List<String> objectives;
  final List<String> vocabulary;

  /// التراكيب اللغوية (English examples).
  final List<String> structures;

  /// Teaching aids used in the lesson.
  final List<String> aids;

  /// Guide-aligned lesson procedure stages.
  final List<PlanStep> steps;

  /// Formative assessment guidance.
  final String assessment;

  /// Homework.
  final String homework;
  final String notes;

  int get totalMinutes => steps.fold<int>(0, (sum, s) => sum + s.minutes);

  LessonPlan copyWith({
    List<String>? objectives,
    List<String>? vocabulary,
    List<String>? structures,
    List<String>? aids,
    List<PlanStep>? steps,
    String? assessment,
    String? homework,
    String? notes,
  }) =>
      LessonPlan(
        lessonId: lessonId,
        unit: unit,
        title: title,
        pages: pages,
        objectives: objectives ?? this.objectives,
        vocabulary: vocabulary ?? this.vocabulary,
        structures: structures ?? this.structures,
        aids: aids ?? this.aids,
        steps: steps ?? this.steps,
        assessment: assessment ?? this.assessment,
        homework: homework ?? this.homework,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'lessonId': lessonId,
        'unit': unit,
        'title': title,
        'pages': pages,
        'objectives': objectives,
        'vocabulary': vocabulary,
        'structures': structures,
        'aids': aids,
        'steps': steps.map((s) => s.toJson()).toList(growable: false),
        'assessment': assessment,
        'homework': homework,
        'notes': notes,
      };
}

/// One row of the annual plan: a month with its weekly content.
class AnnualMonth {
  const AnnualMonth({required this.month, required this.term, required this.weeks});

  factory AnnualMonth.fromJson(Map<String, dynamic> json) => AnnualMonth(
        month: _s(json['month']),
        term: (json['term'] as num?)?.toInt() ?? 1,
        weeks: _ls(json['weeks']),
      );

  /// English month name.
  final String month;
  final int term;

  /// Up to four entries, one per week.
  final List<String> weeks;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'month': month,
        'term': term,
        'weeks': weeks,
      };
}

/// Header fields printed on the exported plans.
class PlanHeader {
  const PlanHeader({
    this.school = '',
    this.teacher = '',
    this.className = 'First Intermediate',
    this.section = '',
    this.date = '',
  });

  factory PlanHeader.fromJson(Map<String, dynamic> json) => PlanHeader(
        school: _s(json['school']),
        teacher: _s(json['teacher']),
        className: _englishClassName(json['className']),
        section: _s(json['section']),
        date: _s(json['date']),
      );

  static String _englishClassName(Object? value) {
    final raw = _s(value).trim();
    if (raw.isEmpty || raw == 'الأول المتوسط' || raw == 'الاول المتوسط' || raw == 'الصف الأول المتوسط') {
      return 'First Intermediate';
    }
    return raw;
  }

  final String school;
  final String teacher;
  final String className;
  final String section;
  final String date;

  PlanHeader copyWith({
    String? school,
    String? teacher,
    String? className,
    String? section,
    String? date,
  }) =>
      PlanHeader(
        school: school ?? this.school,
        teacher: teacher ?? this.teacher,
        className: className ?? this.className,
        section: section ?? this.section,
        date: date ?? this.date,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'school': school,
        'teacher': teacher,
        'className': className,
        'section': section,
        'date': date,
      };
}

class PlanBook {
  const PlanBook({required this.daily, required this.annual, this.annualNotes = const <String>[]});

  factory PlanBook.fromJson(Map<String, dynamic> json) => PlanBook(
        daily: json['daily'] is List
            ? (json['daily'] as List)
                .whereType<Map<String, dynamic>>()
                .map(LessonPlan.fromJson)
                .toList(growable: false)
            : const <LessonPlan>[],
        annual: json['annual'] is List
            ? (json['annual'] as List)
                .whereType<Map<String, dynamic>>()
                .map(AnnualMonth.fromJson)
                .toList(growable: false)
            : const <AnnualMonth>[],
        annualNotes: _ls(json['annualNotes']),
      );

  static const PlanBook empty = PlanBook(daily: <LessonPlan>[], annual: <AnnualMonth>[]);

  final List<LessonPlan> daily;
  final List<AnnualMonth> annual;
  final List<String> annualNotes;

  LessonPlan? dailyFor(String lessonId) {
    for (final plan in daily) {
      if (plan.lessonId == lessonId) return plan;
    }
    return null;
  }
}

/// «إعدادات الورقة» of the printed plans (PDF and Word).
class PlanSheetSettings {
  const PlanSheetSettings({
    this.fontSizePt = 10.5,
    this.showVocabulary = true,
    this.showStructures = true,
    this.showAids = true,
    this.showAssessment = true,
    this.showHomework = true,
    this.showNotes = true,
    this.showSignatures = true,
    this.pageFrame = false,
    this.watermark = false,
  });

  factory PlanSheetSettings.fromJson(Map<String, dynamic> json) {
    bool flag(String key, bool fallback) => json[key] is bool ? json[key] as bool : fallback;
    return PlanSheetSettings(
      fontSizePt: ((json['fontSizePt'] as num?) ?? 10.5).clamp(minFontSize, maxFontSize).toDouble(),
      showVocabulary: flag('showVocabulary', true),
      showStructures: flag('showStructures', true),
      showAids: flag('showAids', true),
      showAssessment: flag('showAssessment', true),
      showHomework: flag('showHomework', true),
      showNotes: flag('showNotes', true),
      showSignatures: flag('showSignatures', true),
      pageFrame: flag('pageFrame', false),
      watermark: flag('watermark', false),
    );
  }

  static const double minFontSize = 9;
  static const double maxFontSize = 14;

  final double fontSizePt;
  final bool showVocabulary;
  final bool showStructures;
  final bool showAids;
  final bool showAssessment;
  final bool showHomework;
  final bool showNotes;
  final bool showSignatures;

  /// Border around every page.
  final bool pageFrame;

  /// Diagonal teacher-name watermark under the text.
  final bool watermark;

  /// Word half-points for the body text.
  int get bodyHalfPoints => (fontSizePt * 2).round();

  PlanSheetSettings copyWith({
    double? fontSizePt,
    bool? showVocabulary,
    bool? showStructures,
    bool? showAids,
    bool? showAssessment,
    bool? showHomework,
    bool? showNotes,
    bool? showSignatures,
    bool? pageFrame,
    bool? watermark,
  }) =>
      PlanSheetSettings(
        fontSizePt: fontSizePt ?? this.fontSizePt,
        showVocabulary: showVocabulary ?? this.showVocabulary,
        showStructures: showStructures ?? this.showStructures,
        showAids: showAids ?? this.showAids,
        showAssessment: showAssessment ?? this.showAssessment,
        showHomework: showHomework ?? this.showHomework,
        showNotes: showNotes ?? this.showNotes,
        showSignatures: showSignatures ?? this.showSignatures,
        pageFrame: pageFrame ?? this.pageFrame,
        watermark: watermark ?? this.watermark,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'fontSizePt': fontSizePt,
        'showVocabulary': showVocabulary,
        'showStructures': showStructures,
        'showAids': showAids,
        'showAssessment': showAssessment,
        'showHomework': showHomework,
        'showNotes': showNotes,
        'showSignatures': showSignatures,
        'pageFrame': pageFrame,
        'watermark': watermark,
      };
}
