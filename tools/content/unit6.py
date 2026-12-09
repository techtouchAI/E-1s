from dsl import BLANK, L, S, bank, unit

B = BLANK

UNIT = unit(
    6, 'Friends abroad',
    sb='54–63', ab='84–101',
    lexical=['Pen friends and letters', 'Describing people: appearance and clothes', 'Food and table manners in Japan'],
    communicative=['Writing to a pen friend', 'Linking ideas with and, but, or, because, as well as',
                   'Formal introductions: How do you do?', 'Describing people', 'Reading for enjoyment: A wolf in the forest'],
    skills=['Reading a letter and a postcard', 'Listening to a conversation and an introduction',
            'Comparing customs in Japan and Iraq', 'Writing a letter / postcard'],
    grammar=['Linking words', 'Future continuous: will be + -ing', 'Frequency adverbs (revision)', 'Continuous tenses'],
    pronunciation=['Formal introductions', 'Nationalities', 'Recognising feelings from intonation'],
    objectives={
        'listening': 'Listen to introductions, a meal conversation and someone reading a postcard.',
        'speaking': 'Introduce people formally, describe people and compare customs.',
        'reading': 'Read a letter from a Japanese pen friend, a description, a story about Fuad in Japan and a postcard.',
        'writing': 'Write a letter to a pen friend and a postcard from a holiday.',
        'mixed': 'Make plans to find a pen friend and find out about his / her country.',
    },
    overview='تتناول الوحدة المراسلة مع صديق من بلد آخر: رسالة يوكي من اليابان، أدوات الربط، وصف الأشخاص، '
             'التعارف الرسمي (How do you do?)، رحلة فؤاد إلى اليابان وأول وجبة هناك، المستقبل المستمر، بطاقة بريدية من فؤاد، '
             'وقصة «ذئب في الغابة».',
    lessons=[
        L(1, 'A Japanese pen friend', '54', '84–85',
          summary='رسالة من يوكي، فتى ياباني عمره 13 سنة يسكن بلدة سوما، إلى فؤاد يعرّفه بنفسه وبلاده.',
          obj=['أن يقرأ الطالب رسالة شخصية ويستخرج المعلومات.', 'أن يعرف شكل الرسالة (العنوان، التاريخ، التحية، الخاتمة).',
               'أن يعبّر عن رغبته في صديق مراسلة.'],
          lang='Would you like to be my pen friend? I am a Japanese boy and I am thirteen years old. What is Iraq like?',
          vocab=['pen friend', 'advertise', 'magazine', 'pastimes', 'judo', 'baseball', 'traditional', 'play', 'wettest'],
          sections=[
              S('reading', 'Read the letter and answer the questions in your Activity Book.', 'SB 54 · A',
                body='PO Box 261, Soma, Honshu, Japan — 12th April\n\nDear Fuad,\n'
                     'I read your name in a magazine. Would you like to be my pen friend? I hope so. I am a Japanese boy and I am thirteen years old. As you can see, '
                     'I live in a small town called Soma. My house is very near the sea. My favourite pastimes are fishing and collecting stamps.\n'
                     'What is Iraq like? Japan is not very big, but it is very beautiful. There are a number of large cities as well as small towns and villages. We have many '
                     'mountains, rivers and lakes. Japan is very green because it rains a lot in summer. The wettest month is September. In winter, it is very cold, and sometimes it snows.\n'
                     'Would you like to visit Japan one day? There are lots of interesting things to see and do. For example, you can visit Disneyland, go to a baseball match or '
                     'learn to do judo. You can also visit lovely gardens or go to see a traditional Japanese play.\n'
                     'Please write and tell me all about yourself and your country.\nYours,\nYuki',
                items=['How did Yuki find Fuad\'s name?', 'How old is Yuki?', 'Where does Yuki live?', 'What are Yuki\'s favourite pastimes?',
                       'Why is Japan very green?', 'Which is the wettest month in Japan?', 'Would you like a pen friend? From which country? Why?'],
                answers=['He read it in a magazine (Fuad advertised for a pen friend).', 'He is thirteen years old.', 'In a small town called Soma, very near the sea.',
                         'Fishing and collecting stamps.', 'Because it rains a lot in summer.', 'September.', 'e.g. Yes – from Japan, because it is beautiful.']),
          ]),
        L(2, 'Linking things', '55', '86–87',
          summary='أدوات الربط and, but, or, because, as well as وتكوين جمل بها.',
          obj=['أن يستخدم الطالب أدوات الربط لربط الأفكار.', 'أن يكوّن جملاً عن نفسه بأدوات الربط.'],
          lang='I\'m tired as well as thirsty. I\'m thirsty because it\'s hot. I don\'t like carrots, but I love peas. You can have carrots or peas.',
          vocab=['and', 'but', 'or', 'because', 'as well as', 'carrots', 'peas', 'thirsty'],
          sections=[
              S('exercise', 'Match the sentences to the pictures.', 'SB 55 · A',
                items=['Today is hot and sunny.', 'I\'m tired as well as thirsty.', 'I\'m thirsty because it\'s hot.',
                       'I don\'t like carrots, but I love peas.', 'You can have carrots or peas.']),
              S('exercise', 'Make sentences about these things using the words in brackets.', 'SB 55 · B',
                items=['Say your three favourite foods. (and)', 'Say one sport you like and one sport you don\'t like. (but)', 'Offer your friend a drink. (or)',
                       'Say why you like a book or film. (because)', 'Say one hobby you enjoy and then add another. (as well as)'],
                answers=['I like rice, chicken and dates.', 'I like football, but I don\'t like tennis.', 'Would you like tea or juice?',
                         'I like this book because it is exciting.', 'I enjoy reading as well as drawing.']),
          ]),
        L(3, "Samar's pen friend", '56', '88–89', tracks=[44],
          summary='تكتب سمر رسالة إلى صديقتها الكندية جودي، وتسألها دانا كيف وجدتها وتريد صديقة مراسلة هي أيضاً.',
          obj=['أن يرتب الطالب أسئلة دانا في الحوار.', 'أن يستخدم الجنسيات (Canada → Canadian).'],
          lang='Who are you writing to? Where does she live? In Canada. She\'s Canadian. How did you find her?',
          vocab=['Canadian', 'advertise', 'magazine', 'all over the world'],
          sections=[
              S('dialogue', 'Read the conversation. What does Dana say? Put each phrase (a–i) in its place (1–9).', 'SB 56 · A',
                items=['Dana: (1) What are you doing, Samar?', 'Samar: I\'m writing a letter.', 'Dana: (2) Who are you writing to?', 'Samar: I\'m writing to Judy.',
                       'Dana: (3) Who\'s Judy?', 'Samar: She\'s my pen friend.', 'Dana: (4) Where does she live?', 'Samar: In Canada. She\'s Canadian.',
                       'Dana: (5) How did you find her?', 'Samar: I advertised in a magazine for a pen friend.', 'Dana: (6) Oh, can I do that, too?',
                       'Samar: Of course you can.', 'Dana: (7) Are those photographs of Canada?', 'Samar: Yes, they are. Judy sent them to me.',
                       'Dana: (8) And do all pen friends come from Canada?', 'Samar: Of course they don\'t. They come from countries all over the world.',
                       'Dana: (9) Have you got the name of the magazine?', 'Samar: Yes, I have. I\'ll get it for you.'],
                answers=['1 e  2 g  3 c  4 b  5 f  6 h  7 i  8 a  9 d — listen and check.']),
          ]),
        L(4, 'Which one is Yuki?', '57', '90–91',
          summary='يرسل يوكي وصفاً لنفسه ولوالديه حتى يتعرف عليهم فؤاد في المطار. وتقديم المستقبل المستمر.',
          obj=['أن يقرأ الطالب وصفاً ويتعرف على الأشخاص.', 'أن يصف الأشخاص (الطول، الشعر، الملابس).', 'أن يستخدم will be + ing.'],
          lang='I am quite short and I have short black hair. I will be wearing a T-shirt and a green jacket at the airport.',
          vocab=['short', 'tall', 'grey hair', 'glasses', 'dark suit', 'kimono', 'recognize', 'arrivals', 'plump', 'thin'],
          sections=[
              S('reading', 'Read and help Fuad find Yuki.', 'SB 57',
                body='Yuki sent this description to Fuad:\nI am quite short and I have short black hair. I will be wearing a T-shirt and a green jacket at the airport. '
                     'You will recognize my parents easily. My father is very tall and he has glasses. He always wears a dark suit. My mother is shorter than my father. '
                     'Her hair is grey. She always wears a kimono.',
                items=['What will Yuki be wearing at the airport?', 'What does Yuki\'s father look like?', 'What does Yuki\'s mother always wear?'],
                answers=['A T-shirt and a green jacket.', 'He is very tall and he has glasses. He always wears a dark suit.', 'A kimono.']),
          ]),
        L(5, 'Fuad meets Yuki', '58', '92–93', tracks=[46],
          summary='يلتقي فؤاد ووالده بيوكي وعائلته في المطار، ويتعرف على عمه الضخم الطيب وأخيه جيرو وأخته ريكو.',
          obj=['أن يؤدي الطالب التعارف الرسمي.', 'أن يقرأ عن عائلة يوكي ويصف أفرادها.'],
          lang='This is my father. Dad, this is Mr Salim and this is Fuad. How do you do? You are very welcome.',
          vocab=['introduce', 'How do you do?', 'welcome', 'noticed', 'signs', 'journey', 'afraid', 'opposite', 'quiet'],
          sections=[
              S('dialogue', 'Listen and read. Then practise the introductions.', 'SB 58 · A',
                items=['Yuki: Hello, are you Fuad?', 'Fuad: Yes. And you must be Yuki.', 'Yuki: Hello. Come and meet my parents.',
                       'Yuki: This is my father. Dad, this is Mr Salim and this is Fuad.', 'Fuad: How do you do, sir?',
                       'Mr Ono: How do you do? You are very welcome.']),
              S('reading', 'Fuad in Japan', 'SB 58 · B',
                body='Yuki introduced Fuad to his parents at the airport. Then they all went to Yuki\'s uncle\'s house by car. Yuki\'s father drove the car on the left. '
                     'On the way, Fuad noticed many other strange things. Some people were wearing traditional clothes. The signs above the shops were in Japanese. '
                     'Fuad could not understand a word, but it was a very interesting journey.\n'
                     'At the house, Fuad and his father met the rest of Yuki\'s family. Yuki\'s uncle is a huge man. At first, Fuad was a little afraid of him, but Mr Mitsubishi '
                     'was very kind and friendly. Yuki\'s brother, Giro, is sixteen. He is tall, thin and very quiet. His sister, Reiko, is the opposite. She is seven and she talks '
                     'a lot. She spoke to Fuad in Japanese because she does not speak English. She laughs a lot, too. Everyone was very friendly.',
                items=['On which side of the road did Yuki\'s father drive?', 'Why was Fuad afraid of Yuki\'s uncle at first?', 'Describe Giro.', 'Why did Reiko speak to Fuad in Japanese?'],
                answers=['On the left.', 'Because he is a huge man.', 'He is sixteen, tall, thin and very quiet.', 'Because she does not speak English.']),
          ]),
        L(6, "Fuad's first meal in Japan (Part A)", '59', '94–95', tracks=[47],
          summary='أول وجبة لفؤاد في اليابان: الجلوس على الأرض والأكل بالعيدان.',
          obj=['أن يقارن الطالب بين عادات الأكل في اليابان والعراق.'],
          lang='We don\'t sit on chairs when we eat. We kneel on the floor. In Japan, we always eat with chopsticks.',
          vocab=['kneel', 'chopsticks', 'knives', 'forks', 'spoons', 'hungry'],
          sections=[
              S('dialogue', 'Listen and read. Then look for differences between Japan and Iraq.', 'SB 59',
                items=['Mrs Ono: Come and eat, Fuad. Are you hungry?', 'Fuad: Yes, I am. But where do I sit?',
                       'Yuki: We don\'t sit on chairs when we eat. We kneel on the floor, like this.', 'Fuad: I see. We sit on the floor in my house.',
                       'Mrs Ono: Let\'s eat, then.', 'Fuad: What are these?', 'Yuki: Chopsticks. In Japan, we always eat with chopsticks.',
                       'Fuad: Oh! In my country, we usually eat with knives, forks and spoons.'],
                answers=['In Japan they kneel on the floor and eat with chopsticks; in Iraq we usually eat with knives, forks and spoons.']),
          ]),
        L(7, "Fuad's first meal in Japan (Part B)", '60', '96–97', tracks=[48],
          summary='فؤاد يجد الأكل بالعيدان صعباً، ويتذوق السمك النيء لأول مرة.',
          obj=['أن يقارن الطالب بين الطعام في اليابان والعراق.', 'أن يؤدي الحوار.'],
          lang='It\'s harder with chopsticks. We don\'t cook it. This is raw fish. It\'s different from home, but it tastes nice.',
          vocab=['raw', 'sauce', 'harder', 'taste', 'different from'],
          sections=[
              S('dialogue', 'Listen and read. Then look for differences between Japan and Iraq.', 'SB 60 · A',
                items=['Fuad: It\'s harder with chopsticks.', 'Yuki: You\'ll learn.', 'Fuad: Or I\'ll be hungry!',
                       'Fuad: This is very nice fish. How do you cook it?', 'Mrs Ono: We don\'t cook it. This is raw fish. We eat it with a sauce.',
                       'Fuad: Really! At home, my mother always cooks the fish.', 'Mrs Ono: Well, sometimes I cook fish, but I like it this way.',
                       'Fuad: Do you cook the meat?', 'Mrs Ono: Of course. We always cook meat. Have some of these vegetables.',
                       'Fuad: Oh, thanks. Well, it\'s different from home, but it tastes nice.']),
          ]),
        L(8, 'A postcard from Fuad', '61', '98–99', tracks=[49],
          summary='بطاقة بريدية من فؤاد في اليابان إلى صديقه صالح في البصرة يحكي فيها ما فعله.',
          obj=['أن يقرأ الطالب البطاقة ويستنتج مشاعر الكاتب.', 'أن يدوّن ما فعله فؤاد بالمضارع التام.'],
          lang='Japan is wonderful. They\'ve taken me everywhere. I\'ve visited Disneyland. I\'ve even tried some raw fish.',
          vocab=['postcard', 'wonderful', 'delicious', 'camera', 'kind'],
          sections=[
              S('reading', 'Read the postcard. Then answer the questions.', 'SB 61 · A',
                body='Hi Salih,\nJapan is wonderful. Yuki\'s family have been really kind. They\'ve taken me everywhere. I\'ve visited Disneyland. That was fantastic. '
                     'I\'ve also been to a traditional Japanese play. I didn\'t understand a word but it was interesting to see. Japanese food is delicious. '
                     'I\'ve even tried some raw fish, and it was quite good. I\'ve bought a new camera for you. I hope you\'ll like it.\nSee you soon.\nFuad\n\n'
                     '(Salih Al Wasiti, P.O. Box 437, Basra, IRAQ)',
                items=['How does Fuad feel about his holiday? Which words in his postcard tell you this?',
                       'Note down the things he has done in Japan. Which did he like best?', 'What has Fuad bought for Salih?'],
                answers=['He is very happy: wonderful, really kind, fantastic, interesting, delicious, quite good.',
                         'He has visited Disneyland (fantastic – best), been to a traditional play (interesting), tried raw fish (quite good), bought a camera.',
                         'A new camera.']),
          ]),
        L(0, 'Round up', '62', '100', kind='roundUp',
          summary='مراجعة الوحدة: وصف الأشخاص، التعارف، الأزمنة المستمرة (الماضي والمضارع والمستقبل).',
          obj=['أن يراجع الطالب لغة الوحدة السادسة.'],
          sections=[
              S('grammar', 'Now you can do these things', 'SB 62',
                items=['Describe people: He\'s very tall and thin. He\'s short and plump. He has grey hair. He wears glasses. She has long, dark hair. '
                       'She\'s wearing a white blouse and a blue skirt.',
                       'Practise introductions: This is my father. How do you do? How do you do?',
                       'Talk about things that will happen in the future and continue for some time. All continuous tenses describe something that goes on for some time.',
                       'Yesterday, I was watching TV when Abla rang me. (past continuous)',
                       'I\'m sitting here thinking about what I\'d like to eat. (present continuous)',
                       'At this time on Thursday, I will be playing basketball. (future continuous)']),
          ]),
        L(0, 'A wolf in the forest', '63', '101', kind='story', tracks=[51],
          summary='بعد هبوط اضطراري لطائرة صغيرة في غابة كندية، يضيع جون هاربر وعائلته، فيقودهم ذئب إلى طريق وقرية ثم يختفي.',
          obj=['أن يقرأ الطالب القصة للمتعة ويجيب عن أسئلتها.'],
          vocab=['plane crash', 'engine', 'land', 'forest', 'wolf', 'follow', 'hurt', 'village'],
          sections=[
              S('reading', 'Listen, read and find out.', 'SB 63',
                body='After a plane crash, a family were lost in a forest.\n'
                     'John Harper, a Canadian, was flying his small plane. With him were his wife, Clare, and his two children, Lucy aged four and Ben, aged nine. They were '
                     'flying over a forest. Suddenly, the engine stopped.\n\'What\'s the matter? Why has the engine stopped?\' asked Clare.\n'
                     '\'I don\'t know,\' said John. He tried to start it again, but nothing happened. \'It\'s no good,\' said John. \'It won\'t start. We\'re going down.\'\n'
                     'John was lucky. He found a clear place between the trees and landed the plane. Nobody was hurt. They climbed out and looked around.\n'
                     '\'Where are we?\' asked Clare. \'I don\'t know,\' answered John. \'Well, we can\'t stay here,\' said Clare. \'Which way do we go?\'\n'
                     '\'Hey, Dad! Look!\' said Ben. He pointed to some trees. \'There\'s a big dog up there near the trees.\'\n'
                     '\'That\'s not a dog. It\'s a wolf,\' said John. \'Is it dangerous?\' asked Clare. \'No,\' said John. \'Wolves don\'t hurt people.\'\n'
                     'The wolf came towards them, then moved away, came towards them again, and moved away again. \'I think he wants us to follow him,\' said Ben.\n'
                     '\'Well, I don\'t know where we are. Maybe he does,\' said John. \'Let\'s follow him.\'\n'
                     'They followed the wolf through the trees. Every now and again, the wolf stopped, looked at them, and then moved off again. After about two hours, they came '
                     'to a road. Just off the road was a village.\n\'Thank God,\' said John. \'We can phone from the village.\'\n'
                     '\'Dad, where\'s the wolf?\' asked Ben. They looked around, but the wolf was not there any more.',
                items=['What happened to them?', 'Who are the characters in the story?', 'How long did they follow the wolf?'],
                answers=['Their plane\'s engine stopped and they landed in a forest; they were lost, and a wolf led them to a village.',
                         'John Harper, his wife Clare, Lucy, Ben and the wolf.', 'About two hours.']),
          ]),
    ],
)

