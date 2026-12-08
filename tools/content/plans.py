"""Generate English-only daily and annual teaching plans.

Daily procedures follow the Teacher's Guide sequence: introduce the topic,
present language in context, practise, use the Activity Book, then transfer
learning and assess it. Plan content is generated from the lesson's actual
pages, audio tracks, language, vocabulary and activity references.
"""

AIDS_BASE = ["Student's Book", "Activity Book", "board and coloured markers"]


def _intro(lesson, previous):
    previous_prompt = f"Briefly review {previous!r}, then " if previous else ""
    return (f"Greet the class and prepare learners for the lesson. {previous_prompt}"
            f"Use the illustrations and prompts on Student's Book page {lesson['sb']} "
            "to elicit what students already know and introduce the topic.")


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
            if s['kind'] in ('exercise', 'writing', 'pronunciation') and s['ref'].startswith('SB')]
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


MONTHS_T1 = ['October', 'November', 'December', 'January']
MONTHS_T2 = ['February', 'March', 'April', 'May']


def _distribute(entries, weeks):
    out, total, start = [], len(entries), 0
    for week in range(weeks):
        end = round(total * (week + 1) / weeks)
        out.append(entries[start:end])
        start = end
    return out


def _label(unit, lesson):
    if lesson['kind'] == 'lesson':
        return f"L{lesson['number']} {lesson['title']}"
    if lesson['kind'] == 'roundUp':
        return 'Round up'
    if lesson['kind'] == 'story':
        return f"Story: {lesson['title']}"
    if lesson['kind'] == 'project':
        return f"Project {lesson['number']}"
    return lesson['title']


def annual(units):
    rows = []
    for term, months in ((1, MONTHS_T1), (2, MONTHS_T2)):
        term_units = [unit for _, unit in sorted(units.items()) if unit['term'] == term]
        entries = []
        for unit in term_units:
            labels = [_label(unit, lesson) for lesson in unit['lessons']]
            if labels:
                labels[0] = f"Unit {unit['number']}: {labels[0]}"
            entries += labels
        if term == 1:
            weeks = ['Orientation, course routines and distribution of books'] + _distribute(entries, 14) + ['General revision and mid-year examinations']
        else:
            weeks = ['Mid-year holiday'] + _distribute(entries, 13) + ['General revision', 'Final examinations']
        for index, month in enumerate(months):
            rows.append({'month': month, 'term': term, 'weeks': weeks[index * 4:(index + 1) * 4]})
    return rows


ANNUAL_NOTES = [
    'The first intermediate English course is planned for five periods per week. Allow approximately two periods for each lesson: Student’s Book followed by Activity Book.',
    'Term 1 covers Units 1–4 (Unit 4 is a review); Term 2 covers Units 5–8 (Unit 8 is a review), following the Teacher’s Guide.',
    'Adjust the sequence to the official school calendar, public holidays and learners’ progress.',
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
    return {'daily': daily, 'annual': annual(units), 'annualNotes': ANNUAL_NOTES}
