from dsl import BLANK, L, S, bank, unit

B = BLANK

UNIT = unit(
    3, 'What have you done today?',
    sb='26–37', ab='40–57',
    lexical=['Chores and jobs around the house', 'Feelings and moods', 'Technology and simple inventions'],
    communicative=['Talking about things you have done recently', 'Asking how people are: What\'s the matter?',
                   'Talking about how people do things', 'Project work: My moods and feelings',
                   'Reading for enjoyment: The bear that wasn\'t a bear'],
    skills=['Listening to a song and a story', 'Reading for gist and reference words',
            'Ordering pictures to tell a story', 'Writing a story'],
    grammar=['Present perfect tense (have / has + past participle)', 'Questions and short answers in the present perfect',
             'Adverbs of manner'],
    pronunciation=['Past tense endings /d/ /ɪd/ /t/', 'Intonation and stress'],
    objectives={
        'listening': 'Listen to a song, conversations about feelings and a traditional story.',
        'speaking': 'Ask and answer about things you have / haven\'t done and about how people feel.',
        'reading': 'Read about chores around the world, a simple invention and a story about respecting older people.',
        'writing': 'Write sentences with adverbs of manner and write a story from pictures.',
        'mixed': 'Make a poster about your moods and feelings and present it to the class.',
    },
    overview='تتناول الوحدة زمن المضارع التام للحديث عن أعمال أُنجزت اليوم أو للتو، والأعمال المنزلية وتقاسمها، '
             'والتعبير عن المشاعر (What\'s the matter?)، وظروف الكيفية (beautifully, slowly, well)، '
             'وقصصاً عن الثعلب الجائع والراعي الكذاب، وقصة «الدب الذي لم يكن دباً».',
    lessons=[
        L(1, "I've finished my work", '26', '40–41', tracks=[24],
          summary='أغنية عن إنجاز الأعمال المنزلية، وتقديم زمن المضارع التام وتصريف الفعل الثالث.',
          obj=['أن يتعرف الطالب على تكوين المضارع التام: have / has + التصريف الثالث.',
               'أن يستخرج التصريف الثالث للأفعال من الأغنية.', 'أن يميز الأفعال المنتظمة من الشاذة.'],
          lang='I\'ve cleaned the windows. He has not washed the car. Is there anything else you want me to do?',
          vocab=['sweep', 'path', 'paint', 'tidy', 'water the plants', 'past participle'],
          sections=[
              S('reading', 'Sing a song.', 'SB 26 · A',
                body='I\'ve cleaned the windows and washed the floor.\nI\'ve swept the path and painted the door.\n'
                     'Is there anything else you want me to do?\nI\'ve finished my work and want something new.\n\n'
                     'I\'ve tidied my garden and watered the plants.\nI\'ve talked to my uncles and talked to my aunts.\n'
                     'Is there anything else you want me to do?\nI\'ve finished my work and want something new.'),
              S('grammar', 'Present perfect tense', 'SB 26 · B',
                body='We make the present perfect tense like this: have / has + the past participle of the verb.\n'
                     'We use it to talk about things that have happened just now, today, this week, this month or this year.',
                items=['How many different past participles can you find in the song?',
                       'What do you add to the verb to make a regular past participle?',
                       'Two past participles in the song are different. Did you find them?'],
                answers=['cleaned, washed, swept, painted, finished, tidied, watered, talked (8).', '-ed (or -d).',
                         'swept (sweep) and … the irregular forms; regular verbs add -ed.']),
          ]),
        L(2, 'Many hands make light work', '27', '42–43', tracks=[25],
          summary='نص عن مساعدة الأطفال في الأعمال المنزلية حول العالم: الطلاب في اليابان ينظفون صفوفهم، وسكان رواندا ينظفون بلدهم يوماً كل شهر.',
          obj=['أن يقرأ الطالب نصاً ويحدد ما تعود إليه الكلمات المظللة.', 'أن يعبّر عن رأيه في تقاسم الأعمال.'],
          lang='Have you done your chores? Yes, father. I\'ve made my bed, I\'ve swept the floor and I\'ve done my homework.',
          vocab=['chores', 'complain', 'excuses', 'fair', 'share', 'responsible', 'advantage', 'rubbish', 'sweep'],
          sections=[
              S('reading', 'Listen and read. Then answer the question below.', 'SB 27 · A',
                body='"Have you done your chores?" "Yes, father. I\'ve made my bed, I\'ve swept the floor and I\'ve done my homework. Can I go out with my friends now?"\n'
                     'Does this conversation sound familiar? Every day, children all over the world help their families with jobs around the house. '
                     'Sometimes children complain or make excuses, but it\'s only fair to share the work.\n'
                     'Doing chores at home is one way that children help. But did you know that children in Japan clean their classrooms at the end of every '
                     'school day? They don\'t just tidy up and throw away the rubbish – they sweep, clean and tidy every day, but only for fifteen minutes. '
                     'Many hands make light work.\n'
                     'Many Japanese people think this is a good idea. They say it teaches children to be responsible. The children know that they have to clean '
                     'anything that is dirty – they are responsible for this. Another advantage is that it teaches students to work as a team. For example, '
                     'they need to agree who is going to sweep the floor and who is going to clean the desks. What do you think? Is this a good idea?\n'
                     'Cleaning the classroom is one thing. But what about cleaning the whole country? This is what the people of Rwanda do. One day, every single '
                     'month, everyone between the ages of 18 and 65 comes out of their houses to pick up rubbish and sweep the streets. Do you think this should happen '
                     'in your country?\nChores aren\'t always fun, but they need to be done. If we all help, we can do the work quickly.',
                items=['Who do the highlighted words refer to?', 'What chores do you do at home?',
                       'Do you think children in your school should clean the classrooms?',
                       'Do you think people in your country should clean the streets?'],
                answers=['They refer to the children / the Japanese people / the people of Rwanda.', 'e.g. I make my bed and I wash the dishes.',
                         'e.g. Yes, because it teaches us to be responsible and to work as a team.', 'e.g. Yes, I do.']),
          ]),
        L(3, 'Good Gwen and Lazy Len', '28', '44–45', tracks=[26],
          summary='عائلة آرتشر في إنكلترا: غوين البنت المجتهدة أنجزت أعمالها، ولين الكسول لم يفعل شيئاً فحُرم من التلفاز.',
          obj=['أن يسأل الطالب ويجيب بالمضارع التام: Have you …? Yes, I have. / No, I haven\'t.',
               'أن يستخدم الاختصارات I\'ve و I haven\'t.'],
          lang='Have you washed the vegetables? Yes, I have. Has Len washed the car? No, he hasn\'t.',
          vocab=['pocket money', 'lazy', 'bowl', 'vegetables', 'water the garden', 'tidy your room'],
          sections=[
              S('dialogue', 'Listen and read. Answer the questions. Then read aloud.', 'SB 28 · A',
                body='The Archers live in England. They have two children. Gwen is their daughter and Len is their son. Gwen is fifteen years old and '
                     'Len is thirteen. Mr and Mrs Archer have asked their children to do some work in the house.',
                items=['Gwen: I\'ve cooked the rice, Mummy. What next?', 'Mrs Archer: Have you washed the vegetables?',
                       'Gwen: Yes, I have. And I\'ve put them in a bowl.', 'Mrs Archer: Thank you, Gwen.',
                       'Gwen: And I\'ve cooked the chicken.',
                       'Mrs Archer: Thank you, Gwen. You\'re a very good girl. Here\'s your pocket money. You can go to the shops.',
                       'Gwen: Thank you, Mummy.',
                       'Mr Archer: Have you watered the garden, Len?', 'Len: No, I haven\'t. Sorry.',
                       'Mr Archer: Have you tidied your room?', 'Len: No, I haven\'t.',
                       'Mr Archer: Have you washed the car?', 'Len: No, I haven\'t.',
                       'Mr Archer: You\'re a lazy boy, Len. You haven\'t helped today. So, no television.',
                       'Len: Dad! I haven\'t watched television all week!']),
              S('exercise', 'Answer the questions.', 'SB 28',
                items=['What can Gwen do? Why?', 'What can\'t Len do? Why?', 'How old is Gwen?', 'Has Gwen cooked the chicken?', 'Has Len washed the car?'],
                answers=['She can go to the shops, because she has helped (cooked the rice and chicken, washed the vegetables).',
                         'He can\'t watch television, because he hasn\'t helped today.', 'She is fifteen years old.',
                         'Yes, she has.', 'No, he hasn\'t.']),
              S('grammar', 'Questions and short answers', 'SB 28',
                items=['I\'ve cooked = I have cooked', 'I haven\'t washed = I have not washed',
                       'Has Gwen cooked the chicken? Yes, she has.', 'Has Len washed the car? No, he hasn\'t.']),
          ]),
        L(4, 'The Hippo Roller', '29', '46–47', tracks=[27],
          summary='نص عن اختراع بسيط يحل مشكلة نقل الماء: برميل يُدحرج كعربة يد بدلاً من حمله على الرأس.',
          obj=['أن يقرأ الطالب نصاً عن المشكلة والفكرة والحل.', 'أن يشرح كيف يسهّل الاختراع الحياة.'],
          lang='How does the Hippo Roller make life easier? The best ideas are often the simplest.',
          vocab=['technology', 'invention', 'gadget', 'container', 'wheelbarrow', 'combine', 'solution', 'distance', 'heavy'],
          sections=[
              S('reading', 'Listen and read. Then answer the questions.', 'SB 29 · A',
                body='When we talk about technology, we often think about phones or computers. We imagine inventions and gadgets that are incredibly complicated '
                     'that need years of research. However, that\'s not always true. Some of the best ideas can often be the simplest. Let\'s look at one example.\n'
                     'The problem: Every morning, women and children in many parts of the world walk long distances to collect water for their families. This is a very '
                     'important chore. We all need water to wash, to cook and to clean. The problem is water is heavy and is difficult to carry. Traditionally, women and '
                     'children carry large water containers on their heads – that\'s not easy to do!\n'
                     'The idea: We do the same things every single day, but sometimes it\'s important to take a step back and ask ourselves: Is there a better way? One way '
                     'to develop new ideas is to combine two inventions. For example, we use wheelbarrows to carry heavy things. Why don\'t we turn the water container into a wheelbarrow?\n'
                     'The solution: The Hippo Roller is a way of carrying water. Instead of carrying the water on their heads, people can push or pull the water container along '
                     'the ground. Remember, the best ideas are often the simplest.',
                items=['What is this? Who uses it?', 'How does the Hippo Roller make life easier?', 'Why is carrying water difficult?'],
                answers=['It is the Hippo Roller. Women and children who collect water use it.',
                         'People can roll / push the water along the ground instead of carrying it on their heads.',
                         'Because water is heavy.']),
          ]),
        L(5, "What's the matter?", '30', '48–49', tracks=[28],
          summary='السؤال عن مشاعر الآخرين وأسبابها مع المضارع التام: ?What\'s the matter / Why are you upset.',
          obj=['أن يسأل الطالب عن الحال والمشاعر.', 'أن يعلل المشاعر بجملة في المضارع التام.'],
          lang='What\'s the matter, Yassir? Why are you so happy, Muna? Dad phoned. He\'s bought me a new computer.',
          vocab=['angry', 'upset', 'frightened', 'excited', 'worried', 'sad', 'happy', 'sick', 'ghost story'],
          sections=[
              S('exercise', 'What are they saying? Read and work it out.', 'SB 30 · A',
                items=['What\'s the matter, Yassir?', 'Why are you so happy, Muna?', 'What\'s wrong, Laith? Why are you angry?',
                       'Tamara, why are you upset?', 'Salman, what\'s the matter? Why are you frightened?',
                       'What is it, Zeena? Why are you so excited?', 'Noora, what\'s the matter? Why are you sad?',
                       'What\'s the matter, Jack? Why are you worried?'],
                answers=['I\'ve just read a ghost story. (frightened)', 'Daddy has given me a present.',
                         'Somebody has drunk all the lemonade.', 'Ahmed has gone to the beach without me.',
                         'I\'ve just read a ghost story.', 'Dad phoned. He\'s bought me a new computer.',
                         'Somebody has taken my elephant.', 'I\'ve forgotten my English books.',
                         '(Also: I feel sick. I\'ve eaten too much chocolate.) — listen and check.']),
          ]),
        L(6, 'Helping Gran', '31', '50–51', tracks=[29],
          summary='تساعد نور جدتها في إجراء مكالمة فيديو، ثم تكتشف أن جدتها حاصلة على ميدالية ذهبية لإسهامها في الرياضيات.',
          obj=['أن يقرأ الطالب قصة ويستنتج مشاعر الشخصيات.', 'أن يناقش احترام كبار السن.'],
          lang='Noor was helping her grandmother make a video call. She only saw an old woman who didn\'t know how to make a video call.',
          vocab=['video call', 'patiently', 'anxious', 'nervous', 'link', 'medal', 'contribution', 'sharp mind', 'embarrassed'],
          sections=[
              S('reading', 'Listen, read and answer the question.', 'SB 31 · A',
                body='Noor was helping her grandmother make a video call, but it wasn\'t going very well. Gran was asking lots of questions. \'What do I speak into?\'\n'
                     '\'Just speak normally,\' Noor said patiently, trying to sound calm.\n\'I need to tidy up. I don\'t want my house to be a mess,\' said Gran as she picked up the books on the table.\n'
                     '\'It\'s fine, Gran. She can only see the room behind you.\' Noor giggled.\n\'Oh, OK,\' Gran said, pushing the books behind the laptop. \'But how do I know I\'m calling the right person?\' '
                     'Gran was getting a little anxious. \'Do I have a link? Where\'s my link? I don\'t have a link, do I?\' Gran was sounding very nervous now.\n'
                     'Luckily, the computer started making a ringing noise. Phew! thought Noor.\n\'Hello, hello? She can\'t hear me. What\'s the matter?\' asked Gran. '
                     'Noor moved Gran\'s finger and helped her click on the Answer button.\n\'Mum, move the screen. I can only see the top of your head,\' said Aunt Dana. '
                     'Gran looked at Noor who quickly moved the screen.\n'
                     'As Gran was talking, Noor looked around the room and found a box. She opened it and saw a big gold medal. On one side it said: Awarded to Mariyam Hussain Khalil '
                     'for her contribution to mathematics.\n'
                     'Noor felt embarrassed. When she looked at Gran she saw an old woman who couldn\'t use a computer. She didn\'t see the strong woman with the sharp mind. '
                     '\'I can only hope I will be as successful as her,\' she thought.',
                items=['Why does Gran need Noor\'s help?', 'What did Noor find in the box?', 'Why did Noor feel embarrassed?', 'Was Noor a good helper? Why?'],
                answers=['Because she doesn\'t know how to make a video call.', 'A big gold medal (for Gran\'s contribution to mathematics).',
                         'Because she only saw an old woman who couldn\'t use a computer, not the strong woman with a sharp mind.',
                         'Yes – she was patient and calm and helped Gran answer the call.']),
          ]),
        L(7, 'The hungry fox', '32', '52–53', tracks=[30],
          summary='قصة الثعلب الماكر الذي خدع الطائر بمدح غنائه حتى طار وترك اللحم. وتقديم ظروف الكيفية.',
          obj=['أن يقرأ الطالب القصة ويجيب عن أسئلتها.', 'أن يكوّن ظروف الكيفية بإضافة ly.', 'أن يعرف الظروف الشاذة (fast, well).'],
          lang='The bird sang beautifully. The fox laughed loudly. He was angry. He shouted angrily.',
          vocab=['shed', 'politely', 'angrily', 'slowly', 'beautifully', 'loudly', 'quickly', 'meat'],
          sections=[
              S('reading', 'Read the story and answer the questions.', 'SB 32 · A',
                body='One day, a fox was looking for food on a farm. He saw a bird on a shed. \'Hello,\' said the fox. \'I\'m hungry. Have you seen the chickens?\'\n'
                     '\'No, I haven\'t. They\'re my friends. Go away!\' said the bird angrily.\n'
                     'The fox saw some meat under the bird\'s foot. \'Can I have some meat, please?\' he asked politely. \'I\'m very, very hungry. I haven\'t eaten today.\'\n'
                     '\'No, you can\'t. It\'s mine,\' said the bird.\n'
                     'The fox thought for a minute. \'Um – Have you sung today?\' asked the fox slowly. \'I haven\'t heard you. They tell me you can sing very well.\'\n'
                     '\'That\'s right,\' said the bird.\n\'Sing for me, please,\' said the fox. \'All right,\' said the bird, and began to sing.\n'
                     '\'You sing beautifully,\' said the fox. \'Can you sing from that tree?\'\n'
                     '\'Thank you,\' said the bird, and flew up to the tree. The fox picked up the meat quickly and ran away, laughing loudly.',
                items=['Why did the fox want to find the chickens?', 'What did the fox tell the bird? Do you believe the fox?', 'Why was the fox laughing?'],
                answers=['Because he was hungry and wanted to eat them.', 'He said the bird sings very well / beautifully. No – he wanted the meat.',
                         'Because he tricked the bird and got the meat.']),
              S('grammar', 'Adverbs of manner', 'SB 32 · B',
                body='Adverbs of manner tell us how somebody does something. We add -ly to the adjective to make most of them.\n'
                     'Be careful! y sometimes changes to i: He was angry. He shouted angrily.',
                items=['The bird\'s song was beautiful. → The bird sang beautifully.', 'The fox had a loud laugh. → The fox laughed loudly.',
                       'Different adverbs: He has a fast car. He drives fast.', 'She is a good singer. She sings well.']),
          ]),
        L(8, 'Once upon a time', '33', '54–55', tracks=[31],
          summary='قصة الراعي الكذاب الذي صاح «ذئب!» مرات عديدة مازحاً، فلم يصدقه أحد عندما جاء الذئب حقاً.',
          obj=['أن يرتب الطالب صور القصة حسب ما يسمع.', 'أن يستنتج معاني الكلمات.', 'أن يستخلص العبرة من القصة.'],
          lang='A wolf! A wolf! We don\'t believe you. That\'s not funny.',
          vocab=['shepherd', 'sheep', 'wolf', 'bored', 'funny', 'dead', 'lie'],
          sections=[
              S('exercise', 'Look at the pictures. Do you know this story? Listen and put the pictures in order.', 'SB 33 · A',
                body='A young shepherd looked after the sheep near the village. He was bored, so he shouted "A wolf! A wolf!" The villagers ran to help, but there was no wolf. '
                     'The boy laughed. He did it again: "A wolf!" – "Not again!" said the people. "That\'s not funny." Then one day a wolf really came. The boy shouted, '
                     'but the people said, "We don\'t believe you." Nobody came, and the wolf killed the sheep.'),
              S('vocabulary', 'What do you think these words mean?', 'SB 33 · B',
                items=['shepherd', 'sheep', 'bored', 'funny', 'wolf', 'dead'],
                answers=['shepherd: a person who looks after sheep', 'sheep: a farm animal that gives us wool',
                         'bored: not interested; nothing to do', 'funny: makes you laugh', 'wolf: a wild animal like a big dog',
                         'dead: not alive']),
              S('exercise', 'Which of these does the story tell you?', 'SB 33 · C',
                items=['Do not laugh at people.', 'Do not tell a lie.', 'Wolves are dangerous.'], answers=['Do not tell a lie.']),
          ]),
        L(0, 'Round up', '34', '56', kind='roundUp',
          summary='مراجعة الوحدة: المضارع التام، السؤال عن المشاعر، ظروف الكيفية.',
          obj=['أن يراجع الطالب لغة الوحدة الثالثة.'],
          sections=[
              S('grammar', 'Now you can do these things', 'SB 34',
                items=['Talk about things you have done or not done recently: I\'ve just finished my dinner. She hasn\'t seen her friend for a long time. We haven\'t finished our homework.',
                       'Ask and answer questions about things you have done: Have you played a computer game this week? Yes, I have. / Have you watched television today? No, I haven\'t.',
                       'Ask questions about how people are: What\'s the matter? What\'s wrong? What is it? Why are you so sad?',
                       'Talk about how people do things: Huda sings beautifully. Ahmed speaks English well. He walked home slowly.']),
          ]),
        L(0, "The bear that wasn't a bear", '35', '57', kind='story', tracks=[32],
          summary='ثلاث فتيات يخيّمن في الغابة ويسمعن صوت خدش خارج الخيمة طوال الليل، فيظنن أنه دب، وفي الصباح لا يجدن أي أثر لحيوان.',
          obj=['أن يقرأ الطالب القصة للمتعة ويجيب عن أسئلتها.'],
          vocab=['camping', 'woods', 'tent', 'scratch', 'whisper', 'nervously', 'tightly', 'sign'],
          sections=[
              S('reading', 'Listen, read and find out.', 'SB 35',
                body='Rachel, Molly and Helen were camping in the woods. It was dark and windy outside, and the girls felt a little scared. But none of them wanted to say how '
                     'they really felt. Instead they laughed and joked nervously.\n\'Listen,\' said Helen. \'It\'s just started to rain.\'\n'
                     '\'It\'s OK, we\'ll stay in the tent. It\'s nice and dry in here,\' Molly replied.\n\'Yes, we\'re all safe here,\' said Rachel. The two others agreed.\n'
                     'Suddenly, the girls stopped laughing and joking. They looked at each other. \'Did you hear that?\' they all asked at the same time. There was something outside! '
                     'They could hear a \'scratch, scratch\' sound. It was getting louder and louder.\n\'Is it a mouse?\' asked Molly. \'No, it\'s bigger,\' said Helen. '
                     '\'Maybe it\'s a fox,\' said Rachel, sounding unsure. The noise was getting louder and louder.\n'
                     '\'It\'s looking for food,\' said Molly. \'But all our food is inside the tent with us!\' \'It\'s a bear!\' Helen whispered loudly. She looked very scared now. '
                     'The three girls held hands tightly.\n\'Scratch, scratch …\' \'Maybe one of us should go outside and look,\' said Molly. They all agreed that was a very good idea. '
                     '\'I don\'t want to go outside. The bear might eat me!\' cried Helen. The other girls were thinking the same thing. Instead, all three girls sat in the tent, '
                     'listening to the scratching sound get louder and louder. All three got more and more scared.\n'
                     'When morning came, the rain and the wind stopped. Slowly, very slowly, Rachel looked out of the tent. She didn\'t see any sign of a bear, or a fox or even a mouse.',
                items=['Why are the girls scared?', 'What made the noise?', 'What was making the noise?'],
                answers=['Because it was dark and windy, and they heard a scratching sound outside.',
                         'They thought it was a mouse, a fox or a bear – but there was no animal.',
                         'Probably the wind and the rain (e.g. a branch scratching the tent).']),
          ]),
        L(2, 'My moods and feelings', '36–37', '', kind='project',
          summary='مشروع: ملصق عن المزاج والمشاعر — الأشياء التي أستمتع بها، والأعمال المنزلية وما أشعر به نحوها.',
          obj=['أن يصمم الطالب ملصقاً يعبّر فيه عن هواياته ومشاعره.', 'أن يعرض ملصقه أمام الصف.'],
          sections=[
              S('text', 'Make a poster about your moods and your feelings. Make notes.', 'SB 36–37',
                items=['Things I enjoy: I love playing football! I feel relaxed when I\'m making things. Baking is my favourite hobby!',
                       'I enjoy learning the guitar. It\'s a lot of fun. I like to learn how things work.',
                       'My chores make me feel …: A lot of people hate doing the washing-up, but I really like to do this. I feel great when I help my parents.',
                       'I usually have to set the table every day. It\'s so boring! But I really like to eat the food when it\'s ready.',
                       'Present your poster to the class.']),
          ]),
    ],
)

