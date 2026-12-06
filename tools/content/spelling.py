"""General Q5-A spelling items, following the patterns of the official paper:

    1. Qatar, Qatari, Germany, ……      (country → nationality)
    2. I have, I've, I will, ……         (contractions)
    3. hot X cold, start X ……           (opposites)
    4. tall, taller, fat, ……            (comparatives)
    5. go, went, try, ……                (past simple)

Each entry: (item, answer, tag, unit). Unit 0 = any unit.
"""

from dsl import BLANK as B

NATIONALITY = [
    ('Qatar, Qatari, Germany, ' + B, 'German'),
    ('Iraq, Iraqi, Japan, ' + B, 'Japanese'),
    ('England, English, France, ' + B, 'French'),
    ('Egypt, Egyptian, Brazil, ' + B, 'Brazilian'),
    ('Kuwait, Kuwaiti, China, ' + B, 'Chinese'),
    ('Oman, Omani, India, ' + B, 'Indian'),
    ('Iraq, Iraqi, Australia, ' + B, 'Australian'),
    ('Yemen, Yemeni, Spain, ' + B, 'Spanish'),
    ('Jordan, Jordanian, Indonesia, ' + B, 'Indonesian'),
    ('Japan, Japanese, Russia, ' + B, 'Russian'),
    ('Germany, German, Turkey, ' + B, 'Turkish'),
    ('Syria, Syrian, America, ' + B, 'American'),
]

CONTRACTION = [
    ('I have, I\'ve, I will, ' + B, 'I\'ll'),
    ('I am, I\'m, he is, ' + B, 'he\'s'),
    ('do not, don\'t, did not, ' + B, 'didn\'t'),
    ('we have, we\'ve, they will, ' + B, 'they\'ll'),
    ('is not, isn\'t, are not, ' + B, 'aren\'t'),
    ('was not, wasn\'t, were not, ' + B, 'weren\'t'),
    ('can not, can\'t, will not, ' + B, 'won\'t'),
    ('has not, hasn\'t, have not, ' + B, 'haven\'t'),
    ('she will, she\'ll, you are, ' + B, 'you\'re'),
    ('it is, it\'s, what is, ' + B, 'what\'s'),
    ('does not, doesn\'t, could not, ' + B, 'couldn\'t'),
]

OPPOSITE = [
    ('hot X cold, start X ' + B, 'finish'),
    ('big X small, fast X ' + B, 'slow'),
    ('happy X sad, early X ' + B, 'late'),
    ('old X new, heavy X ' + B, 'light'),
    ('tall X short, dangerous X ' + B, 'safe'),
    ('first X last, cheap X ' + B, 'expensive'),
    ('open X close, push X ' + B, 'pull'),
    ('wet X dry, lazy X ' + B, 'hard-working'),
    ('day X night, summer X ' + B, 'winter'),
    ('good X bad, always X ' + B, 'never'),
    ('easy X difficult, near X ' + B, 'far'),
    ('come X go, remember X ' + B, 'forget'),
]

COMPARATIVE = [
    ('tall, taller, fat, ' + B, 'fatter'),
    ('small, smaller, big, ' + B, 'bigger'),
    ('cold, colder, hot, ' + B, 'hotter'),
    ('fast, faster, happy, ' + B, 'happier'),
    ('long, longer, easy, ' + B, 'easier'),
    ('old, older, good, ' + B, 'better'),
    ('high, higher, bad, ' + B, 'worse'),
    ('short, shorter, heavy, ' + B, 'heavier'),
    ('small, smallest, big, ' + B, 'biggest'),
    ('cold, coldest, large, ' + B, 'largest'),
    ('nice, nicer, thin, ' + B, 'thinner'),
    ('warm, warmer, wet, ' + B, 'wetter'),
]

PAST = [
    ('go, went, try, ' + B, 'tried'),
    ('see, saw, stop, ' + B, 'stopped'),
    ('eat, ate, study, ' + B, 'studied'),
    ('make, made, drop, ' + B, 'dropped'),
    ('take, took, carry, ' + B, 'carried'),
    ('come, came, plan, ' + B, 'planned'),
    ('swim, swam, cry, ' + B, 'cried'),
    ('write, wrote, visit, ' + B, 'visited'),
    ('buy, bought, play, ' + B, 'played'),
    ('get, got, live, ' + B, 'lived'),
    ('fall, fell, travel, ' + B, 'travelled'),
    ('have, had, watch, ' + B, 'watched'),
]

SPELLING = (
    [(t, a, 'nationality', 0) for t, a in NATIONALITY]
    + [(t, a, 'contraction', 0) for t, a in CONTRACTION]
    + [(t, a, 'opposite', 0) for t, a in OPPOSITE]
    + [(t, a, 'comparative', 0) for t, a in COMPARATIVE]
    + [(t, a, 'past simple', 0) for t, a in PAST]
)

#: General Q5-B sentences (unit 0).
PUNCTUATION = [
    ('are they from iraq\nyes they are', 'Are they from Iraq?\nYes, they are.'),
    ('where does yuki live\nshe lives in tokyo', 'Where does Yuki live?\nShe lives in Tokyo.'),
    ('have you ever been to london\nno i haven\'t', 'Have you ever been to London?\nNo, I haven\'t.'),
    ('is ahmed your brother\nyes he is', 'Is Ahmed your brother?\nYes, he is.'),
    ('what is the date today\nit is the first of may', 'What is the date today?\nIt is the first of May.'),
    ('did you visit basra last summer\nyes i did', 'Did you visit Basra last summer?\nYes, I did.'),
]
