#!/usr/bin/env python3
"""Builds the JSON assets in ``assets/content`` from the hand-authored
modules in ``tools/content``. Deterministic: running it twice gives
byte-identical files (CI checks ``git diff --exit-code assets/``).

    python3 tools/build_content.py          # write the assets
    python3 tools/build_content.py --check  # fail if the assets are stale
"""

import importlib
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT = os.path.join(ROOT, 'assets', 'content')
sys.path.insert(0, os.path.join(HERE, 'content'))

import plans as plan_source  # noqa: E402
from glossary import TERMS  # noqa: E402
from grammar import TOPICS  # noqa: E402
from spelling import PUNCTUATION as GENERAL_PUNCTUATION  # noqa: E402
from spelling import SPELLING  # noqa: E402
from templates import TEMPLATES  # noqa: E402

UNITS = [importlib.import_module(f'unit{n}') for n in range(1, 9)]

KIND_CODE = {'lesson': 'l', 'roundUp': 'ru', 'story': 'st', 'project': 'p', 'extra': 'x'}


def lesson_id(unit_number, lesson):
    code = KIND_CODE[lesson['kind']]
    suffix = lesson['number'] if lesson['kind'] in ('lesson', 'project') else ''
    return f'u{unit_number}{code}{suffix}'


def build_curriculum():
    units = []
    for module in UNITS:
        u = dict(module.UNIT)
        lessons = []
        for lesson in u['lessons']:
            entry = {k: v for k, v in lesson.items() if k != 'plan'}
            entry = {'id': lesson_id(u['number'], lesson), **entry}
            lessons.append(entry)
        u = {'id': f'u{u["number"]}', **u, 'lessons': lessons}
        units.append(u)
    return {
        'title': 'English for Iraq',
        'subtitle': '1st Intermediate — Student\'s Book & Activity Book',
        'edition': 'Student\'s Book / Activity Book 2021 · Teacher\'s Guide 2014',
        'units': units,
    }


# The exam-focused reading list follows the teacher's supplied syllabus image.
# Lesson content remains complete for study; only the generated exam passage pool
# is narrowed to these six prescribed Student's Book readings.
REQUIRED_PASSAGES = {
    1: {
        'title': 'A letter from Australia', 'lesson': 8,
        'section': 'Read the letter and answer the questions.',
        'extra_questions': [
            ('How long did Karen stay with Jane?', 'For two weeks.'),
        ],
    },
    2: {
        'title': 'Different schools', 'lesson': 6,
        'section': 'Read and answer the question.',
        'extra_questions': [
            ('How many weeks’ holiday do students have in summer?', 'Six weeks.'),
        ],
    },
    3: {
        'title': 'Helping Gran', 'lesson': 6,
        'section': 'Listen, read and answer the question.',
        'extra_questions': [
            ('What award did Gran receive?', 'A gold medal for her contribution to mathematics.'),
            ('Who helped Gran answer the video call?', 'Noor.'),
        ],
    },
    5: {
        'title': 'Four countries', 'lesson': 5,
        'sections': ('INDIA', 'OMAN'),
        'questions': [
            ('Which country is bigger – Oman or Japan?', 'Japan.'),
            ('Which country has a larger population – India or France?', 'India.'),
            ('Which country is the biggest?', 'India.'),
            ('What do farmers in India grow?', 'Rice, tea, cotton and many other things.'),
            ('What can visitors do in Oman?', 'Buy jewellery, visit old forts, swim, sail and climb.'),
            ('What is the most important part of India’s economy?', 'Agriculture.'),
        ],
    },
    6: {
        'title': 'A Japanese pen friend', 'lesson': 1,
        'section': 'Read the letter and answer the questions in your Activity Book.',
        'extra_questions': [],
    },
    7: {
        'title': 'Going fishing', 'lesson': 4,
        'section': 'Listen and read. Then answer the questions in your Activity Book.',
        'questions': [
            ('Do Ahmed and Khalid want to buy a boat?', 'No, they want to hire a boat.'),
            ('Where is Mazin’s shop?', 'Near the sea in Um Qasr.'),
            ('What does Mazin say the boys need?', 'Life jackets, a compass and a pair of oars.'),
            ('How much do the boys pay Mazin?', 'Nothing; he gives them everything free if they take him fishing.'),
            ('What will the boys do if they get lost?', 'They will use a compass.'),
            ('What will the boys do if the motor stops?', 'They will row.'),
        ],
    },
}

