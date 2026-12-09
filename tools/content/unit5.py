from dsl import BLANK, L, S, bank, unit

B = BLANK

UNIT = unit(
    5, 'Other countries',
    sb='42–53', ab='66–83',
    lexical=['Countries, continents and nationalities', 'Population, agriculture and industry', 'Places to visit and things to do'],
    communicative=['Talking about experiences: Have you ever …?', 'Comparing countries and places',
                   'Giving recommendations', 'Project work: My experiences', 'Reading for enjoyment: Carrie in the jungle'],
    skills=['Listening to people saying where they come from', 'Reading factual texts about countries',
            'Making notes from a text and writing a description', 'Listening to a tourist advertisement'],
    grammar=['Present perfect with ever / never', 'Present perfect and past simple', 'been / gone',
             'Comparatives and superlatives', 'Questions with prepositions at the end'],
    pronunciation=['Intonation and stress in conversations'],
    objectives={
        'listening': 'Listen to people from different countries and to an advertisement about Indonesia.',
        'speaking': 'Ask and answer about experiences and compare countries.',
        'reading': 'Read a story about a box of memories and factual texts about India, Oman, Japan and France.',
        'writing': 'Write notes and a description of a country; write about your own country.',
        'mixed': 'Make a poster about your experiences and the places you want to visit.',
    },
    overview='تتناول الوحدة البلدان والقارات، والتجارب الحياتية بالمضارع التام مع ever و never، والفرق بين been و gone، '
             'والمقارنة بين المضارع التام والماضي البسيط، ومقارنة البلدان (السكان، الزراعة، الصناعة)، وأماكن سياحية في العراق، '
             'وإندونيسيا، وقصة «كاري في الغابة».',
    lessons=[
        L(1, 'Other countries', '42', '66–67', tracks=[35],
          summary='صور من فرنسا وعُمان والهند واليابان، وأربعة أشخاص يقولون من أين هم.',
          obj=['أن يتعرف الطالب على بلدان مختلفة من الصور.', 'أن يقول من أين يأتي الشخص وما يميز بلده.'],
          lang='Where do you come from? I come from France. You can see elephants in my country.',
          vocab=['country', 'France', 'India', 'Japan', 'Oman', 'come from', 'mountains', 'elephants'],
          sections=[
              S('exercise', 'Talk about the photographs. Which countries do you think the photographs show? Where do they come from?', 'SB 42 · A–C',
                items=['Emile: My name is Emile. I come from France. We have many shops in my country, where you can buy beautiful clothes.',
                       'Sultana: My name is Sultana. I come from Oman. I live near the sea, where you can see lots of boats.',
                       'Raji: My name is Raji. I come from India. You can see elephants in my country.',
                       'Yuki: My name is Yuki. I come from Japan. There are beautiful mountains in my country.'],
                answers=['Emile – France', 'Sultana – Oman', 'Raji – India', 'Yuki – Japan']),
          ]),
        L(2, 'Our world', '43', '68–69',
          summary='خريطة العالم: القارات والبلدان، والسؤال عن التجارب: Have you ever been to …? والفرق بين been و gone.',
          obj=['أن يحدد الطالب البلدان والقارات على الخريطة.', 'أن يسأل ويجيب: Have you ever been to …?',
               'أن يميز بين has gone و has been.'],
          lang='Have you ever been to Spain? Yes, I have. / No, I haven\'t. Laith has gone to London. Laith has been to London.',
          vocab=['Europe', 'Asia', 'Africa', 'North America', 'South America', 'Australia', 'Scotland', 'Canada', 'Germany', 'Spain',
                 'Italy', 'Egypt', 'Pakistan', 'China', 'Russia'],
          sections=[
              S('exercise', 'Ask and answer the questions.', 'SB 43 · A',
                items=['Have you ever been to Spain?', 'Have you ever been to Italy?'], answers=['Yes, I have.', 'No, I haven\'t.']),
              S('exercise', 'Find out.', 'SB 43 · B', body='Which countries have the other students in your class been to?'),
              S('grammar', 'been / gone', 'SB 43',
                items=['Laith has gone to London. = Laith is in London now.', 'Laith has been to London. = Laith is now back home.']),
          ]),
        L(3, "Granny's box of memories", '44', '70–71', tracks=[36],
          summary='تساعد دانا وآزاد جدتهما في نقل أغراضها، فيسقط صندوق ذكريات من بلدان زارتها: كندا وسنغافورة، وميدالية من البرازيل التي لم تزرها.',
          obj=['أن يقرأ الطالب القصة ويجيب: أي بلد لم تزره الجدة؟', 'أن يميز بين المضارع التام (تجربة) والماضي البسيط (وقت محدد).'],
          lang='Have you been to Singapore? Yes. I went before you were born. I\'ve never been there, but I\'ve always wanted to go.',
          vocab=['move house', 'pack', 'shelf', 'curiously', 'maple tree', 'key ring', 'chopsticks', 'scary', 'memories'],
          sections=[
              S('reading', 'Listen and read. Answer the question.', 'SB 44 · A',
                body='Dana and Azad\'s grandmother was moving house, so Dana and Azad were helping her to pack.\n'
                     'Granny reached up and tried to get a box from a shelf. Crash! The box was full of strange objects, and everything fell to the floor.\n'
                     '\'Oh, my goodness! I forgot about this box,\' said Granny.\n\'Can we see?\' asked Azad. He looked curiously at the things inside. '
                     '\'Where does this come from?\' he asked, holding up a dry leaf.\n\'That\'s from Canada,\' Granny replied.\n'
                     '\'Have you been there?\' asked Dana, looking surprised.\n\'Oh, yes. Many times. The maple trees in autumn are beautiful.\' Granny smiled.\n'
                     '\'And where does this key ring come from?\' Azad asked.\n\'That\'s from Brazil,\' Granny answered. \'That was a present. I\'ve never been there, '
                     'but I\'ve always wanted to go.\'\n\'What are these?\' asked Dana. She tried to pick up an elephant, but she dropped it. \'How do you use these?\'\n'
                     '\'Those are chopsticks from Singapore,\' said Granny.\n\'Have you been to Singapore?\' asked Azad, his eyes bigger than ever.\n'
                     '\'Yes. I went before you were born,\' nodded Granny. \'I went to the top of the Marina Bay Sands hotel. It was very scary. I don\'t like high places!\'\n'
                     '\'Wow. You\'ve been to some amazing places,\' said Dana.\n\'And hopefully, you will, too,\' Granny replied.',
                items=['Which country has Granny not visited?', 'Which countries does Granny talk about?', 'Why was Granny moving her things?'],
                answers=['Brazil.', 'Canada, Brazil and Singapore.', 'Because she was moving house.']),
              S('grammar', 'Present perfect and past simple tenses', 'SB 44 · B',
                items=['Have you been to Singapore? → The verb is in the present perfect tense.',
                       'Yes, I went there last year. → The answer talks about a definite time in the past. The verb is in the past simple tense.']),
          ]),
        L(4, "We've been everywhere", '45', '72–73', tracks=[37],
          summary='أغنية ليث وداليا عن رحلاتهما حول العالم بصيغة I\'ve been to.',
          obj=['أن يغني الطالب الأغنية وينطق I\'ve been بشكل صحيح.', 'أن يعيد صياغة الأغنية بكلماته.'],
          lang='I\'ve been to England and I\'ve been to France. I\'ve also been in a plane.',
          vocab=['everywhere', 'rocket', 'round the world', 'the Moon', 'Wales', 'journey'],
          sections=[
              S('reading', 'Sing a song.', 'SB 45 · A',
                body='I\'ve been to England and I\'ve been to France,\nI\'ve been to Australia, too.\nI\'ve been to America and I\'ve been to Japan,\nWhat about you?\n\n'
                     'I\'ve been to India and I\'ve been to Oman,\nI\'ve also been to Spain.\nI\'ve been to Africa and I\'ve been to Wales\nBut now I\'m home again.\n\n'
                     'I\'ve been in a rocket and I\'ve been on a boat,\nI\'ve also been in a plane.\nI\'ve been round the world and I\'ve been to the Moon,\nBut now I\'m home again.\n\n'
                     'I\'ve been to the mountains and I\'ve been to the lake,\nI\'ve also been to the sea.\nI\'m going to the beach and I\'m going to the farm,\nAre you coming with me?'),
          ]),
        L(5, 'Four countries (Part A)', '46', '74–75',
          summary='نصان عن الهند وعُمان: المساحة والسكان والزراعة والصناعة وما يمكن للزوار فعله.',
          obj=['أن يقرأ الطالب نصاً معلوماتياً ويدوّن ملاحظات.', 'أن يكتب فقرة عن بلد من ملاحظاته.'],
          lang='India is a big country with a huge population. Agriculture is the most important part of the economy.',
          vocab=['population', 'agriculture', 'economy', 'industry', 'farmers', 'cotton', 'jewellery', 'forts', 'fishermen', 'oil'],
          sections=[
              S('reading', 'INDIA', 'SB 46',
                body='India is a big country with a huge population. About one thousand million people live there. Agriculture is the most important part of '
                     'the economy. The people are mainly farmers and they grow rice, tea, cotton and many other things. There is also quite a lot of industry. '
                     'They make cars, buses and clothes. Visitors to India can do lots of things. They can ride elephants, look at wild animals and climb mountains.'),
              S('reading', 'OMAN', 'SB 46',
                body='Oman is not very big and it has quite a small population. The oil industry is important, but agriculture is more important. Most people work '
                     'as farmers or fishermen. The farmers grow fruit and vegetables. Visitors to Oman can buy jewellery and visit interesting old forts. They can also '
                     'go swimming, sailing and climbing.'),
              S('exercise', 'Activity Book: Ask and answer.', 'AB 77',
                body='Oman: population 5m, area 300,000 km² · Japan: 126m, 370,000 km² · India: 1.3bn, 3,287,000 km² · France: 67m, 643,000 km²',
                items=['Which country is bigger – Oman or Japan?', 'Which country has a larger population – India or France?', 'Which country is the biggest?'],
                answers=['Japan.', 'India.', 'India.']),
          ]),
        L(6, 'Four countries (Part B)', '47', '76–77',
          summary='نصان عن اليابان وفرنسا، ومقارنة البلدان الأربعة والمقارنة بين العراق وإنكلترا.',
          obj=['أن يدوّن الطالب ملاحظات عن اليابان وفرنسا.', 'أن يستخدم صيغ المقارنة والتفضيل في مقارنة البلدان.'],
          lang='Which country is bigger – Oman or Japan? Iraq is hotter than England.',
          vocab=['temples', 'modern', 'stores', 'famous', 'museums', 'buildings'],
          sections=[
              S('reading', 'JAPAN', 'SB 47',
                body='Japan is not a very big country, but it has a large population. Industry is very important. Japan makes cars, computers and all kinds of things '
                     'for the home. The farmers grow rice and vegetables. Japan is very interesting for visitors. They can see old temples and beautiful gardens. '
                     'They can also go shopping in big modern stores.'),
              S('reading', 'FRANCE', 'SB 47',
                body='France is a big country, but the population is quite small. Industry and agriculture are both important. They make cars and planes and grow '
                     'a lot of fruit and vegetables. France is famous for its shops and restaurants. It also has many interesting museums and old buildings. '
                     'Some people say that France is the most beautiful country in Europe.'),
              S('exercise', 'Activity Book: Complete five sentences to compare Iraq and England.', 'AB 77 · Ex 4',
                body='Iraq: area 438,300 km², population 39.3m, July 40°C · England: area 130,000 km², population 56m, July 22°C',
                answers=['Iraq is hotter than England.', 'Iraq is bigger than England.', 'England has a larger population than Iraq.',
                         'England is colder than Iraq.', 'England is smaller than Iraq.']),
          ]),
        L(7, 'Things to do in Iraq', '48', '78–79', tracks=[38],
          summary='أشياء رائعة يمكن فعلها في العراق: أهوار الحويزة، السمك المسگوف، مدينة الحضر، وبطارية بغداد.',
          obj=['أن يقرأ الطالب عن معالم العراق ويجيب عن الأسئلة.', 'أن يسأل الزائر عن تجاربه ويقدّم له توصيات.'],
          lang='Have you visited the Hawizeh Marshes? Have you eaten masgouf? It\'s great. You should try it.',
          vocab=['culture', 'history', 'marshes', 'eagles', 'duck', 'masgouf', 'sumac', 'pomegranate', 'battery', 'vinegar', 'electricity'],
          sections=[
              S('reading', 'Listen and read. Then answer the question.', 'SB 48 · A',
                body='We all love to travel, experience new things and see new places. When we travel, we learn so much about culture, history, food and so much more. '
                     'But we don\'t need to get on a plane to do this. Our own country is full of incredible things to do, places to see and, of course, things to eat.\n'
                     'Have you visited the Hawizeh Marshes? These beautiful marshes are important for the whole world. Birds such as eagles fly high above looking for food, '
                     'and the marshes are full of insects. And on the water, there are many different kinds of duck.\n'
                     'Have you eaten masgouf? The fish is barbecued on the side of the fire then covered in sumac, pomegranate and lemon. Yum!\n'
                     'Have you seen the ancient city of Hatra? This beautiful city is more than 2,000 years old. History is everywhere and people are still digging for more '
                     'ancient objects today.\n'
                     'Have you heard about the Baghdad Battery? Did people use electricity 2,000 years ago? Who knows? These batteries are around 2,200 years old. Nobody knows '
                     'if they really are batteries. However, when you fill them with vinegar, they can produce electricity!',
                items=['What animals can you see in the Hawizeh Marshes?', 'How old is Hatra?', 'What is masgouf covered in?', 'What are some other things to see and do in Iraq?'],
                answers=['Eagles, insects and many different kinds of duck.', 'More than 2,000 years old.', 'Sumac, pomegranate and lemon.',
                         'e.g. Visit Babylon, the Citadel in Erbil, the Ziggurat of Ur and the Iraq Museum.']),
          ]),
        L(8, 'Have you ever been to Indonesia?', '49', '80–81', tracks=[39],
          summary='إعلان سياحي عن إندونيسيا: بلد الألف جزيرة، الشواطئ، طائر الجنة، إنسان الغاب، المعابد، مسجد الاستقلال، والبراكين.',
          obj=['أن يستنتج الطالب معاني الكلمات من الصور.', 'أن يرتب الصور حسب ما يسمع.', 'أن يكمل وصفاً لإندونيسيا.'],
          lang='Have you ever seen an ape? Indonesia is famous for its volcanoes. The most famous is Mount Rinjani.',
          vocab=['island', 'ape', 'volcano', 'rainforest', 'bird of paradise', 'pepper', 'rubber', 'coast', 'temple', 'mosque'],
          sections=[
              S('listening', 'Listen and number the pictures in the order you hear about them.', 'SB 49 · B',
                body='Come to Indonesia – the country of a thousand islands! Our beaches are the most beautiful in the world. And the sea is warm. Go swimming and sailing from '
                     'our long, sandy coast. Go and look in the forests for the birds of paradise – the birds of many colours. You won\'t believe what you see! Visit our many old '
                     'temples. Stay on farms where they grow pepper, coffee and rubber. Do you know that one of the biggest mosques is in Indonesia? It\'s huge. Fifty thousand people '
                     'can pray there – the Istiqlal Mosque in Jakarta. Have you ever seen an ape? The \'man of the woods\' – a big monkey with long, red hair. It lives in the trees of '
                     'our hot, wet rainforests. Volcanoes! Indonesia is famous for them! The most famous is Mount Rinjani. Have you ever been to Indonesia? You haven\'t? Now is the time.'),
              S('exercise', 'Activity Book: Complete the description of Indonesia.', 'AB 80 · Ex 3',
                body='Area: 1.905 million square kilometres · Population: 270.6m · Weather: warm and wet · Agriculture: coffee, tea, sugar, rice, pepper, rubber trees · '
                     'Industry: oil, gas · Places to visit: volcanoes, beaches, rainforests, temples, mosques'),
          ]),
        L(0, 'Round up', '50', '82', kind='roundUp',
          summary='مراجعة الوحدة: التجارب بالمضارع التام، المقارنة بين البلدان والأماكن، الأسئلة المنتهية بحرف جر.',
          obj=['أن يراجع الطالب لغة الوحدة الخامسة.'],
          sections=[
              S('grammar', 'Now you can do these things', 'SB 50',
                items=['Talk about things you have done or not done in your life: I\'ve been to Spain. I\'ve never ridden a horse.',
                       'Ask and answer questions about what people have done up to now and exactly when: Have you ever climbed a mountain? Yes, I have. '
                       'Have you ever flown in a plane? No, I haven\'t. I\'ve never flown in a plane. When did you see one? I saw an accident last week.',
                       'Ask questions with a preposition at the end: Which countries have you been to? What did he talk about? He talked about his holiday in France.',
                       'Compare countries: Which has the larger population – England or Iraq? England. Which is bigger – Indonesia or Bahrain? Indonesia. '
                       'Which country has the largest population in the world? China.',
                       'Compare places: The mountains in Iraq are more beautiful than the mountains in Jordan. The most beautiful mountains in Iraq are near Mosul.']),
          ]),
        L(0, 'Carrie in the jungle', '51', '83', kind='story', tracks=[41],
          summary='كاري تتجنب نمراً وعنكبوتاً وتبحث عن مفتاح في غابة… ثم يتبين أنها لعبة فيديو تتحكم بها بعينيها.',
          obj=['أن يقرأ الطالب القصة للمتعة ويكتشف المفاجأة في نهايتها.'],
          vocab=['jungle', 'tiger', 'spider', 'key', 'branch', 'flying chair', 'screen', 'keyboard', 'game over'],
          sections=[
              S('reading', 'Listen, read and find out.', 'SB 51',
                body='Carrie moved her eyes quickly and her body moved to the left. \'Phew, that was close,\' she thought. She just missed a tiger that walked out in front of her.\n'
                     'Carrie closed her eyes. She was tired. This was hard work. She opened them just as a spider was looking her straight in the face. She moved her eyes down and '
                     'felt her body drop away from the spider and back to safety.\n'
                     '\'Now, where is it? Where\'s that key?\' she asked herself, moving her eyes around the trees in front of her. Out of the corner of her eye she saw something shine '
                     'in the sun. She turned her eyes to a tree on her right.\n'
                     'She moved her head forward and her flying chair moved closer to the tree. There it was! High up in a branch. She looked up with her eyes and her chair flew straight '
                     'to the top. Her hand reached out and grabbed the key. Easy!\n'
                     'The screen filled with stars and lights. In big letters, the words GAME OVER appeared.\n\'Did you enjoy that?\' asked Carrie\'s dad.\n'
                     'Carrie turned her eyes to the bottom of the screen and a keyboard appeared. Slowly, carefully, Carrie moved her eyes from one letter to the next, typing out her reply.\n'
                     '\'Yes, Dad. I\'ve just been to the jungle!\'',
                items=['What is Carrie doing?', 'What is Carrie looking for?'],
                answers=['She is playing a computer game (in a jungle), using her eyes to move.', 'She is looking for a key.']),
          ]),
        L(3, 'My experiences', '52–53', '', kind='project',
          summary='مشروع: ملصق عن الأماكن التي زرتها والأشياء التي فعلتها، والأماكن التي تريد زيارتها والأشياء التي تريد فعلها.',
          obj=['أن يكتب الطالب عن تجاربه بالمضارع التام وعن أمنياته.', 'أن يعرض ملصقه أمام الصف.'],
          sections=[
              S('text', 'Make a poster about your experiences. Make notes.', 'SB 52–53',
                items=['Places I\'ve visited / Things I\'ve done: We went to the Iraq Museum last year. We saw a really old vase that was 5,000 years old!',
                       'I\'ve been to the Hawizeh Marshes. They were beautiful. I saw two eagles flying above us!',
                       'Places I want to visit / Things I want to do: One day, I will visit the Eiffel Tower. I hope I will walk along the Great Wall of China.',
                       'I want to learn how to do photography. I hope to be a travel photographer one day.',
                       'Talk about your poster to the class.']),
          ]),
    ],
)

