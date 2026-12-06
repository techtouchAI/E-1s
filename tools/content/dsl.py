"""Tiny helpers used by the hand-authored content modules.

Every content module (``unit1.py`` … ``unit8.py``) builds plain dicts with
these helpers; ``tools/build_content.py`` turns them into the JSON assets.
"""


def S(kind, title='', ref='', body='', items=(), answers=()):
    """A lesson section (dialogue, reading, grammar, exercise, …)."""
    return {
        'kind': kind,
        'title': title,
        'ref': ref,
        'body': body.strip('\n'),
        'items': list(items),
        'answers': list(answers),
    }


def L(number, title, sb, ab, kind='lesson', summary='', obj=(), lang='',
      vocab=(), tracks=(), sections=(), plan=None):
    """A lesson. ``plan`` optionally overrides parts of the generated daily plan."""
    return {
        'number': number,
        'kind': kind,
        'title': title,
        'sb': sb,
        'ab': ab,
        'summary': summary,
        'objectives': list(obj),
        'language': lang,
        'vocabulary': list(vocab),
        'tracks': list(tracks),
        'sections': list(sections),
        'plan': plan or {},
    }


def unit(number, title, *, review=False, sb, ab, lexical=(), communicative=(),
         skills=(), grammar=(), pronunciation=(), objectives=None, overview='',
         lessons=()):
    return {
        'number': number,
        'title': title,
        'isReview': review,
        'term': 1 if number <= 4 else 2,
        'sbPages': sb,
        'abPages': ab,
        'lexicalAreas': list(lexical),
        'communicative': list(communicative),
        'skills': list(skills),
        'grammar': list(grammar),
        'pronunciation': list(pronunciation),
        'objectives': objectives or {},
        'overview': overview,
        'lessons': list(lessons),
    }


def bank(*, textbook=(), grammar=(), vocabulary=(), spelling=(), punctuation=(),
         story=(), writing=(), passages=()):
    """Question-bank entries of one unit.

    * textbook / story: ``(question, answer)``
    * grammar / spelling: ``(item, answer, tag)``
    * vocabulary: ``(sentence with a blank, word)``
    * punctuation: ``(lower-case sentence, corrected sentence)``
    * writing: ``prompt`` or ``(prompt, model answer)``
    * passages: ``(title, [paragraph lines], [(question, answer), …])``
    """
    return {
        'textbook': list(textbook),
        'grammar': list(grammar),
        'vocabulary': list(vocabulary),
        'spelling': list(spelling),
        'punctuation': list(punctuation),
        'story': list(story),
        'writing': list(writing),
        'passages': list(passages),
    }


BLANK = '.................'
