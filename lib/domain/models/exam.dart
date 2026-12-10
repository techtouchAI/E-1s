/// Exam-paper domain model for the official Iraqi 1st Intermediate English
/// examination. The structure mirrors the reference Word file
/// `sources/exams/English_Final_Exam_2023_2024.docx`:
///
/// * a borderless three-column header (School / title + year / class, then
///   Date / — / role);
/// * numbered questions `Q1/ … (10M)`, optionally preceded by an underlined
///   section heading such as `Required textbook passage`;
/// * each question holds one or more parts (`A`, `B`) and every part may carry
///   an instruction, a reading passage, a word box and numbered items;
/// * a closing line (`Good Luck`) and the teachers' signature block.
library;

/// Bank sources a part can be generated from.
enum ExamSource {
  passage('passage', 'قطعة الكتاب المطلوبة'),
  textbook('textbook', 'أسئلة من الكتاب'),
  grammar('grammar', 'القواعد (Grammar)'),
  vocabulary('vocabulary', 'المفردات (Vocabulary)'),
  spelling('spelling', 'الإملاء (Spelling)'),
  punctuation('punctuation', 'الترقيم (Punctuation)'),
  story('story', 'القصص (Story time)'),
  writing('writing', 'الإنشاء (Writing)'),
  custom('custom', 'أسئلة يكتبها المدرس');

  const ExamSource(this.id, this.label);

  final String id;
  final String label;

  static ExamSource fromId(String? raw) {
    for (final value in ExamSource.values) {
      if (value.id == raw) return value;
    }
    return ExamSource.custom;
  }
}

/// How the items of a part are printed.
enum ItemStyle {
  /// `1.  text` — the default of every question in the reference paper.
  numbered('numbered'),

  /// Bold, unnumbered lines (the punctuation sentences in Q5 B).
  plainBold('plainBold');

  const ItemStyle(this.id);

  final String id;

  static ItemStyle fromId(String? raw) =>
      raw == plainBold.id ? plainBold : numbered;
}

/// Fonts offered for the printed paper; the Word file names the font and the
/// in-app preview uses the bundled metric-compatible face.
enum ExamFont {
  timesNewRoman('Times New Roman', 'Tinos', 'Times'),
  arial('Arial', 'Arimo', 'Arial');

  const ExamFont(this.wordName, this.previewFamily, this.label);

  final String wordName;
  final String previewFamily;
  final String label;

  static ExamFont fromId(String? raw) {
    for (final value in ExamFont.values) {
      if (value.wordName == raw || value.name == raw) return value;
    }
    return ExamFont.timesNewRoman;
  }
}

String _str(Object? value, [String fallback = '']) =>
    value is String ? value : fallback;

int _int(Object? value, [int fallback = 0]) =>
    value is int ? value : (value is num ? value.toInt() : fallback);

List<String> _strings(Object? value) => value is List
    ? value.whereType<String>().toList(growable: false)
    : const <String>[];

class ExamHeader {
  const ExamHeader({
    this.schoolLabel = 'School :',
    this.dateLabel = 'Date :',
    this.examTitle = 'Final Exam of English',
    this.academicYear = '(2025- 2026)',
    this.gradeLine = '1st intermediate',
    this.roleLine = '1st role',
    this.timeLine = '',
    this.closingLine = 'Good Luck',
    this.teacherTitle = 'مدرس المادة',
    this.teacherNames = const <String>[''],
  });

  factory ExamHeader.fromJson(Map<String, dynamic> json) {
    const d = ExamHeader();
    return ExamHeader(
      schoolLabel: _str(json['schoolLabel'], d.schoolLabel),
      dateLabel: _str(json['dateLabel'], d.dateLabel),
      examTitle: _str(json['examTitle'], d.examTitle),
      academicYear: _str(json['academicYear'], d.academicYear),
      gradeLine: _str(json['gradeLine'], d.gradeLine),
      roleLine: _str(json['roleLine'], d.roleLine),
      timeLine: _str(json['timeLine'], d.timeLine),
      closingLine: _str(json['closingLine'], d.closingLine),
      teacherTitle: _str(json['teacherTitle'], d.teacherTitle),
      teacherNames: json.containsKey('teacherNames')
          ? _strings(json['teacherNames'])
          : d.teacherNames,
    );
  }

