"""Generates the Arabic daily plans (one per lesson) and the annual plan.

Daily plans follow the lesson procedure of the Teacher's Guide (introduce
the topic → present → practise → Activity Book → transfer / round off) and
use the lesson's own pages, tracks, language and vocabulary. A lesson can
override any field with ``L(..., plan={...})``.
"""

AIDS_BASE = ['كتاب الطالب', 'كتاب النشاط', 'السبورة والأقلام الملونة']

SECTION_AR = {
    'dialogue': 'الحوار',
    'reading': 'النص',
    'grammar': 'القاعدة',
    'vocabulary': 'المفردات',
    'exercise': 'التمرين',
    'listening': 'الاستماع',
    'pronunciation': 'اللفظ',
    'writing': 'الكتابة',
    'tip': 'الملاحظة',
    'text': 'النشاط',
}


def _intro(lesson, previous):
    prev = f'مراجعة سريعة لدرس «{previous}» بأسئلة شفوية، ثم ' if previous else ''
    return (f'تحية الطلاب وتهيئة الصف. {prev}عرض صور الصفحة {lesson["sb"]} من كتاب الطالب '
            'وطرح أسئلة بسيطة عنها لإثارة اهتمام الطلاب بموضوع الدرس.')


def _presentation(lesson):
    kinds = [s['kind'] for s in lesson['sections']]
    parts = []
    tracks = lesson['tracks']
    track_text = f' (المسار الصوتي {"، ".join(str(t) for t in tracks)})' if tracks else ''
    if lesson['kind'] == 'story':
        parts.append(f'يستمع الطلاب إلى القصة{track_text} مع متابعة الكتاب، ثم قراءة صامتة لمعرفة الفكرة العامة، '
                     'ثم قراءة جهرية من المدرس وبعض الطلاب مع شرح المفردات الجديدة بالصور والأمثلة.')
    elif lesson['kind'] == 'project':
        parts.append('يشرح المدرس فكرة المشروع ويعرض نموذجاً منه، ويوضّح الأدوات المطلوبة وخطوات العمل، '
                     'ثم يوزّع الطلاب على مجموعات صغيرة.')
    elif lesson['kind'] == 'roundUp':
        parts.append('مراجعة منظّمة للغة الوحدة: يكتب المدرس على السبورة أمثلة كل وظيفة لغوية في صفحة Round up '
                     'ويطلب من الطلاب تكوين جمل مشابهة شفوياً.')
    else:
        if 'dialogue' in kinds:
            parts.append(f'يستمع الطلاب إلى الحوار{track_text} مع متابعة الكتاب، ثم يقرؤه المدرس ويؤدّيه الطلاب في أزواج.')
        elif 'reading' in kinds:
            parts.append(f'قراءة صامتة للنص{track_text} للإجابة عن سؤال عام، ثم قراءة جهرية وشرح المفردات الجديدة.')
        elif tracks:
            parts.append(f'يستمع الطلاب{track_text} ويرددون الكلمات والجمل الجديدة بعد المدرس.')
        if 'grammar' in kinds or lesson['language']:
            parts.append('يكتب المدرس أمثلة اللغة المستهدفة على السبورة ويستنتج القاعدة بمشاركة الطلاب '
                         'مع توضيح المعنى بالعربية عند الحاجة.')
    if lesson['vocabulary']:
        parts.append('المفردات الجديدة: ' + ' – '.join(lesson['vocabulary']) + '.')
    return ' '.join(parts)


def _practice(lesson):
    titles = []
    for s in lesson['sections']:
        if s['kind'] in ('exercise', 'writing', 'pronunciation') and s['ref'].startswith('SB'):
            titles.append(f'{s["ref"]}: {s["title"]}')
    if lesson['kind'] == 'project':
        return 'تعمل المجموعات على إعداد الملصق باتباع خطوات الكتاب، والمدرس يتجوّل للتوجيه والمساعدة في اللغة.'
    if not titles:
        return ('تدريب الطلاب على اللغة الجديدة بأسئلة وأجوبة في أزواج ومجموعات، '
                'مع متابعة المدرس وتصحيح الأخطاء.')
    return 'تنفيذ تمارين كتاب الطالب بشكل فردي ثم ثنائي مع التصحيح الجماعي: ' + ' • '.join(titles)


def _activity_book(lesson):
    if not lesson['ab']:
        return ''
    return (f'حل تمارين كتاب النشاط ص {lesson["ab"]} (أو جزء منها) داخل الصف، '
            'ومتابعة الإجابات على السبورة، وتأجيل ما تبقّى إلى الواجب البيتي.')


def _transfer(lesson):
    if lesson['kind'] == 'story':
        return 'مناقشة أحداث القصة وشخصياتها والدرس المستفاد منها، وطرح أسئلة True/False وأسئلة Wh عنها.'
    if lesson['kind'] == 'project':
        return 'تعرض كل مجموعة ملصقها أمام الصف وتتحدث عنه بجمل قصيرة، ويعلَّق أفضل عمل في الصف.'
    return 'ربط الدرس بحياة الطلاب: يتحدث كل طالب عن نفسه بجملة أو جملتين مستخدماً لغة الدرس، ثم تلخيص ما تعلّموه.'