REQUIRED_WRITING = {
    # unit: a distinctive phrase from the prescribed paragraph topic.
    1: 'letter to karen',
    2: 'eid al-fitr',
    3: 'short story',
    5: 'country you would like to visit',
    6: 'letter to yuki',
    7: 'crossing the street',
}


def _lesson_sections(unit_number, lesson_number):
    module = next(m for m in UNITS if m.UNIT['number'] == unit_number)
    lesson = next(l for l in module.UNIT['lessons'] if l['number'] == lesson_number)
    return lesson['sections']


def _required_passages():
    passages = []
    for unit_number, spec in REQUIRED_PASSAGES.items():
        sections = _lesson_sections(unit_number, spec['lesson'])
        if 'sections' in spec:
            selected = [s for s in sections if s['title'] in spec['sections']]
            paragraphs = [s['body'] for s in selected if s['body'].strip()]
            questions = spec['questions']
        else:
            section = next(s for s in sections if s['title'] == spec['section'])
            if unit_number == 7:
                # The prescribed lesson is a dialogue rather than a prose block.
                paragraphs = [section['body'], *section['items']]
                questions = spec['questions']
            else:
                paragraphs = [section['body']]
                questions = list(zip(section['items'], section['answers']))
                questions.extend(spec['extra_questions'])
        # Use a fresh namespace so saved exams referring to the removed generic
        # passages cannot accidentally resolve to these new syllabus passages.
        pid = f'req-pa{unit_number}-01'
        passages.append({
            'id': pid,
            'title': spec['title'],
            'units': [unit_number],
            'paragraphs': paragraphs,
            'questions': [
                {'id': f'{pid}-q{index}', 'unit': unit_number, 'text': question, 'answer': answer}
                for index, (question, answer) in enumerate(questions, start=1)
            ],
        })
    return passages


def build_bank():
    items = {k: [] for k in ('textbook', 'grammar', 'vocabulary', 'spelling', 'punctuation', 'story', 'writing')}
    prefix = {'textbook': 't', 'grammar': 'g', 'vocabulary': 'v', 'spelling': 's',
              'punctuation': 'p', 'story': 'st', 'writing': 'w'}

    def add(source, unit, text, answer='', tag='', word=''):
        n = sum(1 for i in items[source] if i['unit'] == unit) + 1
        entry = {'id': f'{prefix[source]}{unit}-{n:02d}', 'unit': unit, 'text': text}
        if answer:
            entry['answer'] = answer
        if tag:
            entry['tag'] = tag
        if word:
            entry['word'] = word
        items[source].append(entry)

    for text, answer, tag, unit in SPELLING:
        add('spelling', unit, text, answer, tag)
    for text, answer in GENERAL_PUNCTUATION:
        add('punctuation', 0, text, answer)

    for module in UNITS:
        n = module.UNIT['number']
        b = module.BANK
        story_titles = [l['title'] for l in module.UNIT['lessons'] if l['kind'] == 'story']
        for q, a in b['textbook']:
            add('textbook', n, q, a)
        for q, a, tag in b['grammar']:
            add('grammar', n, q, a, tag)
        for sentence, word in b['vocabulary']:
            add('vocabulary', n, sentence, word, word=word)
        for q, a, tag in b['spelling']:
            add('spelling', n, q, a, tag)
        for q, a in b['punctuation']:
            add('punctuation', n, q, a)
        for q, a in b['story']:
            add('story', n, q, a, story_titles[0] if story_titles else '')

        writing_items = list(b['writing'])
        focused_topic = REQUIRED_WRITING.get(n, '')
        if focused_topic and not any(
            focused_topic in (w if isinstance(w, str) else w[0]).lower()
            for w in writing_items
        ):
            prompt = {
                3: 'Write a short story.',
                5: 'Write about a country you would like to visit.',
                7: 'Write a paragraph about crossing the street.',
            }[n]
            writing_items.append((prompt, ''))
        for w in writing_items:
            prompt, model = (w, '') if isinstance(w, str) else w
            tag = 'examRequired' if focused_topic and focused_topic in prompt.lower() else ''
            add('writing', n, prompt, model, tag)

    return {
        'version': 1,
        'templates': TEMPLATES,
        'passages': _required_passages(),
        'items': items,
    }


