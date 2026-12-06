import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/local/content_loader.dart';
import '../../data/local/stores.dart';
import '../../domain/models/curriculum.dart';
import '../../domain/models/exam.dart';
import '../../domain/models/plan.dart';
import '../../domain/models/progress.dart';
import '../../domain/models/saved_exam.dart';
import '../../domain/services/search_engine.dart';

class AppState extends ChangeNotifier {
  AppState({
    required this.curriculum,
    required this.examBank,
    required this.plans,
    required KeyValueStore storage,
  })  : _progressStore = ProgressStore(storage),
        examStore = SavedExamStore(storage),
        _planStore = StudyPlanStore(storage),
        searchEngine = CurriculumSearchEngine(curriculum) {
    _progress = _progressStore.read();
    _savedExams = examStore.read();
    _planState = _planStore.read();
  }

  static Future<AppState> bootstrap() async {
    final contentFuture = ContentLoader().loadAll();
    final storageFuture = PrefsKeyValueStore.open();
    final content = await contentFuture;
    return AppState(
      curriculum: content.curriculum,
      examBank: content.examBank,
      plans: content.plans,
      storage: await storageFuture,
    );
  }

  final Curriculum curriculum;
  final ExamBank examBank;
  final PlanBook plans;
  final CurriculumSearchEngine searchEngine;
  final ProgressStore _progressStore;
  final SavedExamStore examStore;
  final StudyPlanStore _planStore;

  late StudyProgress _progress;
  late List<SavedExam> _savedExams;
  late StudyPlanState _planState;
  int _navIndex = 0;

  StudyProgress get progress => _progress;
  List<SavedExam> get savedExams => List<SavedExam>.unmodifiable(_savedExams);
  StudyPlanState get planState => _planState;
  int get navIndex => _navIndex;

  ThemeMode get themeMode => _progress.themeMode;
  double get textScale => _progress.textScale;
  AppFont get appFont => _progress.appFont;
  bool get needsOnboarding => !_progress.onboardingDone;

  void selectNav(int index) {
    if (index == _navIndex) return;
    _navIndex = index;
    notifyListeners();
  }

  void _update(StudyProgress next) {
    _progress = next;
    notifyListeners();
    _progressStore.write(next);
  }

  // ---------------------------------------------------------------- lessons
  ({Unit unit, Lesson lesson})? findLesson(String id) {
    for (final unit in curriculum.units) {
      final lesson = unit.lesson(id);
      if (lesson != null) return (unit: unit, lesson: lesson);
    }
    return null;
  }

  bool isCompleted(String lessonId) => _progress.completedLessons.contains(lessonId);
  bool isBookmarked(String lessonId) => _progress.bookmarkedLessons.contains(lessonId);
  bool isWordBookmarked(String word) => _progress.bookmarkedWords.contains(word);

  void toggleCompleted(String lessonId) {
    final set = Set<String>.of(_progress.completedLessons);
    if (!set.remove(lessonId)) set.add(lessonId);
    _update(_progress.copyWith(completedLessons: set));
  }

  void toggleBookmark(String lessonId) {
    final set = Set<String>.of(_progress.bookmarkedLessons);
    if (!set.remove(lessonId)) set.add(lessonId);
    _update(_progress.copyWith(bookmarkedLessons: set));
  }

  void toggleWordBookmark(String word) {
    final set = Set<String>.of(_progress.bookmarkedWords);
    if (!set.remove(word)) set.add(word);
    _update(_progress.copyWith(bookmarkedWords: set));
  }

  void openedLesson(String lessonId) {
    if (_progress.lastLessonId == lessonId) return;
    _update(_progress.copyWith(lastLessonId: lessonId));
  }

  double unitProgress(Unit unit) {
    if (unit.lessons.isEmpty) return 0;
    final done = unit.lessons.where((l) => isCompleted(l.id)).length;
    return done / unit.lessons.length;
  }

  int get totalLessons => curriculum.units.fold<int>(0, (s, u) => s + u.lessons.length);

  void recordQuiz(String key, int percent) {
    final best = Map<String, int>.of(_progress.quizBest);
    if ((best[key] ?? -1) >= percent) return;
    best[key] = percent;
    _update(_progress.copyWith(quizBest: best));
  }

  // --------------------------------------------------------------- settings
  void setThemeMode(ThemeMode mode) => _update(_progress.copyWith(themeMode: mode));
  void setTextScale(double scale) => _update(_progress.copyWith(textScale: scale));
  void setAppFont(AppFont font) => _update(_progress.copyWith(appFont: font));
  void completeOnboarding() => _update(_progress.copyWith(onboardingDone: true));
  void markDeveloperInfoSeen() => _update(_progress.copyWith(developerInfoSeen: true));

