import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/local/auto_backup.dart';
import '../../data/local/content_loader.dart';
import '../../data/local/stores.dart';
import '../../domain/models/curriculum.dart';
import '../../domain/models/exam.dart';
import '../../domain/models/plan.dart';
import '../../domain/models/progress.dart';
import '../../domain/models/saved_exam.dart';
import '../../domain/models/sheet_insert.dart';
import '../../domain/services/search_engine.dart';
import '../../domain/services/study_content_scope.dart';

class AppState extends ChangeNotifier {
  AppState({
    required Curriculum curriculum,
    required ExamBank examBank,
    required PlanBook plans,
    GradeContent? grade2,
    required KeyValueStore storage,
    AutoBackupService? backups,
  })  : _contents = <int, GradeContent>{
          1: GradeContent(curriculum: curriculum, examBank: examBank, plans: plans),
          if (grade2 != null) 2: grade2,
        },
        _progressStore = ProgressStore(storage),
        _storage = storage,
        backups = backups ?? AutoBackupService.disabled() {
    _progress = _progressStore.read();
    if (!_contents.containsKey(_progress.activeGrade)) {
      _progress = _progress.selectGrade(1);
      _progressStore.write(_progress);
    }
    examStore = SavedExamStore(_storage, grade: _progress.activeGrade);
    _planStore = StudyPlanStore(_storage, grade: _progress.activeGrade);
    _savedExams = examStore.read();
    _planState = _planStore.read();
    this.backups.enabled = _progress.autoBackup;
  }

  static Future<AppState> bootstrap() async {
    final contentFuture = ContentLoader().loadAll();
    final storageFuture = PrefsKeyValueStore.open();
    final content = await contentFuture;
    return AppState(
      curriculum: content.curriculum,
      examBank: content.examBank,
      plans: content.plans,
      grade2: content.grade2,
      storage: await storageFuture,
      backups: AutoBackupService(directory: await _backupDirectory()),
    );
  }

