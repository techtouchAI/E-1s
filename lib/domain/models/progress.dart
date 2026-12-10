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

/// Everything the app remembers about the user (persisted as one JSON blob
/// under `first_int.progress.v1`).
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
    this.developerInfoSeen = false,
    this.schoolName = '',
    this.teacherNames = const <String>['', ''],
    this.academicYear = '(2025- 2026)',
    this.showAnswersByDefault = false,
    this.activeTerm = 1,
    this.bookmarkedUnits = const <int>{},
    this.autoBackup = false,
    this.fullContent = true,
  });

  factory StudyProgress.fromJson(Map<String, dynamic> json) {
    Set<String> set(Object? v) =>
        v is List ? v.whereType<String>().toSet() : <String>{};
    final rawBest = json['quizBest'];
    return StudyProgress(
      completedLessons: set(json['completedLessons']),
      bookmarkedLessons: set(json['bookmarkedLessons']),
      bookmarkedWords: set(json['bookmarkedWords']),
      lastLessonId: json['lastLessonId'] is String ? json['lastLessonId'] as String : '',
      quizBest: rawBest is Map
          ? rawBest.map((k, v) => MapEntry(k.toString(), v is num ? v.toInt() : 0))
          : const <String, int>{},
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == json['themeMode'],
        orElse: () => ThemeMode.system,
      ),
      textScale: ((json['textScale'] as num?) ?? 0.85).clamp(0.70, 1.4).toDouble(),
      appFont: AppFont.fromFamily(json['appFont'] as String?),
      onboardingDone: json['onboardingDone'] == true,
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
      bookmarkedUnits: json['bookmarkedUnits'] is List
          ? (json['bookmarkedUnits'] as List).whereType<num>().map((n) => n.toInt()).toSet()
          : const <int>{},
      autoBackup: json['autoBackup'] == true,
      fullContent: json['fullContent'] != false,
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
  final bool developerInfoSeen;

  /// Defaults printed on new exam papers.
  final String schoolName;
  final List<String> teacherNames;
  final String academicYear;
  final bool showAnswersByDefault;

  /// «الفصل الدراسي الحالي»: 1 = units 1–4, 2 = units 5–8.
  final int activeTerm;

  /// Units saved in «محفوظاتي».
  final Set<int> bookmarkedUnits;

  /// Timestamped on-device snapshots after every write of the saved papers
  /// and the plans (off by default).
  final bool autoBackup;

  /// Whether study tools expose the whole curriculum or the verified syllabus
  /// subset. Full content is the backwards-compatible default.
  final bool fullContent;

  /// First signature name, shown as «الأستاذ» on the home banner.
  String get teacherName => teacherNames.isEmpty ? '' : teacherNames.first.trim();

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
    bool? developerInfoSeen,
    String? schoolName,
    List<String>? teacherNames,
    String? academicYear,
    bool? showAnswersByDefault,
    int? activeTerm,
    Set<int>? bookmarkedUnits,
    bool? autoBackup,
    bool? fullContent,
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
        developerInfoSeen: developerInfoSeen ?? this.developerInfoSeen,
        schoolName: schoolName ?? this.schoolName,
        teacherNames: teacherNames ?? this.teacherNames,
        academicYear: academicYear ?? this.academicYear,
        showAnswersByDefault: showAnswersByDefault ?? this.showAnswersByDefault,
        activeTerm: activeTerm ?? this.activeTerm,
        bookmarkedUnits: bookmarkedUnits ?? this.bookmarkedUnits,
        autoBackup: autoBackup ?? this.autoBackup,
        fullContent: fullContent ?? this.fullContent,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'completedLessons': completedLessons.toList()..sort(),
        'bookmarkedLessons': bookmarkedLessons.toList()..sort(),
        'bookmarkedWords': bookmarkedWords.toList()..sort(),
        'lastLessonId': lastLessonId,
        'quizBest': quizBest,
        'themeMode': themeMode.name,
        'textScale': textScale,
        'appFont': appFont.family,
        'onboardingDone': onboardingDone,
        'developerInfoSeen': developerInfoSeen,
        'schoolName': schoolName,
        'teacherNames': teacherNames,
        'academicYear': academicYear,
        'showAnswersByDefault': showAnswersByDefault,
        'activeTerm': activeTerm,
        'bookmarkedUnits': bookmarkedUnits.toList()..sort(),
        'autoBackup': autoBackup,
        'fullContent': fullContent,
      };

  String encode() => jsonEncode(toJson());
}
