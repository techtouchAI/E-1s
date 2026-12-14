import 'dart:convert';

import 'package:flutter/material.dart';

/// Arabic UI font choices offered in the settings screen.
enum AppFont {
  cairo('Cairo', 'القاهرة (Cairo)'),
  almarai('Almarai', 'المراعي (Almarai)');

  const AppFont(this.family, this.label);

  final String family;
  final String label;

  static AppFont fromFamily(String? raw) {
    for (final value in AppFont.values) {
      if (value.family == raw) return value;
    }
    return AppFont.cairo;
  }
}

/// Study-only preferences saved independently for each grade. The top-level
/// values in [StudyProgress] mirror the active grade for backwards-compatible
/// reads by older app versions.
class GradeStudyData {
  const GradeStudyData({
    this.completedLessons = const <String>{},
    this.bookmarkedLessons = const <String>{},
    this.bookmarkedWords = const <String>{},
    this.lastLessonId = '',
    this.quizBest = const <String, int>{},
    this.activeTerm = 1,
    this.bookmarkedUnits = const <int>{},
    this.fullContent = true,
    this.grade2ContentMode = 0,
  });

  factory GradeStudyData.fromJson(Map<String, dynamic> json) {
    Set<String> strings(Object? value) =>
        value is List ? value.whereType<String>().toSet() : <String>{};
    final rawBest = json['quizBest'];
    return GradeStudyData(
      completedLessons: strings(json['completedLessons']),
      bookmarkedLessons: strings(json['bookmarkedLessons']),
      bookmarkedWords: strings(json['bookmarkedWords']),
      lastLessonId: json['lastLessonId'] is String ? json['lastLessonId'] as String : '',
      quizBest: rawBest is Map
          ? rawBest.map((key, value) => MapEntry(key.toString(), value is num ? value.toInt() : 0))
          : const <String, int>{},
      activeTerm: json['activeTerm'] == 2 ? 2 : 1,
      bookmarkedUnits: json['bookmarkedUnits'] is List
          ? (json['bookmarkedUnits'] as List).whereType<num>().map((value) => value.toInt()).toSet()
          : const <int>{},
      fullContent: json['fullContent'] != false,
      grade2ContentMode: json['grade2ContentMode'] is int
          ? (json['grade2ContentMode'] as int).clamp(0, 2).toInt()
          : (json['fullContent'] == false ? 1 : 0),
    );
  }

  final Set<String> completedLessons;
  final Set<String> bookmarkedLessons;
  final Set<String> bookmarkedWords;
  final String lastLessonId;
  final Map<String, int> quizBest;
  final int activeTerm;
  final Set<int> bookmarkedUnits;
  final bool fullContent;

  /// Grade 2 study selection: 0 = all curriculum, 1 = custom references,
  /// 2 = the separate English booklet. Kept per grade for persistent selection.
  final int grade2ContentMode;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'grade2ContentMode': grade2ContentMode,
        'completedLessons': completedLessons.toList()..sort(),
        'bookmarkedLessons': bookmarkedLessons.toList()..sort(),
        'bookmarkedWords': bookmarkedWords.toList()..sort(),
        'lastLessonId': lastLessonId,
        'quizBest': quizBest,
        'activeTerm': activeTerm,
        'bookmarkedUnits': bookmarkedUnits.toList()..sort(),
        'fullContent': fullContent,
      };
}

/// Everything the app remembers about the user (persisted as one JSON blob
/// under `first_int.progress.v1`). General preferences and the teacher profile
/// are shared; learning progress and content scope are isolated by grade.
class StudyProgress {
  const StudyProgress({
    this.completedLessons = const <String>{},
    this.bookmarkedLessons = const <String>{},
    this.bookmarkedWords = const <String>{},
    this.lastLessonId = '',
    this.quizBest = const <String, int>{},
    this.themeMode = ThemeMode.system,
    this.textScale = 0.85,
    this.appFont = AppFont.cairo,
    this.onboardingDone = false,
    this.gradeSelectionDone = false,
    this.developerInfoSeen = false,
    this.schoolName = '',
    this.teacherNames = const <String>['', ''],
    this.academicYear = '(2025- 2026)',
    this.showAnswersByDefault = false,
    this.activeTerm = 1,
    this.activeGrade = 1,
    this.bookmarkedUnits = const <int>{},
    this.autoBackup = false,
    this.fullContent = true,
    this.grade2ContentMode = 0,
    this.gradeStates = const <int, GradeStudyData>{},
  });