  /// Left cell of the first header row, e.g. `School :` or `School : Al-Noor`.
  final String schoolLabel;
  final String dateLabel;
  final String examTitle;
  final String academicYear;
  final String gradeLine;
  final String roleLine;

  /// Optional `Time : 1:30 H` printed under the role when not empty.
  final String timeLine;
  final String closingLine;

  /// Arabic signature caption printed above every teacher name.
  final String teacherTitle;

  /// One signature column per name (the reference paper has two).
  final List<String> teacherNames;

  ExamHeader copyWith({
    String? schoolLabel,
    String? dateLabel,
    String? examTitle,
    String? academicYear,
    String? gradeLine,
    String? roleLine,
    String? timeLine,
    String? closingLine,
    String? teacherTitle,
    List<String>? teacherNames,
  }) =>
      ExamHeader(
        schoolLabel: schoolLabel ?? this.schoolLabel,
        dateLabel: dateLabel ?? this.dateLabel,
        examTitle: examTitle ?? this.examTitle,
        academicYear: academicYear ?? this.academicYear,
        gradeLine: gradeLine ?? this.gradeLine,
        roleLine: roleLine ?? this.roleLine,
        timeLine: timeLine ?? this.timeLine,
        closingLine: closingLine ?? this.closingLine,
        teacherTitle: teacherTitle ?? this.teacherTitle,
        teacherNames: teacherNames ?? this.teacherNames,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'schoolLabel': schoolLabel,
        'dateLabel': dateLabel,
        'examTitle': examTitle,
        'academicYear': academicYear,
        'gradeLine': gradeLine,
        'roleLine': roleLine,
        'timeLine': timeLine,
        'closingLine': closingLine,
        'teacherTitle': teacherTitle,
        'teacherNames': List<String>.of(teacherNames),
      };
}

class ExamItem {
  const ExamItem({required this.text, this.answer = '', this.bankId = ''});

  factory ExamItem.fromJson(Map<String, dynamic> json) => ExamItem(
        text: _str(json['text']),
        answer: _str(json['answer']),
        bankId: _str(json['bankId']),
      );

  final String text;

  /// Model answer, printed only in the answer-key export.
  final String answer;

  /// Bank entry the item came from (empty for teacher-written items).
  final String bankId;

  ExamItem copyWith({String? text, String? answer, String? bankId}) => ExamItem(
        text: text ?? this.text,
        answer: answer ?? this.answer,
        bankId: bankId ?? this.bankId,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'text': text,
        if (answer.isNotEmpty) 'answer': answer,
        if (bankId.isNotEmpty) 'bankId': bankId,
      };
}

class ExamPart {
  const ExamPart({
    this.label = '',
    this.instruction = '',
    this.degree = 0,
    this.chooseCount = 0,
    this.source = ExamSource.custom,
    this.passageTitle = '',
    this.passage = const <String>[],
    this.passageId = '',
    this.wordBox = const <String>[],
    this.items = const <ExamItem>[],
    this.itemStyle = ItemStyle.numbered,
  });

