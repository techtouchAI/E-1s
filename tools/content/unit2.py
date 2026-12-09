from dsl import BLANK, L, S, bank, unit

B = BLANK

UNIT = unit(
    2, 'Dates and seasons',
    sb='16–25', ab='22–39',
    lexical=['Seasons and weather', 'Months, dates and ordinal numbers', 'School terms and holidays', 'Festivals'],
    communicative=['Talking about the weather and the seasons', 'Saying and writing dates',
                   'Talking about the school year and festivals in Iraq',
                   'Reading for enjoyment: New Year\'s Day in London'],
    skills=['Listening to a weather forecast', 'Reading a factual text (Life in Boronuk, Bobsleighing)',
            'Learning a poem and a rhyme', 'Writing about the school year'],
    grammar=['Time phrases', 'Future simple: will / won\'t', 'Time adverbials', 'Comparatives and superlatives'],
    pronunciation=['Intonation: performing two rhymes'],
    objectives={
        'listening': 'Listen to a weather forecast and a conversation about plans and pick out details.',
        'speaking': 'Talk about the seasons, the weather, dates, birthdays and festivals.',
        'reading': 'Read about life in a very cold town, a winter sport, school terms and a story.',
        'writing': 'Write dates correctly and write about your school year and a festival.',
        'mixed': 'Learn and perform a poem about the months and a rhyme about the days of each month.',
    },
    overview='تتناول الوحدة الفصول الأربعة والطقس، والتنبؤ بالمستقبل بـ will، وأسماء الشهور والتواريخ والأعداد الترتيبية، '
             'والحياة في بلدة بورونوك شديدة البرودة، ورياضة الزلاجات، والفصول الدراسية في إنكلترا مقارنة بالعراق، وعيد الفطر، '
             'وقصة «يوم رأس السنة في لندن».',
    lessons=[
        L(1, 'Our four seasons', '16', '22–23', tracks=[13, 14],
          summary='الفصول الأربعة في إنكلترا وطقس كل فصل، ونشرة جوية لمدينة لندن ليوم غد.',
          obj=['أن يسمّي الطالب الفصول الأربعة ويصف طقس كل فصل.',
               'أن يسأل عن الطقس: What\'s the weather like in summer?',
               'أن يفهم نشرة جوية بسيطة بصيغة will.'],
          lang='In winter, it is always cold and it usually snows. What\'s the weather like in summer? It will be sunny tomorrow morning.',
          vocab=['season', 'winter', 'spring', 'summer', 'autumn', 'rain', 'snow', 'sunny', 'warm', 'windy',
                 'cool', 'cloudy', 'mild', 'dry', 'temperature', 'weather forecast'],
          sections=[
              S('reading', 'There are four seasons in England', 'SB 16 · A',
                body='There are four seasons in England. They are called winter, spring, summer and autumn. '
                     'In winter, it is always cold and it usually snows. In spring, it is often warm and it usually rains. '
                     'In summer, it is usually sunny and it is sometimes hot. In autumn, it is cool and it is often windy.'),
              S('exercise', 'Ask and answer questions about the weather in England.', 'SB 16 · B',
                items=['What\'s the weather like in summer?', 'What\'s the weather like in winter?'],
                answers=['In summer, it is usually sunny and it is sometimes hot.',
                         'In winter, it is always cold and it usually snows.']),
              S('reading', 'The weather forecast', 'SB 16 · C',
                body='London – Here is the weather forecast for tomorrow. It will be a mild day, but it will be cloudy with some '
                     'rain in the morning. In the afternoon, it will be dry and sunny. The temperature will be 18 degrees.',
                items=['What will the weather be like in London tomorrow?',
                       'Tom and Susan go to school in London. What do you think they will wear tomorrow morning?'],
                answers=['It will be mild; cloudy with some rain in the morning, then dry and sunny in the afternoon. 18 degrees.',
                         'They will wear coats / raincoats and take umbrellas.']),
              S('tip', 'Time phrases', 'SB 16',
                body='You can usually put phrases like these at the beginning or at the end of sentences.\n'
                     'Tomorrow morning it will be sunny. = It will be sunny tomorrow morning.'),
          ]),
        L(2, 'What will we do?', '17', '24–25', tracks=[15],
          summary='حوار شعري بين جدّ وحفيده عمّا سيفعلانه غداً صباحاً وبعد الظهر وفي الليل وفي العام القادم.',
          obj=['أن يستخدم الطالب will للحديث عن المستقبل.', 'أن يسأل ويجيب: What will you do tomorrow …?'],
          lang='What will we do tomorrow morning? We can make balls of snow to throw. Tomorrow night, you\'ll be on a flight.',
          vocab=['tomorrow', 'next year', 'pack', 'suitcase', 'flight', 'asleep', 'spoon'],
          sections=[
              S('dialogue', 'Listen to the conversation. Number the pictures in the order you hear them.', 'SB 17 · A',
                items=['Grandson: What will we do tomorrow morning?',
                       'Grandfather: Well, the temperature will be low, with lots of snow. We can make balls of snow to throw.',
                       'Grandson: What will we do tomorrow afternoon?',
                       'Grandfather: Tomorrow afternoon is very soon. We can eat snow with a spoon.',
                       'Grandson: What else will we do tomorrow afternoon?',
                       'Grandfather: You will pack your suitcase, because you are leaving. Going back to where it is sunny and warm.',
                       'Grandson: What will we do tomorrow night?',
                       'Grandfather: Tomorrow night, you\'ll be on a flight. I\'ll be at home, asleep.',
                       'Grandson: What will we do next year?',
                       'Grandfather: Next year? This time next year? Why, you will be here.']),
              S('exercise', 'Ask and answer the questions.', 'SB 17 · B',
                items=['What will you do tomorrow morning?', 'What will you do tomorrow afternoon?', 'What will you do tomorrow night?'],
                answers=['e.g. I\'ll go to school.', 'e.g. I\'ll do my homework.', 'e.g. I\'ll watch TV with my family.']),
          ]),
        L(3, 'The months of the year', '18', '26–27', tracks=[16, 17],
          summary='أسماء الشهور وقصيدة عن طقس كل شهر، وجدول درجات الحرارة في إنكلترا.',
          obj=['أن ينطق الطالب أسماء الشهور ويكتبها بحرف كبير.', 'أن يقرأ جدولاً ويجيب عن أسئلته.',
               'أن يستخدم صيغة التفضيل: the coldest / the hottest month.'],
          lang='When does it snow? Which is the coldest month? Which is the hottest month?',
          vocab=['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October',
                 'November', 'December', 'the worst of the lot'],
          sections=[
              S('reading', 'Listen and read. Learn the poem. Which country is this?', 'SB 18 · B',
                body='January, February, the weather\'s cold\nBut in March and April, ice cream is sold.\n'
                     'May is the month when we all have fun –\nWe can swim and play out in the sun.\n'
                     'In June, of course, it\'s very hot,\nJuly and August – the worst of the lot.\n'
                     'September, October, getting cooler again.\nNovember, December, here comes the rain.',
                answers=['Iraq.']),
              S('tip', 'The names of the months', 'SB 18',
                body='The names of the months begin with a capital letter: April, July, December.'),
              S('exercise', 'Look at the table and answer the questions about England.', 'SB 18 · C',
                body='Jan 3°C · Feb 5°C · Mar 9°C · Apr 12°C · May 15°C · Jun 23°C · Jul 26°C · Aug 25°C · Sep 15°C · Oct 8°C · Nov 8°C · Dec 5°C',
                items=['When does it snow?', 'When is it cloudy?', 'When is it windy?',
                       'Which is the coldest month?', 'Which is the hottest month?'],
                answers=['(according to the table symbols) in winter – January, February and December.',
                         '(according to the table symbols)', '(according to the table symbols)',
                         'January (3°C).', 'July (26°C).']),
          ]),
        L(4, "What's the date?", '19', '28–29', tracks=[18, 19],
          summary='قصيدة عدد أيام الشهور، والأعداد الترتيبية، وطريقة قول التاريخ وكتابته.',
          obj=['أن يحفظ الطالب قصيدة عدد أيام الشهور.', 'أن يقرأ الأعداد الترتيبية ويكتبها.',
               'أن يقول التاريخ ويكتبه بطريقتين.', 'أن يسأل عن تاريخ الميلاد.'],
          lang='When is your birthday? My birthday is the twenty-eighth of February. I\'ll be thirteen.',
          vocab=['first', 'second', 'third', 'fourth', 'fifth', 'twelfth', 'twentieth', 'leap year', 'calendar', 'birthday'],
          sections=[
              S('reading', 'Listen and read. Learn the rhyme.', 'SB 19 · A',
                body='Thirty days has September,\nApril, June and November.\nAll the rest have thirty-one,\n'
                     'Except February alone\nWith only twenty-eight days clear\nAnd twenty-nine in each leap year.',
                items=['How many days are there in one year?', 'How many days are there in a leap year?'],
                answers=['365 days.', '366 days.']),
              S('grammar', 'Saying and writing dates', 'SB 19',
                body='We say: The first of July or July the first.\nWe write: 1st July or 1 July.',
                items=['first (1st), second (2nd), third (3rd), fourth (4th), fifth (5th)',
                       'sixth, seventh, eighth, ninth, tenth, eleventh, twelfth',
                       'thirteenth … twentieth, twenty-first, twenty-second … thirtieth, thirty-first']),
              S('exercise', 'Ask and answer.', 'SB 19 · C',
                items=['When is your birthday?', 'How old will you be on your next birthday?'],
                answers=['e.g. My birthday is the twenty-eighth of February.', 'e.g. I\'ll be thirteen.']),
              S('text', 'Iraqi Armed Forces Day', 'SB 19', body='Iraqi Armed Forces Day is 6th January.'),
          ]),
        L(5, 'Life in Boronuk', '20', '30–31', tracks=[20],
          summary='نص عن بلدة بورونوك في شرق روسيا حيث تنخفض الحرارة إلى 67 تحت الصفر، وكيف يتكيف الناس مع البرد.',
          obj=['أن يقرأ الطالب نصاً معلوماتياً ويستخرج التفاصيل.', 'أن يجيب: Why do you have to be careful if you wear glasses?'],
          lang='In winter, the temperature can go as low as -67°C. Drinking water comes in blocks of ice.',
          vocab=['freeze', 'ink', 'adapt', 'complicated', 'blocks of ice', 'battery', 'petrol', 'engine', 'metal', 'stick'],
          sections=[
              S('reading', 'Listen, read and find out.', 'SB 20 · A',
                body='The weather can be very strange, especially in places like England. The weather forecast says it will be warm and sunny, '
                     'but when you wake up it\'s cold and rainy. It also changes very quickly. The sky can be blue one moment, and then covered '
                     'by clouds the next. But can you imagine living somewhere so cold that the ink in your pen freezes? This happens a lot in the '
                     'town of Boronuk in the east of Russia. In winter, the temperature can go as low as -67°C. The inside of your fridge is 4°C, '
                     'and your freezer is around -18°C. Humans are very good at adapting to every new situation. For the people of Boronuk, life '
                     'carries on as normal. There are horses in the field, children go to school and adults go to work.\n'
                     'There are a few things which make life here a little more complicated. Drinking water doesn\'t come in bottles, it comes in '
                     'blocks of ice. The battery in your phone will only work for a few minutes if you don\'t keep it warm. Even the petrol in your '
                     'car will freeze. This is why some people keep their car engines on all day. Oh, and never wear glasses made of metal, because '
                     'they could stick to your face! Nobody in Boronuk asks what the weather will be like tomorrow, because everyone knows. '
                     'It will be cold, cold, cold.',
                items=['Why do you have to be careful if you wear glasses?', 'How cold can it be in Boronuk in winter?',
                       'How does drinking water come in Boronuk?', 'Why do some people keep their car engines on all day?',
                       'Find Boronuk on a map. Why is it so cold there?'],
                answers=['Because glasses made of metal could stick to your face.', 'As low as -67°C.',
                         'It comes in blocks of ice.', 'Because the petrol in the car will freeze.',
                         'It is in the east of Russia, in the far north (Siberia).']),
          ]),
        L(6, 'Different schools', '21', '32–33',
          summary='يلتقي ياسر بسايمون الإنكليزي في الحديقة في كانون الأول، ويتعرف على الفصول الدراسية الثلاثة وعطل المدرسة في إنكلترا.',
          obj=['أن يقرأ الطالب نصاً قصصياً ويجيب عن أسئلته.', 'أن يقارن بين السنة الدراسية في إنكلترا والعراق.',
               'أن يحدد العطل الثابتة والمتغيرة في العراق.'],
          lang='There are three terms in the school year in England. We don\'t have terms. We have semesters.',
          vocab=['term', 'semester', 'half-term', 'skateboard', 'holiday', 'the middle of'],
          sections=[
              S('reading', 'Read and answer the question.', 'SB 21 · A',
                body='One afternoon, Yassir was playing in the park. It was December and it was windy. Another boy was playing on a skateboard. '
                     'He was playing alone. He was not from Iraq.\n'
                     '\'Hello,\' said Yassir. \'My name\'s Yassir. Where are you from?\'\n'
                     'The other boy was from England and his name was Simon. \'My father works in Basra,\' he said. \'I\'m on holiday here.\'\n'
                     '\'On holiday!\' said Yassir. \'Don\'t you go to school?\'\n'
                     '\'Yes,\' said Simon, \'but we have holidays now.\'\n'
                     '\'Holidays in December!\' said Yassir.\n'
                     'Simon explained. There are three terms in the school year in England – the autumn term, the spring term and the summer term. '
                     'The students have two weeks\' holiday at Christmas and two weeks\' holiday in spring. They also have six weeks\' holiday in summer. '
                     'The school year begins in September.\n'
                     '\'And we have one week\'s holiday in the middle of each term. That\'s called a half-term holiday,\' Simon added. \'What about you?\'\n'
                     '\'We don\'t have terms. We have semesters,\' Yassir began. \'Some of our holidays are at the same time every year. Iraqi Armed Forces Day, '
                     'for example. But other holidays are at different times every year. Eid al-Fitr, for example.\'\n'
                     '\'What\'s Eid al-Fitr?\' asked Simon.',
                items=['Which holidays are at the same time every year in Iraq?', 'Where is Simon from?',
                       'Where does Simon\'s father work?', 'How many terms are there in the school year in England?',
                       'When does the school year begin in England?'],
                answers=['Iraqi Armed Forces Day (6th January), for example.', 'He is from England.', 'He works in Basra.',
                         'Three: the autumn term, the spring term and the summer term.', 'In September.']),
              S('exercise', 'Tell Simon about your school year.', 'SB 21 · B',
                answers=['e.g. Our school year begins in October. We have two semesters. We have a mid-year holiday in winter.']),
          ]),
        L(7, 'Bobsleighing: the fastest winter sport', '22', '34–35', tracks=[21],
          summary='نص بأسلوب سؤال وجواب عن رياضة الزلاجات الجماعية: سرعتها وخطورتها ودور كل عضو في الفريق.',
          obj=['أن يقرأ الطالب نصاً بأسلوب سؤال وجواب.', 'أن يستخرج حقائق وأرقاماً من النص.', 'أن يعبّر عن رأيه في هذه الرياضة.'],
          lang='How fast can a bobsleigh travel? It\'s much faster than a car driving along the motorway!',
          vocab=['bobsleigh', 'gravity', 'brake', 'helmet', 'crash', 'motorway', 'world record', 'protected', 'trained'],
          sections=[
              S('reading', 'Listen, read and answer the question.', 'SB 22 · A',
                body='You know what it\'s like to travel fast in a car or on a train. And you know how it feels to run down a hill. It\'s very difficult '
                     'to stay in control. You think you might fall at any moment. Well, how do you feel about the idea of racing down a mountain in a bobsleigh?\n'
                     'Bobsleighing is a very exciting, and dangerous, winter sport. In teams of four, two or one, gravity carries you down the mountain.\n'
                     'Can you control the bobsleigh? Yes, the driver can pull a wire that helps the bobsleigh turn left or right.\n'
                     'Is there a brake? Yes, but teams only use it after they pass the finish line.\n'
                     'How fast can a bobsleigh travel? It\'s very normal for a bobsleigh to travel at 150 km/h, but the world record is an amazing 201 km/h. '
                     'That\'s much faster than a car driving along the motorway!\n'
                     'Is it dangerous? The teams wear helmets and are well protected. They\'re also very well trained and know what to do if there\'s a '
                     'problem. But accidents can still happen, and crashes are common.\n'
                     'What do each of the team members do? In four-person teams, one person is the driver, and another controls the brakes. The other two '
                     'push the bobsleigh at the start. They also make the bobsleigh heavier, and this helps the bobsleigh travel faster.\n'
                     'Can you close your eyes? It\'s not a good idea if you\'re the driver, but the other team members can close their eyes!',
                items=['At what speed did the fastest bobsleigh travel?', 'When do teams use the brake?',
                       'How many people can be in a bobsleigh team?', 'Why do the teams wear helmets?'],
                answers=['201 km/h.', 'Only after they pass the finish line.', 'Four, two or one.',
                         'To be protected, because accidents and crashes can happen.']),
              S('exercise', 'Do you want to try this sport?', 'SB 22 · B', answers=['e.g. Yes, I do. It\'s exciting! / No, I don\'t. It\'s dangerous.']),
          ]),
        L(8, 'Eid al-Fitr', '23', '36–37', tracks=[22],
          summary='والد ياسر يشرح لسايمون عيد الفطر وشهر رمضان: الصيام من الفجر إلى الغروب، والصلاة، والتهاني.',
          obj=['أن يستنتج الطالب معاني الكلمات من الصور والسياق.', 'أن يشرح عيد الفطر ورمضان بالإنكليزية.'],
          lang='What\'s Eid al-Fitr? It\'s a festival at the end of Ramadan. In Ramadan, we fast during the day, from dawn to dusk.',
          vocab=['festival', 'fast', 'dawn', 'dusk', 'break our fast', 'sunset', 'pray', 'Eid mubarak'],
          sections=[
              S('dialogue', 'Yassir\'s father explains Eid al-Fitr to Simon.', 'SB 23 · A',
                items=['Simon: How do you do?', 'Simon: What\'s Eid al-Fitr?',
                       'Father: It\'s a festival at the end of Ramadan.', 'Simon: What\'s Ramadan?',
                       'Father: In Ramadan, we fast during the day, from dawn to dusk. We break our fast after sunset.',
                       'Father: On the day of Eid, first, we pray. … Eid mubarak!']),
              S('vocabulary', 'Work out the meaning of the words.', 'SB 23 · B',
                items=['festival', 'fast', 'dawn', 'dusk', 'break our fast'],
                answers=['festival: a special day or time when people celebrate', 'fast: not eat or drink',
                         'dawn: the time when the sun comes up', 'dusk: the time when the sun goes down',
                         'break our fast: eat our first meal after fasting']),
          ]),
        L(0, 'Round up', '24', '38', kind='roundUp',
          summary='مراجعة الوحدة: التاريخ، المستقبل بـ will، الفصول، السنة الدراسية والأعياد.',
          obj=['أن يراجع الطالب لغة الوحدة الثانية.'],
          sections=[
              S('grammar', 'Now you can do these things', 'SB 24',
                items=['Say and write the date: My birthday is the twenty-first of April. (21st April)',
                       'My friend\'s birthday is the fourth of December. (4 December)',
                       'Say what will happen in the future: Tomorrow morning it will be cold and windy. It will be sunny in the afternoon.',
                       'The temperature will be 14 degrees. I\'ll be fourteen on my next birthday. I won\'t be at school tomorrow morning.',
                       'Talk about the seasons in England: In winter, it is always cold. In spring, it usually rains.',
                       'In summer, it is sometimes hot. In autumn, it is often windy.',
                       'Talk and write about your school year; tell someone about festivals in Iraq; say a rhyme to remember the number of days in each month.']),
          ]),
        L(0, "New Year's Day in London", '25', '39', kind='story', tracks=[23],
          summary='يحكي ياسر عن صعوده عجلة «عين لندن» مع عائلته يوم رأس السنة، فبدأ الثلج يتساقط ولم يروا شيئاً من القمة سوى الثلج.',
          obj=['أن يقرأ الطالب القصة للمتعة ويجيب عن أسئلتها.'],
          vocab=['London Eye', 'wheel', 'cabin', 'New Year\'s Eve', 'midnight', 'view', 'frightened', 'thicker'],
          sections=[
              S('reading', 'Listen, read and find out.', 'SB 25',
                body='I\'ll never forget January the first. I was in London with my parents and older sister, Halla. We wanted to go on the London Eye. '
                     'That\'s a big wheel that takes you up in the air above London. It is 135 metres high and is next to the River Thames. People say '
                     'that the view from the top is fantastic. You can see all over London – and London is over 80 kilometres wide.\n'
                     'We went out after breakfast. It was cloudy and cold. There were not many people in the street because the evening before was '
                     'New Year\'s Eve, the last day of the old year. On New Year\'s Eve, people there have a party. They visit friends or walk round the '
                     'streets. At midnight, they hold hands and sing a special song. They go to bed late.\n'
                     'At the London Eye, we got into one of the cabins. As the door closed, it started to snow. \'Look, Halla! It\'s snowing,\' I shouted.\n'
                     'We started to go up and up. As we went higher and higher, the snow got thicker and thicker. When we reached the top, we could see '
                     'nothing but snow. We could not see the ground. We could not see the famous view. Only snow. We were in a white cloud.\n'
                     '\'Are you frightened, Halla?\' I asked. \'No,\' she said. \'Are you?\' I said nothing. Mum and Dad said nothing. The wheel turned slowly '
                     'and took us back to the ground. It was still snowing. It snowed all day. No, I\'ll never forget New Year\'s Day in London!',
                items=['What did Yassir see from the top of the big wheel?', 'Was he happy that he went on the London Eye?',
                       'Would you like to go on the London Eye?'],
                answers=['Nothing but snow.', 'No – they couldn\'t see the famous view; he will never forget it.', 'e.g. Yes, I would.']),
          ]),
    ],
)

