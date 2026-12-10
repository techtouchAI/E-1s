"""Exam layouts copied from the official paper
``sources/exams/English_Final_Exam_2023_2024.docx`` (1st intermediate, final
exam 2023–2024, 1st role): question order, wording, item counts and marks.

The items below are the official paper's own questions; the generator
replaces every bank-driven part with fresh items from the selected units
while keeping the same number of items in each part.
"""

from dsl import BLANK as B


def _items(pairs):
    return [{'text': t, 'answer': a} for t, a in pairs]


OFFICIAL_QUESTIONS = [
    {
        'heading': 'Required textbook passage',
        'title': 'Read the following passage and answer (5) of the questions below:',
        'degree': 10,
        'parts': [{
            'source': 'passage',
            'instruction': '(Choose 5)',
            'chooseCount': 5,
            'passageTitle': 'Adam\'s lunch',
            'passage': [
                'Adam is a young man. He is twenty-five years old. He works in an office. Yesterday at lunch he',
                'wanted to go to the restaurant. He went and asked his friends if they had ordered something. Ali',
                'wanted a chicken sandwich, and Ahmed ordered big cheeseburgers with ketchup. When Adam',
                'arrived at the restaurant, he couldn\'t remember all the orders. So, he brought pizza for everyone.',
            ],
            'items': _items([
                ('Adam works in an ' + B, 'office'),
                ('Adam wanted to go to the restaurant. (True / False)', 'True'),
                ('Adam is (25 - 20) years old.', '25'),
                ('What did Ali want to eat?', 'He wanted a chicken sandwich.'),
                ('Ahmed ordered an ice-cream. (True / False)', 'False – he ordered big cheeseburgers with ketchup.'),
                ('Adam couldn\'t ' + B + ' the orders. (complete)', 'remember'),
            ]),
        }],
    },
    {
        'title': 'Answer the following questions : (Choose 5)',
        'degree': 10,
        'parts': [{
            'source': 'textbook',
            'chooseCount': 5,
            'items': _items([
                ('Which country has Granny not visited? (Brazil – India)', 'Brazil.'),
                ('What is the size of India?', 'It is about 3,287,000 square kilometres.'),
                ('Do Ahmed and Khalid want to buy a boat?', 'No, they don\'t. They want to hire a boat.'),
                ('How old is Yuki?', 'He is thirteen years old.'),
                ('What does Mazin say the boys need?', 'Life jackets, a compass and a pair of oars.'),
                ('Who is on holiday? (Yassir - Simon)', 'Simon.'),
            ]),
        }],
    },
    {
        'title': 'Grammar:',
        'degree': 10,
        'showDegree': False,
        'parts': [{
            'source': 'grammar',
            'instruction': 'Do as required: (Choose 10)',
            'chooseCount': 10,
            'items': _items([
                ('He has (give) his daughter a present. (Correct)', 'He has given his daughter a present.'),
                ('Have you (ever - never) been to England?', 'ever'),
                ('He will be ' + B + ' a car. (buy - buying)', 'buying'),
                ('I like ' + B + ' (cook - cooking)', 'cooking'),
                ('Reiko is the (smaller - smallest) person in the family.', 'smallest'),
                ('Ali often (drink) milk in the morning. (Correct)', 'Ali often drinks milk in the morning.'),
                ('Ahmed has gone to the park. (Negative)', 'Ahmed hasn\'t gone to the park.'),
                ('never – in – it – summer – snows. (re - order)', 'It never snows in summer.'),
                ('If I ' + B + ' hard, I will pass the exam. (study - studies)', 'study'),
                ('Richard go to Iraq in the holidays. (past simple tense)', 'Richard went to Iraq in the holidays.'),
                ('Nadia had some money, so she bought ' + B + ' a new phone. (herself – himself)', 'herself'),
            ]),
        }],
    },
    {
        'title': 'Vocabulary',
        'underlineTitle': True,
        'degree': 10,
        'showDegree': False,
        'parts': [{
            'source': 'vocabulary',
            'instruction': 'Complete the Following sentences with the suitable words:',
            'wordBox': ['sun', 'huge', 'carefully', 'February', 'matches'],
            'items': _items([
                ('Things you light a fire with ' + B, 'matches'),
                ('It gives us light and heat ' + B, 'sun'),
                (B + ' is the shortest month of the year.', 'February'),
                ('Gwen always does her homework ' + B, 'carefully'),
                ('Japan isn\'t a big country, but it has a ' + B + ' population.', 'huge'),
            ]),
        }],
    },
    {
        'title': 'Spelling and punctuation.',
        'degree': 10,
        'parts': [
            {
                'label': 'A',
                'source': 'spelling',
                'degree': 5,
                'items': _items([
                    ('Qatar, Qatari, Germany, ' + B, 'German'),
                    ('I have, I\'ve, I will, ' + B, 'I\'ll'),
                    ('hot X cold, start X ' + B, 'finish'),
                    ('tall, taller, fat, ' + B, 'fatter'),
                    ('go, went, try, ' + B, 'tried'),
                ]),
            },
            {
                'label': 'B',
                'source': 'punctuation',
                'degree': 5,
                'instruction': 'Re-write the following sentence using Capital letters and punctuation marks:',
                'itemStyle': 'plainBold',
                'items': _items([
                    ('are they from iraq\nyes they are', 'Are they from Iraq?\nYes, they are.'),
                ]),
            },
        ],
    },
    {
        'title': 'Story time: (Choose 5)',
        'degree': 10,
        'parts': [{
            'source': 'story',
            'instruction': 'Answer the following questions:',
            'chooseCount': 5,
            'items': _items([
                ('Who are the characters in the story "A wolf in the forest"?', 'John Harper, his wife Clare, Lucy, Ben and the wolf.'),
                ('Swifts can fly for almost a year. (True / False)', 'True – they can spend up to ten months flying.'),
                ('What is Carrie looking for?', 'She is looking for the key.'),
                ('The wolf wanted to hurt the family. (True / False)', 'False – it led them to a village.'),
                ('The three girls were nervous because they were ' + B, 'camping in the woods and heard a scratching sound outside'),
                ('Who are the characters in the story "Danger at sea"?', 'Tom and Dave (and the coastguards).'),
            ]),
        }],
    },
    {
        'title': 'Writing:',
        'degree': 10,
        'parts': [{
            'source': 'writing',
            'instruction': 'Write (one) of the paragraph:',
            'chooseCount': 1,
            'items': _items([
                ('Write about your country "Iraq".', ''),
                ('Write a letter to Yuki.', ''),
            ]),
        }],
    },
]