  factory ExamPart.fromJson(Map<String, dynamic> json) => ExamPart(
        label: _str(json['label']),
        instruction: _str(json['instruction']),
        degree: _int(json['degree']),
        chooseCount: _int(json['chooseCount']),
        source: ExamSource.fromId(json['source'] as String?),
        passageTitle: _str(json['passageTitle']),
        passage: _strings(json['passage']),
        passageId: _str(json['passageId']),
        wordBox: _strings(json['wordBox']),
        items: ((json['items'] as List<dynamic>?) ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(ExamItem.fromJson)
            .toList(growable: false),
        itemStyle: ItemStyle.fromId(json['itemStyle'] as String?),
      );

  /// `''` for a single-part question, otherwise `A`, `B`, …
  final String label;

  /// Bold line printed before the passage/items, e.g. `(Choose 5)`.
  final String instruction;

  /// Marks of this part; printed only for multi-part questions.
  final int degree;

  /// How many items the student must answer (0 = all).
  final int chooseCount;
  final ExamSource source;
  final String passageTitle;
  final List<String> passage;
  final String passageId;

  /// Words printed centred in brackets: `( sun – huge – carefully )`.
  final List<String> wordBox;
  final List<ExamItem> items;
  final ItemStyle itemStyle;

  bool get hasPassage => passage.any((line) => line.trim().isNotEmpty);

  ExamPart copyWith({
    String? label,
    String? instruction,
    int? degree,
    int? chooseCount,
    ExamSource? source,
    String? passageTitle,
    List<String>? passage,
    String? passageId,
    List<String>? wordBox,
    List<ExamItem>? items,
    ItemStyle? itemStyle,
  }) =>
      ExamPart(
        label: label ?? this.label,
        instruction: instruction ?? this.instruction,
        degree: degree ?? this.degree,
        chooseCount: chooseCount ?? this.chooseCount,
        source: source ?? this.source,
        passageTitle: passageTitle ?? this.passageTitle,
        passage: passage ?? this.passage,
        passageId: passageId ?? this.passageId,
        wordBox: wordBox ?? this.wordBox,
        items: items ?? this.items,
        itemStyle: itemStyle ?? this.itemStyle,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'label': label,
        'instruction': instruction,
        'degree': degree,
        'chooseCount': chooseCount,
        'source': source.id,
        if (passageTitle.isNotEmpty) 'passageTitle': passageTitle,
        if (passage.isNotEmpty) 'passage': List<String>.of(passage),
        if (passageId.isNotEmpty) 'passageId': passageId,
        if (wordBox.isNotEmpty) 'wordBox': List<String>.of(wordBox),
        'items': items.map((item) => item.toJson()).toList(growable: false),
        'itemStyle': itemStyle.id,
      };
}

class ExamQuestion {
  const ExamQuestion({
    this.heading = '',
    required this.title,
    this.underlineTitle = false,
    required this.degree,
    this.showDegree = true,
    required this.parts,
  });

  factory ExamQuestion.fromJson(Map<String, dynamic> json) => ExamQuestion(
        heading: _str(json['heading']),
        title: _str(json['title']),
        underlineTitle: json['underlineTitle'] == true,
        degree: _int(json['degree'], 10),
        showDegree: json['showDegree'] != false,
        parts: ((json['parts'] as List<dynamic>?) ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(ExamPart.fromJson)
            .toList(growable: false),
      );

  /// Underlined line printed above the question (e.g. `Required textbook passage`).
  final String heading;

  /// Text after `Qn/`, e.g. `Grammar:`.
  final String title;
  final bool underlineTitle;
  final int degree;
  final bool showDegree;
  final List<ExamPart> parts;

  /// Degree label on the title row; multi-part questions show part A's marks
  /// there and every following part shows its own marks on its first line.
  String get titleDegreeLabel {
    if (parts.length > 1 && parts.first.degree > 0) {
      return '(${parts.first.degree}M)';
    }
    return '(${degree}M)';
  }

  int get partsDegree => parts.fold<int>(0, (sum, part) => sum + part.degree);

  ExamQuestion copyWith({
    String? heading,
    String? title,
    bool? underlineTitle,
    int? degree,
    bool? showDegree,
    List<ExamPart>? parts,
  }) =>
      ExamQuestion(
        heading: heading ?? this.heading,
        title: title ?? this.title,
        underlineTitle: underlineTitle ?? this.underlineTitle,
        degree: degree ?? this.degree,
        showDegree: showDegree ?? this.showDegree,
        parts: parts ?? this.parts,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        if (heading.isNotEmpty) 'heading': heading,
        'title': title,
        if (underlineTitle) 'underlineTitle': true,
        'degree': degree,
        if (!showDegree) 'showDegree': false,
        'parts': parts.map((part) => part.toJson()).toList(growable: false),
      };
}

class ExamStyle {
  const ExamStyle({
    this.font = ExamFont.timesNewRoman,
    this.bodySizePt = 11.5,
    this.lineSpacing = 1.0,
    this.itemSpacingPt = 0,
    this.questionSpacingPt = 0,
  });

