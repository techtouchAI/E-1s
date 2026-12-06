import '../models/curriculum.dart';

enum SearchKind {
  unit('وحدة'),
  lesson('درس'),
  content('محتوى'),
  grammar('قواعد'),
  word('معجم');

  const SearchKind(this.label);

  final String label;
}

class SearchHit {
  const SearchHit({
    required this.kind,
    required this.title,
    required this.snippet,
    required this.badge,
    required this.unit,
    this.lessonId = '',
    this.grammarId = '',
    this.word = '',
  });

  final SearchKind kind;
  final String title;
  final String snippet;
  final String badge;
  final int unit;
  final String lessonId;
  final String grammarId;
  final String word;
}

/// Normalises English and Arabic text for forgiving matching.
String normalizeForSearch(String input) {
  var s = input.toLowerCase();
  s = s.replaceAll(RegExp('[\u064B-\u0652\u0640]'), ''); // tashkeel, tatweel
  s = s
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll(RegExp('[’‘`]'), "'");
  s = s.replaceAll(RegExp(r"[^\p{L}\p{N}' ]+", unicode: true), ' ');
  return s.replaceAll(RegExp(r'\s+'), ' ').trim();
}

class CurriculumSearchEngine {
  CurriculumSearchEngine(this._curriculum);

  final Curriculum _curriculum;

  List<SearchHit> search(String rawQuery, {SearchKind? kind, int limit = 80}) {
    final query = normalizeForSearch(rawQuery);
    if (query.isEmpty) return const <SearchHit>[];
    final tokens = query.split(' ');
    bool matches(String candidate) {
      final norm = normalizeForSearch(candidate);
      return tokens.every(norm.contains);
    }

    bool want(SearchKind k) => kind == null || kind == k;
    final hits = <SearchHit>[];
    void add(SearchHit hit) {
      if (hits.length < limit) hits.add(hit);
    }

    for (final unit in _curriculum.units) {
      if (want(SearchKind.unit) &&
          matches('${unit.displayTitle} ${unit.lexicalAreas.join(' ')} '
              '${unit.grammar.join(' ')} ${unit.communicative.join(' ')}')) {
        add(SearchHit(
          kind: SearchKind.unit,
          title: unit.displayTitle,
          snippet: unit.grammar.isEmpty ? unit.overview : unit.grammar.join(' • '),
          badge: 'الفصل ${unit.term == 1 ? 'الأول' : 'الثاني'}',
          unit: unit.number,
        ));
      }
      for (final lesson in unit.lessons) {
        if (want(SearchKind.lesson) &&
            matches('${lesson.displayTitle} ${lesson.summary} ${lesson.language}')) {
          add(SearchHit(
            kind: SearchKind.lesson,
            title: lesson.displayTitle,
            snippet: lesson.summary.isNotEmpty ? lesson.summary : lesson.language,
            badge: 'Unit ${unit.number} • ${lesson.pagesLabel}',
            unit: unit.number,
            lessonId: lesson.id,
          ));
          continue;
        }
        if (!want(SearchKind.content)) continue;
        for (final section in lesson.sections) {
          final pieces = <String>[section.body, ...section.items, ...section.answers];
          final hit = pieces.firstWhere(matches, orElse: () => '');
          if (hit.isEmpty && !matches(section.title)) continue;
          add(SearchHit(
            kind: SearchKind.content,
            title: '${lesson.displayTitle} — ${section.title}',
            snippet: snippet(hit.isEmpty ? section.title : hit),
            badge: 'Unit ${unit.number}${section.ref.isEmpty ? '' : ' • ${section.ref}'}',
            unit: unit.number,
            lessonId: lesson.id,
          ));
          break;
        }
      }
    }
    if (want(SearchKind.grammar)) {
      for (final topic in _curriculum.grammar) {
        if (matches('${topic.title} ${topic.arabicTitle} ${topic.explanation} '
            '${topic.examples.join(' ')} ${topic.rules.join(' ')}')) {
          add(SearchHit(
            kind: SearchKind.grammar,
            title: topic.title,
            snippet: topic.arabicTitle,
            badge: 'Unit ${topic.unit}',
            unit: topic.unit,
            grammarId: topic.id,
          ));
        }
      }
    }
    if (want(SearchKind.word)) {
      for (final term in _curriculum.glossary) {
        if (matches('${term.word} ${term.arabic}')) {
          add(SearchHit(
            kind: SearchKind.word,
            title: term.word,
            snippet: term.arabic,
            badge: 'Unit ${term.reference}',
            unit: term.unit,
            word: term.word,
          ));
        }
      }
    }
    return hits;
  }

  static String snippet(String text, {int max = 140}) {
    final flat = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return flat.length <= max ? flat : '${flat.substring(0, max)}…';
  }
}