  /// `<Documents>/1st Int backups`, or null where unavailable.
  static Future<Directory?> _backupDirectory() async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      return Directory('${docs.path}${Platform.pathSeparator}1st Int backups');
    } catch (_) {
      return null;
    }
  }

  final Map<int, GradeContent> _contents;
  final Map<String, CurriculumSearchEngine> _searchEngines = <String, CurriculumSearchEngine>{};
  final ProgressStore _progressStore;
  final KeyValueStore _storage;
  late SavedExamStore examStore;
  late StudyPlanStore _planStore;
  final AutoBackupService backups;

  late StudyProgress _progress;
  late List<SavedExam> _savedExams;
  late StudyPlanState _planState;
  int _navIndex = 0;

  StudyProgress get progress => _progress;
  List<SavedExam> get savedExams => List<SavedExam>.unmodifiable(_savedExams);
  StudyPlanState get planState => _planState;

  PlanHeader get planHeader => _headerForGrade(_planState.header, activeGrade);

  int get navIndex => _navIndex;

  int get activeGrade => _progress.activeGrade;

  String get gradeName => activeGrade == 2 ? 'الصف الثاني المتوسط' : 'الصف الأول المتوسط';

  String get gradeEnglishName => activeGrade == 2 ? 'Second Intermediate' : 'First Intermediate';

  String get gradeShortName => activeGrade == 2 ? '2nd Int' : '1st Int';

  GradeContent get activeContent => _contents[activeGrade]!;

  /// The complete bundled content of the active grade, independent of the
  /// selected study mode. Screens read the scope-aware getters below.
  Curriculum get curriculum => activeContent.curriculum;
  ExamBank get examBank => activeContent.examBank;
  PlanBook get plans => activeContent.plans;

  /// The curriculum search engine of the active grade, restricted to the
  /// selected study mode (nothing in «الملزمة»).
  CurriculumSearchEngine get searchEngine {
    final key = '$activeGrade:${_progress.grade2ContentMode}:${_progress.fullContent}';
    return _searchEngines.putIfAbsent(key, () => CurriculumSearchEngine(studyCurriculum));
  }

  /// Current study-content selection of the active grade.
  StudyMode get studyMode => StudyMode.resolve(
        grade: activeGrade,
        fullContent: _progress.fullContent,
        grade2ContentMode: _progress.grade2ContentMode,
      );

  /// Whether the active grade offers the «الملزمة» choice (2nd grade only).
  bool get supportsHandout => activeGrade == 2;

  /// Whether the active grade has structured study content in the current
  /// mode. False in the booklet mode («الملزمة»), where the study tools are
  /// empty and only the supplied booklet pages are available.
  bool get hasStudyContent => studyMode != StudyMode.handout;

  ThemeMode get themeMode => _progress.themeMode;
  double get textScale => _progress.textScale;
  AppFont get appFont => _progress.appFont;
  bool get needsOnboarding => !_progress.onboardingDone || !_progress.gradeSelectionDone;

  // ------------------------------------------------------------------ term
  /// «الفصل الدراسي الحالي» (1 or 2).
  int get activeTerm => _progress.activeTerm;

  static String termName(int term) => term == 2 ? 'الفصل الثاني' : 'الفصل الأول';

  String get termTitle => termName(activeTerm);

  /// `الوحدات 1 – 4` / `الوحدات 5 – 8`.
  String termRange(int term) {
    final numbers = unitsOfTerm(term).map((u) => u.number).toList();
    if (numbers.isEmpty) return '';
    return 'الوحدات ${numbers.first} – ${numbers.last}';
  }

  /// Units of [term] inside the current study scope.
  List<Unit> unitsOfTerm(int term) =>
      studyUnits.where((u) => u.term == term).toList(growable: false);

  List<Unit> get termUnits => unitsOfTerm(activeTerm);

  List<int> get termUnitNumbers => termUnits.map((u) => u.number).toList(growable: false);

  /// Grammar topics that belong to the units of the active term, in book
  /// order — used by the home screen's quick-strip.
  List<GrammarTopic> get termGrammar => studyCurriculum.grammar
      .where((g) => termUnitNumbers.contains(g.unit))
      .toList(growable: false);

  /// The unit of the last opened lesson, or the first unit of the active
  /// term when nothing has been opened yet — the «متابعة الدراسة» card.
  Unit? get resumeUnit {
    final lastId = _progress.lastLessonId;
    if (lastId.isNotEmpty) {
      final found = studyLesson(lastId);
      if (found != null && found.unit.term == activeTerm) return found.unit;
    }
    return termUnits.isEmpty ? null : termUnits.first;
  }

  /// Whether a unit has been read (at least one of its in-scope lessons
  /// completed).
  bool isUnitRead(int unitNumber) {
    final unit = studyCurriculum.unit(unitNumber);
    if (unit == null || unit.lessons.isEmpty) return false;
    return unit.lessons.any((l) => isCompleted(l.id));
  }

  void setActiveTerm(int term) {
    final next = term == 2 ? 2 : 1;
    if (next == activeTerm) return;
    _update(_progress.copyWith(activeTerm: next));
  }

  /// Saves a grade selected during onboarding. Grade 3 is intentionally not
  /// accepted until its curriculum has been added.
  bool setActiveGrade(int grade) {
    if (grade == 3 || !_contents.containsKey(grade)) return false;
    if (grade == activeGrade) return true;
    _progress = _progress.selectGrade(grade);
    examStore = SavedExamStore(_storage, grade: grade);
    _planStore = StudyPlanStore(_storage, grade: grade);
    _savedExams = examStore.read();
    _planState = _planStore.read();
    _progressStore.write(_progress);
    notifyListeners();
    return true;
  }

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
  /// Finds a lesson in the full curriculum of the active grade, ignoring the
  /// selected study mode.
  ({Unit unit, Lesson lesson})? findLesson(String id) {
    for (final unit in curriculum.units) {
      final lesson = unit.lesson(id);
      if (lesson != null) return (unit: unit, lesson: lesson);
    }
    return null;
  }

  /// Finds a lesson inside the current study scope; null when the lesson is
  /// outside it (focused scope) or the mode has no structured content
  /// («الملزمة»).
  ({Unit unit, Lesson lesson})? studyLesson(String id) {
    for (final unit in studyUnits) {
      final lesson = unit.lesson(id);
      if (lesson != null) return (unit: unit, lesson: lesson);
    }
    return null;
  }

  bool isCompleted(String lessonId) => _progress.completedLessons.contains(lessonId);
  bool isBookmarked(String lessonId) => _progress.bookmarkedLessons.contains(lessonId);
  bool isWordBookmarked(String word) => _progress.bookmarkedWords.contains(word);
  bool isUnitBookmarked(int unit) => _progress.bookmarkedUnits.contains(unit);

  void toggleUnitBookmark(int unit) {
    final set = Set<int>.of(_progress.bookmarkedUnits);
    if (!set.remove(unit)) set.add(unit);
    _update(_progress.copyWith(bookmarkedUnits: set));
  }

  /// Completed lessons in [units], restricted to the selected content mode.
  int completedIn(Iterable<Unit> units) => units.fold<int>(
      0,
      (sum, unit) => sum +
          unit.lessons.where((lesson) => includesStudyLesson(lesson.id) && isCompleted(lesson.id)).length);

  int lessonsIn(Iterable<Unit> units) => units.fold<int>(
      0,
      (sum, unit) => sum + unit.lessons.where((lesson) => includesStudyLesson(lesson.id)).length);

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

  /// Progress of [unit] over its lessons that belong to the current study
  /// scope.
  double unitProgress(Unit unit) {
    final lessons = unit.lessons.where((l) => includesStudyLesson(l.id)).toList(growable: false);
    if (lessons.isEmpty) return 0;
    final done = lessons.where((l) => isCompleted(l.id)).length;
    return done / lessons.length;
  }

  /// Lessons in the current study scope (74/80 in «كل المنهج», 18/70 in
  /// «المحتوى المخصص», 0 in «الملزمة»).
  int get totalLessons => studyUnits.fold<int>(0, (s, u) => s + u.lessons.length);

  void recordQuiz(String key, int percent) {
    final best = Map<String, int>.of(_progress.quizBest);
    if ((best[key] ?? -1) >= percent) return;
    best[key] = percent;
    _update(_progress.copyWith(quizBest: best));
  }

  // --------------------------------------------------------------- settings
  void setThemeMode(ThemeMode mode) => _update(_progress.copyWith(themeMode: mode));
  void setTextScale(double scale) =>
      _update(_progress.copyWith(textScale: scale.clamp(minTextScale, maxTextScale).toDouble()));

  static const double minTextScale = 0.70;
  static const double maxTextScale = 1.4;

  /// Step used by the +/- buttons in the app bars.
  void adjustTextScale(double delta) {
    final next = ((textScale + delta) * 100).round() / 100;
    setTextScale(next);
  }

  /// Teacher and school shown on the home banner and printed on papers.
  void setTeacherProfile({String? teacherName, String? schoolName}) {
    var names = List<String>.of(_progress.teacherNames);
    if (teacherName != null) {
      if (names.isEmpty) names = <String>['', ''];
      names[0] = teacherName;
    }
    _update(_progress.copyWith(teacherNames: names, schoolName: schoolName));
  }

  bool get autoBackupEnabled => _progress.autoBackup;

  bool get fullContent => _progress.fullContent;

  /// Grade 2's third study choice is the supplied English booklet.
  int get grade2ContentMode => _progress.grade2ContentMode;

  /// Selects one of the grade's study modes.
  ///
  /// * 2nd grade: [StudyMode.full] = all curriculum + all references,
  ///   [StudyMode.focused] = units 1, 2, 3, 5, 6, 7 + the three custom
  ///   references, [StudyMode.handout] = the supplied booklet only.
  /// * 1st grade: [StudyMode.full] or [StudyMode.focused] (the exam scope);
  ///   the booklet mode does not exist for this grade.
  void setStudyMode(StudyMode mode) {
    if (activeGrade == 2) {
      setGrade2ContentMode(mode.index);
      return;
    }
    if (mode == StudyMode.handout) return;
    setFullContent(mode == StudyMode.full);
  }

  void setGrade2ContentMode(int mode) {
    if (activeGrade != 2) return;
    final safeMode = mode.clamp(0, 2).toInt();
    _update(_progress.copyWith(
      grade2ContentMode: safeMode,
      fullContent: safeMode == 0,
    ));
  }

  /// Units of the active grade in the current study mode, with their lessons
  /// already filtered to the mode (empty in «الملزمة»).
  List<Unit> get studyUnits => StudyContentScope.units(
        curriculum,
        fullContent: fullContent,
        grade: activeGrade,
        grade2ContentMode: grade2ContentMode,
      );

  Curriculum get studyCurriculum => StudyContentScope.curriculum(
        curriculum,
        fullContent: fullContent,
        grade: activeGrade,
        grade2ContentMode: grade2ContentMode,
      );

  ExamBank get studyExamBank => StudyContentScope.examBank(
        examBank,
        fullContent: fullContent,
        grade: activeGrade,
        grade2ContentMode: grade2ContentMode,
      );

  PlanBook get studyPlans => StudyContentScope.plans(
        plans,
        curriculum,
        fullContent: fullContent,
        grade: activeGrade,
        grade2ContentMode: grade2ContentMode,
      );

  List<int> studyUnitsOfTerm(int term) =>
      studyUnits.where((unit) => unit.term == term).map((unit) => unit.number).toList(growable: false);

  bool includesStudyLesson(String lessonId) {
    final mode = studyMode;
    if (mode == StudyMode.full) return findLesson(lessonId) != null;
    if (mode == StudyMode.handout) return false;
    final found = findLesson(lessonId);
    return found != null &&
        StudyContentScope.includesLesson(
          found.unit,
          found.lesson,
          fullContent: false,
          grade: activeGrade,
          grade2ContentMode: grade2ContentMode,
        );
  }

  /// Kept for older callers and stored data: on the 2nd grade [value] still
  /// selects between «كل المنهج» and «المحتوى المخصص»; the booklet mode is
  /// chosen with [setStudyMode] or [setGrade2ContentMode].
  void setFullContent(bool value) => _update(_progress.copyWith(
        fullContent: value,
        grade2ContentMode: activeGrade == 2 ? (value ? 0 : 1) : _progress.grade2ContentMode,
      ));

  /// Turns the automatic snapshots on/off; a first snapshot of each kind is
  /// taken right away when switching on.
  void setAutoBackup(bool enabled) {
    backups.enabled = enabled;
    _update(_progress.copyWith(autoBackup: enabled));
    if (enabled) {
      final suffix = '_g$activeGrade';
      final snapshot = exportBackup();
      unawaited(backups.snapshot('${AutoBackupService.examsKind}$suffix', snapshot));
      unawaited(backups.snapshot('${AutoBackupService.plansKind}$suffix', snapshot));
    }
  }

  void setAppFont(AppFont font) => _update(_progress.copyWith(appFont: font));
  void completeOnboarding() =>
      _update(_progress.copyWith(onboardingDone: true, gradeSelectionDone: true));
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

  void resetProgress() => _update(_progress.copyWith(
        completedLessons: const <String>{},
        bookmarkedLessons: const <String>{},
        bookmarkedWords: const <String>{},
        lastLessonId: '',
        quizBest: const <String, int>{},
        bookmarkedUnits: const <int>{},
        onboardingDone: true,
        gradeSelectionDone: true,
      ));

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
    _writeExams();
  }

  void deleteExam(String id) {
    _savedExams = _savedExams.where((e) => e.id != id).toList();
    notifyListeners();
    _writeExams();
  }

  void renameExam(String id, String title) {
    final index = _savedExams.indexWhere((e) => e.id == id);
    if (index < 0) return;
    final next = List<SavedExam>.of(_savedExams);
    next[index] = next[index].copyWith(title: title.trim());
    _savedExams = next;
    notifyListeners();
    _writeExams();
  }

  Future<void> _writeExams() async {
    final store = examStore;
    final exams = List<SavedExam>.of(_savedExams);
    final plans = _planState;
    final grade = activeGrade;
    final snapshot = _encodeBackup(grade, exams, plans);
    await store.write(exams);
    // Snapshots use the manual-backup envelope and remain grade-scoped.
    if (backups.isActive) {
      await backups.snapshot('${AutoBackupService.examsKind}_g$grade', snapshot);
    }
  }

  SavedExam duplicateExam(SavedExam source) {
    final now = DateTime.now();
    final copy = SavedExam(
      id: newId(),
      title: '${source.displayTitle} (نسخة)',
      createdAt: now,
      updatedAt: now,
      paper: source.paper,
    );
    upsertExam(copy);
    return copy;
  }

  // ----------------------------------------------------------------- plans
  LessonPlan? lessonPlan(String lessonId) {
    if (!includesStudyLesson(lessonId)) return null;
    final original = studyPlans.dailyFor(lessonId);
    final edited = _planState.edited[lessonId];
    if (edited == null || original == null) return edited ?? original;

    // Existing installs may contain Arabic text saved by the previous plan
    // editor. Keep English user edits, but replace legacy Arabic fields with
    // their guide-aligned English defaults so this section remains English-only.
    String english(String value, String fallback) => _containsArabic(value) ? fallback : value;
    List<String> englishList(List<String> values, List<String> fallback) {
      // Legacy list fields were commonly edited as a whole; if any entry is
      // Arabic, restore the complete English source list rather than returning
      // a truncated list of the few entries that happened to survive migration.
      if (values.any(_containsArabic)) return List<String>.of(fallback, growable: false);
      return values.where((value) => value.trim().isNotEmpty).toList(growable: false);
    }

    final stepCount = edited.steps.length > original.steps.length ? edited.steps.length : original.steps.length;
    final steps = <PlanStep>[
      for (var i = 0; i < stepCount; i++)
        (i < edited.steps.length ? edited.steps[i] : original.steps[i]).copyWith(
          title: i < edited.steps.length
              ? english(edited.steps[i].title, i < original.steps.length ? original.steps[i].title : '')
              : original.steps[i].title,
          text: i < edited.steps.length
              ? english(edited.steps[i].text, i < original.steps.length ? original.steps[i].text : '')
              : original.steps[i].text,
        ),
    ];
    return edited.copyWith(
      objectives: englishList(edited.objectives, original.objectives),
      vocabulary: englishList(edited.vocabulary, original.vocabulary),
      structures: englishList(edited.structures, original.structures),
      aids: englishList(edited.aids, original.aids),
      steps: steps,
      assessment: english(edited.assessment, original.assessment),
      homework: english(edited.homework, original.homework),
      notes: english(edited.notes, original.notes),
    );
  }

  static final RegExp _arabicScript = RegExp(r'[\u0600-\u06ff]');

  static bool _containsArabic(String value) => _arabicScript.hasMatch(value);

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

  void setPlanSheet(PlanSheetSettings sheet) => _setPlanState(_planState.copyWith(sheet: sheet));

  /// Moves or resizes one element of the sheet (a viewer drag or the width
  /// slider of the toolbox).
  void placePlanInsert(String id, int pageIndex, Rect rect) => setPlanSheet(
        _planState.sheet.withPlacedInsert(id, pageIndex, rect.left, rect.top, rect.width, rect.height),
      );

  /// Deletes one element of the sheet.
  void removePlanInsert(String id) => setPlanSheet(_planState.sheet.removeInsert(id));

  /// Swaps the drawing of a shape element.
  void changePlanInsertShape(String id, SheetShape shape) =>
      setPlanSheet(_planState.sheet.withInsertShape(id, shape));

  /// Adds (or replaces) one element of the sheet.
  void addPlanInsert(SheetInsert insert) => setPlanSheet(_planState.sheet.withInsert(insert));

  /// Drops every edited daily plan (header, sheet settings and inserted
  /// elements stay).
  void resetAllPlans() =>
      _setPlanState(_planState.copyWith(edited: const <String, LessonPlan>{}));

  int get editedPlanCount => _planState.edited.length;

  void _setPlanState(StudyPlanState next) {
    _planState = next;
    notifyListeners();
    unawaited(_writePlans());
  }

  Future<void> _writePlans() async {
    final store = _planStore;
    final plans = _planState;
    final exams = List<SavedExam>.of(_savedExams);
    final grade = activeGrade;
    final snapshot = _encodeBackup(grade, exams, plans);
    await store.write(plans);
    if (backups.isActive) {
      await backups.snapshot('${AutoBackupService.plansKind}_g$grade', snapshot);
    }
  }

  // ---------------------------------------------------------------- backup
  String exportBackup() => _encodeBackup(activeGrade, _savedExams, _planState);

  String _encodeBackup(int grade, List<SavedExam> exams, StudyPlanState plans) =>
      const JsonEncoder.withIndent(' ').convert(<String, dynamic>{
        'app': '1st Int',
        'version': 1,
        'grade': grade,
        'exportedAt': DateTime.now().toIso8601String(),
        'exams': exams.map((exam) => exam.toJson()).toList(growable: false),
        'plans': plans.copyWith(header: _headerForGrade(plans.header, grade)).toJson(),
      });

  PlanHeader _headerForGrade(PlanHeader header, int grade) {
    if (header.className == 'First Intermediate' || header.className == 'Second Intermediate') {
      return header.copyWith(className: grade == 2 ? 'Second Intermediate' : 'First Intermediate');
    }
    return header;
  }

  /// Reads a backup produced by [exportBackup]; null when the file is not a
  /// 1st Int backup.
  static BackupContents? parseBackup(String raw) {
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic> || json['app'] != '1st Int') return null;
      final exams = (json['exams'] as List? ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(SavedExam.fromJson)
          .where((e) => e.id.isNotEmpty)
          .toList(growable: false);
      final plansJson = json['plans'];
      return BackupContents(
        exams: exams,
        plans: plansJson is Map<String, dynamic> ? StudyPlanState.fromJson(plansJson) : null,
        exportedAt: DateTime.tryParse(json['exportedAt'] as String? ?? ''),
        grade: json['grade'] == 2 ? 2 : 1,
      );
    } catch (_) {
      return null;
    }
  }

  /// Applies [backup]. `merge` adds new papers and updates existing ones only
  /// when the backup copy is newer; `replace` swaps everything for the
  /// backup contents.
  ImportResult applyBackup(BackupContents backup, {required bool replace}) {
    if (backup.grade != activeGrade) {
      return ImportResult(added: 0, updated: 0, skipped: backup.exams.length);
    }
    var added = 0;
    var updated = 0;
    var skipped = 0;
    if (replace) {
      _savedExams = List<SavedExam>.of(backup.exams);
      added = backup.exams.length;
      if (backup.plans != null) _planState = backup.plans!;
    } else {
      final byId = <String, SavedExam>{for (final e in _savedExams) e.id: e};
      for (final incoming in backup.exams) {
        final current = byId[incoming.id];
        if (current == null) {
          byId[incoming.id] = incoming;
          added++;
        } else if (incoming.updatedAt.isAfter(current.updatedAt)) {
          byId[incoming.id] = incoming;
          updated++;
        } else {
          skipped++;
        }
      }
      _savedExams = byId.values.toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      final plans = backup.plans;
      if (plans != null) {
        _planState = _planState.copyWith(
          header: plans.header,
          sheet: plans.sheet,
          edited: <String, LessonPlan>{..._planState.edited, ...plans.edited},
        );
      }
    }
    notifyListeners();
    unawaited(_writeExams());
    unawaited(_writePlans());
    return ImportResult(added: added, updated: updated, skipped: skipped);
  }

  /// Merges a backup; returns the number of new papers, or -1 when the file
  /// is not a 1st Int backup.
  int importBackup(String raw) {
    final backup = parseBackup(raw);
    if (backup == null) return -1;
    return applyBackup(backup, replace: false).added;
  }
}

/// Parsed «نسخة احتياطية».
class BackupContents {
  const BackupContents({required this.exams, this.plans, this.exportedAt, this.grade = 1});

  final List<SavedExam> exams;
  final StudyPlanState? plans;
  final DateTime? exportedAt;
  final int grade;
}

class ImportResult {
  const ImportResult({required this.added, required this.updated, required this.skipped});

  final int added;
  final int updated;
  final int skipped;

  bool get changedNothing => added == 0 && updated == 0;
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
