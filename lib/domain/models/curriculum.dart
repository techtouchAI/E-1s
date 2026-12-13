/// Curriculum model for *English for Iraq — 1st Intermediate* (Student's
/// Book and Activity Book, revised edition 2021) parsed from
/// `assets/content/curriculum.json`, `glossary.json` and `grammar.json`.
library;

String _s(Object? v, [String fallback = '']) => v is String ? v : fallback;

int _i(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;

List<String> _ls(Object? v) => v is List
    ? v.whereType<String>().toList(growable: false)
    : const <String>[];

List<T> _objects<T>(Object? v, T Function(Map<String, dynamic>) parse) =>
    v is List
        ? v.whereType<Map<String, dynamic>>().map(parse).toList(growable: false)
        : <T>[];

/// Kinds of entries inside a unit, in book order.
enum LessonKind {
  lesson('lesson', 'درس'),
  roundUp('roundUp', 'مراجعة الوحدة (Round up)'),
  story('story', 'القصة (Story time)'),
  project('project', 'المشروع (Project)'),
  extra('extra', 'أنشطة إضافية (Extra activities)');

  const LessonKind(this.id, this.label);

  final String id;
  final String label;

  static LessonKind fromId(String? raw) {
    for (final value in LessonKind.values) {
      if (value.id == raw) return value;
    }
    return LessonKind.lesson;
  }
}

/// One block of a lesson page: a dialogue, a grammar box, an exercise …
class LessonSection {
  const LessonSection({
    required this.kind,
    required this.title,
    this.ref = '',
    this.body = '',
    this.items = const <String>[],
    this.answers = const <String>[],
    this.sourceBook = '',
    this.sourcePages = const <int>[],
    this.answerNote = '',
  });

  factory LessonSection.fromJson(Map<String, dynamic> json) => LessonSection(
        kind: _s(json['kind'], 'text'),
        title: _s(json['title']),
        ref: _s(json['ref']),
        body: _s(json['body']),
        items: _ls(json['items']),
        answers: _ls(json['answers']),
        sourceBook: _s(json['sourceBook']),
        sourcePages: json['sourcePages'] is List
            ? (json['sourcePages'] as List).whereType<num>().map((page) => page.toInt()).toList(growable: false)
            : const <int>[],
        answerNote: _s(json['answerNote']),
      );

  /// `dialogue`, `reading`, `grammar`, `vocabulary`, `exercise`, `tip`, `text`.
  final String kind;
  final String title;

  /// Book reference such as `SB 4 · A` or `AB 5 · Ex 3`.
  final String ref;
  final String body;
  final List<String> items;

  /// Model answers (from an official key, the book itself, or clearly labelled models).
  final List<String> answers;

  /// Source book identifier for OCR-transcribed source pages (`SB` or `AB`).
  final String sourceBook;

  /// Printed page numbers represented by this section.
  final List<int> sourcePages;

  /// Provenance/caveat shown beside answers when they are not official.
  final String answerNote;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.kind,
    required this.number,
    required this.title,
    required this.sb,
    required this.ab,
    this.summary = '',
    this.objectives = const <String>[],
    this.language = '',
    this.vocabulary = const <String>[],
    this.tracks = const <int>[],
    this.sections = const <LessonSection>[],
  });

  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
        id: _s(json['id']),
        kind: LessonKind.fromId(json['kind'] as String?),
        number: _i(json['number']),
        title: _s(json['title']),
        sb: _s(json['sb']),
        ab: _s(json['ab']),
        summary: _s(json['summary']),
        objectives: _ls(json['objectives']),
        language: _s(json['language']),
        vocabulary: _ls(json['vocabulary']),
        tracks: (json['tracks'] is List)
            ? (json['tracks'] as List).whereType<num>().map((n) => n.toInt()).toList(growable: false)
            : const <int>[],
        sections: _objects(json['sections'], LessonSection.fromJson),
      );

  final String id;
  final LessonKind kind;

  /// Lesson number inside the unit (0 for round up, story, project …).
  final int number;
  final String title;

  /// Student's Book page(s), e.g. `4` or `14–15`; empty when not in the SB.
  final String sb;

  /// Activity Book page(s); empty when the entry has no AB pages.
  final String ab;
  final String summary;
  final List<String> objectives;
  final String language;
  final List<String> vocabulary;
  final List<int> tracks;
  final List<LessonSection> sections;

  /// `Lesson 3: You were watching the flamingos …` / `Story time: …`.
  String get displayTitle {
    switch (kind) {
      case LessonKind.lesson:
        return 'Lesson $number: $title';
      case LessonKind.roundUp:
        return 'Round up';
      case LessonKind.story:
        return 'Story time: $title';
      case LessonKind.project:
        return 'Project $number: $title';
      case LessonKind.extra:
        return title;
    }
  }

  String get pagesLabel {
    final parts = <String>[
      if (sb.isNotEmpty) 'SB $sb',
      if (ab.isNotEmpty) 'AB $ab',
    ];
    return parts.join(' · ');
  }
}

class Unit {
  const Unit({
    required this.id,
    required this.number,
    required this.title,
    required this.isReview,
    required this.term,
    required this.sbPages,
    required this.abPages,
    this.lexicalAreas = const <String>[],
    this.communicative = const <String>[],
    this.skills = const <String>[],
    this.grammar = const <String>[],
    this.pronunciation = const <String>[],
    this.objectives = const <String, String>{},
    this.overview = '',
    required this.lessons,
  });