  factory StudyProgress.fromJson(Map<String, dynamic> json) {
    Set<String> stringSet(Object? value) =>
        value is List ? value.whereType<String>().toSet() : <String>{};
    final rawBest = json['quizBest'];
    final rawGrades = json['gradeStates'];
    final gradeStates = <int, GradeStudyData>{};
    if (rawGrades is Map) {
      rawGrades.forEach((key, value) {
        final grade = int.tryParse(key.toString());
        if ((grade == 1 || grade == 2) && value is Map) {
          gradeStates[grade!] = GradeStudyData.fromJson(Map<String, dynamic>.from(value));
        }
      });
    }
    return StudyProgress(
      completedLessons: stringSet(json['completedLessons']),
      bookmarkedLessons: stringSet(json['bookmarkedLessons']),
      bookmarkedWords: stringSet(json['bookmarkedWords']),
      lastLessonId: json['lastLessonId'] is String ? json['lastLessonId'] as String : '',
      quizBest: rawBest is Map
          ? rawBest.map((key, value) => MapEntry(key.toString(), value is num ? value.toInt() : 0))
          : const <String, int>{},
      themeMode: ThemeMode.values.firstWhere(
        (mode) => mode.name == json['themeMode'],
        orElse: () => ThemeMode.system,
      ),
      textScale: ((json['textScale'] as num?) ?? 0.85).clamp(0.70, 1.4).toDouble(),
      appFont: AppFont.fromFamily(json['appFont'] as String?),
      onboardingDone: json['onboardingDone'] == true,
      gradeSelectionDone: json['gradeSelectionDone'] == true,
      developerInfoSeen: json['developerInfoSeen'] == true,
      schoolName: json['schoolName'] is String ? json['schoolName'] as String : '',
      teacherNames: json['teacherNames'] is List
          ? (json['teacherNames'] as List).whereType<String>().toList(growable: false)
          : const <String>['', ''],
      academicYear: json['academicYear'] is String
          ? json['academicYear'] as String
          : '(2025- 2026)',
      showAnswersByDefault: json['showAnswersByDefault'] == true,
      activeTerm: json['activeTerm'] == 2 ? 2 : 1,
      activeGrade: json['activeGrade'] == 2 ? 2 : 1,
      bookmarkedUnits: json['bookmarkedUnits'] is List
          ? (json['bookmarkedUnits'] as List).whereType<num>().map((value) => value.toInt()).toSet()
          : const <int>{},
      autoBackup: json['autoBackup'] == true,
      fullContent: json['fullContent'] != false,
      grade2ContentMode: json['grade2ContentMode'] is int
          ? (json['grade2ContentMode'] as int).clamp(0, 2).toInt()
          : (json['fullContent'] == false ? 1 : 0),
      gradeStates: gradeStates,
    );
  }

  static StudyProgress decode(String? raw) {
    if (raw == null || raw.isEmpty) return const StudyProgress();
    try {
      final json = jsonDecode(raw);
      if (json is Map<String, dynamic>) return StudyProgress.fromJson(json);
    } catch (_) {
      // Corrupt data: start fresh rather than crash.
    }
    return const StudyProgress();
  }

  final Set<String> completedLessons;
  final Set<String> bookmarkedLessons;
  final Set<String> bookmarkedWords;
  final String lastLessonId;

  /// Best quiz score (percent) per quiz key, e.g. `u3` or `all`.
  final Map<String, int> quizBest;
  final ThemeMode themeMode;
  final double textScale;
  final AppFont appFont;
  final bool onboardingDone;

  /// False for existing installs that have not yet confirmed a grade. This
  /// prompts the new selector once while keeping their existing profile.
  final bool gradeSelectionDone;
  final bool developerInfoSeen;

  /// Defaults printed on new exam papers.
  final String schoolName;
  final List<String> teacherNames;
  final String academicYear;
  final bool showAnswersByDefault;

  /// «الفصل الدراسي الحالي»: 1 or 2, stored independently per grade.
  final int activeTerm;

  /// «الصف الدراسي الحالي»: 1 = الأول المتوسط, 2 = الثاني المتوسط.
  /// Grade 3 remains a non-persisted «قريبا» option.
  final int activeGrade;

  /// Units saved in «محفوظاتي», independently per grade.
  final Set<int> bookmarkedUnits;

  /// Timestamped on-device snapshots after every write of saved papers/plans.
  final bool autoBackup;

  /// Whether study tools expose all or focused content, independently by grade.
  final bool fullContent;

  /// Grade 2 mode: 0 curriculum, 1 custom supplied references, 2 supplied booklet.
  final int grade2ContentMode;

  /// Inactive grades' last saved progress. The active grade is also mirrored in
  /// the legacy top-level fields when encoding.
  final Map<int, GradeStudyData> gradeStates;

  /// First signature name, shown as «الأستاذ» on the home banner.
  String get teacherName => teacherNames.isEmpty ? '' : teacherNames.first.trim();

