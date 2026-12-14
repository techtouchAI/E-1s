"""Generate English-only daily and annual teaching plans.

Daily procedures follow the Teacher's Guide sequence: introduce the topic,
present language in context, practise, use the Activity Book, then transfer
learning and assess it. Plan content is generated from the lesson's actual
pages, audio tracks, language, vocabulary and activity references.
"""

AIDS_BASE = ["Student's Book", "Activity Book", "board and coloured markers"]

KIND_CODE = {'lesson': 'l', 'roundUp': 'ru', 'story': 'st', 'project': 'p', 'extra': 'x'}


def _intro(lesson, previous):
    previous_prompt = f"Briefly review {previous!r}, then " if previous else ""
    if lesson['sb']:
        source = f"Use the illustrations and prompts on Student's Book page {lesson['sb']}"
    elif lesson['ab']:
        source = f"Use the activities on Activity Book page {lesson['ab']}"
    else:
        source = "Use the lesson topic and students' prior knowledge"
    return (f"Greet the class and prepare learners for the lesson. {previous_prompt}"
            f"{source} to elicit what students already know and introduce the topic.")


def _presentation(lesson):
    kinds = {section['kind'] for section in lesson['sections']}
    tracks = lesson['tracks']
    audio = f"track{'s' if len(tracks) != 1 else ''} {', '.join(map(str, tracks))}"
    parts = []
    if lesson['kind'] == 'story':
        parts.append(f"Students listen to the story ({audio}) while following the book, identify its main idea, then read it aloud and clarify new words from context.")
    elif lesson['kind'] == 'project':
        parts.append("Explain the project outcome, show a simple model, clarify the materials and stages, and organise students into small groups.")
    elif lesson['kind'] == 'roundUp':
        parts.append("Review the unit's key language and functions. Elicit examples, model accurate forms on the board and invite students to make similar sentences.")
    else:
        if 'dialogue' in kinds:
            parts.append((f"Students listen to the dialogue ({audio}) while following the book; model it, check meaning, and have pairs practise the roles.") if tracks else
                         "Model the dialogue, check meaning and have pairs practise the roles.")
        elif 'reading' in kinds:
            parts.append((f"Students listen to or read the text ({audio}) for its main idea, then read selected parts aloud and work out new words from context.") if tracks else
                         "Students read the text for its main idea, then read selected parts aloud and work out new words from context.")
        elif tracks:
            parts.append(f"Play {audio}. Students listen for key information, repeat useful language and compare answers.")
        if lesson['language']:
            parts.append("Elicit the target form from the examples, clarify meaning and pronunciation, and record the model language on the board.")
    if lesson['vocabulary']:
        parts.append("Teach and check key vocabulary in context: " + " – ".join(lesson['vocabulary']) + ".")
    return " ".join(parts)


def _practice(lesson):
    refs = [f"{s['ref']}: {s['title']}" for s in lesson['sections']
            if s['kind'] in ('exercise', 'writing', 'pronunciation')
            and s['ref'].startswith('SB') and not s.get('sourceBook')]
    if lesson['kind'] == 'project':
        return "Groups plan and produce their project using the book stages. Monitor collaboration and support accurate English without taking over the task."
    if refs:
        return "Students complete the relevant Student's Book tasks individually, then compare and check answers in pairs: " + "; ".join(refs)
    return "Use guided question-and-answer, pair work and short individual tasks to practise the new language. Monitor learning and give focused feedback."


def _activity_book(lesson):
    if not lesson['ab']:
        return ''
    return (f"Students complete suitable tasks on Activity Book pages {lesson['ab']} independently or in pairs. Check answers together and assign unfinished work for homework.")


def _transfer(lesson):
    if lesson['kind'] == 'story':
        return "Students retell the main events, describe the characters and support their answers with evidence from the story. End with a brief comprehension check."
    if lesson['kind'] == 'project':
        return "Groups present their work in short, clear English. Peers ask questions and give constructive feedback; display completed work where appropriate."
    if lesson['kind'] == 'roundUp':
        return "Students complete a short mixed review task and explain one answer. Use the results to identify language that needs further practice."
    return "Students use the target language in a personal or real-life example, then share it with a partner. Review the lesson's success criteria and check understanding."


