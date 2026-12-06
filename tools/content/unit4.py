from dsl import BLANK, L, S, bank, unit

B = BLANK

UNIT = unit(
    4, 'Review', review=True,
    sb='38–41', ab='58–65',
    lexical=['Revision of the vocabulary of Units 1–3'],
    communicative=['Talking about what someone did yesterday', 'Acting a conversation with feeling',
                   'Working out the meaning of new words', 'Writing an interesting story'],
    skills=['Vocabulary tip: collecting words in groups', 'Speaking tip: copying how speakers feel',
            'Reading tip: using clues to work out meaning', 'Writing tip: using adjectives and adverbs'],
    grammar=['Revision: past simple, present perfect, adverbs of manner', 'Punctuation: the exclamation mark'],
    pronunciation=['Making your writing (and speaking) more interesting'],
    objectives={
        'listening': 'Listen and check a conversation; copy how the speakers feel.',
        'speaking': 'Talk about Len\'s day with adverbs and play Word chains.',
        'reading': 'Work out the meaning of unknown words from context in a story.',
        'writing': 'Make a story more interesting by answering questions and adding adjectives and adverbs.',
        'mixed': 'Get ready for the end of semester examination.',
    },
    overview='وحدة مراجعة للوحدات 1–3 تمهيداً لامتحان نصف السنة: تجميع المفردات في مجموعات، ظروف الكيفية، علامة التعجب، '
             'استنتاج معاني الكلمات من السياق، وكتابة قصة ممتعة باستخدام الصفات والظروف.',
    lessons=[
        L(1, "Lazy Len's day", '38', '58',
          summary='الحديث عمّا فعله لين أمس باستخدام ظروف الكيفية، ونصيحة لتذكّر المفردات، ولعبة سلسلة الكلمات.',
          obj=['أن يجمع الطالب المفردات في مجموعات (أسماء، صفات، ظروف).', 'أن يصف أفعال لين أمس بالماضي البسيط مع ظرف كيفية.'],
          lang='He sang badly. He ate his breakfast quickly. He did his homework carefully.',
          vocab=['angrily', 'badly', 'beautifully', 'carefully', 'easily', 'loudly', 'noisily', 'politely', 'quickly', 'quietly', 'slowly'],
          sections=[
              S('tip', 'Vocabulary tip 1 – How to remember words', 'SB 38',
                body='Collect words in groups in your notebook. For example, you can collect:\n'
                     'nouns: the names of food, buildings, …\nadjectives: to describe feelings, places, …\n'
                     'adverbs: that tell you how, or how often people do things.'),
              S('exercise', 'Talk about what Len did yesterday. Use the pictures and an adverb from the box to make sentences.', 'SB 38 · A',
                items=['angrily', 'badly', 'beautifully', 'carefully', 'easily', 'loudly', 'noisily', 'politely', 'quickly', 'quietly', 'slowly'],
                answers=['Example: He sang badly.', 'e.g. He ate his breakfast quickly. He shouted angrily. He walked to school slowly.']),
              S('exercise', 'Play the game: Word chains', 'SB 38 · B',
                body='One student says a word, for example, breakfast. Each student has to think of a word that goes with the one before '
                     '(breakfast → tea → eggs …). Try to play the game quickly. Start with: beach, park, trainers, dinner.'),
          ]),
        L(2, "Khalid's birthday present", '39', '59', tracks=[33],
          summary='أحمد سعيد ولايث غاضب لأنه أضاع محفظته ولم يشترِ هدية لخالد، ثم يجدها على مكتب المدرس. مع علامة التعجب.',
          obj=['أن يرتب الطالب جمل الحوار.', 'أن يعرف استعمالات علامة التعجب.', 'أن يؤدي الحوار معبّراً عن المشاعر.'],
          lang='What\'s the matter? Why are you angry? I haven\'t bought him a present and I\'ve lost my wallet.',
          vocab=['wallet', 'mall', 'model plane', 'Hang on!', 'exclamation mark'],
          sections=[
              S('dialogue', 'Read the conversation. What does Laith say? Put each phrase (a–f) in its place (1–6).', 'SB 39 · A',
                body='Ahmed is at school with his friend, Laith. Ahmed is feeling happy, but Laith is angry at first.',
                items=['Ahmed: Hey, Laith! Don\'t forget. It\'s Khalid\'s birthday tomorrow.',
                       'Laith: (1) I haven\'t forgotten. The tenth of January.',
                       'Ahmed: What\'s the matter? Why are you angry?',
                       'Laith: (2) I haven\'t bought him a present and I\'ve lost my wallet.',
                       'Ahmed: Oh, Laith! When did you lose it?',
                       'Laith: (3) I\'ve no idea. Yesterday afternoon in the mall, I think.',
                       'Ahmed: What did you want to get him?',
                       'Laith: (4) A model plane, of course. What do you think?',
                       'Ahmed: I\'ve just bought him a model plane.',
                       'Laith: (5) I can\'t get him anything now.',
                       'Ahmed: Hey! Hang on! What\'s that on the teacher\'s desk?',
                       'Laith: (6) Great! Fantastic! I lost it here. We\'ll go shopping after school.'],
                answers=['Listen and check your answers. Then practise the conversation.']),
              S('tip', 'Punctuation: !', 'SB 39',
                body='! This is an exclamation mark. It shows that the speaker is giving an order, or is surprised, or is speaking loudly, or is happy about something.'),
              S('tip', 'Speaking tip 2', 'SB 39 · B',
                body='When you act the conversation, think about how the boys feel. Try to copy how they speak on the audio.'),
          ]),
        L(3, 'The monkey in the café', '40', '60',
          summary='قرد صغير جائع يدخل مقهى فيخطف الطعام ويقلب الطاولات ثم يهرب. يتعلم الطالب استنتاج معاني الكلمات من القرائن.',
          obj=['أن يستنتج الطالب معاني الكلمات الملونة من السياق.', 'أن يستخدم الكلمات الجديدة في جمل.'],
          lang='Suddenly, a monkey came in through the door. It\'s starving. It wants some food.',
          vocab=['popular', 'artist', 'freezing', 'luckily', 'scream', 'calm down', 'starving', 'grab', 'leap', 'chase', 'spill', 'escape'],
          sections=[
              S('tip', 'Reading tip 1', 'SB 40',
                body='When you read, you will find some words that you don\'t understand. This is not a problem. You can often work out what they mean. '
                     'Look for clues in the same sentence or in other sentences.'),
              S('exercise', 'Work out the meaning of the orange words.', 'SB 40 · A',
                items=['The amusement park is very popular. A lot of people go there every day.',
                       'Stubbs is a very famous English artist. He painted many pictures of horses.',
                       'When I went to England last winter, it was freezing. I had to buy more clothes to keep warm.',
                       'Luckily, I saw the car coming before I started to cross the road.'],
                answers=['popular: liked by many people', 'artist: a person who paints pictures',
                         'freezing: very cold', 'luckily: by good luck']),
              S('reading', 'Read the story and work out the meaning of the orange words.', 'SB 40 · B',
                body='One day, Muna was having lunch in the café with her mother and father. Suddenly, a monkey came in through the door. Muna was frightened.\n'
                     '\'Look, Mummy!\' she screamed. \'A gorilla!\'\n\'No, no, Muna. It\'s not a gorilla. It\'s just a little monkey,\' said Mrs Saif. She wanted to calm Muna down.\n'
                     'The monkey stayed near the door. It was very thin. \'It\'s starving,\' said Mr Saif. \'It wants some food.\'\n'
                     'Suddenly, the monkey jumped up on to their table and grabbed a burger from Mr Saif\'s plate. \'Hey! Stop that!\' he shouted.\n'
                     'The monkey leapt over to another table and grabbed some salad. All the waiters chased the monkey, but they could not catch it. It knocked over a table '
                     'and all the drinks spilt on to the floor. It threw food everywhere and then escaped through the door. All the people in the café helped tidy up the mess.\n'
                     '\'Where did it come from?\' asked Mr Saif.',
                answers=['screamed: shouted loudly because she was frightened', 'calm down: make someone stop being frightened',
                         'starving: very hungry', 'grabbed: took quickly', 'leapt: jumped', 'chased: ran after',
                         'spilt: fell out of the glasses', 'escaped: got away']),
          ]),
        L(4, 'Writing a story', '41', '61',
          summary='قصة ياسر المملة عن الصحراء والأفعى، وأسئلة المدرس التي تساعده على جعلها أكثر تشويقاً باستخدام الصفات والظروف.',
          obj=['أن يجيب الطالب عن أسئلة تضيف تفاصيل للقصة.', 'أن يعيد كتابة القصة بصفات وظروف تجعلها ممتعة.'],
          lang='We were in the desert. We were thirsty. We found some water. Then we saw a snake.',
          vocab=['desert', 'thirsty', 'snake', 'bite', 'rescue helicopter', 'mobile'],
          sections=[
              S('reading', 'Yassir had to use these pictures to write a story. Read his story below.', 'SB 41 · A',
                body='We were in the desert. We were thirsty. We found some water. Then we saw a snake. It bit my friend. I called the police. A doctor came.',
                items=['What do you think of the story?'], answers=['It\'s boring. It\'s not very interesting.']),
              S('exercise', 'Yassir\'s teacher asked these questions. Can you answer the teacher\'s questions?', 'SB 41 · B',
                items=['Who and why? (We were in the desert.)', 'Why? (We were thirsty.)', 'What was it like? (We found some water.)',
                       'What did it look like? (Then we saw a snake.)', 'Who? How did he feel? (It bit my friend.)',
                       'When? How did you feel? (I called the police.)', 'What happened next? (A doctor came.)'],
                answers=['Model: Last summer, my friend Ali and I were in the desert because we wanted to see the old ruins. '
                         'We were very thirsty because it was extremely hot. Luckily, we found some cool, clean water near a big rock. '
                         'Suddenly, we saw a long, black snake. It quickly bit my friend on the leg. He shouted loudly – he was very frightened. '
                         'I called the police on my mobile immediately. Soon a rescue helicopter came with a doctor, and my friend was safe.']),
              S('tip', 'Writing tip 3', 'SB 41',
                body='When you write a story, try to paint a picture. Use adjectives and adverbs so that your reader can see what happened.'),
          ]),
        L(0, 'Extra activities (Units 1–4)', '', '62–65', kind='extra',
          summary='تمارين إضافية في كتاب النشاط لمراجعة الوحدات 1–4 قبل امتحان نصف السنة.',
          obj=['أن يراجع الطالب قواعد ومفردات الفصل الأول.'],
          sections=[S('text', 'Activity Book extra activities', 'AB 62–65',
                      body='Revision exercises for Units 1–4: past simple and past continuous, frequency adverbs, will, dates, comparatives, '
                           'present perfect and adverbs of manner.')]),
    ],
)

