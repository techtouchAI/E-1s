from dsl import BLANK, L, S, bank, unit

B = BLANK

UNIT = unit(
    8, 'Review', review=True,
    sb='76–79', ab='120–127',
    lexical=['Revision of the vocabulary of Units 5–7'],
    communicative=['Asking and answering Yes / No questions with correct intonation', 'Choosing a pen friend',
                   'Listening to opinions on the radio', 'Reading a story quickly'],
    skills=['Reading tip 2: finding information quickly (scanning)', 'Listening tip 1: keep listening',
            'Reading tip 3: using titles and pictures to predict'],
    grammar=['Revision: present perfect, can, would like, comparatives, first conditional'],
    pronunciation=['Yes / No question intonation'],
    objectives={
        'listening': 'Listen to three people talking on the radio and note good and bad points.',
        'speaking': 'Ask and answer Yes / No questions with the correct intonation.',
        'reading': 'Scan pen-friend adverts for information and predict a story from its title and pictures.',
        'writing': 'Write a reply to a pen-friend advert.',
        'mixed': 'Get ready for the end of year examination.',
    },
    overview='وحدة مراجعة للوحدات 5–7 تمهيداً لامتحان نهاية السنة: تنغيم أسئلة Yes/No، قراءة إعلانات أصدقاء المراسلة بسرعة، '
             'الاستماع المتواصل، والتنبؤ بمحتوى القصة من العنوان والصور.',
    lessons=[
        L(1, 'Pronunciation', '76', '120', tracks=[60],
          summary='تنغيم أسئلة Yes/No: يرتفع الصوت في نهاية السؤال وينخفض في نهاية الجواب.',
          obj=['أن ينطق الطالب أسئلة Yes/No بتنغيم صاعد والإجابات بتنغيم هابط.', 'أن يكوّن حوارات أطول بأفكاره.'],
          lang='Can you use a computer? Yes, of course I can. Have you ever been ice skating? No, I haven\'t. Would you like to? Oh, yes! I\'d love to.',
          vocab=['intonation', 'ice skating', 'balloon', 'camel', 'Jet Ski'],
          sections=[
              S('tip', 'Asking and answering Yes / No questions', 'SB 76',
                body='The voice goes up at the end of the question. The voice goes down at the end of the answer.'),
              S('exercise', 'Ask and answer questions about the things in the pictures.', 'SB 76 · B',
                items=['Have you ever been in a balloon?', 'Have you ever been on a plane?', 'Have you ever been on a Jet Ski?', 'Have you ever been to a football match?',
                       'Have you ever ridden a camel / a horse?', 'Can you play tennis / basketball?', 'Have you ever made a cake?'],
                answers=['Yes, I have. / No, I haven\'t.', 'Yes, I can. / No, I can\'t.']),
              S('dialogue', 'Listen and read the longer conversations.', 'SB 76 · C',
                items=['A: Can you use a computer?', 'B: No, I can\'t.', 'C: I can. It\'s easy.', 'D: And it\'s fun, too.',
                       'A: Can you use a computer?', 'B: No, I can\'t.', 'A: Would you like to?', 'B: Oh, yes! I\'d love to.']),
          ]),
        L(2, 'Pen friends', '77', '121',
          summary='أربعة إعلانات لأصدقاء مراسلة (رنا من كندا، جوش من أمريكا، هانز من ألمانيا، نسرين من الهند) وقراءتها بسرعة لاستخراج المعلومات.',
          obj=['أن يقرأ الطالب بسرعة ويستخرج المعلومات باستخدام القرائن.', 'أن يختار صديق مراسلة ويبرر اختياره.'],
          lang='I\'m looking for a pen friend. I\'d like a pen friend anywhere in the world. When I grow up, I want to be a doctor.',
          vocab=['polar bear', 'surfboard', 'riding the waves', 'surfing the Net', 'mall', 'pastime', 'grow up'],
          sections=[
              S('tip', 'Reading tip 2', 'SB 77',
                body='To find information quickly, look for clues in the questions.\n1 What are their names? What do people\'s names begin with? (a capital letter)\n'
                     '2 Are they boys or girls? Look for words like boy, girl, he, she.\n3 How old are they? Look for a number.\n'
                     '4 Which countries are they from? What do names of countries begin with?'),
              S('reading', 'Will you be my pen friend?', 'SB 77 · A',
                items=['My name is Rona. I\'m looking for a pen friend. I\'d like her to be a girl like myself, but a little bit older. I\'m eleven and I\'m Canadian. '
                       'Our country is very big, but not many people live here. Maybe that\'s because the winters are very, very cold. I like taking photographs. '
                       'In fact, it\'s my main pastime. Last winter, I took a photograph of a polar bear. I\'m sending it to the magazine. I hope they print it.',
                       'I\'m Josh. I live in California on the south-west coast of America. I\'m thirteen years old. I\'d like a pen friend anywhere in the world, boy or girl. '
                       'I like riding the waves on my surfboard. When I\'m not doing that, I meet my friends at the mall. I also like cars, but I\'m too young to drive. '
                       'I can\'t wait until I\'m sixteen. Please write to me. I\'ll answer all letters.',
                       'My name is Hans. I live in Munich, a city in Germany. I have four sisters, two older than me and two younger. I\'m thirteen and I\'m the only boy '
                       'in the family. When I\'m not at school I spend a lot of time on my computer, playing computer games and surfing the internet. I also spend a lot of '
                       'time in the kitchen because I like cooking. Please write to me or, if you have a computer, send me an email.',
                       'I\'m a fourteen-year-old girl from Delhi, the capital of India. My name is Nasreen. I\'d like a pen friend from anywhere in the world. My pastimes are '
                       'listening to music, collecting stamps and growing flowers in the garden. When I grow up, I want to be a doctor. I also want to travel to other parts of the world.'],
                answers=['Rona – girl – 11 – Canada', 'Josh – boy – 13 – America (California)', 'Hans – boy – 13 – Germany (Munich)', 'Nasreen – girl – 14 – India (Delhi)']),
          ]),
        L(3, 'Keep listening!', '78', '122', tracks=[62],
          summary='ثلاثة أشخاص يتحدثون في الراديو عن الطعام، والسيارات والطائرات، والهواتف المحمولة، ونصيحة الاستماع المتواصل.',
          obj=['أن يستمر الطالب في الاستماع حتى لو لم يفهم كلمة.', 'أن يدوّن الإيجابيات والسلبيات ويعبّر عن رأيه.'],
          lang='You\'re not listening to me, Ahmed. Yes, I am, sir. What did you say? Can I have a mobile phone, Dad?',
          vocab=['good points', 'bad points', 'mobile phone', 'information', 'radio'],
          sections=[
              S('tip', 'Listening tip 1', 'SB 78',
                body='Listening can be hard work. You have to do it yourself. Nobody else can do it for you. Do you sometimes stop listening? Do you sometimes think of other things? '
                     'What do you expect to hear? Are there any clues? If you don\'t understand a word, or miss something, don\'t stop listening. Perhaps it won\'t matter. '
                     'Perhaps you can guess the word.'),
              S('exercise', 'Listen again. What do the speakers say about these things? Make notes.', 'SB 78 · C',
                items=['1 Food', '2 Cars, planes', '3 Mobile phones', '4 Information on TV, internet'],
                body='Good points / Bad points. What do you think about these things? Which of the speakers do you agree with?'),
          ]),
        L(4, 'A different kind of holiday', '79', '123',
          summary='قصة رجل يقضي عطلته في العمادية بدهوك، فيهاجمه كلب فيسقط من فوق الجبل ويستيقظ في سيارة إسعاف.',
          obj=['أن يتنبأ الطالب بمحتوى القصة من العنوان والصور.', 'أن يقرأ بسرعة دون التوقف عند الكلمات الصعبة.'],
          lang='Last summer, I went to Amadiya in Duhok. It was a holiday I\'ll never forget!',
          vocab=['province', 'valley', 'scenery', 'barking', 'rushing', 'hillside', 'steep', 'roll'],
          sections=[
              S('tip', 'Reading tip 3', 'SB 79',
                body='Before you start reading, ask yourself: What is it about? Are there any clues in the title? Are there any pictures? Then read the story quite quickly '
                     'and check your ideas. If you don\'t know the meaning of some words, don\'t stop. Keep reading!'),
              S('reading', 'Look at the pictures and talk about your ideas. Then read quickly and check.', 'SB 79 · A',
                body='I usually go on holiday to a different province in my country, Iraq, that I\'ve never been to before. Last summer, I went to Amadiya in Duhok. '
                     'It was a holiday I\'ll never forget!\n'
                     'One day, I was driving my car high up in the mountains. When I saw a parking place, I stopped the car and got out to look at the view. I walked to the edge '
                     'of the road and looked down into the valley below. The view was lovely. I was enjoying the scenery and the quiet, when I heard a dog barking. The next thing '
                     'I knew, a huge dog was rushing at me. I stepped back, of course, and suddenly I was falling, falling down the hillside. Over and over I rolled, hitting rocks, '
                     'stones and trees. I tried to stop myself but the hill was too steep. I just fell faster and faster. This is it, I thought. I\'ll be dead soon. Then everything went black.\n'
                     '… \'Is he dead?\' I asked. \'Where are we going? Where are you taking me?\' I shouted. \'Calm down! Calm down!\' said one of the men. \'To hospital,\' said the other man. '
                     'The hospital! Everything went black again.',
                items=['Where is he going? What do you think happens next?'],
                answers=['To hospital, in an ambulance. (Read the rest of the story in the Activity Book.)']),
          ]),
        L(0, 'Extra activities (Units 5–8)', '', '124–127', kind='extra',
          summary='تمارين إضافية في كتاب النشاط لمراجعة الوحدات 5–8 قبل امتحان نهاية السنة.',
          obj=['أن يراجع الطالب قواعد ومفردات الفصل الثاني.'],
          sections=[S('text', 'Activity Book extra activities', 'AB 124–127',
                      body='Revision exercises for Units 5–8: present perfect with ever / never, comparatives and superlatives, linking words, '
                           'future continuous, reflexive pronouns and first conditional.')]),
    ],
)