def daily_plan(unit, lesson, lesson_id, previous_title):
    aids = list(AIDS_BASE)
    if lesson['tracks']:
        aids.append('جهاز التسجيل / المسارات الصوتية ' + '، '.join(str(t) for t in lesson['tracks']))
    aids.append('بطاقات المفردات والصور')
    if lesson['kind'] == 'project':
        aids += ['ورق مقوّى، مجلات وصور، مقص، صمغ، أقلام ملونة']
    steps = [
        {'title': 'التمهيد', 'minutes': 5, 'text': _intro(lesson, previous_title)},
        {'title': 'العرض', 'minutes': 15, 'text': _presentation(lesson)},
        {'title': 'التدريب', 'minutes': 12, 'text': _practice(lesson)},
    ]
    ab = _activity_book(lesson)
    if ab:
        steps.append({'title': 'كتاب النشاط', 'minutes': 8, 'text': ab})
    steps.append({'title': 'النشاط الختامي', 'minutes': 5 if ab else 13, 'text': _transfer(lesson)})
    structures = []
    if lesson['language']:
        structures = [s.strip() for s in lesson['language'].replace('? ', '?|').replace('. ', '.|').split('|') if s.strip()]
    title = {
        'lesson': f'Unit {unit["number"]} – Lesson {lesson["number"]}: {lesson["title"]}',
        'roundUp': f'Unit {unit["number"]} – Round up',
        'story': f'Unit {unit["number"]} – Story time: {lesson["title"]}',
        'project': f'Unit {unit["number"]} – Project {lesson["number"]}: {lesson["title"]}',
        'extra': f'Unit {unit["number"]} – {lesson["title"]}',
    }[lesson['kind']]
    pages = ' / '.join(p for p in (f'SB {lesson["sb"]}' if lesson['sb'] else '',
                                    f'AB {lesson["ab"]}' if lesson['ab'] else '') if p)
    objectives = lesson['objectives'] or ['أن يتعرف الطالب على لغة الدرس ويستخدمها في مواقف تواصلية.']
    plan = {
        'lessonId': lesson_id,
        'unit': unit['number'],
        'title': title,
        'pages': pages,
        'objectives': objectives,
        'vocabulary': lesson['vocabulary'],
        'structures': structures,
        'aids': aids,
        'steps': steps,
        'assessment': 'أسئلة شفوية سريعة عن محتوى الدرس، وملاحظة أداء الطلاب في العمل الثنائي، '
                      'وتصحيح إجاباتهم في التمارين.',
        'homework': (f'إكمال تمارين كتاب النشاط ص {lesson["ab"]} ' if lesson['ab'] else '')
                    + ('وكتابة خمس جمل عن نفسك باستخدام لغة الدرس.' if lesson['kind'] == 'lesson'
                       else 'ومراجعة مفردات الدرس.'),
        'notes': '',
    }
    plan.update(lesson.get('plan') or {})
    return plan


MONTHS_T1 = ['تشرين الأول', 'تشرين الثاني', 'كانون الأول', 'كانون الثاني']
MONTHS_T2 = ['شباط', 'آذار', 'نيسان', 'أيار']


def _distribute(entries, weeks):
    """Splits ``entries`` into ``weeks`` consecutive groups (as even as possible)."""
    out = []
    total = len(entries)
    start = 0
    for w in range(weeks):
        end = round(total * (w + 1) / weeks)
        out.append(entries[start:end])
        start = end
    return out


def _label(unit, lesson):
    if lesson['kind'] == 'lesson':
        return f'L{lesson["number"]} {lesson["title"]}'
    if lesson['kind'] == 'roundUp':
        return 'Round up'
    if lesson['kind'] == 'story':
        return f'Story: {lesson["title"]}'
    if lesson['kind'] == 'project':
        return f'Project {lesson["number"]}'
    return lesson['title']


def annual(units):
    rows = []
    for term, months in ((1, MONTHS_T1), (2, MONTHS_T2)):
        term_units = [u for n, u in sorted(units.items()) if u['term'] == term]
        entries = []
        for u in term_units:
            labels = [_label(u, l) for l in u['lessons']]
            if labels:
                labels[0] = f'U{u["number"]}: {labels[0]}'
            entries += labels
        if term == 1:
            teaching_weeks = 14  # wk 1 = orientation; last wk = mid-year exams
            groups = _distribute(entries, teaching_weeks)
            weeks = ['تهيئة الطلاب ومراجعة ما سبق وتوزيع الكتب'] + ['، '.join(g) for g in groups] + ['مراجعة عامة وامتحانات نصف السنة']
        else:
            teaching_weeks = 13  # wk 1 = mid-year holiday; last 2 wks = revision & final exams
            groups = _distribute(entries, teaching_weeks)
            weeks = ['عطلة نصف السنة'] + ['، '.join(g) for g in groups] + ['مراجعة عامة', 'الامتحانات النهائية']
        for i, month in enumerate(months):
            rows.append({'month': month, 'term': term, 'weeks': weeks[i * 4:(i + 1) * 4]})
    return rows


ANNUAL_NOTES = [
    'حصص اللغة الإنكليزية للصف الأول المتوسط: خمس حصص أسبوعياً؛ يُخصَّص لكل درس حصتان تقريباً (كتاب الطالب ثم كتاب النشاط).',
    'الفصل الأول: الوحدات 1–4 (الوحدة 4 مراجعة)، والفصل الثاني: الوحدات 5–8 (الوحدة 8 مراجعة) وفق دليل المدرس.',
    'يمكن للمدرس تعديل التوزيع بحسب التقويم المدرسي والعطل الرسمية.',
]


def build(curriculum, units):
    daily = []
    for unit in curriculum['units']:
        previous = ''
        for lesson in unit['lessons']:
            source = next(l for l in units[unit['number']]['lessons']
                          if l['kind'] == lesson['kind'] and l['number'] == lesson['number']
                          and l['title'] == lesson['title'])
            daily.append(daily_plan(unit, source, lesson['id'], previous))
            previous = lesson['title']
    return {'daily': daily, 'annual': annual(units), 'annualNotes': ANNUAL_NOTES}