def _lesson_texts():
    """unit number -> [(lesson number or 0, lower-case text)] in book order."""
    out = {}
    for module in UNITS:
        u = module.UNIT
        rows = []
        for l in u['lessons']:
            parts = [l['title'], l['language'], ' '.join(l['vocabulary'])]
            for s in l['sections']:
                parts += [s['title'], s['body'], *s['items'], *s['answers']]
            number = l['number'] if l['kind'] == 'lesson' else 0
            rows.append((number, ' '.join(parts).lower()))
        out[u['number']] = rows
    return out


def _find_lesson(word, unit, texts):
    base = re.split(r'\s*\(', word)[0].split('/')[0].strip().lower()
    if not base:
        return 0
    pattern = re.compile(r'(?<![a-z])' + re.escape(base) + r'(?![a-z])')
    rows = texts.get(unit, [])
    for number, text in rows:
        if number and pattern.search(text):
            return number
    return 0


def build_glossary():
    texts = _lesson_texts()
    terms = []
    seen = {}
    for word, unit, lesson, pos, testable, arabic in TERMS:
        if lesson < 0:
            lesson = 0 if lesson == -99 else -lesson
        else:
            lesson = _find_lesson(word, unit, texts)
        key = (word.lower(), unit, lesson)
        if key in seen:
            if testable:
                seen[key].pop('testable', None)
            continue
        entry = {'word': word, 'arabic': arabic, 'unit': unit, 'lesson': lesson}
        seen[key] = entry
        if pos:
            entry['pos'] = pos
        if not testable:
            entry['testable'] = False
        terms.append(entry)
    terms.sort(key=lambda t: (t['word'].lower().lstrip("'"), t['unit'], t['lesson']))
    return {'terms': terms}


def build_grammar():
    return {'topics': TOPICS}


def build_plans(curriculum):
    return plan_source.build(curriculum, {m.UNIT['number']: m.UNIT for m in UNITS})


def dump(obj):
    return json.dumps(obj, ensure_ascii=False, indent=1, sort_keys=False) + '\n'


def main():
    check = '--check' in sys.argv
    curriculum = build_curriculum()
    outputs = {
        'curriculum.json': curriculum,
        'exam_bank.json': build_bank(),
        'glossary.json': build_glossary(),
        'grammar.json': build_grammar(),
        'plans.json': build_plans(curriculum),
    }
    os.makedirs(OUT, exist_ok=True)
    stale = []
    for name, obj in outputs.items():
        path = os.path.join(OUT, name)
        text = dump(obj)
        old = open(path, encoding='utf-8').read() if os.path.exists(path) else None
        if old != text:
            stale.append(name)
            if not check:
                with open(path, 'w', encoding='utf-8', newline='\n') as f:
                    f.write(text)
    if check and stale:
        print('Stale assets:', ', '.join(stale))
        sys.exit(1)
    print('Assets', 'checked' if check else 'written', '—', ', '.join(f'{k}' for k in outputs))


if __name__ == '__main__':
    main()