BANK = bank(
    textbook=[
        ('How old is Rona? (eleven – thirteen)', 'Eleven.'),
        ('What is Rona\'s main pastime?', 'Taking photographs.'),
        ('Where does Josh live?', 'In California, on the south-west coast of America.'),
        ('Why can\'t Josh drive?', 'Because he is too young.'),
        ('How many sisters does Hans have?', 'Four sisters.'),
        ('Where does Nasreen come from?', 'From Delhi, the capital of India.'),
        ('What does Nasreen want to be when she grows up? (a doctor – a teacher)', 'A doctor.'),
        ('Where did the man go on holiday last summer?', 'To Amadiya in Duhok.'),
        ('What rushed at the man in the mountains? (a huge dog – a wolf)', 'A huge dog.'),
        ('Where did the men take him?', 'To hospital.'),
    ],
    grammar=[
        ('Can you use a computer? (Answer with Yes)', 'Yes, I can.', 'short answers'),
        ('Have you ever ridden a camel? (Answer with No)', 'No, I haven\'t.', 'short answers'),
        ('Nasreen is (old) than Rona. (Correct)', 'Nasreen is older than Rona.', 'comparative'),
        ('I was enjoying the view when I (hear) a dog. (Correct)', 'I was enjoying the view when I heard a dog.', 'past continuous'),
        ('I tried to stop (me). (Correct)', 'I tried to stop myself.', 'reflexive'),
        ('If you write to me, I (answer) your letter. (Correct)', 'If you write to me, I will answer your letter.', 'conditional'),
        ('Josh can drive a car. (Negative)', 'Josh can\'t drive a car.', 'negative'),
        ('like – Would – to – you – pen friend – a – have? (re - order)', 'Would you like to have a pen friend?', 're-order'),
    ],
    vocabulary=[
        ('Rona took a photograph of a ' + B + ' bear.', 'polar'),
        ('Josh rides the waves on his ' + B + '.', 'surfboard'),
        ('Low land between two mountains is a ' + B + '.', 'valley'),
        ('The hill was too ' + B + ', so he fell faster and faster.', 'steep'),
        ('Iraq has eighteen ' + B + ', such as Duhok and Babil.', 'provinces'),
        ('A big shopping centre is a ' + B + '.', 'mall'),
    ],
    story=[],
    writing=[
        ('Write a reply to one of the pen-friend adverts (Rona, Josh, Hans or Nasreen).',
         'Dear Nasreen, I read your advert in the magazine. My name is Zainab and I\'m thirteen. I live in Hilla, near Babylon. '
         'Like you, I enjoy collecting stamps and listening to music. I want to be a doctor, too. Would you like to be my pen friend? Please write soon. Zainab'),
        ('Write a paragraph about a holiday you will never forget.', ''),
    ],
    punctuation=[
        ('can you use a computer', 'Can you use a computer?'),
        ('nasreen lives in delhi india', 'Nasreen lives in Delhi, India.'),
        ('last summer i went to amadiya in duhok', 'Last summer I went to Amadiya in Duhok.'),
    ],
)