BANK = bank(
    textbook=[
        ('Where do the Archers live?', 'They live in England.'),
        ('How old is Gwen? (fifteen – thirteen)', 'Fifteen.'),
        ('Has Len washed the car?', 'No, he hasn\'t.'),
        ('Why can\'t Len watch television?', 'Because he hasn\'t helped today.'),
        ('What did Mrs Archer give Gwen?', 'Her pocket money.'),
        ('What do children in Japan do at the end of every school day?', 'They clean their classrooms.'),
        ('How long do Japanese children clean their classrooms? (fifteen minutes – one hour)', 'Fifteen minutes.'),
        ('What do the people of Rwanda do one day every month?', 'They pick up rubbish and sweep the streets.'),
        ('Why do Japanese people think cleaning classrooms is a good idea?', 'It teaches children to be responsible and to work as a team.'),
        ('What is the Hippo Roller?', 'It is a way of carrying water.'),
        ('Why is carrying water difficult?', 'Because water is heavy.'),
        ('Who was helping Gran make a video call? (Noor – Dana)', 'Noor.'),
        ('What did Noor find in the box?', 'A big gold medal.'),
        ('Gran got a medal for her contribution to ' + B + '.', 'mathematics'),
        ('What did the fox see under the bird\'s foot?', 'Some meat.'),
        ('How did the bird sing? (badly – beautifully)', 'Beautifully.'),
        ('Why did the fox laugh?', 'Because he got the meat from the bird.'),
        ('What does the shepherd story tell you?', 'Do not tell a lie.'),
        ('Who looks after sheep?', 'A shepherd.'),
    ],
    grammar=[
        ('He has (give) his daughter a present. (Correct)', 'He has given his daughter a present.', 'present perfect'),
        ('I have (clean) the windows. (Correct)', 'I have cleaned the windows.', 'present perfect'),
        ('She has (write) a story. (Correct)', 'She has written a story.', 'present perfect'),
        ('Ahmed has gone to the park. (Negative)', 'Ahmed hasn\'t gone to the park.', 'negative'),
        ('Gwen has cooked the chicken. (Negative)', 'Gwen hasn\'t cooked the chicken.', 'negative'),
        ('Len has washed the car. (Make a question)', 'Has Len washed the car?', 'question'),
        ('Have you tidied your room? (Answer with No)', 'No, I haven\'t.', 'short answers'),
        ('Gwen ' + B + ' done her homework. (has – have)', 'has', 'present perfect'),
        ('The bird sang (beautiful – beautifully).', 'beautifully', 'adverbs'),
        ('He shouted (angry). (Correct)', 'He shouted angrily.', 'adverbs'),
        ('She is a good singer. She sings (good – well).', 'well', 'adverbs'),
        ('He drives (fast – fastly).', 'fast', 'adverbs'),
        ('carefully – does – Gwen – homework – her. (re - order)', 'Gwen does her homework carefully.', 're-order'),
        ('just – I\'ve – my – finished – dinner. (re - order)', 'I\'ve just finished my dinner.', 're-order'),
        ('The fox run away quickly. (past simple tense)', 'The fox ran away quickly.', 'past simple'),
        ('Noor help her grandmother. (past simple tense)', 'Noor helped her grandmother.', 'past simple'),
    ],
    vocabulary=[
        ('Gwen always does her homework ' + B, 'carefully'),
        ('Jobs around the house are called ' + B + '.', 'chores'),
        ('Len doesn\'t help. He is a ' + B + ' boy.', 'lazy'),
        ('The money parents give children every week is ' + B + ' money.', 'pocket'),
        ('A person who looks after sheep is a ' + B + '.', 'shepherd'),
        ('Gran got a gold ' + B + ' for mathematics.', 'medal'),
        ('We use a ' + B + ' to carry heavy things in the garden.', 'wheelbarrow'),
        ('Children in Japan throw away the ' + B + ' every day.', 'rubbish'),
        ('"I\'ve forgotten my books!" Jack is ' + B + '.', 'worried'),
        ('The fox asked ' + B + ', "Can I have some meat, please?"', 'politely'),
        ('Many hands make ' + B + ' work.', 'light'),
        ('The girls slept in a ' + B + ' in the woods.', 'tent'),
    ],
    story=[
        ('Who are the characters in the story "The bear that wasn\'t a bear"?', 'Rachel, Molly and Helen.'),
        ('The three girls were nervous because they were ' + B, 'camping in the woods at night (it was dark and windy)'),
        ('Where were the girls camping? (in the woods – on the beach)', 'In the woods.'),
        ('What sound did the girls hear?', 'A "scratch, scratch" sound.'),
        ('Helen thought it was a ' + B + '.', 'bear'),
        ('One of the girls went outside to look. (True / False)', 'False – they all stayed in the tent.'),
        ('Where was all their food?', 'Inside the tent with them.'),
        ('What did Rachel see in the morning?', 'She didn\'t see any sign of a bear, a fox or a mouse.'),
        ('The girls held hands ' + B + '. (tightly – slowly)', 'tightly'),
        ('What is the story about?', 'Three girls are camping at night when they hear a noise outside their tent.'),
        ('Why were the girls nervous?', 'They heard strange noises outside the tent.'),
        ('Which animals did the girls think were making the scratching noise?', 'A mouse, a fox and a bear.'),
        ("Why didn't any of the girls want to look outside?", 'They were all too scared.'),
        ('What made the scratching noise?', 'It is not clear; it was probably a branch of a tree touching the tent.'),
    ],
    writing=[
        ('Write about the chores you do at home.',
         'I help my family every day. In the morning I make my bed and tidy my room. After lunch I wash the dishes with my sister. '
         'On Fridays I water the plants in the garden. Chores aren\'t always fun, but it\'s fair to share the work.'),
        ('Write about what you have done today.',
         'Today I have got up early and I have had breakfast with my family. I have gone to school and I have studied English. '
         'I have done my homework, but I haven\'t watched TV yet.'),
        ('Write a story using these words: desert – thirsty – water – snake – helicopter.', ''),
        ('Write a paragraph about your moods and feelings.', ''),
    ],
    punctuation=[
        ('have you done your homework', 'Have you done your homework?'),
        ('gwen and len live in england', 'Gwen and Len live in England.'),
        ('what\'s the matter yassir', 'What\'s the matter, Yassir?'),
        ('noor helped her gran', 'Noor helped her Gran.'),
        ('children in japan clean their classrooms', 'Children in Japan clean their classrooms.'),
    ],
    passages=[
        ('Zaid helps his mother',
         ['Zaid is fourteen years old. He lives in Najaf with his parents and his little sister, Rana. Every Friday Zaid helps',
          'his mother in the house. Today he has already swept the floor and cleaned the windows. He has also watered the',
          'plants in the garden. Rana has tidied her room, but she hasn\'t washed the dishes yet. Their mother is very happy,',
          'so she has given them some pocket money. They want to buy a new football.'],
         [('Zaid lives in ' + B + '.', 'Najaf'),
          ('Zaid helps his mother every Friday. (True / False)', 'True'),
          ('Rana is Zaid\'s (sister - cousin).', 'sister'),
          ('What has Zaid done today?', 'He has swept the floor, cleaned the windows and watered the plants.'),
          ('Rana has washed the dishes. (True / False)', 'False – she hasn\'t washed them yet.'),
          ('What do they want to buy?', 'A new football.')]),
    ],
)