  factory ExamStyle.fromJson(Map<String, dynamic> json) => ExamStyle(
        font: ExamFont.fromId(json['font'] as String?),
        bodySizePt:
            ((json['bodySizePt'] as num?) ?? 11.5).clamp(9, 16).toDouble(),
        lineSpacing: ((json['lineSpacing'] as num?) ?? 1.0).clamp(minLineSpacing, maxLineSpacing).toDouble(),
        itemSpacingPt: ((json['itemSpacingPt'] as num?) ?? 0).clamp(0, maxItemSpacing).toDouble(),
        questionSpacingPt:
            ((json['questionSpacingPt'] as num?) ?? 0).clamp(0, maxQuestionSpacing).toDouble(),
      );

  static const double minLineSpacing = 1.0;
  static const double maxLineSpacing = 2.0;
  static const double maxItemSpacing = 12;
  static const double maxQuestionSpacing = 24;

  final ExamFont font;

  /// Body size in points; the reference file uses 11.5 pt (`w:sz="23"`).
  final double bodySizePt;

  /// «تباعد الأسطر»: multiple of single line spacing (Word `w:line`/240).
  final double lineSpacing;

  /// «المسافة بين الفقرات»: extra space after every numbered item, in pt.
  final double itemSpacingPt;

  /// «المسافة بين الأسئلة»: extra space at every separator, in pt.
  final double questionSpacingPt;

  /// True when the spacing matches the reference paper (compact).
  bool get isCompactSpacing => lineSpacing == 1.0 && itemSpacingPt == 0 && questionSpacingPt == 0;

  /// Word line value (`240` = single).
  int get wordLine => (240 * lineSpacing).round();

  /// Extra twips after items / around separators.
  int get itemExtraTwips => (itemSpacingPt * 20).round();
  int get questionExtraTwips => (questionSpacingPt * 20).round();

  ExamStyle copyWith({
    ExamFont? font,
    double? bodySizePt,
    double? lineSpacing,
    double? itemSpacingPt,
    double? questionSpacingPt,
  }) =>
      ExamStyle(
        font: font ?? this.font,
        bodySizePt: bodySizePt ?? this.bodySizePt,
        lineSpacing: lineSpacing ?? this.lineSpacing,
        itemSpacingPt: itemSpacingPt ?? this.itemSpacingPt,
        questionSpacingPt: questionSpacingPt ?? this.questionSpacingPt,
      );

  /// «استعادة التباعد المضغوط».
  ExamStyle compactSpacing() => copyWith(lineSpacing: 1.0, itemSpacingPt: 0, questionSpacingPt: 0);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'font': font.wordName,
        'bodySizePt': bodySizePt,
        'lineSpacing': lineSpacing,
        'itemSpacingPt': itemSpacingPt,
        'questionSpacingPt': questionSpacingPt,
      };
}

class ExamPaper {
  const ExamPaper({
    this.templateId = '',
    this.units = const <int>[],
    required this.header,
    required this.questions,
    this.style = const ExamStyle(),
  });

