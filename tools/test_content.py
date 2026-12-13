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


class Grade2ContentTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.curriculum = load('curriculum_g2.json')
        cls.bank = load('exam_bank_g2.json')
        cls.grammar = load('grammar_g2.json')['topics']
        cls.glossary = load('glossary_g2.json')['terms']
        cls.plans = load('plans_g2.json')
        cls.units = {unit['number']: unit for unit in cls.curriculum['units']}

    def test_curriculum_matches_the_second_grade_book_map(self):
        expected = [
            ('A school magazine', '4–16', '4–21', 8),
            ('Healthy lifestyle', '17–27', '22–39', 8),
            ('Sports', '28–42', '40–57', 8),
            ('Review', '43–46', '58–61', 4),
            ('Getting and sending information', '47–59', '66–83', 8),
            ('Jobs', '60–70', '84–101', 8),
            ('The world around us', '71–85', '102–119', 8),
            ('Review', '86–89', '120–123', 4),
        ]
        self.assertEqual(len(self.units), 8)
        for number, (title, sb, ab, lesson_count) in enumerate(expected, start=1):
            unit = self.units[number]
            self.assertEqual((unit['title'], unit['sbPages'], unit['abPages']), (title, sb, ab))
            lessons = [entry for entry in unit['lessons'] if entry['kind'] == 'lesson']
            self.assertEqual(len(lessons), lesson_count, f'unit {number}')
            self.assertEqual([entry['number'] for entry in lessons], list(range(1, lesson_count + 1)))
            self.assertTrue(all(entry['sections'] for entry in unit['lessons']), f'unit {number}')
        self.assertEqual(sum(len(unit['lessons']) for unit in self.units.values()), 80)
        extra_sb_pages = {
            1: '99', 3: '99', 5: '108', 6: '108', 7: '109',
        }
        extra_ab_pages = {
            1: '62', 2: '63', 3: '64', 4: '65',
            5: '124', 6: '125', 7: '126', 8: '127',
        }
        for number, unit in self.units.items():
            extra = next(lesson for lesson in unit['lessons'] if lesson['kind'] == 'extra')
            self.assertEqual(extra['sb'], extra_sb_pages.get(number, ''), f'unit {number} SB extras')
            self.assertEqual(extra['ab'], extra_ab_pages[number], f'unit {number} AB extras')
            self.assertEqual('كتاب الطالب' in extra['summary'], bool(extra_sb_pages.get(number)),
                             f'unit {number} extra source summary')
        self.assertIn('Teacher\'s Guide not supplied', self.curriculum['edition'])

    def test_visual_page_audit_maps_printed_pages_and_transcript_columns(self):
        unit1_lesson1 = next(lesson for lesson in self.units[1]['lessons']
                             if lesson['kind'] == 'lesson' and lesson['number'] == 1)
        sb_notice = next(section for section in unit1_lesson1['sections']
                         if section.get('sourceBook') == 'SB' and section.get('sourcePages') == [4])
        ab_exercises = next(section for section in unit1_lesson1['sections']
                           if section.get('sourceBook') == 'AB' and section.get('sourcePages') == [4, 5])
        self.assertIn('Choose any of these sections:', sb_notice['body'])
        self.assertIn('f descriptions of events, for example, football matches', sb_notice['body'])
        self.assertIn("Rafel scored just before half-time.", ab_exercises['body'])
        self.assertIn('g The (children) ______ toys are all over the floor.', ab_exercises['body'])
        self.assertLess(ab_exercises['body'].index('a My (friend)'),
                        ab_exercises['body'].index('family is visiting us.'))

        unit5_extra = next(lesson for lesson in self.units[5]['lessons'] if lesson['kind'] == 'extra')
        grammar117 = next(section for section in unit5_extra['sections']
                          if section.get('sourceBook') == 'SB'
                          and 117 in section.get('sourcePages', []))
        self.assertIn('[SB ص 117]\nGrammar and functions reference\nThe present passive with can',
                      grammar117['body'])
        self.assertNotIn('077', grammar117['body'])

        unit7 = self.units[7]
        lesson1 = next(lesson for lesson in unit7['lessons']
                       if lesson['kind'] == 'lesson' and lesson['number'] == 1)
        lesson2 = next(lesson for lesson in unit7['lessons']
                       if lesson['kind'] == 'lesson' and lesson['number'] == 2)
        ab1 = next(section for section in lesson1['sections']
                   if section.get('sourceBook') == 'AB' and section.get('sourcePages') == [102, 103])
        ab2 = next(section for section in lesson2['sections']
                   if section.get('sourceBook') == 'AB')
        self.assertEqual(lesson1['ab'], '102–103')
        self.assertEqual(lesson2['ab'], '104–105')
        self.assertIn('[AB ص 103]\nRead the newspaper report', ab1['body'])
        self.assertEqual(ab2['sourcePages'], [104, 105])
        self.assertIn('[AB ص 104]\nUnit\nLesson 2: How can we help?', ab2['body'])

        def transcript(unit_number, phrase):
            extra = next(lesson for lesson in self.units[unit_number]['lessons']
                         if lesson['kind'] == 'extra')
            section = next(section for section in extra['sections']
                           if section.get('sourceBook') == 'SB'
                           and 94 in section.get('sourcePages', [])
                           and section['kind'] == 'listening')
            self.assertIn(phrase, section['body'])
            return section['body']

        unit2 = transcript(2, 'Camping')
        unit3 = transcript(3, 'Ashby Sports Centre')
        self.assertNotIn('Ashby Sports Centre', unit2)
        self.assertNotIn('Camping', unit3)

    def test_glossary_and_grammar_are_grade_specific_and_translated(self):
        self.assertGreaterEqual(len(self.glossary), 300)
        lesson_numbers = {
            number: {lesson['number'] for lesson in unit['lessons'] if lesson['kind'] == 'lesson'}
            for number, unit in self.units.items()
        }
        for term in self.glossary:
            self.assertRegex(term['arabic'], '[\\u0600-\\u06FF]', term['word'])
            self.assertIn(term['unit'], self.units, term['word'])
            if term['lesson']:
                self.assertIn(term['lesson'], lesson_numbers[term['unit']], term['word'])
        self.assertEqual(len(self.grammar), 31)
        self.assertTrue(all(topic['id'].startswith('g2-') for topic in self.grammar))
        self.assertTrue(all(topic['unit'] in self.units for topic in self.grammar))
        self.assertTrue(all(topic['arabicTitle'] and (topic['rules'] or topic['examples']) for topic in self.grammar))
        topics = {topic['id']: topic for topic in self.grammar}
        self.assertTrue({
            'g2-u3-descriptions',
            'g2-u5-active-past',
            'g2-u6-good-at',
        } <= topics.keys())
        self.assertIn('We played well.', topics['g2-u3-descriptions']['examples'])
        self.assertIn('a lot of water', topics['g2-u2-quantifiers']['examples'])
        self.assertIn('I want some help.', topics['g2-u2-want-infinitive']['examples'])
        self.assertIn('I want to ask for help.', topics['g2-u2-want-infinitive']['examples'])
        self.assertEqual(topics['g2-u5-active-past']['table'][0],
                         ['Infinitive', 'Past simple', 'Past participle'])

    def test_daily_and_annual_plans_cover_every_grade_two_entry(self):
        ids = {lesson['id'] for unit in self.units.values() for lesson in unit['lessons']}
        daily = self.plans['daily']
        self.assertEqual({plan['lessonId'] for plan in daily}, ids)
        self.assertEqual(len(daily), 80)
        for plan in daily:
            self.assertEqual(sum(step['minutes'] for step in plan['steps']), 45, plan['lessonId'])
            self.assertTrue(plan['objectives'], plan['lessonId'])
        annual = self.plans['annual']
        self.assertIn('Proposed pacing', annual['source'])
        self.assertIn('periods are estimates', annual['source'])
        self.assertTrue(any('proposed estimates' in note for note in annual['notes']))
        annual_ids = {
            row['lessonId']
            for term in annual['terms']
            for unit in term['units']
            for row in unit['lessons']
        }
        self.assertEqual(annual_ids, ids)
        self.assertEqual(sum(len(unit['lessons']) for term in annual['terms'] for unit in term['units']), 80)

    def test_second_attempt_paper_follows_the_supplied_reference(self):
        self.assertEqual(len(self.bank['templates']), 1)
        template = self.bank['templates'][0]
        self.assertEqual(template['id'], 'g2-final-2024-second-attempt')
        self.assertNotIn(template['id'], {'final', 'midyear', 'second_role'})
        paper = template['paper']
        self.assertEqual(paper['templateId'], template['id'])
        self.assertEqual(paper['units'], [1, 2, 3, 5, 6, 7])
        self.assertEqual(paper['header']['gradeLine'], 'Second class')
        self.assertEqual(paper['header']['roleLine'], '2nd attempt')
        self.assertEqual(paper['header']['timeLine'], '1 : 30 H')
        self.assertEqual(paper['header']['examTitle'], 'Final Examination in English')
        questions = paper['questions']
        self.assertEqual(len(questions), 7)
        self.assertEqual([question['degree'] for question in questions], [10] * 7)
        self.assertEqual(sum(question['degree'] for question in questions), 70)
        self.assertEqual(
            [len(question['parts'][0]['items']) for question in questions],
            [6, 6, 7, 6, 6, 6, 2],
        )
        self.assertEqual(
            [question['parts'][0]['source'] for question in questions],
            ['passage', 'textbook', 'grammar', 'vocabulary', 'spelling', 'story', 'writing'],
        )
        self.assertEqual([questions[i]['parts'][0]['chooseCount'] for i in (0, 1, 2, 3, 5, 6)], [5, 5, 5, 5, 5, 1])
        self.assertEqual([part['degree'] for part in questions[4]['parts']], [5, 5])
        self.assertEqual(questions[4]['parts'][1]['source'], 'punctuation')
        self.assertEqual(questions[4]['parts'][1]['items'][0]['text'], 'did tariq go to england last december')
        self.assertEqual(
            questions[3]['parts'][0]['wordBox'],
            ['article', 'firefighter', 'grilled', 'lighthouses', 'library', 'upset'],
        )
        self.assertEqual(
            {item['text'] for item in questions[6]['parts'][0]['items']},
            {prompt for prompt, _ in (('Write a paragraph about your most embarrassing moment.', ''),
                                      ('Write a paragraph about your own career plan.', ''))},
        )

    def test_custom_focus_matches_sample_paper_teaching_units(self):
        focused_units = [1, 2, 3, 5, 6, 7]
        paper = self.bank['templates'][0]['paper']
        teaching_units = [number for number, unit in self.units.items() if not unit['isReview']]
        self.assertEqual(paper['units'], focused_units)
        self.assertEqual(teaching_units, focused_units)
        for source, entries in self.bank['items'].items():
            for item in entries:
                self.assertTrue(item['unit'] == 0 or item['unit'] in focused_units,
                                f"{source}/{item['id']} falls outside the sampled focus")
        self.assertEqual(len(self.bank['passages']), 4)
        self.assertTrue(all(set(passage['units']) <= set(focused_units)
                            for passage in self.bank['passages']))

    def test_all_grade_two_bank_entries_are_answered_and_scoped(self):
        allowed_units = set(self.units)
        ids = set()
        for source, entries in self.bank['items'].items():
            for item in entries:
                self.assertTrue(item['text'].strip(), item['id'])
                self.assertIn(item['unit'], allowed_units | {0}, item['id'])
                self.assertNotIn(item['id'], ids)
                ids.add(item['id'])
                if source != 'writing':
                    self.assertTrue(item.get('answer', '').strip(), item['id'])
        for passage in self.bank['passages']:
            self.assertTrue(passage['paragraphs'], passage['id'])
            self.assertTrue(set(passage['units']) <= allowed_units, passage['id'])
            self.assertGreaterEqual(len(passage['questions']), 6, passage['id'])
            for question in passage['questions']:
                self.assertTrue(question['answer'].strip(), question['id'])
                self.assertIn(question['unit'], passage['units'], question['id'])
        self.assertEqual({item['text'] for item in self.bank['items']['writing']}, {
            'Write a paragraph about your most embarrassing moment.',
            'Write a paragraph about your own career plan.',
        })


if __name__ == '__main__':
    unittest.main()