  /// Switch the grade while saving the current study state and restoring the
  /// selected grade's state (empty when no progress exists yet).
  StudyProgress selectGrade(int grade) {
    if (grade != 1 && grade != 2) return this;
    if (grade == activeGrade) return this;
    final states = Map<int, GradeStudyData>.of(gradeStates)
      ..[activeGrade] = GradeStudyData(
        completedLessons: completedLessons,
        bookmarkedLessons: bookmarkedLessons,
        bookmarkedWords: bookmarkedWords,
        lastLessonId: lastLessonId,
        quizBest: quizBest,
        activeTerm: activeTerm,
        bookmarkedUnits: bookmarkedUnits,
        fullContent: fullContent,
        grade2ContentMode: grade2ContentMode,
      );
    final next = states[grade] ?? const GradeStudyData();
    return copyWith(
      activeGrade: grade,
      completedLessons: next.completedLessons,
      bookmarkedLessons: next.bookmarkedLessons,
      bookmarkedWords: next.bookmarkedWords,
      lastLessonId: next.lastLessonId,
      quizBest: next.quizBest,
      activeTerm: next.activeTerm,
      bookmarkedUnits: next.bookmarkedUnits,
      fullContent: next.fullContent,
      grade2ContentMode: next.grade2ContentMode,
      gradeStates: states,
    );
  }

  Map<String, dynamic> toJson() {
    final states = Map<int, GradeStudyData>.of(gradeStates)
      ..[activeGrade] = GradeStudyData(
        completedLessons: completedLessons,
        bookmarkedLessons: bookmarkedLessons,
        bookmarkedWords: bookmarkedWords,
        lastLessonId: lastLessonId,
        quizBest: quizBest,
        activeTerm: activeTerm,
        bookmarkedUnits: bookmarkedUnits,
        fullContent: fullContent,
        grade2ContentMode: grade2ContentMode,
      );
    return <String, dynamic>{
      'grade2ContentMode': grade2ContentMode,
      'completedLessons': completedLessons.toList()..sort(),
      'bookmarkedLessons': bookmarkedLessons.toList()..sort(),
      'bookmarkedWords': bookmarkedWords.toList()..sort(),
      'lastLessonId': lastLessonId,
      'quizBest': quizBest,
      'themeMode': themeMode.name,
      'textScale': textScale,
      'appFont': appFont.family,
      'onboardingDone': onboardingDone,
      'gradeSelectionDone': gradeSelectionDone,
      'developerInfoSeen': developerInfoSeen,
      'schoolName': schoolName,
      'teacherNames': teacherNames,
      'academicYear': academicYear,
      'showAnswersByDefault': showAnswersByDefault,
      'activeTerm': activeTerm,
      'activeGrade': activeGrade,
      'bookmarkedUnits': bookmarkedUnits.toList()..sort(),
      'autoBackup': autoBackup,
      'fullContent': fullContent,
      'gradeStates': <String, dynamic>{
        for (final entry in states.entries) entry.key.toString(): entry.value.toJson(),
      },
    };
  }

  StudyProgress copyWith({
    Set<String>? completedLessons,
    Set<String>? bookmarkedLessons,
    Set<String>? bookmarkedWords,
    String? lastLessonId,
    Map<String, int>? quizBest,
    ThemeMode? themeMode,
    double? textScale,
    AppFont? appFont,
    bool? onboardingDone,
    bool? gradeSelectionDone,
    bool? developerInfoSeen,
    String? schoolName,
    List<String>? teacherNames,
    String? academicYear,
    bool? showAnswersByDefault,
    int? activeTerm,
    int? activeGrade,
    Set<int>? bookmarkedUnits,
    bool? autoBackup,
    bool? fullContent,
    int? grade2ContentMode,
    Map<int, GradeStudyData>? gradeStates,
  }) =>
      StudyProgress(
        completedLessons: completedLessons ?? this.completedLessons,
        bookmarkedLessons: bookmarkedLessons ?? this.bookmarkedLessons,
        bookmarkedWords: bookmarkedWords ?? this.bookmarkedWords,
        lastLessonId: lastLessonId ?? this.lastLessonId,
        quizBest: quizBest ?? this.quizBest,
        themeMode: themeMode ?? this.themeMode,
        textScale: textScale ?? this.textScale,
        appFont: appFont ?? this.appFont,
        onboardingDone: onboardingDone ?? this.onboardingDone,
        gradeSelectionDone: gradeSelectionDone ?? this.gradeSelectionDone,
        developerInfoSeen: developerInfoSeen ?? this.developerInfoSeen,
        schoolName: schoolName ?? this.schoolName,
        teacherNames: teacherNames ?? this.teacherNames,
        academicYear: academicYear ?? this.academicYear,
        showAnswersByDefault: showAnswersByDefault ?? this.showAnswersByDefault,
        activeTerm: activeTerm ?? this.activeTerm,
        activeGrade: activeGrade ?? this.activeGrade,
        bookmarkedUnits: bookmarkedUnits ?? this.bookmarkedUnits,
        autoBackup: autoBackup ?? this.autoBackup,
        fullContent: fullContent ?? this.fullContent,
        grade2ContentMode: grade2ContentMode ?? this.grade2ContentMode,
        gradeStates: gradeStates ?? this.gradeStates,
      );

  String encode() => jsonEncode(toJson());
}
