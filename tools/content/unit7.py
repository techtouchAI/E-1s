from dsl import BLANK, L, S, bank, unit

B = BLANK

UNIT = unit(
    7, 'Danger!',
    sb='64–75', ab='102–119',
    lexical=['Instructions and warnings', 'Dangers at home, at sea and in the street', 'Safety equipment'],
    communicative=['Giving instructions, orders and warnings', 'Talking about possible results: If …, … will …',
                   'Identifying dangers in the street', 'Project work: How to stay safe', 'Reading for enjoyment: Danger at sea'],
    skills=['Reading signs, posters and warnings', 'Completing a rhyming poem', 'Ordering a conversation', 'Listening for dangers'],
    grammar=['Imperatives (Do / Don\'t / Always / Never)', 'Reflexive pronouns', 'might for possible dangers', 'First conditional'],
    pronunciation=['Intonation and stress', 'Reading aloud'],
    objectives={
        'listening': 'Listen to conversations about dangers and check answers.',
        'speaking': 'Give instructions and warnings; ask and answer What will you do if …?',
        'reading': 'Read signs, safety posters, a poem, conversations and a story about danger at sea.',
        'writing': 'Write warnings and if sentences; write safety advice.',
        'mixed': 'Make a poster about how to stay safe at home, outside and when you travel.',
    },
    overview='تتناول الوحدة التعليمات والتحذيرات وجمل الأمر، والمخاطر في البيت والشارع والبحر، وضمائر الانعكاس '
             '(myself, herself…)، والجملة الشرطية من النوع الأول (If you …, you will …)، وسلامة الطريق، وقصة «خطر في البحر».',
    lessons=[
        L(1, 'Instructions', '64', '102–103',
          summary='قراءة التعليمات واللافتات ومطابقتها مع الصور، وجمل الأمر المثبتة والمنفية.',
          obj=['أن يفهم الطالب التعليمات واللافتات.', 'أن يكوّن جمل أمر مثبتة ومنفية.'],
          lang='Keep off the grass. Don\'t write in this space. Add water and mix with the flour.',
          vocab=['instructions', 'keep off', 'grass', 'flour', 'mix', 'healthy', 'official use', 'warnings'],
          sections=[
              S('exercise', 'Talk about the pictures. Then read and match the instructions to the pictures.', 'SB 64 · A',
                items=['Keep off the grass.', 'Don\'t write in this space.', 'Add water and mix with the flour.', 'Eat plenty of fruit and vegetables.',
                       'Don\'t leave keys in the car.', 'Don\'t put hot plates on the table.']),
              S('exercise', 'Look for warnings at home, in the street, in the park.', 'SB 64 · B'),
          ]),
        L(2, 'Warnings to children', '65', '104–105',
          summary='الحديث عن المخاطر في صورة المطبخ باستخدام might وضمائر الانعكاس، ومطابقة المخاطر بالأشياء.',
          obj=['أن يصف الطالب المخاطر باستخدام might.', 'أن يستخدم ضمائر الانعكاس.', 'أن يطابق أنواع المخاطر مع الأشياء.'],
          lang='She might burn herself. She might cut herself. She might fall.',
          vocab=['burn', 'cut', 'scald', 'fall', 'poisoning', 'drowning', 'choking', 'herself'],
          sections=[
              S('exercise', 'Look at the picture. Talk about the dangers you can see.', 'SB 65 · A',
                items=['She might burn herself.', 'She might cut herself.', 'She might fall.', 'She might hurt herself.',
                       'She might make herself sick.', 'She might scald herself.']),
              S('grammar', 'Find out. What\'s the difference between the two sentences?', 'SB 65',
                items=['She might burn herself. (= a hot thing, fire)', 'She might scald herself. (= a hot liquid, very hot water)']),
              S('exercise', 'Match the dangers from the box to the objects.', 'SB 65 · B',
                items=['a poisoning', 'b drowning', 'c cuts', 'd scalds', 'e choking', 'f burns', 'g falls'],
                answers=['medicine → poisoning; pool → drowning; knife → cuts; hot water → scalds; small things / plastic bags → choking; fire / matches → burns; stairs → falls']),
          ]),
        L(3, 'Watch out!', '66', '106–107',
          summary='ملصق توعوي: معظم الحوادث تقع في البيت، ونصائح لحماية الأطفال.',
          obj=['أن يستنتج الطالب معاني الكلمات من الملصق.', 'أن يستخدم Always / Never في التحذيرات.'],
          lang='Most accidents happen at home. Never let children play with matches. Always keep medicine out of the reach of children.',
          vocab=['accidents', 'medicine', 'out of the reach of', 'matches', 'plastic bags', 'knives', 'pools'],
          sections=[
              S('reading', 'Read the posters and try to work out the meaning of new words.', 'SB 66',
                body='Where do most accidents happen? In the street? On the beach? At school? No! Most accidents happen at home. DON\'T LET ACCIDENTS HAPPEN IN YOUR HOME!',
                items=['Never let children play in the kitchen.', 'Always keep medicine out of the reach of children.', 'Always keep knives away from children.',
                       'Never let children play with matches.', 'Never let children play in pools alone.', 'Always keep plastic bags out of the reach of children.']),
          ]),
        L(4, 'Going fishing', '67', '108–109', tracks=[52],
          summary='خالد وأحمد في محل مازن في أم قصر لاستئجار قارب للصيد، ومازن يسألهما: ماذا ستفعلان إذا…؟',
          obj=['أن يجيب الطالب عن أسئلة الحوار.', 'أن يسأل ويجيب: What will you do if …? If …, I\'ll …'],
          lang='What will you do if the boat sinks? If the boat sinks, we\'ll swim. If we get lost, we\'ll use a compass.',
          vocab=['hire', 'sink', 'life jacket', 'compass', 'motor', 'row', 'oars', 'free'],
          sections=[
              S('dialogue', 'Listen and read. Then answer the questions in your Activity Book.', 'SB 67 · A',
                body='Mazin has a shop near the sea in Um Qasr. When people want to go fishing, they can buy or hire everything they need in his shop. '
                     'Khalid and Ahmed are going fishing. They are in Mazin\'s shop.',
                items=['Khalid: Hi, Mazin! We\'d like to hire a boat.', 'Mazin: OK. But fishing is dangerous. Have you got everything?', 'Ahmed: I think so.',
                       'Mazin: What will you do if the boat sinks?', 'Ahmed: If the boat sinks, we\'ll swim.', 'Mazin: Yes, but you\'ll need these life jackets.',
                       'Ahmed: Oh, yes. Thanks.', 'Mazin: What will you do if you get lost?', 'Khalid: If we get lost, we\'ll use a compass.',
                       'Mazin: Right. Here you are. One compass.', 'Khalid: Thanks.', 'Mazin: Now, what will you do if the motor stops?',
                       'Ahmed: If the motor stops, we\'ll row.', 'Mazin: OK. So, you\'ll need oars, won\'t you?', 'Ahmed: Oh, yes.',
                       'Mazin: Right. One pair of oars. I think you\'ll be safe now.', 'Khalid: How much is that, Mazin?',
                       'Mazin: Let me see … Well, if you take me fishing, I\'ll give you everything free.', 'Khalid: Fantastic! Let\'s go!']),
              S('exercise', 'Activity Book: Answer the questions about the conversation.', 'AB 108 · Ex 1',
                items=['Do Ahmed and Khalid want to buy a boat?', 'Where is Mazin\'s shop?', 'What does Mazin say the boys need?', 'How much do they pay Mazin?'],
                answers=['No, they don\'t. They want to hire a boat.', 'Near the sea in Um Qasr.', 'Life jackets, a compass and a pair of oars.',
                         'Nothing – Mazin gives them everything free if they take him fishing.']),
          ]),
        L(5, 'If you do that …', '68', '110–111', tracks=[53],
          summary='قصيدة «لا تقلق!» عن نتائج الأفعال الخطرة، وقاعدة الجملة الشرطية من النوع الأول.',
          obj=['أن يكمل الطالب القصيدة بالنهايات المناسبة معتمداً على القافية.', 'أن يستنتج قاعدة الجملة الشرطية.'],
          lang='If you stand on the ball, you will fall. If I miss the first bus, I will take the next one.',
          vocab=['harm', 'joke', 'swallow', 'pill', 'scald', 'smoke', 'ambulance', 'cruel', 'brain'],
          sections=[
              S('reading', 'Complete the poem using the sentence endings from the box.', 'SB 68 · A',
                body='DON\'T WORRY!\nThere are things all around that can cause us pain.\nIt\'s easy to worry, but just use your brain.\n'
                     'If you stand on the ball, (1) …\nIf you cut your arm, (2) …\nIf you swallow a pill, (3) …\nIf you get a scald, (4) …\n'
                     'If you swallow smoke, (5) …\nIf you\'re silly in the pool, that\'s not cool.\nAnd remember that water can be cruel!\n'
                     'If something goes wrong, (6) …\nStand up tall and give a call,\nTo someone who can help.',
                items=['a it will make you ill', 'b it will cause you harm', 'c it will not be a joke', 'd you will fall', 'e you\'ll stay strong',
                       'f the ambulance will be called'],
                answers=['1 d (ball – fall)', '2 b (arm – harm)', '3 a (pill – ill)', '4 f (scald – called)', '5 c (smoke – joke)', '6 e (wrong – strong)']),
              S('grammar', 'Sentences with if', 'SB 68 · B',
                body='We use if sentences to talk about possible situations in the future. These sentences have two clauses – two linked ideas.\n'
                     'If I miss the first bus, I will take the next one.\n'
                     'Rule: With if sentences, we use the present simple tense in the if clause and will + the infinitive in the result clause.\n'
                     'We can also write if sentences with the result clause first: We will take the next bus if we miss the first one.'),
          ]),
        L(6, 'What will we do if …?', '69', '112–113', tracks=[54],
          summary='فراس (5 سنوات) يسأل أخته نورة (13 سنة) أسئلة كثيرة قبل أول رحلة تخييم في نيوزيلندا.',
          obj=['أن يخمّن الطالب إجابات نورة.', 'أن يستخدم الجملة الشرطية في السؤال والجواب.'],
          lang='What will we do if we get lost? We\'ll look at the map. What will we do if it rains? We\'ll stay in the tent.',
          vocab=['camping', 'run out of', 'petrol', 'nervous', 'map', 'tent', 'New Zealand'],
          sections=[
              S('dialogue', 'Read the conversation. Can you guess Noora\'s answers to Firas\' questions?', 'SB 69 · A',
                body='Firas and his sister, Noora, live in New Zealand. They are going camping with their family. Firas, who is five, is excited because it\'s his first '
                     'camping trip. But he\'s also nervous, so he\'s asking Noora, who is thirteen, a lot of questions.',
                items=['Firas: Where are we going?', 'Noora: We\'re going camping.', 'Firas: How are we going?', 'Noora: By car.',
                       'Firas: What will we do if we run out of petrol?', 'Noora: We\'ll (1) …', 'Firas: What will we do if we get lost?', 'Noora: We\'ll (2) …',
                       'Firas: What will we do if it rains?', 'Noora: We\'ll (3) …', 'Firas: What will we do if we get wet?', 'Noora: We\'ll (4) …',
                       'Firas: What will we do if we get hungry?', 'Noora: Mum and Dad have made sandwiches.', 'Firas: What will we do if we see a bear?',
                       'Noora: We\'ll (5) …', 'Firas: What will we do if we see a snake?', 'Noora: The same thing. We\'ll (6) … But, Firas …',
                       'Firas: Yes, Noora?', 'Noora: There aren\'t any snakes or bears in New Zealand!'],
                answers=['Possible answers: 1 buy some more / walk to a petrol station  2 look at the map  3 stay in the tent  4 change our clothes  '
                         '5 run back to the car  6 run back to the car — listen and check.']),
          ]),
        L(7, 'Danger!', '70', '114–115', tracks=[55],
          summary='الأم تبحث عن الطفلة أمل، ويتذكر سعد أنه ملأ حوض الاستحمام بماء ساخن جداً، فيركض وينقذها.',
          obj=['أن يرتب الطالب جمل سعد في الحوار.', 'أن يؤدي الحوار بنبرة مناسبة.'],
          lang='Saad, where\'s Amal? Have you seen her? I\'ve filled the bath with very hot water. Run! Run!',
          vocab=['sitting room', 'bath', 'bathroom', 'Run!', 'I\'ve got her'],
          sections=[
              S('dialogue', 'Read the conversation. What does Saad say? Put each phrase (a–g) in its place (1–7).', 'SB 70 · A',
                items=['Mum: Saad, where\'s Amal?', 'Saad: (1) I don\'t know.', 'Mum: Have you seen her?', 'Saad: (2) She was in the sitting room two minutes ago.',
                       'Mum: Did she go into the garden with you?', 'Saad: (3) No, she didn\'t.', 'Mum: Oh, no!', 'Saad: (4) What about the bathroom?',
                       'Mum: The bathroom! I\'ve filled the bath with very hot water.', 'Saad: (5) I\'ll go and look.', 'Mum: Run! Run!',
                       'Saad: (6) I\'ve got her, Mum. She\'s OK.'],
                answers=['Listen and check your answers. Then practise the conversation.']),
          ]),
        L(8, 'Road safety', '71', '116–117', tracks=[56],
          summary='اكتشاف المخاطر في صور الشارع: الدراج، حزام الأمان، الرصيف، ممر المشاة، ومقارنتها بشوارع العراق.',
          obj=['أن يحدد الطالب المخاطر في الشارع.', 'أن يعطي نصائح السلامة على الطريق.'],
          lang='Always wear a seat belt. Always use a zebra crossing. Look both ways when you cross the road.',
          vocab=['cyclist', 'handlebars', 'seat belt', 'pavement', 'zebra crossing', 'traffic lights', 'road safety'],
          sections=[
              S('exercise', 'Look at the pictures. How many dangers can you see?', 'SB 71 · A',
                items=['cyclist', 'handlebars', 'seat belt', 'pavement', 'zebra crossing'],
                answers=['e.g. A cyclist isn\'t holding the handlebars. A child isn\'t wearing a seat belt. A boy is playing in the road, not on the pavement. '
                         'People aren\'t using the zebra crossing.']),
              S('exercise', 'Talk about the pictures. How are they similar to the streets in Iraq? How are they different?', 'SB 71 · B'),
          ]),
        L(0, 'Round up', '72', '118', kind='roundUp',
          summary='مراجعة الوحدة: التعليمات والأوامر والتحذيرات، ضمائر الانعكاس، جمل الشرط.',
          obj=['أن يراجع الطالب لغة الوحدة السابعة.'],
          sections=[
              S('grammar', 'Now you can do these things', 'SB 72',
                items=['Give instructions: Cut the page along that line. Hold the knife in your right hand. Hold the fish with your left hand.',
                       'Give orders: Open the window, please. Drink this medicine. It\'s good for you.',
                       'Give warnings: Don\'t pick up that broken glass. You\'ll cut yourself. Never get into a very hot bath. You\'ll burn yourself. '
                       'Always look before you cross the street.',
                       'Use reflexive pronouns: She cut herself with a sharp knife. I bought myself a new camera yesterday. Did you hurt yourself when you fell? '
                       'We enjoyed ourselves at the park.',
                       'Use if sentences: If the phone rings, I\'ll answer it. We\'ll go home if it starts to rain. They\'ll lose the match if they don\'t try harder.']),
          ]),
        L(0, 'Danger at sea', '73', '119', kind='story', tracks=[59],
          summary='يخرج توم وديف للصيد، وينسى ديف سترة النجاة. تنقلب العاصفة القارب فينقذ توم صديقه، ثم تصل مروحية خفر السواحل لأن توم أخبرهم بوجهتهما.',
          obj=['أن يقرأ الطالب القصة للمتعة ويجيب عن سؤال ديف في النهاية.'],
          vocab=['calm', 'life jacket', 'coastguard', 'set off', 'waves', 'upturned', 'blankets', 'saved my life'],
          sections=[
              S('reading', 'Listen, read and find out.', 'SB 73',
                body='It was a lovely, sunny day. The sea was calm and quiet. Tom and Dave decided to go fishing. When they got to the boat, they put the oars, their food '
                     'and water into it.\n\'Where\'s your life jacket?\' asked Tom.\n\'It\'s at home,\' said Dave. \'I forgot it.\'\n'
                     '\'If you don\'t have a life jacket, you won\'t come in my boat,\' said Tom.\n\'Don\'t be silly,\' replied Dave. \'I won\'t need it. The weather is beautiful.\'\n'
                     '\'I don\'t like it,\' said Tom. \'The weather can change.\'\n'
                     'Tom phoned the coastguards on his mobile phone and told them where they were going. Then they got into the boat, started the motor and set off.\n'
                     'They had a good morning\'s fishing. Early in the afternoon, the sky got black and dark. \'I don\'t like that sky,\' said Tom. \'We\'re going home.\'\n'
                     '\'I agree,\' said Dave. \'Start the motor.\' But the motor wouldn\'t start. They got out the oars and tried to row, but the wind got stronger and stronger '
                     'and the waves got bigger and bigger. Suddenly, a huge wave lifted the boat up and turned it over. Tom and Dave found themselves in the water.\n'
                     '\'Hang on, Dave,\' shouted Tom. \'I\'m coming!\' Tom reached Dave and pulled him over to the upturned boat. They held on to the boat and waited for help.\n'
                     'About three hours later, they heard a noise and looked up. There was a coastguard helicopter in the sky above them. Soon they were in it. They sat there, '
                     'cold and wet, wrapped in blankets.\n\'Thanks, Tom,\' said Dave. \'You saved my life.\'\n'
                     '\'That\'s all right,\' said Tom. \'But next time you come in my boat, you\'ll wear a life jacket.\'\n'
                     '\'Yes, of course I will,\' said Dave. \'But how did they know where to look for us?\'',
                items=['Can you answer Dave\'s question?', 'Who are the characters in the story?', 'What did Dave forget?'],
                answers=['Because Tom phoned the coastguards before they set off and told them where they were going.',
                         'Tom, Dave (and the coastguards).', 'His life jacket.']),
          ]),
        L(4, 'How to stay safe', '74–75', '', kind='project',
          summary='مشروع: ملصق «كيف تبقى آمناً» بثلاثة أقسام: السلامة في البيت، في الخارج، وعند السفر.',
          obj=['أن يكتب الطالب نصائح سلامة بجمل الأمر وجمل الشرط.', 'أن يعرض الملصق ويقترح تحسينات لملصقات زملائه.'],
          sections=[
              S('text', 'You are going to make a poster. Follow the instructions.', 'SB 74–75',
                items=['Divide your poster into three sections: Safety at home – Safety outside – Safety when you travel.',
                       'Make a list of advice for each section. Find some pictures to decorate your poster. Give your poster a title.',
                       'Safety at home: Don\'t leave sharp things out. Never play in the kitchen! Don\'t run on a wet floor. Never leave medicine near small children.',
                       'Safety outside: Look both ways when you cross the road. Always use a zebra crossing. Always stay on the pavement. Always wait for the traffic lights.',
                       'Safety when you travel: What will you do if you go swimming? I\'ll make sure there\'s a lifeguard. What will you do if you get lost? '
                       'I\'ll write down the name of the hotel. I\'ll ask for directions if I need to.',
                       'Present your poster to the class. Give the other groups suggestions on how to improve their posters.']),
          ]),
    ],
)