  factory ExamPaper.fromJson(Map<String, dynamic> json) => ExamPaper(
        templateId: _str(json['templateId']),
        units: ((json['units'] as List<dynamic>?) ?? const <dynamic>[])
            .whereType<num>()
            .map((n) => n.toInt())
            .toList(growable: false),
        header: ExamHeader.fromJson(
          (json['header'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
        ),
        questions: ((json['questions'] as List<dynamic>?) ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(ExamQuestion.fromJson)
            .toList(growable: false),
        style: ExamStyle.fromJson(
          (json['style'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
        ),
      );

  final String templateId;

  /// Book units the paper covers (used by the smart generator and the bank).
  final List<int> units;
  final ExamHeader header;
  final List<ExamQuestion> questions;
  final ExamStyle style;

  int get totalDegree => questions.fold<int>(0, (sum, q) => sum + q.degree);

  ExamPaper copyWith({
    String? templateId,
    List<int>? units,
    ExamHeader? header,
    List<ExamQuestion>? questions,
    ExamStyle? style,
  }) =>
      ExamPaper(
        templateId: templateId ?? this.templateId,
        units: units ?? this.units,
        header: header ?? this.header,
        questions: questions ?? this.questions,
        style: style ?? this.style,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'templateId': templateId,
        'units': List<int>.of(units),
        'header': header.toJson(),
        'questions': questions.map((q) => q.toJson()).toList(growable: false),
        'style': style.toJson(),
      };
}

/// A ready-made paper layout bundled in `exam_bank.json`.
class ExamTemplate {
  const ExamTemplate({
    required this.id,
    required this.label,
    required this.description,
    required this.paper,
  });

  factory ExamTemplate.fromJson(Map<String, dynamic> json) => ExamTemplate(
        id: _str(json['id']),
        label: _str(json['label']),
        description: _str(json['description']),
        paper: ExamPaper.fromJson(json['paper'] as Map<String, dynamic>),
      );

  final String id;
  final String label;
  final String description;
  final ExamPaper paper;
}

/// One reusable entry of the question bank.
class BankItem {
  const BankItem({
    required this.id,
    required this.source,
    required this.unit,
    required this.text,
    this.answer = '',
    this.tag = '',
    this.word = '',
  });

  factory BankItem.fromJson(Map<String, dynamic> json, ExamSource source) =>
      BankItem(
        id: _str(json['id']),
        source: source,
        unit: _int(json['unit']),
        text: _str(json['text']),
        answer: _str(json['answer']),
        tag: _str(json['tag']),
        word: _str(json['word']),
      );

  final String id;
  final ExamSource source;

  /// Book unit (1–8); 0 means general / any unit.
  final int unit;
  final String text;
  final String answer;

  /// Grammar point, story title or spelling pattern.
  final String tag;

  /// Vocabulary items: the word that fills the blank (shown in the word box).
  final String word;

  ExamItem toExamItem() => ExamItem(text: text, answer: answer, bankId: id);
}

/// A prescribed textbook passage with its ready questions.
class BankPassage {
  const BankPassage({
    required this.id,
    required this.title,
    required this.units,
    required this.paragraphs,
    required this.questions,
  });

  factory BankPassage.fromJson(Map<String, dynamic> json) => BankPassage(
        id: _str(json['id']),
        title: _str(json['title']),
        units: ((json['units'] as List<dynamic>?) ?? const <dynamic>[])
            .whereType<num>()
            .map((n) => n.toInt())
            .toList(growable: false),
        paragraphs: _strings(json['paragraphs']),
        questions: ((json['questions'] as List<dynamic>?) ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map((q) => BankItem.fromJson(q, ExamSource.passage))
            .toList(growable: false),
      );

  final String id;
  final String title;

  /// Units whose language the passage uses (empty = any).
  final List<int> units;
  final List<String> paragraphs;
  final List<BankItem> questions;
}

class ExamBank {
  const ExamBank({
    required this.templates,
    required this.passages,
    required this.items,
  });

  factory ExamBank.fromJson(Map<String, dynamic> json) {
    final items = <BankItem>[];
    final bank = (json['items'] as Map<String, dynamic>?) ??
        const <String, dynamic>{};
    for (final source in ExamSource.values) {
      final list = bank[source.id];
      if (list is List) {
        items.addAll(
          list
              .whereType<Map<String, dynamic>>()
              .map((e) => BankItem.fromJson(e, source)),
        );
      }
    }
    return ExamBank(
      templates: ((json['templates'] as List<dynamic>?) ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(ExamTemplate.fromJson)
          .toList(growable: false),
      passages: ((json['passages'] as List<dynamic>?) ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(BankPassage.fromJson)
          .toList(growable: false),
      items: items,
    );
  }

  static const ExamBank empty = ExamBank(
    templates: <ExamTemplate>[],
    passages: <BankPassage>[],
    items: <BankItem>[],
  );

  final List<ExamTemplate> templates;
  final List<BankPassage> passages;
  final List<BankItem> items;

  ExamTemplate? template(String id) {
    for (final t in templates) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Items of [source] inside [units] (general items, unit 0, always match).
  List<BankItem> itemsFor(ExamSource source, {List<int> units = const <int>[]}) =>
      items
          .where((item) =>
              item.source == source &&
              (units.isEmpty || item.unit == 0 || units.contains(item.unit)))
          .toList(growable: false);

  List<BankPassage> passagesFor({List<int> units = const <int>[]}) => passages
      .where((p) =>
          units.isEmpty || p.units.isEmpty || p.units.every(units.contains))
      .toList(growable: false);
}