  factory Unit.fromJson(Map<String, dynamic> json) {
    final rawObjectives = json['objectives'];
    return Unit(
      id: _s(json['id']),
      number: _i(json['number']),
      title: _s(json['title']),
      isReview: json['isReview'] == true,
      term: _i(json['term'], 1),
      sbPages: _s(json['sbPages']),
      abPages: _s(json['abPages']),
      lexicalAreas: _ls(json['lexicalAreas']),
      communicative: _ls(json['communicative']),
      skills: _ls(json['skills']),
      grammar: _ls(json['grammar']),
      pronunciation: _ls(json['pronunciation']),
      objectives: rawObjectives is Map
          ? rawObjectives.map((k, v) => MapEntry(k.toString(), _s(v)))
          : const <String, String>{},
      overview: _s(json['overview']),
      lessons: _objects(json['lessons'], Lesson.fromJson),
    );
  }

  final String id;
  final int number;
  final String title;
  final bool isReview;

  /// 1 = first term (units 1–4), 2 = second term (units 5–8).
  final int term;
  final String sbPages;
  final String abPages;
  final List<String> lexicalAreas;
  final List<String> communicative;
  final List<String> skills;
  final List<String> grammar;
  final List<String> pronunciation;

  /// Teacher's-guide unit objectives keyed by `listening`, `speaking`,
  /// `reading`, `writing`, `mixed`.
  final Map<String, String> objectives;
  final String overview;
  final List<Lesson> lessons;

  String get displayTitle => 'Unit $number: $title';

  Lesson? lesson(String id) {
    for (final lesson in lessons) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }

  Iterable<Lesson> get stories =>
      lessons.where((l) => l.kind == LessonKind.story);
}

class GlossaryTerm {
  const GlossaryTerm({
    required this.word,
    required this.arabic,
    required this.unit,
    required this.lesson,
    this.pos = '',
    this.testable = true,
  });

  factory GlossaryTerm.fromJson(Map<String, dynamic> json) => GlossaryTerm(
        word: _s(json['word']),
        arabic: _s(json['arabic']),
        unit: _i(json['unit']),
        lesson: _i(json['lesson']),
        pos: _s(json['pos']),
        testable: json['testable'] != false,
      );

  final String word;
  final String arabic;
  final int unit;
  final int lesson;

  /// Part of speech note from the word list, e.g. `(v)`, `(pp)`.
  final String pos;

  /// The teacher's guide marks non-testable words with `*`.
  final bool testable;

  /// `5.3` (unit 5, lesson 3) or just `5` for stories, projects and reviews.
  String get reference => lesson > 0 ? '$unit.$lesson' : '$unit';

  /// Arabic location label: `الوحدة 5 • الدرس 3`.
  String get locationLabel =>
      lesson > 0 ? 'الوحدة $unit • الدرس $lesson' : 'الوحدة $unit';
}

/// A grammar point from the *Grammar and functions reference* with an
/// Arabic explanation for the teacher and student.
class GrammarTopic {
  const GrammarTopic({
    required this.id,
    required this.unit,
    required this.title,
    required this.arabicTitle,
    required this.explanation,
    this.rules = const <String>[],
    this.examples = const <String>[],
    this.table = const <List<String>>[],
    this.tips = const <String>[],
  });

  factory GrammarTopic.fromJson(Map<String, dynamic> json) => GrammarTopic(
        id: _s(json['id']),
        unit: _i(json['unit']),
        title: _s(json['title']),
        arabicTitle: _s(json['arabicTitle']),
        explanation: _s(json['explanation']),
        rules: _ls(json['rules']),
        examples: _ls(json['examples']),
        table: (json['table'] is List)
            ? (json['table'] as List)
                .whereType<List>()
                .map((row) => row.whereType<String>().toList(growable: false))
                .toList(growable: false)
            : const <List<String>>[],
        tips: _ls(json['tips']),
      );

  final String id;
  final int unit;
  final String title;
  final String arabicTitle;

  /// Arabic explanation of the rule.
  final String explanation;

  /// Form rules in English (as in the book).
  final List<String> rules;
  final List<String> examples;

  /// Optional table; the first row is the header.
  final List<List<String>> table;

  /// Arabic notes: common mistakes, exam tips.
  final List<String> tips;
}

class Curriculum {
  const Curriculum({
    required this.title,
    required this.subtitle,
    required this.edition,
    required this.units,
    required this.glossary,
    required this.grammar,
  });

  factory Curriculum.fromJson({
    required Map<String, dynamic> curriculum,
    Map<String, dynamic> glossary = const <String, dynamic>{},
    Map<String, dynamic> grammar = const <String, dynamic>{},
  }) =>
      Curriculum(
        title: _s(curriculum['title']),
        subtitle: _s(curriculum['subtitle']),
        edition: _s(curriculum['edition']),
        units: _objects(curriculum['units'], Unit.fromJson),
        glossary: _objects(glossary['terms'], GlossaryTerm.fromJson),
        grammar: _objects(grammar['topics'], GrammarTopic.fromJson),
      );

  static const Curriculum empty = Curriculum(
    title: '',
    subtitle: '',
    edition: '',
    units: <Unit>[],
    glossary: <GlossaryTerm>[],
    grammar: <GrammarTopic>[],
  );

  final String title;
  final String subtitle;
  final String edition;
  final List<Unit> units;
  final List<GlossaryTerm> glossary;
  final List<GrammarTopic> grammar;

  Unit? unit(int number) {
    for (final unit in units) {
      if (unit.number == number) return unit;
    }
    return null;
  }

  List<GrammarTopic> grammarFor(int unit) =>
      grammar.where((g) => g.unit == unit).toList(growable: false);

  List<GlossaryTerm> glossaryFor(int unit) =>
      glossary.where((g) => g.unit == unit).toList(growable: false);
}