def _paper(template_id, header, units):
    return {
        'templateId': template_id,
        'units': units,
        'header': header,
        'questions': OFFICIAL_QUESTIONS,
        'style': {'font': 'Times New Roman', 'bodySizePt': 11.5},
    }


TEMPLATES = [
    {
        'id': 'final',
        'label': 'امتحان نهاية السنة (النموذج الرسمي)',
        'description': 'ترتيب أسئلة امتحان الأول المتوسط 2023–2024 وتوزيع درجاته — 7 أسئلة، 70 درجة، كل الوحدات.',
        'paper': _paper('final', {
            'examTitle': 'Final Exam of English',
            'academicYear': '(2025- 2026)',
            'gradeLine': '1st intermediate',
            'roleLine': '1st role',
            'teacherTitle': 'مدرس المادة',
            'teacherNames': ['', ''],
        }, []),
    },
    {
        'id': 'midyear',
        'label': 'امتحان نصف السنة (الوحدات 1–4)',
        'description': 'النموذج الرسمي نفسه بترتيبه ودرجاته، مقصوراً على وحدات الفصل الأول.',
        'paper': _paper('midyear', {
            'examTitle': 'Mid-year Exam of English',
            'academicYear': '(2025- 2026)',
            'gradeLine': '1st intermediate',
            'roleLine': '1st role',
            'teacherTitle': 'مدرس المادة',
            'teacherNames': ['', ''],
        }, [1, 2, 3, 4]),
    },
    {
        'id': 'second_role',
        'label': 'امتحان الدور الثاني',
        'description': 'النموذج الرسمي لامتحان الدور الثاني — كل الوحدات.',
        'paper': _paper('second_role', {
            'examTitle': 'Final Exam of English',
            'academicYear': '(2025- 2026)',
            'gradeLine': '1st intermediate',
            'roleLine': '2nd role',
            'teacherTitle': 'مدرس المادة',
            'teacherNames': ['', ''],
        }, []),
    },
]