def _objectives(lesson):
    outcomes = []
    if lesson['language']:
        sample = lesson['language'].replace('\n', ' ').strip()
        if len(sample) > 105:
            sample = sample[:102].rsplit(' ', 1)[0] + '…'
        outcomes.append(f"Use the target language accurately in context, for example: {sample}")
    else:
        outcomes.append("Identify and use the lesson's key language and functions in context.")
    if lesson['vocabulary']:
        outcomes.append("Understand and use key lesson vocabulary in spoken and written activities.")
    if lesson['kind'] == 'story':
        outcomes.append("Identify the main idea, sequence key events and answer comprehension questions using evidence from the text.")
    elif lesson['kind'] == 'project':
        outcomes.append("Collaborate to plan, create and present a project using clear English.")
    elif lesson['kind'] == 'roundUp':
        outcomes.append("Review and apply the unit's language skills in integrated tasks.")
    elif 'writing' in {s['kind'] for s in lesson['sections']}:
        outcomes.append("Complete a short written task, then check spelling, punctuation and language accuracy.")
    else:
        outcomes.append("Listen, speak, read or write to complete the lesson tasks and communicate meaning.")
    return outcomes


def daily_plan(unit, lesson, lesson_id, previous_title):
    aids = list(AIDS_BASE)
    if lesson['tracks']:
        aids.append("audio tracks " + ", ".join(map(str, lesson['tracks'])))
    aids.append("pictures and vocabulary cards")
    if lesson['kind'] == 'project':
        aids += ["card, magazines or printed pictures, scissors, glue and coloured pens"]
    steps = [
        {'title': 'Warm-up and Introduction', 'minutes': 5, 'text': _intro(lesson, previous_title)},
        {'title': 'Presentation', 'minutes': 15, 'text': _presentation(lesson)},
        {'title': 'Guided Practice', 'minutes': 12, 'text': _practice(lesson)},
    ]
    activity_book = _activity_book(lesson)
    if activity_book:
        steps.append({'title': 'Activity Book', 'minutes': 8, 'text': activity_book})
    steps.append({'title': 'Transfer and Closure', 'minutes': 5 if activity_book else 13, 'text': _transfer(lesson)})
    structures = []
    if lesson['language']:
        structures = [part.strip() for part in lesson['language'].replace('? ', '?|').replace('. ', '.|').split('|') if part.strip()]
    title = {
        'lesson': f"Unit {unit['number']} – Lesson {lesson['number']}: {lesson['title']}",
        'roundUp': f"Unit {unit['number']} – Round up",
        'story': f"Unit {unit['number']} – Story time: {lesson['title']}",
        'project': f"Unit {unit['number']} – Project {lesson['number']}: {lesson['title']}",
        'extra': f"Unit {unit['number']} – {lesson['title']}",
    }[lesson['kind']]
    pages = ' / '.join(page for page in (f"SB {lesson['sb']}" if lesson['sb'] else '',
                                         f"AB {lesson['ab']}" if lesson['ab'] else '') if page)
    plan = {
        'lessonId': lesson_id,
        'unit': unit['number'],
        'title': title,
        'pages': pages,
        'objectives': _objectives(lesson),
        'vocabulary': lesson['vocabulary'],
        'structures': structures,
        'aids': aids,
        'steps': steps,
        'assessment': "Use focused oral questions, pair-work observation and the lesson tasks to check understanding, pronunciation and accurate use of the target language. Give immediate, supportive feedback.",
        'homework': (f"Complete the assigned Activity Book work on pages {lesson['ab']}. " if lesson['ab'] else '')
                    + ("Write a short paragraph using the lesson language." if lesson['kind'] == 'lesson'
                       else "Review the key vocabulary and prepare to use it in the next lesson."),
        'notes': '',
    }
    plan.update(lesson.get('plan') or {})
    return plan


# --------------------------------------------------------------------------
# Annual (term) plan — the Teacher's Guide's unit-by-unit schedule.
#
# The guide states the annual schedule explicitly, not as a calendar: every
# unit opens with a *Unit Summary* table (Lesson | Materials | Topic area |
# Activities | Language) whose rows carry the lesson number and the periods
# (`1/2` = two periods), and the introduction says the course is planned for
# five periods a week, Units 1–4 in the first term and 5–8 in the second.
# The annual plan is therefore that table, filled in row by row, with the week
# of every row counted from the cumulative periods (and restarted each term);
# the empty `week` field means "count it", never "leave a hole".
# --------------------------------------------------------------------------

PERIODS_PER_WEEK = 5