  void setExamDefaults({
    String? schoolName,
    List<String>? teacherNames,
    String? academicYear,
    bool? showAnswersByDefault,
  }) =>
      _update(_progress.copyWith(
        schoolName: schoolName,
        teacherNames: teacherNames,
        academicYear: academicYear,
        showAnswersByDefault: showAnswersByDefault,
      ));

  void resetProgress() {
    _update(StudyProgress(
      onboardingDone: true,
      developerInfoSeen: _progress.developerInfoSeen,
      themeMode: _progress.themeMode,
      textScale: _progress.textScale,
      appFont: _progress.appFont,
      schoolName: _progress.schoolName,
      teacherNames: _progress.teacherNames,
      academicYear: _progress.academicYear,
    ));
  }

  /// Header pre-filled from the teacher's saved defaults.
  ExamHeader defaultHeader(ExamHeader base) => base.copyWith(
        schoolLabel: _progress.schoolName.trim().isEmpty
            ? 'School :'
            : 'School : ${_progress.schoolName.trim()}',
        academicYear: _progress.academicYear,
        teacherNames: _progress.teacherNames.any((n) => n.trim().isNotEmpty)
            ? _progress.teacherNames
            : base.teacherNames,
      );

  // ----------------------------------------------------------- saved exams
  static String newId() {
    final rnd = Random();
    final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    return 'x$stamp${rnd.nextInt(1 << 20).toRadixString(36)}';
  }

  SavedExam? savedExam(String id) {
    for (final exam in _savedExams) {
      if (exam.id == id) return exam;
    }
    return null;
  }

  /// Inserts or replaces [exam] (most recent first).
  void upsertExam(SavedExam exam) {
    _savedExams = <SavedExam>[exam, ..._savedExams.where((e) => e.id != exam.id)];
    notifyListeners();
    examStore.write(_savedExams);
  }

  void deleteExam(String id) {
    _savedExams = _savedExams.where((e) => e.id != id).toList();
    notifyListeners();
    examStore.write(_savedExams);
  }

  SavedExam duplicateExam(SavedExam source) {
    final now = DateTime.now();
    final copy = SavedExam(
      id: newId(),
      title: '${source.title} (نسخة)',
      createdAt: now,
      updatedAt: now,
      paper: source.paper,
    );
    upsertExam(copy);
    return copy;
  }

  // ----------------------------------------------------------------- plans
  LessonPlan? lessonPlan(String lessonId) =>
      _planState.edited[lessonId] ?? plans.dailyFor(lessonId);

  bool isPlanEdited(String lessonId) => _planState.edited.containsKey(lessonId);

  void savePlan(LessonPlan plan) {
    final edited = Map<String, LessonPlan>.of(_planState.edited)..[plan.lessonId] = plan;
    _setPlanState(_planState.copyWith(edited: edited));
  }

  void resetPlan(String lessonId) {
    final edited = Map<String, LessonPlan>.of(_planState.edited)..remove(lessonId);
    _setPlanState(_planState.copyWith(edited: edited));
  }

  void setPlanHeader(PlanHeader header) => _setPlanState(_planState.copyWith(header: header));

  void _setPlanState(StudyPlanState next) {
    _planState = next;
    notifyListeners();
    _planStore.write(next);
  }

  // ---------------------------------------------------------------- backup
  String exportBackup() => const JsonEncoder.withIndent(' ').convert(<String, dynamic>{
        'app': '1st Int',
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'exams': _savedExams.map((e) => e.toJson()).toList(growable: false),
        'plans': _planState.toJson(),
      });

  /// Merges a backup produced by [exportBackup]; returns the number of
  /// exams imported, or -1 when the file is not a 1st Int backup.
  int importBackup(String raw) {
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic> || json['app'] != '1st Int') return -1;
      final exams = (json['exams'] as List? ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(SavedExam.fromJson)
          .where((e) => e.id.isNotEmpty)
          .toList();
      final known = _savedExams.map((e) => e.id).toSet();
      _savedExams = <SavedExam>[
        ...exams.where((e) => !known.contains(e.id)),
        ..._savedExams,
      ];
      examStore.write(_savedExams);
      final plansJson = json['plans'];
      if (plansJson is Map<String, dynamic>) {
        final imported = StudyPlanState.fromJson(plansJson);
        _planState = _planState.copyWith(
          header: imported.header,
          edited: <String, LessonPlan>{..._planState.edited, ...imported.edited},
        );
        _planStore.write(_planState);
      }
      notifyListeners();
      return exams.where((e) => !known.contains(e.id)).length;
    } catch (_) {
      return -1;
    }
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found');
    return scope!.notifier!;
  }

  /// Reads the state without subscribing to changes.
  static AppState read(BuildContext context) {
    final element = context.getElementForInheritedWidgetOfExactType<AppScope>();
    return (element!.widget as AppScope).notifier!;
  }
}
