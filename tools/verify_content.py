#!/usr/bin/env python3
"""Validates the JSON assets in ``assets/content``.

Checks the shapes the Flutter models expect, cross-file references (plans →
lessons, glossary → units), both grade-specific exam layouts and that each
bank can fill its templates for the full scope and both terms.
"""

import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CONTENT = os.path.join(ROOT, 'assets', 'content')

errors = []


def err(msg):
    errors.append(msg)


def load(name):
    with open(os.path.join(CONTENT, name), encoding='utf-8') as f:
        return json.load(f)


def nonempty_str(value, where):
    if not isinstance(value, str) or not value.strip():
        err(f'{where}: expected a non-empty string, got {value!r}')


def str_list(value, where, allow_empty=True):
    if not isinstance(value, list) or not all(isinstance(v, str) for v in value):
        err(f'{where}: expected a list of strings')
    elif not allow_empty and not value:
        err(f'{where}: list is empty')


LESSON_KINDS = {'lesson', 'roundUp', 'story', 'project', 'extra'}
SECTION_KINDS = {'dialogue', 'reading', 'grammar', 'vocabulary', 'exercise', 'tip', 'text',
                 'listening', 'pronunciation', 'writing'}
SOURCES = ['passage', 'textbook', 'grammar', 'vocabulary', 'spelling', 'punctuation', 'story', 'writing', 'custom']


def check_curriculum(cur):
    units = cur.get('units')
    if not isinstance(units, list) or len(units) != 8:
        err('curriculum: expected 8 units')
        return set()
    ids = set()
    for n, u in enumerate(units, start=1):
        where = f'unit {n}'
        if u.get('number') != n:
            err(f'{where}: number is {u.get("number")}')
        if u.get('id') != f'u{n}':
            err(f'{where}: id is {u.get("id")}')
        if u.get('term') != (1 if n <= 4 else 2):
            err(f'{where}: wrong term')
        if u.get('isReview') != (n in (4, 8)):
            err(f'{where}: isReview should be {n in (4, 8)}')
        nonempty_str(u.get('title'), f'{where}.title')
        nonempty_str(u.get('overview'), f'{where}.overview')
        lessons = u.get('lessons') or []
        numbered = [l for l in lessons if l.get('kind') == 'lesson']
        expected = 4 if n in (4, 8) else 8
        if len(numbered) != expected:
            err(f'{where}: expected {expected} lessons, got {len(numbered)}')
        if [l['number'] for l in numbered] != list(range(1, expected + 1)):
            err(f'{where}: lessons are not numbered 1..{expected}')
        if n not in (4, 8):
            for kind in ('roundUp', 'story'):
                if sum(1 for l in lessons if l.get('kind') == kind) != 1:
                    err(f'{where}: expected one {kind}')
        if n in (1, 3, 5, 7) and not any(l.get('kind') == 'project' for l in lessons):
            err(f'{where}: project missing')
        for l in lessons:
            lw = f'{where}/{l.get("id")}'
            if l.get('kind') not in LESSON_KINDS:
                err(f'{lw}: bad kind {l.get("kind")}')
            if not re.fullmatch(rf'u{n}(l\d|ru|st|p\d|x)', l.get('id', '')):
                err(f'{lw}: bad id')
            if l['id'] in ids:
                err(f'{lw}: duplicate id')
            ids.add(l['id'])
            nonempty_str(l.get('title'), f'{lw}.title')
            nonempty_str(l.get('summary'), f'{lw}.summary')
            if not (l.get('sb') or l.get('ab')):
                err(f'{lw}: no book pages')
            str_list(l.get('objectives'), f'{lw}.objectives', allow_empty=False)
            str_list(l.get('vocabulary'), f'{lw}.vocabulary')
            if not all(isinstance(t, int) for t in l.get('tracks', [])):
                err(f'{lw}: tracks must be integers')
            sections = l.get('sections') or []
            if not sections:
                err(f'{lw}: no sections')
            for i, s in enumerate(sections):
                sw = f'{lw}#{i}'
                if s.get('kind') not in SECTION_KINDS:
                    err(f'{sw}: bad section kind {s.get("kind")}')
                str_list(s.get('items'), f'{sw}.items')
                str_list(s.get('answers'), f'{sw}.answers')
                if not (s.get('body') or s.get('items') or s.get('title')):
                    err(f'{sw}: empty section')
    return ids