BANK = bank(
    textbook=[
        ('Which country has Granny not visited? (Brazil – India)', 'Brazil.'),
        ('Where does the dry leaf come from?', 'It comes from Canada.'),
        ('What did Granny bring from Singapore?', 'Chopsticks.'),
        ('Why were Dana and Azad helping Granny?', 'Because she was moving house.'),
        ('What is the size of India?', 'It is about 3,287,000 square kilometres.'),
        ('Which country has a larger population – India or France?', 'India.'),
        ('What do farmers in India grow?', 'They grow rice, tea and cotton.'),
        ('What can visitors to Oman do?', 'They can buy jewellery, visit old forts, and go swimming, sailing and climbing.'),
        ('What does Japan make?', 'Cars, computers and all kinds of things for the home.'),
        ('Which country is famous for its shops and restaurants? (France – Oman)', 'France.'),
        ('Where does Raji come from?', 'He comes from India.'),
        ('Where does Sultana come from? (Oman – Japan)', 'Oman.'),
        ('What is masgouf covered in?', 'Sumac, pomegranate and lemon.'),
        ('How old is the city of Hatra?', 'More than 2,000 years old.'),
        ('What do you fill the Baghdad Battery with to produce electricity?', 'Vinegar.'),
        ('Which is the country of a thousand islands?', 'Indonesia.'),
        ('What is the most famous volcano in Indonesia?', 'Mount Rinjani.'),
        ('How many people can pray in the Istiqlal Mosque? (fifty thousand – five thousand)', 'Fifty thousand.'),
    ],
    grammar=[
        ('Have you (ever - never) been to England?', 'ever', 'ever / never'),
        ('I have (ever - never) ridden a horse.', 'never', 'ever / never'),
        ('Have you ever (fly) in a plane? (Correct)', 'Have you ever flown in a plane?', 'present perfect'),
        ('Granny has been to Canada. (Negative)', 'Granny hasn\'t been to Canada.', 'negative'),
        ('She has visited Singapore. (Make a question)', 'Has she visited Singapore?', 'question'),
        ('I ' + B + ' to Basra last year. (went – have been)', 'went', 'past vs perfect'),
        ('Laith has ' + B + ' to London. He is in London now. (gone – been)', 'gone', 'been / gone'),
        ('India is (big) than Oman. (Correct)', 'India is bigger than Oman.', 'comparative'),
        ('China has the (large) population in the world. (Correct)', 'China has the largest population in the world.', 'superlative'),
        ('France is the (beautiful) country in Europe. (Correct)', 'France is the most beautiful country in Europe.', 'superlative'),
        ('Iraq is (hotter – hottest) than England.', 'hotter', 'comparative'),
        ('been – Have – to – you – ever – Japan? (re - order)', 'Have you ever been to Japan?', 're-order'),
        ('Granny go to Singapore before Azad was born. (past simple tense)', 'Granny went to Singapore before Azad was born.', 'past simple'),
        ('He talked about his holiday. (Ask a question ending with a preposition)', 'What did he talk about?', 'question'),
    ],
    vocabulary=[
        ('Japan isn\'t a big country, but it has a ' + B + ' population.', 'huge'),
        ('The number of people in a country is its ' + B + '.', 'population'),
        ('Growing food and keeping animals is ' + B + '.', 'agriculture'),
        ('Making cars and clothes in factories is ' + B + '.', 'industry'),
        ('People use ' + B + ' to eat in Singapore and Japan.', 'chopsticks'),
        ('A mountain that sends out fire and hot rocks is a ' + B + '.', 'volcano'),
        ('Masgouf is ' + B + ' on the side of the fire.', 'barbecued'),
        ('Visitors to Oman can buy ' + B + ' and visit old forts.', 'jewellery'),
        ('An ' + B + ' is a big monkey with long, red hair.', 'ape'),
        ('Indonesia has a thousand ' + B + '.', 'islands'),
        ('Large birds such as ' + B + ' fly high above the marshes.', 'eagles'),
        ('Granny kept her memories in a ' + B + '.', 'box'),
    ],
    story=[
        ('What is Carrie looking for?', 'She is looking for the key.'),
        ('Who are the characters in the story "Carrie in the jungle"?', 'Carrie and her dad.'),
        ('Carrie was really in the jungle. (True / False)', 'False – she was playing a computer game.'),
        ('What animal walked out in front of Carrie? (a tiger – a lion)', 'A tiger.'),
        ('Where was the key?', 'High up in a branch of a tree.'),
        ('How did Carrie move in the game?', 'With her eyes.'),
        ('What words appeared on the screen at the end?', 'GAME OVER.'),
        ('Carrie typed: "Yes, Dad. I\'ve just been to the ' + B + '!"', 'jungle'),
        ('What is Carrie doing?', 'She has just finished playing a computer game and is talking to her dad.'),
        ('What is the story about?', 'Carrie is in a wheelchair and cannot speak; she is playing a video game.'),
        ('What does Carrie do when she sees a spider? Why?', 'She looks down to control her character in the game with her eyes.'),
        ('Why is Carrie looking for a key?', 'The key will help her win the game.'),
        ('What happened when Carrie picked up the key?', 'The game finished.'),
        ('How does Carrie answer her dad?', 'She types a message using her eyes.'),
    ],
    writing=[
        ('Write about your country "Iraq".',
         'Iraq is a big country in Asia. Its capital is Baghdad. About forty million people live in Iraq. It is very hot in summer. '
         'Agriculture is important: farmers grow dates, rice and vegetables. The oil industry is very important too. '
         'Visitors can see Babylon, Hatra and Ur, and eat masgouf. I love my country.'),
        ('Write about a country you have visited or want to visit.', ''),
        ('Write about the places you have visited and things you have done.',
         'I have been to Basra and Erbil. I have visited the Iraq Museum and I have seen very old things there. '
         'I have eaten masgouf, but I have never been to the Hawizeh Marshes. I hope to visit them one day.'),
    ],
    punctuation=[
        ('have you ever been to france', 'Have you ever been to France?'),
        ('yuki comes from japan', 'Yuki comes from Japan.'),
        ('granny has been to canada and singapore', 'Granny has been to Canada and Singapore.'),
        ('where does raji come from', 'Where does Raji come from?'),
    ],
    passages=[
        ('A visit to Babylon',
         ['Last spring, Hassan and his family visited Babylon. It is an ancient city near Hilla, about 100 kilometres south of Baghdad.',
          'They saw the famous Ishtar Gate and the old walls of the city. Hassan took a lot of photographs. His sister, Zahra,',
          'bought a small model of the lion of Babylon. Hassan has been to many places in Iraq, but he thinks Babylon is the most',
          'interesting. He has never been to another country, but he wants to visit Egypt one day.'],
         [('Babylon is near ' + B + '.', 'Hilla'),
          ('Hassan visited Babylon last spring. (True / False)', 'True'),
          ('Zahra bought a model of the (lion - gate).', 'lion'),
          ('What did they see in Babylon?', 'The Ishtar Gate and the old walls of the city.'),
          ('Hassan has been to Egypt. (True / False)', 'False – he has never been to another country.'),
          ('Hassan thinks Babylon is the most ' + B + '.', 'interesting')]),
    ],
)
