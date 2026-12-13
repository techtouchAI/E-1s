#!/usr/bin/env python3
"""Builds the JSON assets in ``assets/content`` from the hand-authored
modules in ``tools/content``. Deterministic: running it twice gives
byte-identical files (CI checks ``git diff --exit-code assets/``).

    python3 tools/build_content.py          # write the assets
    python3 tools/build_content.py --check  # fail if the assets are stale
"""

import copy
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
import grade2 as grade2_source  # noqa: E402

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


# This is the exam-only scope identified by the supplied syllabus image.
# The rest of each lesson remains intact for study and teacher resources.
REQUIRED_PASSAGES = {
    1: {
        'title': 'A letter from Australia', 'lessons': (8,),
        'sections': ('Read the letter and answer the questions.',),
        'questions': [
            ('Where does Karen come from?', 'From Australia.'),
            ('Who is Jane?', "She is Karen's friend."),
            ('What does Karen like to eat?', 'Fish.'),
            ('What does she do in her spare time?', 'Collecting photographs of countries.'),
            ('How many questions does Karen ask?', 'Six.'),
            ('How long did Karen stay with Jane?', 'For two weeks.'),
        ],
    },
    2: {
        'title': 'Different schools', 'lessons': (6,),
        'sections': ('Read and answer the question.',),
        'questions': [
            ('What season is it?', 'Winter.'),
            ('Who is Simon playing with?', 'Nobody; he is playing alone.'),
            ('Who speaks first?', 'Yassir.'),
            ('Who is on holiday?', 'Simon.'),
            ('What are the three parts of the school year in England called?', 'Terms.'),
            ('How many half-term holidays does Simon have in a year?', 'Three.'),
            ("How many weeks' holiday does Simon have every year?", 'Thirteen.'),
        ],
    },
    3: {
        'title': 'Helping Gran', 'lessons': (6,),
        'sections': ('Listen, read and answer the question.',),
        'questions': [
            ("Why does Gran need Noor's help?", "Because she doesn't know how to use a computer."),
            ('Was Noor a good helper? Why?', 'Yes. She was patient and helped Gran make the video call.'),
            ('Does Noor like helping her grandmother? How do you know?', 'No. She becomes angry and impatient, although she still helps Gran with the call.'),
            ("How does Gran feel about making a video call?", 'She feels that it is difficult.'),
            ('Why does Noor feel embarrassed?', 'Because she saw Gran’s gold medal and realized that Gran was a strong, successful woman with a sharp mind.'),
            ('What did Noor find in the box?', 'A gold medal awarded to Gran for her contribution to mathematics.'),
        ],
    },
    5: {
        'title': 'Four countries', 'lessons': (5, 6),
        'sections': ('INDIA', 'OMAN', 'JAPAN', 'FRANCE'),
        'questions': [
            ('Which country is bigger – Oman or Japan?', 'Japan.'),
            ('Which country has a larger population – India or France?', 'India.'),
            ('Which country is the biggest?', 'India.'),
            ('What do farmers in India grow?', 'Rice, tea, cotton and many other things.'),
            ('What can visitors do in Oman?', 'Buy jewellery, visit old forts, swim, sail and climb.'),
            ('What does Japan make?', 'Cars, computers and things for the home.'),
            ('What is France famous for?', 'Its shops and restaurants.'),
            ('Which country do some people say is the most beautiful in Europe?', 'France.'),
        ],
    },
    6: {
        'title': 'A Japanese pen friend', 'lessons': (1,),
        'sections': ('Read the letter and answer the questions in your Activity Book.',),
        'questions': [
            ('How old is Yuki?', 'Thirteen (13).'),
            ("What is Yuki's nationality?", 'Japanese.'),
            ('Where does Yuki live?', 'Soma.'),
            ("What are Yuki's favourite pastimes?", 'Fishing and collecting stamps.'),
            ("What is the size of Japan?", 'It is not very big.'),
            ('How is the weather in Japan?', 'Rainy in summer and snowy in winter.'),
            ('What things make Japan beautiful?', 'The mountains, rivers and lakes; it is very green.'),
            ('What can visitors do in Japan?', 'Visit Disneyland, learn judo, visit lovely gardens or see a traditional Japanese play.'),
        ],
    },
    7: {
        'title': 'Going fishing', 'lessons': (4,),
        'sections': ('Listen and read. Then answer the questions in your Activity Book.',),
        'dialogue': True,
        'questions': [
            ('Do Ahmed and Khalid want to buy a boat?', 'No. They want to hire one.'),
            ('Mazin says fishing is dangerous. What does he say can happen?', 'The boat can sink, they can get lost, and the motor can stop.'),
            ('What does Mazin say the boys need?', 'Life jackets, oars and a compass.'),
            ('How much do they pay Mazin?', 'Nothing. He gives them everything free.'),
            ('What will the boys do if they get lost?', 'They will use a compass.'),
            ('What will the boys do if the motor stops?', 'They will row.'),
        ],
    },
}

