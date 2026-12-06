import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/plan.dart';
import '../../domain/models/progress.dart';
import '../../domain/models/saved_exam.dart';

/// Key/value persistence used by every store; backed by
/// [SharedPreferences] in the app and by a map in tests.
abstract class KeyValueStore {
  String? getString(String key);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);
}

class PrefsKeyValueStore implements KeyValueStore {
  PrefsKeyValueStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<PrefsKeyValueStore> open() async =>
      PrefsKeyValueStore(await SharedPreferences.getInstance());

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) => _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

class MemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> values = <String, String>{};

  @override
  String? getString(String key) => values[key];

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}

abstract final class StorageKeys {
  static const String progress = 'first_int.progress.v1';
  static const String savedExams = 'first_int.saved_exams.v1';
  static const String studyPlans = 'first_int.study_plans.v1';
  static const String examDraft = 'first_int.exam_draft.v1';
}

class ProgressStore {
  ProgressStore(this._kv);

  final KeyValueStore _kv;

  StudyProgress read() => StudyProgress.decode(_kv.getString(StorageKeys.progress));

  Future<void> write(StudyProgress progress) =>
      _kv.setString(StorageKeys.progress, progress.encode());
}

class SavedExamStore {
  SavedExamStore(this._kv);

  final KeyValueStore _kv;

  List<SavedExam> read() {
    final raw = _kv.getString(StorageKeys.savedExams);
    if (raw == null || raw.isEmpty) return <SavedExam>[];
    try {
      final json = jsonDecode(raw);
      final list = json is Map<String, dynamic> ? json['exams'] : json;
      if (list is List) {
        return list
            .whereType<Map<String, dynamic>>()
            .map(SavedExam.fromJson)
            .where((e) => e.id.isNotEmpty)
            .toList();
      }
    } catch (_) {
      // Ignore corrupt data.
    }
    return <SavedExam>[];
  }

  Future<void> write(List<SavedExam> exams) =>
      _kv.setString(StorageKeys.savedExams, encode(exams));

  static String encode(List<SavedExam> exams) => jsonEncode(<String, dynamic>{
        'version': 1,
        'exams': exams.map((e) => e.toJson()).toList(growable: false),
      });

  String? readDraft() => _kv.getString(StorageKeys.examDraft);

  Future<void> writeDraft(String json) => _kv.setString(StorageKeys.examDraft, json);

  Future<void> clearDraft() => _kv.remove(StorageKeys.examDraft);
}

/// Teacher edits of the daily plans plus the printed header and sheet
/// settings.
class StudyPlanState {
  const StudyPlanState({
    this.header = const PlanHeader(),
    this.edited = const <String, LessonPlan>{},
    this.sheet = const PlanSheetSettings(),
  });

  factory StudyPlanState.fromJson(Map<String, dynamic> json) {
    final edited = <String, LessonPlan>{};
    final raw = json['edited'];
    if (raw is Map) {
      raw.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          edited[key.toString()] = LessonPlan.fromJson(value);
        }
      });
    }
    return StudyPlanState(
      header: PlanHeader.fromJson(
        (json['header'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
      ),
      edited: edited,
      sheet: PlanSheetSettings.fromJson(
        (json['sheet'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
      ),
    );
  }

  final PlanHeader header;
  final Map<String, LessonPlan> edited;
  final PlanSheetSettings sheet;

  StudyPlanState copyWith({
    PlanHeader? header,
    Map<String, LessonPlan>? edited,
    PlanSheetSettings? sheet,
  }) =>
      StudyPlanState(
        header: header ?? this.header,
        edited: edited ?? this.edited,
        sheet: sheet ?? this.sheet,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'header': header.toJson(),
        'edited': edited.map((k, v) => MapEntry(k, v.toJson())),
        'sheet': sheet.toJson(),
      };
}

class StudyPlanStore {
  StudyPlanStore(this._kv);

  final KeyValueStore _kv;

  StudyPlanState read() {
    final raw = _kv.getString(StorageKeys.studyPlans);
    if (raw == null || raw.isEmpty) return const StudyPlanState();
    try {
      final json = jsonDecode(raw);
      if (json is Map<String, dynamic>) return StudyPlanState.fromJson(json);
    } catch (_) {
      // Ignore corrupt data.
    }
    return const StudyPlanState();
  }

  Future<void> write(StudyPlanState state) =>
      _kv.setString(StorageKeys.studyPlans, encode(state));

  static String encode(StudyPlanState state) => jsonEncode(state.toJson());
}