def check_glossary(glo):
    terms = glo.get('terms')
    if not isinstance(terms, list) or len(terms) < 200:
        err('glossary: expected at least 200 terms')
        return
    seen = set()
    for t in terms:
        where = f'glossary/{t.get("word")}'
        nonempty_str(t.get('word'), where + '.word')
        nonempty_str(t.get('arabic'), where + '.arabic')
        if not re.search('[\u0600-\u06FF]', t.get('arabic', '')):
            err(f'{where}: arabic has no Arabic letters')
        if not isinstance(t.get('unit'), int) or not 1 <= t['unit'] <= 8:
            err(f'{where}: bad unit')
        if not isinstance(t.get('lesson'), int) or t['lesson'] < 0:
            err(f'{where}: bad lesson')
        key = (t.get('word', '').lower(), t.get('unit'), t.get('lesson'))
        if key in seen:
            err(f'{where}: duplicate entry')
        seen.add(key)


def check_grammar(gr):
    topics = gr.get('topics')
    if not isinstance(topics, list) or not topics:
        err('grammar: no topics')
        return
    ids = set()
    for t in topics:
        where = f'grammar/{t.get("id")}'
        for key in ('id', 'title', 'arabicTitle', 'explanation'):
            nonempty_str(t.get(key), f'{where}.{key}')
        if t.get('id') in ids:
            err(f'{where}: duplicate id')
        ids.add(t.get('id'))
        if not isinstance(t.get('unit'), int) or not 1 <= t['unit'] <= 8:
            err(f'{where}: bad unit')
        table = t.get('table', [])
        if table and len({len(r) for r in table}) != 1:
            err(f'{where}: ragged table')


OFFICIAL = [
    # 1st Intermediate reference: (source per part, item count, choose count), degree.
    ([('passage', 6, 5)], 10),
    ([('textbook', 6, 5)], 10),
    ([('grammar', 11, 10)], 10),
    ([('vocabulary', 5, 0)], 10),
    ([('spelling', 5, 0), ('punctuation', 1, 0)], 10),
    ([('story', 6, 5)], 10),
    ([('writing', 2, 1)], 10),
]

OFFICIAL_G2 = [
    # Supplied 2nd Intermediate paper: (source per part, item count, choose count), degree.
    ([('passage', 6, 5)], 10),
    ([('textbook', 6, 5)], 10),
    ([('grammar', 7, 5)], 10),
    ([('vocabulary', 6, 5)], 10),
    ([('spelling', 6, 5), ('punctuation', 1, 0)], 10),
    ([('story', 6, 5)], 10),
    ([('writing', 2, 1)], 10),
]


def check_bank(bank, lesson_ids, *, grade=1):
    official = OFFICIAL_G2 if grade == 2 else OFFICIAL
    expected_first = 'g2-final-2024-second-attempt' if grade == 2 else 'final'
    items = bank.get('items', {})
    for source in items:
        if source not in SOURCES:
            err(f'bank: unknown source {source}')
    ids = set()
    for source, entries in items.items():
        for e in entries:
            where = f'bank/{e.get("id")}'
            if e.get('id') in ids:
                err(f'{where}: duplicate id')
            ids.add(e.get('id'))
            nonempty_str(e.get('text'), where + '.text')
            if not isinstance(e.get('unit'), int) or not 0 <= e['unit'] <= 8:
                err(f'{where}: bad unit')
            if source in ('textbook', 'grammar', 'vocabulary', 'spelling', 'punctuation', 'story'):
                nonempty_str(e.get('answer'), where + '.answer')
            if source == 'vocabulary':
                nonempty_str(e.get('word'), where + '.word')
                if '....' not in e.get('text', ''):
                    err(f'{where}: vocabulary item without a blank')
            if source == 'spelling' and '....' not in e.get('text', ''):
                err(f'{where}: spelling item without a blank')
            if source == 'punctuation':
                text, answer = e.get('text', ''), e.get('answer', '')
                if text != text.lower():
                    err(f'{where}: punctuation text must be lower case')
                if re.sub(r'[^a-z]', '', answer.lower()) != re.sub(r'[^a-z]', '', text):
                    err(f'{where}: punctuation answer changes the words')
    for p in bank.get('passages', []):
        where = f'passage/{p.get("id")}'
        str_list(p.get('paragraphs'), where + '.paragraphs', allow_empty=False)
        if len(p.get('questions', [])) < 6:
            err(f'{where}: needs at least 6 questions')
        for q in p.get('questions', []):
            nonempty_str(q.get('answer'), f'{where}/{q.get("id")}.answer')

    templates = bank.get('templates', [])
    if not templates or templates[0].get('id') != expected_first:
        err(f'bank: first template must be {expected_first!r}')
    for t in templates:
        where = f'template/{t.get("id")}'
        paper = t.get('paper', {})
        if paper.get('templateId') != t.get('id'):
            err(f'{where}: paper.templateId mismatch')
        qs = paper.get('questions', [])
        if len(qs) != len(official):
            err(f'{where}: expected {len(official)} questions')
            continue
        total = sum(q.get('degree', 0) for q in qs)
        if total != 70:
            err(f'{where}: total is {total}, expected 70')
        for qi, (q, (parts, degree)) in enumerate(zip(qs, official), start=1):
            if q.get('degree') != degree:
                err(f'{where} Q{qi}: degree {q.get("degree")}')
            if len(q.get('parts', [])) != len(parts):
                err(f'{where} Q{qi}: expected {len(parts)} parts')
                continue
            if len(parts) > 1 and sum(p.get('degree', 0) for p in q['parts']) != degree:
                err(f'{where} Q{qi}: part degrees do not add up')
            for part, (source, count, choose) in zip(q['parts'], parts):
                if part.get('source') != source:
                    err(f'{where} Q{qi}: source {part.get("source")} != {source}')
                if len(part.get('items', [])) != count:
                    err(f'{where} Q{qi}: {len(part.get("items", []))} items, expected {count}')
                if part.get('chooseCount', 0) != choose:
                    err(f'{where} Q{qi}: chooseCount {part.get("chooseCount")} != {choose}')
                if source == 'vocabulary' and len(part.get('wordBox', [])) != count:
                    err(f'{where} Q{qi}: word box size')

        # Can the bank refill this template for its units and for each term?
        scopes = [paper.get('units') or list(range(1, 9))]
        if not paper.get('units') or grade == 2:
            scopes += [[1, 2, 3, 4], [5, 6, 7, 8]]
        for units in scopes:
            for (parts, _), q in zip(official, qs):
                for source, count, _ in parts:
                    if source == 'passage':
                        n = sum(1 for p in bank.get('passages', []) if all(u in units for u in p.get('units', [])))
                        if n < 2:
                            err(f'{where}: fewer than 2 passages for units {units}')
                        continue
                    pool = [e for e in items.get(source, []) if e['unit'] == 0 or e['unit'] in units]
                    if source == 'vocabulary':
                        pool = list({e['word'].lower(): e for e in pool}.values())
                    minimum = count if grade == 2 else count * 2
                    if len(pool) < minimum:
                        err(f'{where}: only {len(pool)} {source} items for units {units} (need {minimum})')


