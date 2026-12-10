#!/usr/bin/env python3
"""Unit tests for the generated content that the app screens rely on.

Run with ``python3 -m unittest discover -s tools -p 'test_content.py' -v``.
Complements ``verify_content.py`` (shapes and exam templates) with checks of
what the screens added after the Arabic-1s comparison need:

* every unit has review questions (unit screen) and textbook solutions
  («حلول الكتاب (دليل المدرس)»);
* each term has grammar summaries for the home strip;
* the student summary can print every question pattern for every term;
* no Arabic-language (subject) material is left in the app or the assets.
"""

import json
import os
import re
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CONTENT = os.path.join(ROOT, 'assets', 'content')

REVIEW_SOURCES = ('textbook', 'grammar', 'vocabulary', 'story')
PRINT_SOURCES = ('textbook', 'grammar', 'vocabulary', 'spelling', 'punctuation', 'story', 'writing')


def load(name):
    with open(os.path.join(CONTENT, name), encoding='utf-8') as f:
        return json.load(f)


class ContentTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.curriculum = load('curriculum.json')
        cls.bank = load('exam_bank.json')
        cls.grammar = load('grammar.json')['topics']
        cls.glossary = load('glossary.json')['terms']
        cls.units = {u['number']: u for u in cls.curriculum['units']}

    def items(self, source, unit=None):
        return [i for i in self.bank['items'].get(source, []) if unit is None or i['unit'] == unit]

    def test_terms_split_units(self):
        terms = {n: u['term'] for n, u in self.units.items()}
        self.assertEqual([n for n, t in sorted(terms.items()) if t == 1], [1, 2, 3, 4])
        self.assertEqual([n for n, t in sorted(terms.items()) if t == 2], [5, 6, 7, 8])

    def test_every_unit_has_review_questions(self):
        for n in self.units:
            count = sum(len(self.items(s, n)) for s in REVIEW_SOURCES)
            self.assertGreaterEqual(count, 5, f'unit {n} has {count} review questions')

    def test_every_unit_has_textbook_solutions(self):
        for n, unit in self.units.items():
            answered = [s for l in unit['lessons'] for s in l['sections'] if s.get('answers')]
            self.assertTrue(answered, f'unit {n} has no answered exercises')
            for s in answered:
                self.assertTrue(all(isinstance(a, str) and a.strip() for a in s['answers']), s['title'])

    def test_each_term_has_grammar_summaries(self):
        for term, numbers in ((1, range(1, 5)), (2, range(5, 9))):
            topics = [g for g in self.grammar if g['unit'] in numbers]
            self.assertGreaterEqual(len(topics), 3, f'term {term}')
            for g in topics:
                self.assertTrue(g['arabicTitle'].strip(), g['id'])
                self.assertTrue(g['rules'] or g['examples'], g['id'])

    def test_student_summary_covers_every_pattern_per_term(self):
        for numbers in (range(1, 5), range(5, 9)):
            for source in PRINT_SOURCES:
                # Unit 0 items (e.g. spelling) belong to every unit.
                found = [i for i in self.items(source) if i['unit'] in numbers or i['unit'] == 0]
                self.assertTrue(found, f'{source} has no items for units {list(numbers)}')
        passage_units = {u for p in self.bank['passages'] for u in p['units']}
        self.assertTrue(passage_units & set(range(1, 5)))
        self.assertTrue(passage_units & set(range(5, 9)))

    def test_bank_items_have_answers_except_writing(self):
        for source, items in self.bank['items'].items():
            for item in items:
                self.assertTrue(item['text'].strip(), item['id'])
                if source != 'writing':
                    self.assertTrue(item.get('answer', '').strip(), item['id'])

    def test_exam_passages_match_the_supplied_syllabus_image(self):
        expected = [
            (1, 'A letter from Australia'),
            (2, 'Different schools'),
            (3, 'Helping Gran'),
            (5, 'Four countries'),
            (6, 'A Japanese pen friend'),
            (7, 'Going fishing'),
        ]
        actual = [(p['units'][0], p['title']) for p in self.bank['passages']]
        self.assertEqual(actual, expected)
        by_unit = {p['units'][0]: p for p in self.bank['passages']}
        for passage in self.bank['passages']:
            self.assertGreaterEqual(len(passage['questions']), 6, passage['title'])
            self.assertTrue(all(line.strip() for line in passage['paragraphs']), passage['title'])

        required_questions = {
            2: {
                'What season is it?',
                'Who is Simon playing with?',
                'Who speaks first?',
                "How many weeks' holiday does Simon have every year?",
            },
            3: {
                'Does Noor like helping her grandmother? How do you know?',
                "How does Gran feel about making a video call?",
                'Why does Noor feel embarrassed?',
            },
            6: {
                "What is Yuki's nationality?",
                "What is the size of Japan?",
                'How is the weather in Japan?',
                'What can visitors do in Japan?',
            },
            7: {
                'Mazin says fishing is dangerous. What does he say can happen?',
            },
        }
        for unit, questions in required_questions.items():
            actual_questions = {q['text'] for q in by_unit[unit]['questions']}
            self.assertTrue(questions <= actual_questions, f'unit {unit}: {questions - actual_questions}')

        gran_questions = {q['text']: q['answer'] for q in by_unit[3]['questions']}
        self.assertTrue(gran_questions['Does Noor like helping her grandmother? How do you know?'].startswith('No.'))
        self.assertIn('gold medal', gran_questions['Why does Noor feel embarrassed?'].lower())

        for template in self.bank['templates']:
            question = template['paper']['questions'][0]
            part = question['parts'][0]
            self.assertEqual(question['heading'], 'Required textbook passage')
            self.assertEqual(part['passageTitle'], expected[0][1])
            self.assertNotIn('Adam', ' '.join(part['passage']))
            self.assertEqual(len(part['items']), 6)

        countries = ' '.join(by_unit[5]['paragraphs']).lower()
        for country in ('india', 'oman', 'japan', 'france'):
            self.assertIn(country, countries)

    def test_only_syllabus_paragraph_topics_are_exam_eligible(self):
        required = {
            1: 'letter to karen',
            2: 'write to an english friend about eid al-fitr',
            3: 'write your own story.',
            5: 'write about a country that you would like to visit',
            6: 'imagine yuki is your penfriend',
            7: 'write a paragraph about one of the pictures above',
        }
        eligible = [i for i in self.items('writing') if i.get('tag') == 'examRequired']
        self.assertEqual(len(eligible), len(required))
        self.assertEqual({i['unit'] for i in eligible}, set(required))
        for unit, phrase in required.items():
            item = next(i for i in eligible if i['unit'] == unit)
            self.assertIn(phrase, item['text'].lower())

        prompts = {item['unit']: item['text'].lower() for item in eligible}
        for phrase in ('two paragraphs', 'last eid', 'number them in the best order'):
            self.assertIn(phrase, prompts[2])
        for phrase in ('with a partner', 'tells lies', 'once upon a time'):
            self.assertIn(phrase, prompts[3])
        for phrase in ('paragraph 1', 'how many people live', 'what they grow', 'what they make', 'paragraph 2'):
            self.assertIn(phrase, prompts[5])
        for phrase in ('read it to a partner', 'final copy', 'your address', 'the date'):
            self.assertIn(phrase, prompts[6])

    def test_story_bank_contains_only_required_story_units_and_handout_questions(self):
        stories = self.items('story')
        self.assertEqual({item['unit'] for item in stories}, {1, 2, 3, 5, 6, 7})
        self.assertTrue(all(item.get('tag') for item in stories))
        by_unit = {
            unit: {item['text'] for item in stories if item['unit'] == unit}
            for unit in {1, 2, 3, 5, 6, 7}
        }
        required = {
            1: {'What is the story about?', 'Where is the story set?', 'When did the story happen?'},
            2: {'What is the story about?', 'Why did Yassir not answer Halla when she asked if he was frightened?'},
            3: {'Do you think the girls should look outside the tent? Why?', 'What made the scratching noise?'},
            5: {'What does Carrie do when she sees a spider? Why?', 'How does Carrie answer her dad?'},
            6: {'John Harper was sailing his boat. (True / False)', 'What happened to them?'},
            7: {'How did the wind and waves change?', 'What type of helicopter rescued the boys?'},
        }
        for unit, questions in required.items():
            self.assertTrue(questions <= by_unit[unit], f'unit {unit}: {questions - by_unit[unit]}')

    def test_templates_follow_the_official_marks(self):
        for template in self.bank['templates']:
            degrees = [q['degree'] for q in template['paper']['questions']]
            self.assertEqual(sum(degrees), 70, template['id'])
            self.assertEqual(len(degrees), 7, template['id'])

    def test_no_arabic_subject_material(self):
        # Terms that only belong to the Arabic-language subject of Arabic-1s.
        banned = re.compile('إعراب|تقويم اللسان|النحو العربي|مادة اللغة العربية|قواعد اللغة العربية')
        roots = [os.path.join(ROOT, 'lib'), CONTENT]
        hits = []
        for root in roots:
            for dirpath, _, files in os.walk(root):
                for name in files:
                    if not name.endswith(('.dart', '.json')):
                        continue
                    path = os.path.join(dirpath, name)
                    with open(path, encoding='utf-8') as f:
                        for no, line in enumerate(f, 1):
                            if banned.search(line):
                                hits.append(f'{os.path.relpath(path, ROOT)}:{no}')
        self.assertEqual(hits, [], 'Arabic-subject material found')

    def test_glossary_entries_are_translated(self):
        self.assertGreater(len(self.glossary), 500)
        for term in self.glossary:
            self.assertRegex(term['arabic'], '[\u0600-\u06FF]', term['word'])
            self.assertIn(term['unit'], self.units, term['word'])


if __name__ == '__main__':
    unittest.main()