BANK = bank(
    textbook=[
        ('How many seasons are there in England?', 'There are four seasons.'),
        ('What is the weather like in England in winter?', 'It is always cold and it usually snows.'),
        ('What will the temperature be in London tomorrow? (18 – 25) degrees', '18 degrees.'),
        ('What will the weather be like in London in the afternoon?', 'It will be dry and sunny.'),
        ('Where is Boronuk?', 'It is in the east of Russia.'),
        ('How cold can it be in Boronuk in winter?', 'As low as -67°C.'),
        ('How does drinking water come in Boronuk? (in bottles – in blocks of ice)', 'In blocks of ice.'),
        ('Why shouldn\'t people in Boronuk wear glasses made of metal?', 'Because they could stick to their faces.'),
        ('Where does Simon\'s father work?', 'He works in Basra.'),
        ('Who is on holiday? (Yassir - Simon)', 'Simon.'),
        ('How many terms are there in the school year in England?', 'Three terms.'),
        ('When does the school year begin in England?', 'In September.'),
        ('What is a half-term holiday?', 'One week\'s holiday in the middle of each term.'),
        ('What is the world record for a bobsleigh?', '201 km/h.'),
        ('When do bobsleigh teams use the brake?', 'Only after they pass the finish line.'),
        ('What is Eid al-Fitr?', 'It\'s a festival at the end of Ramadan.'),
        ('When do Muslims fast in Ramadan? (from dawn to dusk – from dusk to dawn)', 'From dawn to dusk.'),
        ('When is Iraqi Armed Forces Day?', 'On the 6th of January.'),
        ('How many days are there in a leap year?', '366 days.'),
    ],
    grammar=[
        ('It (be) sunny tomorrow. (Correct)', 'It will be sunny tomorrow.', 'will'),
        ('I will be at school tomorrow morning. (Negative)', 'I won\'t be at school tomorrow morning.', 'negative'),
        ('It will rain tomorrow. (Make a question)', 'Will it rain tomorrow?', 'question'),
        ('What ' + B + ' we do tomorrow? (will – did)', 'will', 'will'),
        ('January is the (colder – coldest) month in England.', 'coldest', 'superlative'),
        ('July is (hotter – hottest) than March.', 'hotter', 'comparative'),
        ('Bobsleighing is the (fast) winter sport. (Correct)', 'Bobsleighing is the fastest winter sport.', 'superlative'),
        ('A bobsleigh is (fast) than a car. (Correct)', 'A bobsleigh is faster than a car.', 'comparative'),
        ('is – My – birthday – May – in. (re - order)', 'My birthday is in May.', 're-order'),
        ('it – winter – In – snows – usually. (re - order)', 'In winter, it usually snows.', 're-order'),
        ('My birthday is ' + B + ' the 3rd of April. (on – in)', 'on', 'prepositions'),
        ('It is cold ' + B + ' winter. (in – at)', 'in', 'prepositions'),
        ('Yassir was playing in the park when he (meet) Simon. (Correct)', 'Yassir was playing in the park when he met Simon.', 'past simple'),
        ('Simon go to the park in December. (past simple tense)', 'Simon went to the park in December.', 'past simple'),
        ('We have three terms. (Negative)', 'We don\'t have three terms.', 'negative'),
        ('I\'ll be thirteen on my next birthday. (Ask a question)', 'How old will you be on your next birthday?', 'question'),
    ],
    vocabulary=[
        ('The four seasons are winter, spring, summer and ' + B + '.', 'autumn'),
        (B + ' is the shortest month of the year.', 'February'),
        ('A year with 366 days is a ' + B + ' year.', 'leap'),
        ('The time when the sun comes up is ' + B + '.', 'dawn'),
        ('The time when the sun goes down is ' + B + '.', 'dusk'),
        ('Eid al-Fitr is a ' + B + ' at the end of Ramadan.', 'festival'),
        ('In Boronuk, the ink in your pen ' + B + '.', 'freezes'),
        ('The weather ' + B + ' tells us what the weather will be like tomorrow.', 'forecast'),
        ('The bobsleigh team wear ' + B + ' to protect their heads.', 'helmets'),
        ('In England, the school year has three ' + B + '.', 'terms'),
        ('In Iraq, the school year has two ' + B + '.', 'semesters'),
        ('Not too hot and not too cold. It is a ' + B + ' day.', 'mild'),
    ],
    story=[
        ('Who are the characters in the story "New Year\'s Day in London"?', 'Yassir, his sister Halla and their parents.'),
        ('What is the London Eye?', 'A big wheel that takes you up in the air above London.'),
        ('How high is the London Eye? (135 – 80) metres', '135 metres.'),
        ('The London Eye is next to the River ' + B + '.', 'Thames'),
        ('Why were there not many people in the street?', 'Because the evening before was New Year\'s Eve and people went to bed late.'),
        ('What happened when the cabin door closed?', 'It started to snow.'),
        ('They could see all of London from the top. (True / False)', 'False – they could see nothing but snow.'),
        ('What do people in London do at midnight on New Year\'s Eve?', 'They hold hands and sing a special song.'),
        ('Halla was frightened at the top of the wheel. (True / False)', 'False – she said "No".'),
        ('What is the story about?', 'A ride on the London Eye on a snowy day.'),
        ('Why were the streets quiet?', "It was New Year's Day, a public holiday."),
        ('What is the name of the last day of the year?', "New Year's Eve."),
        ('Why did Yassir not answer Halla when she asked if he was frightened?', 'Maybe he was frightened, disappointed, or both.'),
    ],
    writing=[
        ('Write about the four seasons in Iraq.',
         'There are four seasons in Iraq. In winter, it is cold and it sometimes rains. In spring, it is warm and sunny. '
         'Summer is very hot – July and August are the hottest months. In autumn, it is getting cooler again.'),
        ('Write about your school year.',
         'Our school year begins in October. We have two semesters. We have a holiday in the middle of the year. '
         'Some of our holidays are at the same time every year, like Iraqi Armed Forces Day on the 6th of January.'),
        ('Write about Eid al-Fitr.',
         'Eid al-Fitr is a festival at the end of Ramadan. In Ramadan, we fast from dawn to dusk. On the day of Eid, '
         'first we pray, then we visit our relatives and friends. We wear new clothes and say "Eid mubarak!"'),
        ('Write a paragraph about your birthday.', ''),
    ],
    punctuation=[
        ('my birthday is on the first of may', 'My birthday is on the first of May.'),
        ('what will the weather be like tomorrow', 'What will the weather be like tomorrow?'),
        ('simon is from england', 'Simon is from England.'),
        ('when is eid al-fitr', 'When is Eid al-Fitr?'),
        ('the london eye is next to the river thames', 'The London Eye is next to the River Thames.'),
    ],
    passages=[
        ('Winter in Erbil',
         ['Sara lives in Erbil in the north of Iraq. Winter there is colder than in Baghdad. In January it often rains and',
          'sometimes it snows on the mountains. Last year, on the 15th of January, Sara and her brother went to the mountains',
          'with their father. They made balls of snow and threw them at each other. They wore warm coats and gloves.',
          'Sara thinks winter is the best season because she loves the snow.'],
         [('Sara lives in ' + B + '.', 'Erbil'),
          ('Winter in Erbil is colder than in Baghdad. (True / False)', 'True'),
          ('It sometimes (snows - rains) on the mountains.', 'snows'),
          ('When did Sara go to the mountains?', 'On the 15th of January last year.'),
          ('What did they wear?', 'They wore warm coats and gloves.'),
          ('Sara thinks ' + B + ' is the best season.', 'winter')]),
        ('A school in England',
         ['Tom is twelve years old. He goes to a school in London. His school year begins in September and has three terms.',
          'Tom has two weeks\' holiday at Christmas and six weeks\' holiday in summer. In the middle of each term he has a',
          'one-week holiday. Tom\'s favourite season is summer because he can play football in the park every day.',
          'He doesn\'t like winter because it is cold and dark early in the evening.'],
         [('Tom goes to a school in ' + B + '.', 'London'),
          ('Tom\'s school year has two semesters. (True / False)', 'False – it has three terms.'),
          ('Tom has (six - two) weeks\' holiday in summer.', 'six'),
          ('When does Tom\'s school year begin?', 'In September.'),
          ('Why does Tom like summer?', 'Because he can play football in the park every day.'),
          ('Tom doesn\'t like ' + B + '.', 'winter')]),
    ],
)
