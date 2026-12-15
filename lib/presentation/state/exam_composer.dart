import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../domain/models/exam.dart';
import '../../domain/models/saved_exam.dart';
import '../../domain/services/exam_generator.dart';
import '../../domain/services/study_content_scope.dart';
import 'app_state.dart';

/// Editing session of one exam paper with undo and autosave.
///
/// Every edit is written to «أسئلتي المحفوظة» automatically (debounced);
/// drafts left by older versions can still be restored.
class ExamComposer extends ChangeNotifier {
  ExamComposer._(this._app, this._paper, {String? savedId, String title = ''})
      : _savedId = savedId,
        _title = title;

  factory ExamComposer.fromTemplate(AppState app, ExamTemplate template, {List<int>? units}) {
    final paper = template.paper.copyWith(
      templateId: template.id,
      header: app.defaultHeader(template.paper.header),
      units: units ?? template.paper.units,
    );
    return ExamComposer._(app, paper);
  }

  factory ExamComposer.fromSaved(AppState app, SavedExam exam) =>
      ExamComposer._(app, exam.paper, savedId: exam.id, title: exam.title);

  /// Restores the unsaved draft, if any.
  static ExamComposer? fromDraft(AppState app) {
    final raw = app.examStore.readDraft();
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return ExamComposer._(app, ExamPaper.fromJson(json));
    } catch (_) {
      return null;
    }
  }

  final AppState _app;
  ExamPaper _paper;
  String? _savedId;
  String _title;
  final List<ExamPaper> _undo = <ExamPaper>[];
  final List<ExamPaper> _redo = <ExamPaper>[];
  Timer? _autosave;
  bool _dirty = false;
  bool _disposed = false;
  final Random _random = Random();

  ExamPaper get paper => _paper;
  String? get savedId => _savedId;
  String get title => _title;
  bool get isSaved => _savedId != null;
  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;
  bool get hasPendingSave => _dirty;
  /// The bank of the active grade, already filtered to the study mode.
  ExamBank get bank => _app.studyExamBank;

  /// Whether unscoped writing activities may be drawn. Only «كل المنهج»
  /// exposes them; «المحتوى المخصص» keeps the verified topics and «الملزمة»
  /// has no bank at all.
  bool get _fullContent => _app.studyMode == StudyMode.full;

  void _commit(ExamPaper next, {bool recordUndo = true}) {
    if (recordUndo) {
      _undo.add(_paper);
      if (_undo.length > 40) _undo.removeAt(0);
      _redo.clear();
    }
    _paper = next;
    _dirty = true;
    notifyListeners();
    _autosave?.cancel();
    _autosave = Timer(const Duration(milliseconds: 700), flush);
  }

  /// Writes pending changes immediately. A paper is stored in
  /// «أسئلتي المحفوظة» from its first edit; every later write bumps its
  /// revision.
  Future<void> flush() async {
    _autosave?.cancel();
    if (!_dirty) return;
    _dirty = false;
    final firstSave = _savedId == null;
    final id = _savedId ??= AppState.newId();
    final existing = _app.savedExam(id);
    final now = DateTime.now();
    _app.upsertExam(SavedExam(
      id: id,
      title: _title,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      paper: _paper,
      revision: (existing?.revision ?? 0) + 1,
    ));
    if (firstSave) {
      await _app.examStore.clearDraft();
      if (!_disposed) notifyListeners();
    }
  }

  /// Revision of the stored copy (0 before the first save).
  int get revision => _savedId == null ? 0 : (_app.savedExam(_savedId!)?.revision ?? 0);

  /// Time of the last automatic save, if any.
  DateTime? get lastSavedAt => _savedId == null ? null : _app.savedExam(_savedId!)?.updatedAt;

  void undo() {
    if (_undo.isEmpty) return;
    _redo.add(_paper);
    _commit(_undo.removeLast(), recordUndo: false);
  }

  void redo() {
    if (_redo.isEmpty) return;
    _undo.add(_paper);
    _commit(_redo.removeLast(), recordUndo: false);
  }

  /// Saves into «محفوظاتي» (first time) or renames.
  Future<void> saveAs(String title) async {
    _title = title.trim().isEmpty ? _defaultTitle() : title.trim();
    _savedId ??= AppState.newId();
    _dirty = true;
    await flush();
    await _app.examStore.clearDraft();
    if (!_disposed) notifyListeners();
  }

  String _defaultTitle() {
    final units = List<int>.of(_paper.units)..sort();
    final label = units.isEmpty ? 'كل الوحدات' : 'الوحدات ${units.join('، ')}';
    return '${_paper.header.examTitle} — $label';
  }

  // ------------------------------------------------------------- generation
  void setUnits(List<int> units) =>
      _commit(_paper.copyWith(units: (List<int>.of(units)..sort())));

  /// Refills every bank-driven part from the selected units.
  void generate() {
    _commit(ExamGenerator.generate(
      layout: _paper,
      bank: bank,
      units: _paper.units,
      random: _random,
      fullContent: _fullContent,
    ));
  }

  /// Applies a template layout (keeps header and units) and fills its bank
  /// slots immediately from the currently selected content mode.
  void applyTemplate(ExamTemplate template) {
    final layout = template.paper.copyWith(
      templateId: template.id,
      header: _paper.header,
      units: _paper.units,
      style: _paper.style,
    );
    _commit(ExamGenerator.generate(
      layout: layout,
      bank: bank,
      units: _paper.units,
      random: _random,
      fullContent: _fullContent,
    ));
  }

  /// Ids already printed on the paper.
  Set<String> get usedBankIds => <String>{
        for (final q in _paper.questions)
          for (final p in q.parts)
            for (final i in p.items)
              if (i.bankId.isNotEmpty) i.bankId,
      };

  /// Refills one part only.
  void regeneratePart(int qi, int pi) {
    final single = ExamPaper(
      header: _paper.header,
      units: _paper.units,
      questions: <ExamQuestion>[
        _paper.questions[qi].copyWith(parts: <ExamPart>[_paper.questions[qi].parts[pi]]),
      ],
    );
    final filled = ExamGenerator.generate(
      layout: single,
      bank: bank,
      units: _paper.units,
      random: _random,
      fullContent: _fullContent,
    );
    updatePart(qi, pi, filled.questions.first.parts.first);
  }

  /// Bank candidates that can replace an item of part ([qi], [pi]).
  List<BankItem> alternativesFor(int qi, int pi) {
    final part = _paper.questions[qi].parts[pi];
    if (part.source == ExamSource.custom) return const <BankItem>[];
    if (part.source == ExamSource.passage) {
      final passage = bank.passages.where((p) => p.id == part.passageId);
      if (passage.isEmpty) return const <BankItem>[];
      final used = part.items.map((i) => i.bankId).toSet();
      return passage.first.questions.where((q) => !used.contains(q.id)).toList();
    }
    final used = usedBankIds;
    final selected = bank
        .itemsFor(part.source, units: _paper.units)
        .where((item) => !used.contains(item.id))
        .toList(growable: false);
    if (selected.isNotEmpty) return selected;
    // The generator completes a short section from the rest of the active
    // grade's bank, so expose those same candidates when a selected-unit pool
    // has no unused alternative left.
    return bank.itemsFor(part.source).where((item) => !used.contains(item.id)).toList();
  }

  /// Replaces item [ii] with a random unused bank entry; returns false when
  /// the bank has nothing left.
  bool replaceItem(int qi, int pi, int ii, {BankItem? withItem}) {
    final candidates = withItem == null ? alternativesFor(qi, pi) : <BankItem>[withItem];
    if (candidates.isEmpty) return false;
    final pick = candidates[_random.nextInt(candidates.length)];
    final part = _paper.questions[qi].parts[pi];
    final items = List<ExamItem>.of(part.items);
    final old = items[ii];
    items[ii] = pick.toExamItem();
    var wordBox = part.wordBox;
    if (part.source == ExamSource.vocabulary) {
      final oldWord = bank.items
          .where((b) => b.id == old.bankId)
          .map((b) => b.word)
          .firstWhere((w) => w.isNotEmpty, orElse: () => '');
      wordBox = List<String>.of(part.wordBox);
      final index = wordBox.indexOf(oldWord);
      if (index >= 0) {
        wordBox[index] = pick.word;
      } else if (pick.word.isNotEmpty) {
        wordBox.add(pick.word);
      }
    }
    updatePart(qi, pi, part.copyWith(items: items, wordBox: wordBox));
    return true;
  }

  // ---------------------------------------------------------------- editing
  void updateHeader(ExamHeader header) => _commit(_paper.copyWith(header: header));

  void updateStyle(ExamStyle style) => _commit(_paper.copyWith(style: style));

  void updateQuestion(int qi, ExamQuestion question) {
    final questions = List<ExamQuestion>.of(_paper.questions);
    questions[qi] = question;
    _commit(_paper.copyWith(questions: questions));
  }

  void updatePart(int qi, int pi, ExamPart part) {
    final q = _paper.questions[qi];
    final parts = List<ExamPart>.of(q.parts);
    parts[pi] = part;
    updateQuestion(qi, q.copyWith(parts: parts));
  }

  void updateItem(int qi, int pi, int ii, ExamItem item) {
    final part = _paper.questions[qi].parts[pi];
    final items = List<ExamItem>.of(part.items);
    items[ii] = item;
    updatePart(qi, pi, part.copyWith(items: items));
  }

  void addItem(int qi, int pi) {
    final part = _paper.questions[qi].parts[pi];
    updatePart(qi, pi, part.copyWith(
      items: <ExamItem>[...part.items, const ExamItem(text: '')],
    ));
  }

  void removeItem(int qi, int pi, int ii) {
    final part = _paper.questions[qi].parts[pi];
    final items = List<ExamItem>.of(part.items)..removeAt(ii);
    updatePart(qi, pi, part.copyWith(items: items));
  }

  void moveItem(int qi, int pi, int from, int to) {
    final part = _paper.questions[qi].parts[pi];
    final items = List<ExamItem>.of(part.items);
    if (to < 0 || to >= items.length) return;
    final item = items.removeAt(from);
    items.insert(to, item);
    updatePart(qi, pi, part.copyWith(items: items));
  }

  void removeQuestion(int qi) {
    final questions = List<ExamQuestion>.of(_paper.questions)..removeAt(qi);
    _commit(_paper.copyWith(questions: questions));
  }

  void moveQuestion(int from, int to) {
    final questions = List<ExamQuestion>.of(_paper.questions);
    if (to < 0 || to >= questions.length) return;
    final q = questions.removeAt(from);
    questions.insert(to, q);
    _commit(_paper.copyWith(questions: questions));
  }

  void addCustomQuestion() {
    _commit(_paper.copyWith(questions: <ExamQuestion>[
      ..._paper.questions,
      const ExamQuestion(
        title: 'Answer the following:',
        degree: 10,
        parts: <ExamPart>[ExamPart(items: <ExamItem>[ExamItem(text: '')])],
      ),
    ]));
  }

  @override
  void dispose() {
    _disposed = true;
    if (_dirty) {
      unawaited(flush());
    }
    _autosave?.cancel();
    super.dispose();
  }
}