BANK = bank(
    textbook=[
        ('How old is Yuki?', 'He is thirteen years old.'),
        ('Where does Yuki live? (in Soma – in Tokyo)', 'In Soma, a small town near the sea.'),
        ('What are Yuki\'s favourite pastimes?', 'Fishing and collecting stamps.'),
        ('Why is Japan very green?', 'Because it rains a lot in summer.'),
        ('Which is the wettest month in Japan?', 'September.'),
        ('Where does Judy live?', 'In Canada. She\'s Canadian.'),
        ('How did Samar find her pen friend?', 'She advertised in a magazine.'),
        ('What will Yuki be wearing at the airport?', 'A T-shirt and a green jacket.'),
        ('What does Yuki\'s mother always wear? (a kimono – a dark suit)', 'A kimono.'),
        ('How old is Reiko?', 'She is seven.'),
        ('Why did Reiko speak to Fuad in Japanese?', 'Because she does not speak English.'),
        ('Who is sixteen, tall, thin and very quiet? (Giro – Yuki)', 'Giro.'),
        ('What do Japanese people eat with?', 'They always eat with chopsticks.'),
        ('How do the Onos eat the fish?', 'Raw, with a sauce.'),
        ('Who did Fuad send the postcard to?', 'To his friend Salih in Basra.'),
        ('What has Fuad bought for Salih?', 'A new camera.'),
        ('What did Fuad like best in Japan?', 'Disneyland – it was fantastic.'),
    ],
    grammar=[
        ('He will be ' + B + ' a car. (buy - buying)', 'buying', 'future continuous'),
        ('This time tomorrow, I (fly) to Japan. (Correct)', 'This time tomorrow, I will be flying to Japan.', 'future continuous'),
        ('Yuki will be wearing a green jacket. (Negative)', 'Yuki won\'t be wearing a green jacket.', 'negative'),
        ('Reiko is the (smaller - smallest) person in the family.', 'smallest', 'superlative'),
        ('Yuki\'s mother is (short) than his father. (Correct)', 'Yuki\'s mother is shorter than his father.', 'comparative'),
        ('I don\'t like carrots, ' + B + ' I love peas. (but – because)', 'but', 'linking words'),
        ('I\'m thirsty ' + B + ' it\'s hot. (because – or)', 'because', 'linking words'),
        ('You can have tea ' + B + ' juice. (or – but)', 'or', 'linking words'),
        ('always – chopsticks – They – eat – with. (re - order)', 'They always eat with chopsticks.', 're-order'),
        ('Fuad meet Yuki at the airport. (past simple tense)', 'Fuad met Yuki at the airport.', 'past simple'),
        ('Fuad has (try) raw fish. (Correct)', 'Fuad has tried raw fish.', 'present perfect'),
        ('Judy lives in Canada. (Ask a question with Where)', 'Where does Judy live?', 'question'),
        ('I was watching TV when Abla (ring) me. (Correct)', 'I was watching TV when Abla rang me.', 'past continuous'),
        ('Reiko speaks English. (Negative)', 'Reiko doesn\'t speak English.', 'negative'),
    ],
    vocabulary=[
        ('A friend in another country who you write to is a ' + B + '.', 'pen friend'),
        ('Fish that is not cooked is ' + B + ' fish.', 'raw'),
        ('A traditional Japanese dress is a ' + B + '.', 'kimono'),
        ('Japanese people sit on their knees. They ' + B + ' on the floor.', 'kneel'),
        ('Japanese food is ' + B + '. Fuad liked it very much.', 'delicious'),
        ('You will ' + B + ' my parents easily at the airport.', 'recognize'),
        ('Fuad sent a ' + B + ' from Japan to Salih.', 'postcard'),
        ('Judy comes from Canada. She is ' + B + '.', 'Canadian'),
        ('Yuki\'s uncle is a ' + B + ' man.', 'huge'),
        ('Samar ' + B + ' in a magazine for a pen friend.', 'advertised'),
        ('Reiko talks a lot. She is the ' + B + ' of Giro.', 'opposite'),
    ],
    story=[
        ('Who are the characters in the story "A wolf in the forest"?', 'John Harper, his wife Clare, their children Lucy and Ben, and the wolf.'),
        ('The wolf wanted to hurt the family. (True / False)', 'False – it led them to a village.'),
        ('What happened to the plane\'s engine?', 'It stopped suddenly.'),
        ('How old is Ben? (nine – four)', 'Nine.'),
        ('Ben thought the wolf was a big ' + B + '.', 'dog'),
        ('Was anybody hurt when the plane landed?', 'No, nobody was hurt.'),
        ('How long did they follow the wolf?', 'About two hours.'),
        ('Where did the wolf take them?', 'To a road and a village.'),
        ('John Harper is (Canadian – Japanese).', 'Canadian'),
        ('John Harper was sailing his boat. (True / False)', 'False – he was flying his small plane.'),
        ('Suddenly, the plane caught fire. (True / False)', 'False – the engine stopped.'),
        ('The family knew how to get home. (True / False)', "False – they didn't know where they were."),
        ('The family ran away from the wolf. (True / False)', 'False – they followed the wolf.'),
        ('The wolf waited in the village. (True / False)', 'False – the wolf disappeared.'),
        ('What happened to them?', 'The wolf led the family to a village where they could phone for help.'),
        ('What is the story about?', 'A family lost after a plane crash who were helped by a wolf.'),
    ],
    writing=[
        ('Write a letter to Yuki.',
         'Dear Yuki, Thank you for your letter. I would like to be your pen friend. I am thirteen years old and I live in Baghdad. '
         'Iraq is a big country. It is very hot in summer. My favourite pastimes are football and reading. Would you like to visit Iraq one day? '
         'You can see Babylon and eat masgouf. Please write soon. Yours, Fuad'),
        ('Write a postcard to your friend from a holiday.',
         'Hi Ali, Erbil is wonderful. I\'ve visited the Citadel. That was fantastic. I\'ve also been to the mountains and I\'ve eaten delicious food. '
         'I\'ve bought a present for you. See you soon. Ahmed'),
        ('Describe a member of your family.', ''),
    ],
    punctuation=[
        ('would you like to be my pen friend', 'Would you like to be my pen friend?'),
        ('fuad sent a postcard to salih in basra', 'Fuad sent a postcard to Salih in Basra.'),
        ('how do you do mr ono', 'How do you do, Mr Ono?'),
        ('yuki lives in soma japan', 'Yuki lives in Soma, Japan.'),
    ],
    passages=[
        ('A pen friend from Egypt',
         ['My name is Layla. I\'m thirteen years old and I live in Mosul. Last year I advertised in a magazine for a pen friend.',
          'A girl from Cairo wrote to me. Her name is Mona and she is twelve. She likes drawing and collecting stamps. Mona',
          'sent me some photographs of the Pyramids and the River Nile. Next summer, I will be visiting her with my parents.',
          'We will be staying in Cairo for two weeks. I can\'t wait to meet her!'],
         [('Layla lives in ' + B + '.', 'Mosul'),
          ('Mona is (twelve - thirteen) years old.', 'twelve'),
          ('Mona comes from Cairo. (True / False)', 'True'),
          ('How did Layla find a pen friend?', 'She advertised in a magazine.'),
          ('What did Mona send to Layla?', 'Photographs of the Pyramids and the River Nile.'),
          ('Layla will be staying in Cairo for one month. (True / False)', 'False – for two weeks.')]),
    ],
)