def check_plans(plans, lesson_ids):
    daily = plans.get('daily', [])
    planned = {p.get('lessonId') for p in daily}
    missing = lesson_ids - planned
    if missing:
        err(f'plans: no daily plan for {sorted(missing)}')
    extra = planned - lesson_ids
    if extra:
        err(f'plans: plans for unknown lessons {sorted(extra)}')
    for p in daily:
        where = f'plan/{p.get("lessonId")}'
        for text in text_values(p):
            if re.search(r'[\u0600-\u06ff]', text):
                err(f'{where}: plan content must be English only')
                break
        nonempty_str(p.get('title'), where + '.title')
        if not p.get('steps'):
            err(f'{where}: no steps')
        total = sum(s.get('minutes', 0) for s in p.get('steps', []))
        if total != 45:
            err(f'{where}: steps add up to {total} minutes, expected 45')
        str_list(p.get('objectives'), where + '.objectives', allow_empty=False)
    check_annual(plans.get('annual'), lesson_ids)


def text_values(value):
    if isinstance(value, str):
        yield value
    elif isinstance(value, list):
        for item in value:
            yield from text_values(item)
    elif isinstance(value, dict):
        for item in value.values():
            yield from text_values(item)


def check_annual(annual, lesson_ids):
    """Check unit-by-unit annual pacing: each library lesson appears once,
    each row states its periods, and the teacher can fill the week column."""
    if not isinstance(annual, dict):
        err('plans: annual plan should be an object')
        return
    periods_per_week = annual.get('periodsPerWeek')
    if not isinstance(periods_per_week, int) or not 1 <= periods_per_week <= 12:
        err(f'plans: annual periodsPerWeek should be 1..12, got {periods_per_week!r}')
    nonempty_str(annual.get('source'), 'plan/annual.source')
    str_list(annual.get('notes'), 'plan/annual.notes', allow_empty=False)
    terms = annual.get('terms')
    if not isinstance(terms, list) or [t.get('term') for t in terms] != [1, 2]:
        err('plans: annual plan should list terms 1 and 2 in order')
        return
    scheduled = []
    numbers = []
    for term in terms:
        units = term.get('units')
        if not isinstance(units, list) or not units:
            err(f'plan/annual/term{term.get("term")}: no units')
            continue
        for unit in units:
            where = f'plan/annual/{unit.get("id")}'
            if any(re.search(r'[\u0600-\u06ff]', text) for text in text_values(unit)):
                err(f'{where}: plan content must be English only')
            if unit.get('term') != term.get('term'):
                err(f'{where}: unit term does not match its term section')
            nonempty_str(unit.get('title'), where + '.title')
            if not isinstance(unit.get('number'), int) or unit['number'] < 1:
                err(f'{where}: bad unit number')
            else:
                numbers.append(unit['number'])
            for unit_key in ('sbPages', 'abPages'):
                nonempty_str(unit.get(unit_key), f'{where}.{unit_key}')
            lessons = unit.get('lessons')
            if not isinstance(lessons, list) or not lessons:
                err(f'{where}: no lessons')
                continue
            for row in lessons:
                row_where = f'{where}/{row.get("label") or row.get("lessonId")}'
                nonempty_str(row.get('title'), row_where + '.title')
                nonempty_str(row.get('label'), row_where + '.label')
                nonempty_str(row.get('language'), row_where + '.language')
                if row.get('topicArea') not in ('vocabulary', 'grammar', 'pronunciation',
                                                'skills', 'revision'):
                    err(f'{row_where}: bad topicArea {row.get("topicArea")!r}')
                periods = row.get('periods')
                if not isinstance(periods, int) or not 1 <= periods <= 4:
                    err(f'{row_where}: periods should be 1..4, got {periods!r}')
                if row.get('week') != '':
                    err(f'{row_where}: the week column starts empty for the teacher')
                scheduled.append(row.get('lessonId'))
    if sorted(numbers) != sorted(set(numbers)):
        err('plans: a unit appears twice in the annual plan')
    if sorted(scheduled) != sorted(lesson_ids):
        missing = sorted(set(lesson_ids) - set(scheduled))
        extra = sorted(set(scheduled) - set(lesson_ids))
        if missing:
            err(f'plans: annual plan is missing {missing}')
        if extra:
            err(f'plans: annual plan lists unknown lessons {extra}')
        if not missing and not extra:
            err('plans: a lesson appears twice in the annual plan')
    weeks = {}
    for term in terms:
        total = 0
        for unit in term.get('units', []):
            for row in unit.get('lessons', []):
                total += row.get('periods', 0)
        weeks[term.get('term')] = total
    lessons = sum(len(u.get('lessons', [])) for t in terms for u in t.get('units', []))
    periods = sum(r.get('periods', 0) for t in terms
                  for u in t.get('units', []) for r in u.get('lessons', []))
    if periods_per_week and lessons and not periods:
        err('plans: annual plan states no periods at all')
    # The sheet counts a week per `periodsPerWeek` periods: every term must be
    # long enough for the counted week numbers to be meaningful.
    for term_number, term_periods in weeks.items():
        if periods_per_week and term_periods and term_periods < periods_per_week:
            err(f'plan/annual/term{term_number}: fewer periods than one teaching week')