REQUIRED_WRITING = {
    1: {
        'match': 'letter to karen',
        'prompt': 'Write the letter to Karen.',
    },
    2: {
        'match': 'write to an english friend about eid al-fitr',
        'prompt': 'Write to an English friend about Eid al-Fitr. Write two paragraphs. Paragraph 1: Explain Eid al-Fitr. Paragraph 2: Write about the last Eid (what did you and your family do?). Make a plan: write notes of your ideas, number them in the best order, then look back at Writing tip 1 on page 5.',
    },
    3: {
        'match': 'write your own story.',
        'prompt': 'Write your own story. With a partner, write a short story about a boy or girl who tells lies. Begin: “Once upon a time …” What has he or she done, seen or heard? Is it true? Do people believe the boy or girl? What happens at the end? How does the boy or girl feel?',
    },
    5: {
        'match': 'write about a country that you would like to visit',
        'prompt': 'Write about a country that you would like to visit. First, make notes. Paragraph 1: Write what you know about the country: where it is, how big it is, how many people live there, what they grow there and what they make. Paragraph 2: Write why you would like to visit this country and the places you would like to see.',
    },
    6: {
        'match': 'imagine yuki is your penfriend',
        'prompt': 'Imagine Yuki is your penfriend. Write a reply to his letter. Follow the plan of Yuki’s letter; make notes about what you will tell him in each paragraph; write a draft; check and correct spelling, punctuation and grammar; read it to a partner and improve it; then write the final copy in your best handwriting. Remember to add your address and the date.',
    },
    7: {
        'match': 'write a paragraph about one of the pictures above',
        'prompt': 'Write a paragraph about one of the pictures above (road safety).',
    },
}


def _lesson_sections(unit_number, lesson_numbers):
    module = next(m for m in UNITS if m.UNIT['number'] == unit_number)
    selected = set(lesson_numbers)
    return [
        section
        for lesson in module.UNIT['lessons']
        if lesson['number'] in selected
        for section in lesson['sections']
    ]


def _required_passages():
    passages = []
    for unit_number, spec in REQUIRED_PASSAGES.items():
        sections = _lesson_sections(unit_number, spec['lessons'])
        selected = [section for section in sections if section['title'] in spec['sections']]
        if len(selected) != len(spec['sections']):
            raise ValueError(f'Incomplete required passage source for unit {unit_number}')
        paragraphs = []
        for section in selected:
            paragraphs.extend(
                [section['body'], *section['items']]
                if spec.get('dialogue')
                else [section['body']]
            )
        # Use a new namespace so old saved papers cannot map deleted generic
        # passage IDs to the curated syllabus content.
        pid = f'req-pa{unit_number}-01'
        passages.append({
            'id': pid,
            'title': spec['title'],
            'units': [unit_number],
            'paragraphs': [paragraph for paragraph in paragraphs if paragraph.strip()],
            'questions': [
                {'id': f'{pid}-q{index}', 'unit': unit_number, 'text': question, 'answer': answer}
                for index, (question, answer) in enumerate(spec['questions'], start=1)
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
        writing_spec = REQUIRED_WRITING.get(n)
        focused_topic = writing_spec['match'] if writing_spec else ''
        if writing_spec and not any(
            focused_topic in (w if isinstance(w, str) else w[0]).lower()
            for w in writing_items
        ):
            writing_items.append((writing_spec['prompt'], ''))
        for w in writing_items:
            prompt, model = (w, '') if isinstance(w, str) else w
            tag = 'examRequired' if focused_topic and focused_topic in prompt.lower() else ''
            add('writing', n, prompt, model, tag)

    passages = _required_passages()
    templates = copy.deepcopy(TEMPLATES)
    first_passage = passages[0]
    first_questions = first_passage['questions']
    for template in templates:
        question = template['paper']['questions'][0]
        question['heading'] = 'Required textbook passage'
        part = question['parts'][0]
        part['passageId'] = first_passage['id']
        part['passageTitle'] = first_passage['title']
        part['passage'] = first_passage['paragraphs']
        part['items'] = [
            {
                'text': item['text'],
                'answer': item['answer'],
                'bankId': item['id'],
            }
            for item in first_questions[:len(part['items'])]
        ]

    return {
        'version': 1,
        'templates': templates,
        'passages': passages,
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
        **grade2_source.build_all(),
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
