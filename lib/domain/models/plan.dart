/// English daily and annual teaching plans bundled in `assets/content/plans.json`.
///
/// The daily plans are one 45-minute sheet per guide session; the annual plan
/// is the term-by-term table of the Teacher's Guide's *Unit Summary* pages
/// (unit · lesson · language focus · pages · periods), which is the schedule
/// the guide itself defines. Content is English only — the surrounding
/// interface is Arabic.
library;

import 'sheet_insert.dart';

List<String> _ls(Object? v) => v is List
    ? v.whereType<String>().toList(growable: false)
    : const <String>[];

String _s(Object? v) => v is String ? v : '';

int _i(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;

double _d(Object? v, [double fallback = 0]) => v is num ? v.toDouble() : fallback;

/// One stage of a lesson's procedure, with the minutes it is planned for.
class PlanStep {
  const PlanStep({required this.title, required this.minutes, required this.text});

  factory PlanStep.fromJson(Map<String, dynamic> json) => PlanStep(
        title: _s(json['title']),
        minutes: _i(json['minutes']),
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
        unit: _i(json['unit']),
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

  /// The target language (grammar / functions) of the lesson.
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

/// The *Topic area* of a lesson, as the Teacher's Guide's Unit Summary groups
/// its rows: a short English tag printed in the annual table.
enum AnnualTopicArea {
  vocabulary('Vocabulary'),
  grammar('Grammar'),
  pronunciation('Pronunciation'),
  skills('Skills'),
  revision('Revision');

  const AnnualTopicArea(this.label);

  final String label;

  static AnnualTopicArea fromId(Object? raw) {
    for (final value in AnnualTopicArea.values) {
      if (value.name == raw) return value;
    }
    return AnnualTopicArea.skills;
  }
}

/// One row of the annual plan: a lesson of the Teaching Guide's schedule.
class AnnualLesson {
  const AnnualLesson({
    required this.lessonId,
    required this.label,
    required this.title,
    this.topicArea = AnnualTopicArea.skills,
    this.language = '',
    this.sb = '',
    this.ab = '',
    this.periods = 1,
    this.week = '',
    this.notes = '',
  });

  factory AnnualLesson.fromJson(Map<String, dynamic> json) => AnnualLesson(
        lessonId: _s(json['lessonId']),
        label: _s(json['label']),
        title: _s(json['title']),
        topicArea: AnnualTopicArea.fromId(json['topicArea']),
        language: _s(json['language']),
        sb: _s(json['sb']),
        ab: _s(json['ab']),
        periods: _i(json['periods'], 1).clamp(0, 20),
        week: _s(json['week']),
        notes: _s(json['notes']),
      );

  /// Id of the curriculum lesson (`u1l1`, `u1ru`, …); empty for a row that
  /// has no library lesson.
  final String lessonId;

  /// The guide's lesson label inside the unit: `1` … `8`, `R` (Round up),
  /// `S` (Story time), `P` (Project), `X` (Extra activities).
  final String label;

  /// The lesson title as printed in the guide's Topic column.
  final String title;

  /// Which summary column the guide lists the row under.
  final AnnualTopicArea topicArea;

  /// The guide's *Language* cell: the target language of the lesson.
  final String language;

  /// Student's Book page(s).
  final String sb;

  /// Activity Book page(s).
  final String ab;

  /// Teaching periods the guide allocates to the lesson (`1/2` = two).
  final int periods;

  /// The week the teacher writes by hand on the printed sheet.
  final String week;

  final String notes;

  /// `SB 4 / AB 4–5`, omitting the book that has no pages.
  String get pagesLabel => <String>[
        if (sb.trim().isNotEmpty) 'SB ${sb.trim()}',
        if (ab.trim().isNotEmpty) 'AB ${ab.trim()}',
      ].join(' / ');

  Map<String, dynamic> toJson() => <String, dynamic>{
        'lessonId': lessonId,
        'label': label,
        'title': title,
        'topicArea': topicArea.name,
        'language': language,
        'sb': sb,
        'ab': ab,
        'periods': periods,
        'week': week,
        'notes': notes,
      };
}

/// One unit of the annual plan with its schedule rows.
class AnnualUnit {
  const AnnualUnit({
    required this.id,
    required this.number,
    required this.title,
    required this.term,
    required this.lessons,
    this.isReview = false,
    this.sbPages = '',
    this.abPages = '',
  });

  factory AnnualUnit.fromJson(Map<String, dynamic> json) => AnnualUnit(
        id: _s(json['id']),
        number: _i(json['number']),
        title: _s(json['title']),
        term: _i(json['term'], 1) == 2 ? 2 : 1,
        isReview: json['isReview'] == true,
        sbPages: _s(json['sbPages']),
        abPages: _s(json['abPages']),
        lessons: json['lessons'] is List
            ? (json['lessons'] as List)
                .whereType<Map<String, dynamic>>()
                .map(AnnualLesson.fromJson)
                .toList(growable: false)
            : const <AnnualLesson>[],
      );

  final String id;
  final int number;
  final String title;
  final int term;
  final bool isReview;
  final String sbPages;
  final String abPages;
  final List<AnnualLesson> lessons;

  /// `Unit 1 · My spare time`, or `Review` for the revision units.
  String get displayTitle =>
      number <= 0 ? title : 'Unit $number · $title';

  int get periods => lessons.fold<int>(0, (sum, lesson) => sum + lesson.periods);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'number': number,
        'title': title,
        'term': term,
        'isReview': isReview,
        'sbPages': sbPages,
        'abPages': abPages,
        'lessons': lessons.map((lesson) => lesson.toJson()).toList(growable: false),
      };
}

/// The annual plan: the guide's term-by-term schedule with the periods it
/// allocates, so the table has no gaps and the totals are checkable.
class AnnualPlan {
  const AnnualPlan({
    this.terms = const <int, List<AnnualUnit>>{},
    this.periodsPerWeek = 5,
    this.notes = const <String>[],
    this.source = '',
  });

  factory AnnualPlan.fromJson(Object? json) => switch (json) {
        Map<String, dynamic> map => AnnualPlan._fromMap(map),
        List<dynamic> legacy => AnnualPlan._fromLegacyMonths(legacy),
        _ => empty,
      };

  factory AnnualPlan._fromMap(Map<String, dynamic> json) {
    final terms = <int, List<AnnualUnit>>{};
    final rawTerms = json['terms'];
    if (rawTerms is List) {
      for (final rawTerm in rawTerms.whereType<Map<String, dynamic>>()) {
        final term = _i(rawTerm['term'], 1) == 2 ? 2 : 1;
        final units = rawTerm['units'] is List
            ? (rawTerm['units'] as List)
                .whereType<Map<String, dynamic>>()
                .map(AnnualUnit.fromJson)
                .toList(growable: false)
            : const <AnnualUnit>[];
        terms[term] = units;
      }
    }
    return AnnualPlan(
      terms: terms,
      periodsPerWeek: _i(json['periodsPerWeek'], 5).clamp(1, 12),
      notes: _ls(json['notes']),
      source: _s(json['source']),
    );
  }

  /// Reads the month/week layout of the first release (`annual: [{month,
  /// term, weeks}]`) into unit/lesson rows, so an install upgraded in place
  /// still shows what it used to show instead of an empty table.
  factory AnnualPlan._fromLegacyMonths(List<dynamic> months) {
    final terms = <int, List<AnnualUnit>>{};
    final notes = <String>[];
    for (final raw in months.whereType<Map<String, dynamic>>()) {
      final term = _i(raw['term'], 1) == 2 ? 2 : 1;
      final monthsInTerm = terms.putIfAbsent(term, () => <AnnualUnit>[]);
      for (final label in _ls(raw['weeks'])) {
        if (label.trim().isEmpty) continue;
        final unit = monthsInTerm.isEmpty || label.startsWith('Unit ')
            ? _legacyNewUnit(monthsInTerm.length, term, label)
            : null;
        if (unit != null) {
          monthsInTerm.add(unit);
        } else {
          final current = monthsInTerm.last;
          monthsInTerm[monthsInTerm.length - 1] = AnnualUnit(
            id: current.id,
            number: current.number,
            title: current.title,
            term: current.term,
            isReview: current.isReview,
            sbPages: current.sbPages,
            abPages: current.abPages,
            lessons: <AnnualLesson>[
              ...current.lessons,
              AnnualLesson(lessonId: '', label: '', title: label),
            ],
          );
        }
      }
    }
    notes.add('This plan was saved by an earlier release; review it against '
        "the Teacher's Guide and rebuild the content.");
    return AnnualPlan(terms: terms, notes: notes);
  }

  static AnnualUnit? _legacyNewUnit(int index, int term, String label) {
    final match = RegExp(r'^Unit (\d+):\s*(.*)$').firstMatch(label.trim());
    if (match == null) return null;
    return AnnualUnit(
      id: 'u${match.group(1)}',
      number: int.tryParse(match.group(1)!) ?? index + 1,
      title: '',
      term: term,
      lessons: <AnnualLesson>[
        AnnualLesson(lessonId: '', label: '', title: match.group(2) ?? ''),
      ],
    );
  }

  static const AnnualPlan empty = AnnualPlan();

  /// Units per term (1 and 2); a missing term is simply empty.
  final Map<int, List<AnnualUnit>> terms;
  final int periodsPerWeek;
  final List<String> notes;

  /// Where the schedule comes from, printed under the table title.
  final String source;

  List<AnnualUnit> unitsInTerm(int term) => terms[term] ?? const <AnnualUnit>[];

  bool get isEmpty => terms.values.every((units) => units.isEmpty);

  List<AnnualUnit> get units =>
      <AnnualUnit>[for (final term in const <int>[1, 2]) ...unitsInTerm(term)];

  int get lessonCount => units.fold<int>(0, (sum, unit) => sum + unit.lessons.length);

  int get periodCount => units.fold<int>(0, (sum, unit) => sum + unit.periods);

  /// Whole teaching weeks the schedule needs at [periodsPerWeek] periods a
  /// week, rounded up — a real figure the sheet states instead of a blank.
  int get totalWeeks =>
      periodsPerWeek <= 0 ? 0 : (periodCount / periodsPerWeek).ceil();

  int periodsInTerm(int term) =>
      unitsInTerm(term).fold<int>(0, (sum, unit) => sum + unit.periods);

  int weeksInTerm(int term) => periodsPerWeek <= 0
      ? 0
      : (periodsInTerm(term) / periodsPerWeek).ceil();

  Map<String, dynamic> toJson() => <String, dynamic>{
        'periodsPerWeek': periodsPerWeek,
        'source': source,
        'terms': <Map<String, dynamic>>[
          for (final term in const <int>[1, 2])
            <String, dynamic>{
              'term': term,
              'units': unitsInTerm(term).map((unit) => unit.toJson()).toList(growable: false),
            },
        ],
        'notes': notes,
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
    if (raw == 'الثاني المتوسط' || raw == 'الصف الثاني المتوسط') {
      return 'Second Intermediate';
    }
    return raw;
  }

  final String school;
  final String teacher;
  final String className;
  final String section;
  final String date;

  /// `First Intermediate / A`, omitting the section when it is empty.
  String get classLine =>
      section.trim().isEmpty ? className.trim() : '${className.trim()} / ${section.trim()}';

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
  const PlanBook({required this.daily, this.annual = AnnualPlan.empty});

  factory PlanBook.fromJson(Map<String, dynamic> json) => PlanBook(
        daily: json['daily'] is List
            ? (json['daily'] as List)
                .whereType<Map<String, dynamic>>()
                .map(LessonPlan.fromJson)
                .toList(growable: false)
            : const <LessonPlan>[],
        // `annual` is an object; earlier releases wrote `annual` (months) and
        // `annualNotes` side by side, which the legacy reader still accepts.
        annual: json.containsKey('annual')
            ? AnnualPlan.fromJson(json['annual'])
            : AnnualPlan(notes: _ls(json['annualNotes'])),
      );

  static const PlanBook empty = PlanBook(daily: <LessonPlan>[]);

  final List<LessonPlan> daily;
  final AnnualPlan annual;

  LessonPlan? dailyFor(String lessonId) {
    for (final plan in daily) {
      if (plan.lessonId == lessonId) return plan;
    }
    return null;
  }
}

/// Columns of the printed annual table, in the order of the Teacher's Guide.
enum AnnualColumn {
  rowNumber('#', '#'),
  unit('Unit', 'الوحدة'),
  lesson('Lesson', 'الدرس'),
  focus('Topic area', 'المجال'),
  language('Language focus', 'المحتوى اللغوي'),
  pages('Pages', 'الصفحات'),
  periods('Periods', 'الحصص'),
  week('Week', 'الأسبوع');

  const AnnualColumn(this.label, this.arabicLabel);

  /// English caption printed in the sheet's header row.
  final String label;

  /// Arabic caption shown in the sheet-settings chips.
  final String arabicLabel;

  /// Column id used in the saved settings: the name, except for [rowNumber]
  /// whose id stays `index` so settings saved by earlier builds still open.
  String get id => this == AnnualColumn.rowNumber ? 'index' : name;

  /// Columns the guide's Unit Summary states outright, plus the week the
  /// teacher fills in; these are shown by default so the table never opens
  /// with holes in it.
  static const Set<String> defaultIds = <String>{
    'unit',
    'lesson',
    'language',
    'pages',
    'periods',
    'week',
  };

  static const Set<String> allIds = <String>{
    'index',
    'unit',
    'lesson',
    'focus',
    'language',
    'pages',
    'periods',
    'week',
  };

  static AnnualColumn? byId(String id) {
    for (final column in AnnualColumn.values) {
      if (column.id == id) return column;
    }
    return null;
  }

  /// Drops ids that no longer exist and adds the lesson column to any saved
  /// selection that lost it, so the table always keeps a row caption.
  static Set<String> migrate(Iterable<String> saved) {
    final ids = <String>{
      for (final id in saved)
        if (allIds.contains(id)) id,
    };
    if (ids.isEmpty) return defaultIds;
    ids.add(AnnualColumn.lesson.id);
    return ids;
  }
}

/// «إعدادات الورقة» of the printed plans (A4 preview, PDF and Word).
///
/// Every measurement is in PDF points (1/72 inch) so the on-screen sheet, the
/// PDF export and the Word export use the same physical sizes.
class PlanSheetSettings {
  const PlanSheetSettings({
    this.fontSizePt = 10.5,
    this.headingFontSizePt = 13,
    this.lineSpacingPt = 1.5,
    this.rowSpacingPt = 3,
    this.annualColumns = AnnualColumn.defaultIds,
    this.showVocabulary = true,
    this.showStructures = true,
    this.showAids = true,
    this.showAssessment = true,
    this.showHomework = true,
    this.showNotes = true,
    this.showSignatures = true,
    this.showTeacherLine = true,
    this.frameStyle = SheetFrameStyle.none,
    this.marginPreset = SheetMarginPreset.auto,
    this.watermark = false,
    this.inserts = const <SheetInsert>[],
  });

  factory PlanSheetSettings.fromJson(Map<String, dynamic> json) {
    bool flag(String key, bool fallback) => json[key] is bool ? json[key] as bool : fallback;
    final frameName = json['frameStyle'];
    final frame = frameName is String
        ? SheetFrameStyle.values.firstWhere(
            (style) => style.name == frameName,
            orElse: () => SheetFrameStyle.none,
          )
        // Releases before the frame styles offered a single page border.
        : (json['pageFrame'] == true ? SheetFrameStyle.solid : SheetFrameStyle.none);
    final marginName = json['marginPreset'];
    final columns = json['annualColumns'];
    return PlanSheetSettings(
      fontSizePt: _d(json['fontSizePt'], 10.5).clamp(minFontSize, maxFontSize).toDouble(),
      headingFontSizePt:
          _d(json['headingFontSizePt'], 13).clamp(minFontSize, maxFontSize).toDouble(),
      lineSpacingPt: _d(json['lineSpacingPt'], 1.5).clamp(minLineSpacing, maxLineSpacing).toDouble(),
      rowSpacingPt: _d(json['rowSpacingPt'], 3).clamp(minRowSpacing, maxRowSpacing).toDouble(),
      annualColumns: columns is List
          ? AnnualColumn.migrate(columns.whereType<String>())
          : AnnualColumn.defaultIds,
      showVocabulary: flag('showVocabulary', true),
      showStructures: flag('showStructures', true),
      showAids: flag('showAids', true),
      showAssessment: flag('showAssessment', true),
      showHomework: flag('showHomework', true),
      showNotes: flag('showNotes', true),
      showSignatures: flag('showSignatures', true),
      showTeacherLine: flag('showTeacherLine', true),
      frameStyle: frame,
      marginPreset: marginName is String
          ? SheetMarginPreset.values.firstWhere(
              (preset) => preset.name == marginName,
              orElse: () => SheetMarginPreset.auto,
            )
          : SheetMarginPreset.auto,
      watermark: flag('watermark', false),
      inserts: json['inserts'] is List
          ? (json['inserts'] as List)
              .whereType<Map<String, dynamic>>()
              .map(SheetInsert.fromJson)
              .where((insert) => insert.isValid)
              .toList(growable: false)
          : const <SheetInsert>[],
    );
  }

  static const double minFontSize = 8;
  static const double maxFontSize = 16;
  static const double minLineSpacing = 0;
  static const double maxLineSpacing = 8;
  static const double minRowSpacing = 0;
  static const double maxRowSpacing = 10;

  /// Body size of the sheet.
  final double fontSizePt;

  /// Size of the sheet title and of the section headings.
  final double headingFontSizePt;

  /// Extra spacing between text lines, in points.
  final double lineSpacingPt;

  /// Vertical padding of a table row, in points.
  final double rowSpacingPt;

  /// Columns printed in the annual table.
  final Set<String> annualColumns;

  final bool showVocabulary;
  final bool showStructures;
  final bool showAids;
  final bool showAssessment;
  final bool showHomework;
  final bool showNotes;

  /// Signature lines at the foot of a daily sheet.
  final bool showSignatures;

  /// The school/teacher/class line printed under the sheet title.
  final bool showTeacherLine;

  /// Border drawn along the page margins.
  final SheetFrameStyle frameStyle;

  /// Sheet margin; [SheetMarginPreset.auto] keeps the renderer's own width.
  final SheetMarginPreset marginPreset;

  /// Diagonal teacher-name watermark printed under the text.
  final bool watermark;

  /// Pictures and shapes the teacher adds to the sheet.
  final List<SheetInsert> inserts;

  /// Word half-points for the body text.
  int get bodyHalfPoints => (fontSizePt * 2).round();

  /// Word half-points for headings.
  int get headingHalfPoints => (headingFontSizePt * 2).round();

  /// The margin in points applied by the sheet renderer.
  double resolveMargin(double fallback) {
    final resolved = marginPreset.resolve(current: fallback);
    return resolved < SheetFrameStyle.contentInset + 4 ? fallback : resolved;
  }

  /// Whether [column] is printed in the annual table.
  bool showsColumn(AnnualColumn column) => annualColumns.contains(column.id);

  PlanSheetSettings copyWith({
    double? fontSizePt,
    double? headingFontSizePt,
    double? lineSpacingPt,
    double? rowSpacingPt,
    Set<String>? annualColumns,
    bool? showVocabulary,
    bool? showStructures,
    bool? showAids,
    bool? showAssessment,
    bool? showHomework,
    bool? showNotes,
    bool? showSignatures,
    bool? showTeacherLine,
    SheetFrameStyle? frameStyle,
    SheetMarginPreset? marginPreset,
    bool? watermark,
    List<SheetInsert>? inserts,
  }) =>
      PlanSheetSettings(
        fontSizePt: (fontSizePt ?? this.fontSizePt).clamp(minFontSize, maxFontSize).toDouble(),
        headingFontSizePt:
            (headingFontSizePt ?? this.headingFontSizePt).clamp(minFontSize, maxFontSize).toDouble(),
        lineSpacingPt:
            (lineSpacingPt ?? this.lineSpacingPt).clamp(minLineSpacing, maxLineSpacing).toDouble(),
        rowSpacingPt:
            (rowSpacingPt ?? this.rowSpacingPt).clamp(minRowSpacing, maxRowSpacing).toDouble(),
        annualColumns: annualColumns ?? this.annualColumns,
        showVocabulary: showVocabulary ?? this.showVocabulary,
        showStructures: showStructures ?? this.showStructures,
        showAids: showAids ?? this.showAids,
        showAssessment: showAssessment ?? this.showAssessment,
        showHomework: showHomework ?? this.showHomework,
        showNotes: showNotes ?? this.showNotes,
        showSignatures: showSignatures ?? this.showSignatures,
        showTeacherLine: showTeacherLine ?? this.showTeacherLine,
        frameStyle: frameStyle ?? this.frameStyle,
        marginPreset: marginPreset ?? this.marginPreset,
        watermark: watermark ?? this.watermark,
        inserts: inserts ?? this.inserts,
      );

  /// Replaces (or adds) one inserted element, keeping the rest in order.
  PlanSheetSettings withInsert(SheetInsert insert) => copyWith(
        inserts: <SheetInsert>[
          for (final item in inserts)
            if (item.id != insert.id) item,
          insert,
        ],
      );

  /// Moves or resizes one inserted element on the sheet (drag, corner handle
  /// or width slider), leaving every other element untouched.
  PlanSheetSettings withPlacedInsert(
    String id,
    int pageIndex,
    double left,
    double top,
    double width,
    double height,
  ) =>
      copyWith(
        inserts: <SheetInsert>[
          for (final item in inserts)
            item.id == id ? item.placedOn(pageIndex, left, top, width, height) : item,
        ],
      );

  PlanSheetSettings removeInsert(String id) =>
      copyWith(inserts: <SheetInsert>[for (final insert in inserts) if (insert.id != id) insert]);

  PlanSheetSettings withInsertShape(String id, SheetShape shape) => copyWith(
        inserts: <SheetInsert>[
          for (final insert in inserts)
            insert.id == id ? insert.copyWith(shape: shape) : insert,
        ],
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'fontSizePt': fontSizePt,
        'headingFontSizePt': headingFontSizePt,
        'lineSpacingPt': lineSpacingPt,
        'rowSpacingPt': rowSpacingPt,
        'annualColumns': annualColumns.toList(growable: false),
        'showVocabulary': showVocabulary,
        'showStructures': showStructures,
        'showAids': showAids,
        'showAssessment': showAssessment,
        'showHomework': showHomework,
        'showNotes': showNotes,
        'showSignatures': showSignatures,
        'showTeacherLine': showTeacherLine,
        'frameStyle': frameStyle.name,
        'marginPreset': marginPreset.name,
        'watermark': watermark,
        'inserts': <Map<String, dynamic>>[for (final insert in inserts) insert.toJson()],
      };
}