BANK = bank(
    textbook=[
        ('When is Khalid\'s birthday?', 'On the tenth of January.'),
        ('Why was Laith angry?', 'Because he hadn\'t bought a present and he had lost his wallet.'),
        ('Where did Laith lose his wallet? (in the mall – at school)', 'At school – it was on the teacher\'s desk.'),
        ('What did Ahmed buy Khalid?', 'A model plane.'),
        ('Where was Muna having lunch?', 'In the café with her mother and father.'),
        ('Muna thought the monkey was a ' + B + '.', 'gorilla'),
        ('What did the monkey grab from Mr Saif\'s plate? (a burger – some salad)', 'A burger.'),
        ('Did the waiters catch the monkey?', 'No, they didn\'t.'),
        ('Where was Yassir in his story? (in the desert – in the jungle)', 'In the desert.'),
        ('What bit Yassir\'s friend?', 'A snake.'),
    ],
    grammar=[
        ('He sang (bad). (Correct)', 'He sang badly.', 'adverbs'),
        ('The waiters chased the monkey (quick – quickly).', 'quickly', 'adverbs'),
        ('Laith has lost his wallet. (Negative)', 'Laith hasn\'t lost his wallet.', 'negative'),
        ('I\'ve just (buy) him a model plane. (Correct)', 'I\'ve just bought him a model plane.', 'present perfect'),
        ('The monkey escape through the door. (past simple tense)', 'The monkey escaped through the door.', 'past simple'),
        ('Muna was having lunch when a monkey (come) in. (Correct)', 'Muna was having lunch when a monkey came in.', 'past continuous'),
        ('a – They – birthday – present – bought – Khalid. (re - order)', 'They bought Khalid a birthday present.', 're-order'),
        ('We found some water. (Make a question)', 'Did you find any water?', 'question'),
    ],
    vocabulary=[
        ('The monkey was very hungry. It was ' + B + '.', 'starving'),
        ('Laith lost his ' + B + ' in the mall.', 'wallet'),
        ('A person who paints pictures is an ' + B + '.', 'artist'),
        ('Very cold weather is ' + B + '.', 'freezing'),
        ('The monkey ' + B + ' through the door.', 'escaped'),
        ('A lot of people go there every day. It is very ' + B + '.', 'popular'),
        ('The drinks ' + B + ' on to the floor.', 'spilt'),
        ('A ' + B + ' bit Yassir\'s friend in the desert.', 'snake'),
    ],
    story=[],
    writing=[
        ('Write a story using the pictures: desert – thirsty – water – snake – mobile – rescue helicopter.',
         'Last summer, my friend and I were in the desert. We were very thirsty because it was extremely hot. Luckily, we found some cool water. '
         'Suddenly, we saw a long black snake. It quickly bit my friend. I called the police on my mobile and a rescue helicopter came with a doctor.'),
        ('Write about a day when something funny happened.', ''),
    ],
    punctuation=[
        ('hey laith don\'t forget', 'Hey, Laith! Don\'t forget.'),
        ('it\'s khalid\'s birthday tomorrow', 'It\'s Khalid\'s birthday tomorrow.'),
        ('look mummy a gorilla', 'Look, Mummy! A gorilla!'),
    ],
)