# The guide numbers a Round up as lesson 9, the Story time as 10 and the
# Project as 11 (Unit 1 Summary); the review units run 1–7 including the
# Extra activities.
PERIODS_BY_LESSON_NUMBER = {
    'lesson': 2,
    'roundUp': 1,
    'story': 1,
    'project': 2,
    'extra': 2,
}

# Language focus per lesson kind, from the guide's *Language* column of the
# Unit Summary (which names a length per row, not per activity).
LANGUAGE_BY_LESSON_KIND = {
    'roundUp': 'Revision of the unit',
    'story': 'Reading for enjoyment',
    'project': 'Project work',
    'extra': 'Revision and consolidation',
}


def _periods(lesson, class_count):
    if lesson['kind'] == 'lesson' and class_count == 4:
        # Review unit: each lesson is a double period, the extras close it.
        return 2
    return PERIODS_BY_LESSON_NUMBER[lesson['kind']]


def _lesson_label(lesson):
    if lesson['kind'] == 'lesson':
        return str(lesson['number'])
    if lesson['kind'] == 'roundUp':
        return 'R'
    if lesson['kind'] == 'story':
        return 'S'
    if lesson['kind'] == 'project':
        return 'P'
    return 'X'


def _topic_area(lesson):
    if lesson['kind'] in ('roundUp', 'extra'):
        return 'revision'
    if lesson['kind'] in ('story', 'project'):
        return 'skills'
    kinds = {section['kind'] for section in lesson['sections']}
    if lesson['language']:
        if kinds & {'grammar'}:
            return 'grammar'
        return 'vocabulary' if lesson['vocabulary'] else 'grammar'
    if 'pronunciation' in kinds:
        return 'pronunciation'
    return 'skills'


def _language_focus(lesson):
    if lesson['kind'] in LANGUAGE_BY_LESSON_KIND and lesson['kind'] != 'extra':
        return LANGUAGE_BY_LESSON_KIND[lesson['kind']]
    if lesson['kind'] == 'extra':
        return 'Extra activities'
    language = (lesson['language'] or '').replace('\n', ' ').strip()
    if not language:
        return 'Skills practice'
    if len(language) > 72:
        language = language[:69].rsplit(' ', 1)[0] + '…'
    return language


def annual(units):
    terms = {1: [], 2: []}
    for number in sorted(units):
        unit = units[number]
        class_count = sum(1 for lesson in unit['lessons'] if lesson['kind'] == 'lesson')
        lessons = []
        for lesson in unit['lessons']:
            lessons.append({
                'lessonId': f"u{unit['number']}{KIND_CODE[lesson['kind']]}"
                            f"{lesson['number'] if lesson['kind'] in ('lesson', 'project') else ''}",
                'label': _lesson_label(lesson),
                'title': lesson['title'],
                'topicArea': _topic_area(lesson),
                'language': _language_focus(lesson),
                'sb': lesson['sb'],
                'ab': lesson['ab'],
                'periods': _periods(lesson, class_count),
                'week': '',
                'notes': '',
            })
        terms[unit['term']].append({
            'id': f"u{unit['number']}",
            'number': unit['number'],
            'title': unit['title'],
            'term': unit['term'],
            'isReview': unit['isReview'],
            'sbPages': unit['sbPages'],
            'abPages': unit['abPages'],
            'lessons': lessons,
        })
    return {
        'periodsPerWeek': PERIODS_PER_WEEK,
        'source': "Schedule of the Teacher's Guide (Unit Summaries), five periods a week.",
        'terms': [{'term': term, 'units': terms[term]} for term in (1, 2)],
        'notes': ANNUAL_NOTES,
    }


ANNUAL_NOTES = [
    "Each row is one lesson of the Teacher's Guide schedule, with the periods the guide "
    "allows it (1/2 = two periods: Student's Book then Activity Book).",
    'The Week column is counted from the periods (five a week, restarted every term), so '
    'no row is left blank; a week you type by hand always replaces the counted one.',
    'Term 1 covers Units 1–4 (Unit 4 is the review unit); Term 2 covers Units 5–8 '
    '(Unit 8 is the review unit).',
]


def build(curriculum, units):
    daily = []
    for unit in curriculum['units']:
        previous = ''
        for lesson in unit['lessons']:
            source = next(item for item in units[unit['number']]['lessons']
                          if item['kind'] == lesson['kind'] and item['number'] == lesson['number']
                          and item['title'] == lesson['title'])
            daily.append(daily_plan(unit, source, lesson['id'], previous))
            previous = lesson['title']
    return {'daily': daily, 'annual': annual(units)}