BANK = bank(
    textbook=[
        ('Do Ahmed and Khalid want to buy a boat?', 'No, they don\'t. They want to hire a boat.'),
        ('What does Mazin say the boys need?', 'Life jackets, a compass and a pair of oars.'),
        ('Where is Mazin\'s shop? (in Um Qasr – in Basra)', 'In Um Qasr, near the sea.'),
        ('What will the boys do if they get lost?', 'They will use a compass.'),
        ('What will the boys do if the motor stops?', 'They will row.'),
        ('How much do the boys pay Mazin?', 'Nothing – he gives them everything free if they take him fishing.'),
        ('Where do most accidents happen?', 'At home.'),
        ('Where should we keep medicine?', 'Out of the reach of children.'),
        ('Where do Firas and Noora live?', 'In New Zealand.'),
        ('How old is Firas? (five – thirteen)', 'Five.'),
        ('Why is Firas nervous?', 'Because it\'s his first camping trip.'),
        ('Are there any bears in New Zealand?', 'No, there aren\'t any snakes or bears in New Zealand.'),
        ('Where was Amal two minutes ago?', 'In the sitting room.'),
        ('Why was Saad\'s mother worried about the bathroom?', 'Because she had filled the bath with very hot water.'),
        ('What should you always wear in a car?', 'A seat belt.'),
        ('Where should you cross the road?', 'At a zebra crossing.'),
    ],
    grammar=[
        ('If I ' + B + ' hard, I will pass the exam. (study - studies)', 'study', 'conditional'),
        ('If it (rain), we will stay at home. (Correct)', 'If it rains, we will stay at home.', 'conditional'),
        ('If you touch the fire, you (burn) yourself. (Correct)', 'If you touch the fire, you will burn yourself.', 'conditional'),
        ('If the boat sinks, we ' + B + ' swim. (will – would)', 'will', 'conditional'),
        ('Nadia had some money, so she bought ' + B + ' a new phone. (herself – himself)', 'herself', 'reflexive'),
        ('Be careful! You\'ll cut ' + B + '. (yourself – myself)', 'yourself', 'reflexive'),
        ('We enjoyed (us) at the park. (Correct)', 'We enjoyed ourselves at the park.', 'reflexive'),
        ('Ali hurt (him) when he fell. (Correct)', 'Ali hurt himself when he fell.', 'reflexive'),
        ('Play with matches. (Negative)', 'Don\'t play with matches.', 'imperative'),
        ('Touch the hot plates. (Negative)', 'Don\'t touch the hot plates.', 'imperative'),
        ('let – Never – children – with – play – matches. (re - order)', 'Never let children play with matches.', 're-order'),
        ('get – If – lost – we, – we\'ll – compass – a – use. (re - order)', 'If we get lost, we\'ll use a compass.', 're-order'),
        ('Tom phone the coastguards. (past simple tense)', 'Tom phoned the coastguards.', 'past simple'),
        ('Dave forget his life jacket. (past simple tense)', 'Dave forgot his life jacket.', 'past simple'),
        ('She might (burn) herself. (Correct)', 'She might burn herself.', 'might'),
    ],
    vocabulary=[
        ('Things you light a fire with ' + B, 'matches'),
        ('We wear a ' + B + ' in a boat to stay safe in the water.', 'life jacket'),
        ('A ' + B + ' shows you which way is north.', 'compass'),
        ('We use ' + B + ' to row a boat.', 'oars'),
        ('When you pay to use a boat for a short time, you ' + B + ' it.', 'hire'),
        ('We cross the road at a ' + B + ' crossing.', 'zebra'),
        ('People walk on the ' + B + ', not in the road.', 'pavement'),
        ('Always wear a ' + B + ' in the car.', 'seat belt'),
        ('The ' + B + ' takes sick people to hospital.', 'ambulance'),
        ('Keep medicine out of the ' + B + ' of children.', 'reach'),
        ('The ' + B + ' helicopter saved Tom and Dave.', 'coastguard'),
        ('Very hot water can ' + B + ' you.', 'scald'),
    ],
    story=[
        ('Who are the characters in the story "Danger at sea"?', 'Tom and Dave (and the coastguards).'),
        ('What did Dave forget? (his life jacket – his mobile)', 'His life jacket.'),
        ('Who did Tom phone before they set off?', 'The coastguards.'),
        ('The weather was bad in the morning. (True / False)', 'False – it was a lovely, sunny day.'),
        ('What happened to the motor?', 'It wouldn\'t start.'),
        ('A huge ' + B + ' turned the boat over.', 'wave'),
        ('How long did they wait for help?', 'About three hours.'),
        ('How did the coastguards know where to look?', 'Because Tom told them where they were going.'),
        ('Dave said: "Thanks, Tom. You ' + B + ' my life."', 'saved'),
    ],
    writing=[
        ('Write about how to stay safe at home.',
         'Most accidents happen at home, so we must be careful. Never let children play in the kitchen or with matches. Always keep medicine and knives '
         'out of the reach of children. Don\'t run on a wet floor. If you touch something hot, you will burn yourself.'),
        ('Write about road safety.',
         'Always look both ways before you cross the road and use a zebra crossing. Walk on the pavement, not in the road. '
         'Always wear a seat belt in the car. If you ride a bike, hold the handlebars and wear a helmet.'),
        ('Write what you will do if you get lost in a city.', ''),
    ],
    punctuation=[
        ('watch out', 'Watch out!'),
        ('don\'t play with matches', 'Don\'t play with matches.'),
        ('what will you do if the boat sinks', 'What will you do if the boat sinks?'),
        ('mazin has a shop in um qasr', 'Mazin has a shop in Um Qasr.'),
    ],
    passages=[
        ('A day at the beach',
         ['Last Friday, Omar and his family went to the beach near Basra. Before he went into the sea, his father said,',
          '"If you swim too far, you will be in danger. Stay near the lifeguard." Omar swam and played with his brother.',
          'At midday, the sun was very hot, so his mother told them to wear their hats. Suddenly, Omar\'s little brother cut',
          'himself on a sharp shell. Luckily, the lifeguard had a first aid box. Omar learnt that the sea can be dangerous.'],
         [('Omar went to the beach last ' + B + '.', 'Friday'),
          ('Omar\'s father told him to stay near the lifeguard. (True / False)', 'True'),
          ('Omar\'s brother cut himself on a (shell - knife).', 'shell'),
          ('Why did his mother tell them to wear hats?', 'Because the sun was very hot.'),
          ('Who had a first aid box?', 'The lifeguard.'),
          ('What did Omar learn?', 'That the sea can be dangerous.')]),
    ],
)