def check_grade2_scope(curriculum, bank):
    """Keep the 2nd-grade focused view tied to the sample-paper teaching units."""
    expected = [1, 2, 3, 5, 6, 7]
    teaching_units = [u.get('number') for u in curriculum.get('units', []) if not u.get('isReview')]
    if teaching_units != expected:
        err(f'grade2 scope: teaching units {teaching_units} != {expected}')
    templates = bank.get('templates', [])
    paper_units = templates[0].get('paper', {}).get('units', []) if templates else []
    if paper_units != expected:
        err(f'grade2 scope: sample paper units {paper_units} != {expected}')
    for source, entries in bank.get('items', {}).items():
        for item in entries:
            unit = item.get('unit')
            if unit != 0 and unit not in expected:
                err(f'grade2 scope: {source}/{item.get("id")} references unit {unit}')
    for passage in bank.get('passages', []):
        if not set(passage.get('units', [])) <= set(expected):
            err(f'grade2 scope: passage/{passage.get("id")} is outside the sample-paper focus')


def main():
    cur = load('curriculum.json')
    lesson_ids = check_curriculum(cur)
    check_glossary(load('glossary.json'))
    check_grammar(load('grammar.json'))
    check_bank(load('exam_bank.json'), lesson_ids)
    check_plans(load('plans.json'), lesson_ids)

    cur_g2 = load('curriculum_g2.json')
    lesson_ids_g2 = check_curriculum(cur_g2)
    check_glossary(load('glossary_g2.json'))
    check_grammar(load('grammar_g2.json'))
    bank_g2 = load('exam_bank_g2.json')
    check_bank(bank_g2, lesson_ids_g2, grade=2)
    check_grade2_scope(cur_g2, bank_g2)
    check_plans(load('plans_g2.json'), lesson_ids_g2)
    if errors:
        print(f'{len(errors)} problem(s):')
        for e in errors:
            print('  -', e)
        sys.exit(1)
    print(f'Content OK — {len(lesson_ids)} first-grade and {len(lesson_ids_g2)} second-grade lesson entries.')


if __name__ == '__main__':
    main()
