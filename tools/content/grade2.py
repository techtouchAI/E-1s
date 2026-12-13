"""Structured content for the 2nd Intermediate English books.

Sources: the 2021 revised Student's Book and Activity Book under ``2s/``.
Page-addressable OCR transcriptions are build-time source text in
``grade2_pages.py``. The repository's ``sources/teacher_guide.pdf`` is for
1st Intermediate; no 2nd-grade Teacher's Guide was supplied, so answers are
not attributed to a missing official guide.
"""

import re

from dsl import BLANK, L, S, unit
from grade2_pages import ACTIVITY_BOOK_PAGES, STUDENT_BOOK_PAGES


# Book-map information, Student's Book pp. 2–3.
UNIT_META = {
    1: {
        'title': 'A school magazine', 'sb': '4–16', 'ab': '4–21',
        'lexical': ['School magazines and their sections', 'Writing, editing and publishing', 'Personality adjectives'],
        'communicative': ['Making suggestions', 'Expressing preferences and opinions', 'Interviewing a local personality'],
        'skills': ['Reading for gist, sequence and detail', 'Taking notes and expanding them', 'Writing an interview and a short personal story'],
        'grammar': ["Possessive apostrophe s", 'Gerunds after like, love and dislike', 'Defining relative clauses with who', 'For and since', 'Very for emphasis', 'Should and should not'],
        'pronunciation': ['Syllable stress', 'Reading interviews and stories aloud'],
        'overview': 'تعرّف الوحدة الطالب بصحافة المدرسة وأقسام المجلة، وتدرّبه على إجراء مقابلة وكتابة النصيحة والقصة الشخصية، مع مراجعة الملكية وعبارات الإعجاب والزمن مع for و since.',
    },
    2: {
        'title': 'Healthy lifestyle', 'sb': '17–27', 'ab': '22–39',
        'lexical': ['Exercise and fitness', 'Food and healthy eating', 'Ailments, treatment and restaurants'],
        'communicative': ['Giving advice about health', 'Ordering food politely', 'Describing an illness and wishing someone well'],
        'skills': ['Reading a health report and an informal letter', 'Listening for details', 'Writing a short story and a limerick'],
        'grammar': ['Should and should not', 'Quantifiers: too much, too many, a little and a few', 'Have got and ailments', 'Want plus object and infinitive', 'Imperatives'],
        'pronunciation': ['Rhyme and rhythm in limericks', 'Stress in food and health words'],
        'overview': 'تتناول الوحدة اللياقة والغذاء الصحي والأمراض الشائعة والطلب في المطعم. يتعلم الطالب تقديم النصيحة، ووصف الألم، واستخدام أدوات الكمية، ثم يقرأ قصة ويكتب رسالة أو ليمريك.',
    },
    3: {
        'title': 'Sports', 'sb': '28–42', 'ab': '40–57',
        'lexical': ['Sports and games', 'Sports-centre classes and timetables', 'The Olympic Games and athletes'],
        'communicative': ['Talking about sports preferences and ability', 'Booking a sports class', 'Conducting and reporting a survey'],
        'skills': ['Reading timetables for information', 'Listening for details', 'Writing a short account of a sports event'],
        'grammar': ['Do, go and play with sports', 'Would like and How good are you at …?', 'Learn how to', 'Comparative adjectives and adverbs', 'Used to'],
        'pronunciation': ['Tongue-twisters', 'Saying times, measurements and years'],
        'overview': 'تعرّف الوحدة أنواع الرياضة ومواعيد التدريب والألعاب الأولمبية، وتدرّب الطالب على حجز الدروس والتعبير عن قدرته وميوله، ثم تنفيذ استبيان رياضي.',
    },
    4: {
        'title': 'Review', 'sb': '43–46', 'ab': '58–61',
        'lexical': ['Review of Units 1–3'],
        'communicative': ['Reviewing listening, reading, speaking and writing strategies'],
        'skills': ['Integrated skills practice', 'Reading and writing for different purposes'],
        'grammar': ['Revision of language from Units 1–3'],
        'pronunciation': ['Reading aloud and clear sentence stress'],
        'overview': 'وحدة مراجعة تجمع تدريبات الاستماع والقراءة والمحادثة والكتابة لما سبق في الفصل الأول.',
    },
    5: {
        'title': 'Getting and sending information', 'sb': '47–59', 'ab': '66–83',
        'lexical': ['Ways of sending information', 'Reference books and dictionaries', 'Telephones and inventions'],
        'communicative': ['Asking for and giving information', 'Making impersonal telephone calls', 'Using a dictionary and a timetable'],
        'skills': ['Scanning short factual texts', 'Reading for gist and detail', 'Writing about an illustrated process'],
        'grammar': ['Past simple and past continuous', 'Present and past passive', 'Can in the passive', 'Imperatives with do', 'Parts of speech'],
        'pronunciation': ['Stress and intonation in telephone calls', 'Word stress'],
        'overview': 'تستعرض الوحدة وسائل نقل المعلومات قديماً وحديثاً والمعاجم والاختراعات والمكالمات الهاتفية، مع تدريب على المبني للمجهول وقراءة النصوص المرجعية.',
    },
    6: {
        'title': 'Jobs', 'sb': '60–70', 'ab': '84–101',
        'lexical': ['Occupations and workplaces', 'School subjects and abilities', 'Career plans and timetables'],
        'communicative': ['Describing jobs and abilities', 'Asking about future plans', 'Reading and discussing career plans'],
        'skills': ['Finding information in a train timetable', 'Reading plans for gist and detail', 'Planning and writing a career plan'],
        'grammar': ['The indefinite article before jobs', 'Question formation', 'Future with be going to', 'When with the present tense for future time'],
        'pronunciation': ['Syllable stress in job names', 'Intonation in questions'],
        'overview': 'تتناول الوحدة المهن ومهامها والقدرات والمواد الدراسية والخطط المهنية، وتدرّب الطالب على الحديث عن المستقبل باستخدام be going to و when.',
    },
    7: {
        'title': 'The world around us', 'sb': '71–85', 'ab': '102–119',
        'lexical': ['World problems and pollution', 'Animals in danger and habitats', 'Climate change, waste and recycling'],
        'communicative': ['Agreeing and disagreeing', 'Making offers to help', 'Discussing environmental problems and solutions'],
        'skills': ['Reading newspaper headlines and factual texts', 'Interpreting information', 'Writing a short letter and an illustrated method'],
        'grammar': ['Headlines with omitted verbs and articles', 'Must, should and will', 'Will in offers', 'May and might for possibility', 'Present and past passive'],
        'pronunciation': ['Syllable stress', 'Intonation when agreeing and disagreeing'],
        'overview': 'تبحث الوحدة في التلوث والحيوانات المهددة وتغير المناخ والنفايات والتصحر، وتناقش حلولاً عملية مثل تنظيف الأنهار وإعادة التدوير والتشجير.',
    },
    8: {
        'title': 'Review', 'sb': '86–89', 'ab': '120–123',
        'lexical': ['Review of Units 5–7'],
        'communicative': ['Reviewing listening, speaking, reading and writing strategies'],
        'skills': ['Integrated skills practice', 'Planning and checking written work'],
        'grammar': ['Revision of language from Units 5–7'],
        'pronunciation': ['Clear pronunciation and reading aloud'],
        'overview': 'وحدة مراجعة تجمع مهارات الفصل الثاني وتعيد تطبيق المفردات والتراكيب الواردة في الوحدات 5–7.',
    },
}

# Each numbered lesson is tied to the exact SB/AB page range and a concise
# description of the text, task and target language. Word lists are translated
# in the same row so the second-grade glossary cannot accidentally borrow a
# first-grade meaning.
LESSONS = {
    1: [
        ('A school magazine', '4', '4–5', 'يقرأ الطالب إعلان مجلة المدرسة ويتعرف أقسامها، ثم يلاحظ الفرق بين ملكية المفرد والمثنى والجمع.', "Possessive apostrophe: the boy's bag; the boys' bags.", [('magazine', 'مجلة'), ('section', 'قسم'), ('puzzle', 'لغز'), ('poetry', 'شعر'), ('school news', 'أخبار المدرسة')], 'The school magazine invites students to write stories, school news, sports reports, jokes and interviews.', 'Read the notice, put the sections in alphabetical order and match each section to its definition.'),
        ('A new project', '5', '6–7', 'تخطط مجموعة من الطلاب لإصدار مجلة إنكليزية، وتتوزع الأدوار بين المحرر والمراسل والمصور.', "Making suggestions: Why don't we …? / Let's … / What sections shall we have?", [('article', 'مقال'), ('cover', 'غلاف'), ('edit', 'يحرر'), ('editor', 'محرر'), ('printer', 'طابعة أو طبّاع'), ('reporter', 'مراسل')], 'The students decide to start a magazine, choose an editor and plan its sections.', 'Listen to the discussion, identify who chooses each job, then write a short conversation making a suggestion.'),
        ('An interview (Part A)', '6', '8–9', 'يقرأ الطالب مقابلة مع جاك جيمس صاحب مقهى، ويستخرج صفات الأشخاص وما يحبونه أو لا يحبونه.', 'Like, love, enjoy and dislike are followed by a verb ending in -ing.', [('interview', 'مقابلة'), ('personality', 'شخصية'), ('polite', 'مهذب'), ('impolite', 'غير مهذب'), ('well-known', 'معروف'), ('cafe', 'مقهى')], 'Jack James talks about his cafe, the people he likes, his food and television preferences, and his spare-time activities.', 'Read the interview and find words with the requested meanings; answer questions about the interview.'),
        ('An interview (Part B)', '7', '10–11', 'يكمل الطالب المقابلة ويتدرب على السؤال عن مدة حدوث شيء، والتمييز بين for و since.', 'Use for with a length of time and since with a starting point: for ten years; since 2015.', [('for', 'لمدة'), ('since', 'منذ'), ('spare time', 'وقت الفراغ'), ('painting', 'الرسم'), ('washing-up', 'غسل الصحون'), ('gardening', 'البستنة')], "Jack has worked at the cafe for ten years and has lived in Ashby since he was born.", 'Ask and answer How long have you …? questions; complete sentences with for or since.'),
        ('Problems', '8', '12–13', 'يناقش الطالب الخجل والمواقف الاجتماعية، ويقرأ رسائل طلب النصيحة ويتعلم كيف يصف المشاعر.', 'Use very, very before an adjective for emphasis; give advice with should and should not.', [('shy', 'خجول'), ('embarrassed', 'محرج'), ('stammer', 'يتأتئ'), ('advice', 'نصيحة'), ('eye contact', 'التواصل البصري'), ('friendly', 'ودود')], 'The lesson presents personal problems and advice about speaking confidently and behaving in a friendly way.', 'Read the letters, decide whether the advice is helpful and improve it using should or should not.'),
        ('Ask Aunt Sally', '9', '14–15', 'يستخدم الطالب ملاحظات مختصرة واختصارات شائعة لكتابة نصائح واضحة لأصحاب المشكلات.', 'Give advice with should or should not; write advice from brief notes.', [('abbreviation', 'اختصار'), ('worry', 'قلق'), ('exam', 'امتحان'), ('copy', 'ينسخ'), ('semester', 'فصل دراسي'), ('advice column', 'باب النصائح')], 'Aunt Sally turns short notes about school and personal problems into useful advice.', 'Match abbreviations to their meanings, then use Aunt Sally’s notes to write one paragraph of advice.'),
        ('Embarrassing moments', '10', '16–17', 'يقرأ الطالب قصصاً قصيرة عن مواقف محرجة، ويرتب أحداث القصة ويكتب فقرة عن موقف شخصي.', 'Past simple and past continuous describe a completed event and its background.', [('embarrassing', 'محرج'), ('moment', 'لحظة'), ('spill', 'يسكب'), ('nearly', 'كد'), ('black eye', 'عين مصابة بكدمة'), ('story', 'قصة')], 'The reading tip explains how pronouns and there connect sentences; students examine stories about embarrassing moments.', 'Put story sentences in order, work out meanings from context and write a one-paragraph story.'),
        ('The Global Youth Magazine', '11', '18–19', 'يقرأ الطالب مادة من مجلة شبابية عالمية، ويقارن الآراء ثم يكتب نصاً مناسباً للنشر.', 'Defining relative clauses with who describe people: people who are polite.', [('global', 'عالمي'), ('youth', 'شباب'), ('magazine', 'مجلة'), ('opinion', 'رأي'), ('relative clause', 'جملة صلة'), ('publish', 'ينشر')], 'Students read and discuss a youth-magazine contribution and decide what makes a useful school-magazine story.', 'Read for gist and detail, identify people described with who, and prepare a short magazine contribution.'),
    ],
    2: [
        ('Keep fit!', '17', '22–23', 'يقرأ الطالب مقالاً عن اللياقة والتمارين المنتظمة، ويتعلم تقديم النصح لشخص يريد تحسين صحته.', 'Use should and should not to give advice: You should take exercise.', [('fit', 'لائق بدنياً'), ('unfit', 'غير لائق بدنياً'), ('exercise', 'تمرين'), ('regularly', 'بانتظام'), ('cycling', 'ركوب الدراجة'), ('out of breath', 'لاهث')], 'Exercise such as swimming, cycling and walking helps people become fit and enjoy life.', 'Read the article, identify each paragraph’s main idea and give advice to people who feel unfit.'),
        ('Eat the right food', '18', '24–25', 'يقرأ الطالب تقريراً عن الغذاء الصحي ويقارن بين الكميات المناسبة والأطعمة التي ينبغي تناولها باعتدال.', 'Use too much with uncountable nouns, too many with plural countable nouns, and a little or a few for small amounts.', [('fruit', 'فاكهة'), ('vegetable', 'خضار'), ('fat', 'دهون'), ('salt', 'ملح'), ('sugar', 'سكر'), ('a few', 'قليل من المعدود')], 'Nurse Janette recommends fruit, vegetables and water, and warns against too much fat, salt and sugar.', 'Discuss the foods in the pictures, read Layla’s report and complete sentences using quantifiers.'),
        ('In a restaurant', '19', '26–27', 'يتعرف الطالب أسماء الأطباق وطرق طهيها، ويمثل حواراً لطلب الطعام بأدب في المطعم.', 'Polite requests and offers: Are you ready to order? / Can I take your order?', [('menu', 'قائمة الطعام'), ('waiter', 'نادل'), ('order', 'يطلب'), ('grilled', 'مشوي'), ('baked', 'مخبوز'), ('fried', 'مقلي')], 'Waleed and Meena visit a restaurant; the menu includes grilled fish, lamb curry, fruit salad and drinks.', 'Use the menu and definitions to identify unfamiliar dishes, then role-play a restaurant order.'),
        ('Aches and pains', '20', '28–29', 'يسمي الطالب آلاماً شائعة ويقرأ حوارات قصيرة عن العلاج، ثم يقدم نصيحة مناسبة للمريض.', 'Have got with an ailment: I have got a headache. / My head aches.', [('headache', 'صداع'), ('earache', 'ألم الأذن'), ('toothache', 'ألم الأسنان'), ('stomachache', 'ألم المعدة'), ('dentist', 'طبيب أسنان'), ('drops', 'قطرات')], 'The children describe a toothache, earache, stomachache and headache and discuss what they should do.', 'Match symptoms to pictures, read the conversations aloud and make a new doctor-and-patient dialogue.'),
        ("Jalal's story", '21', '30–31', 'يقرأ الطالب قصة جلال وأخيه إبراهيم، ويستنتج أثر عدم الإصغاء إلى شكوى شخص مريض.', 'Past simple and past continuous sequence events in a story.', [('look after', 'يعتني بـ'), ('pain', 'ألم'), ('ambulance', 'سيارة إسعاف'), ('appendix', 'الزائدة الدودية'), ('frightened', 'خائف'), ('fault', 'خطأ أو ذنب')], 'Jalal ignores his younger brother Ibrahim’s stomach pain; the family later learns that Ibrahim needs an operation.', 'Read the true story quickly, answer comprehension questions and discuss the lesson Jalal learned.'),
        ("'Get well' cards", '22', '32–33', 'يقرأ الطالب بطاقات التمني بالشفاء ويربط العبارات بالرسائل المناسبة لصديق مريض.', 'Use short wishes and imperatives in a friendly get-well message.', [('get well', 'يتعافى'), ('cheer up', 'تشجع'), ('miss', 'يفتقد'), ('card', 'بطاقة'), ('hurry up', 'أسرع'), ('better', 'أفضل أو متعافٍ')], 'The cards use friendly messages such as Get well soon, Cheer up and We miss you.', 'Discuss when to send a get-well card, match cards to messages and choose one for a friend.'),
        ('A letter', '23', '34–35', 'يدرس الطالب رسالة سارة إلى صديقتها في المستشفى، ويتعرف تنظيم الرسالة غير الرسمية.', 'Informal letter: greeting, news, wishes, closing and signature.', [('hospital', 'مستشفى'), ('accident', 'حادث'), ('nurse', 'ممرضة'), ('netball', 'كرة الشبكة'), ('coach', 'مدرب'), ('best wishes', 'أطيب التمنيات')], 'Sara writes to Muna in hospital about a nurse’s visit, a netball coach and news from school.', 'Read the letter, answer questions about the visits and plan a short informal reply.'),
        ('Limericks', '24', '36–37', 'يتعرف الطالب شكل الليمريك وقواعد القافية، ثم يكتب قصيدة قصيرة مرحة لمجلة المدرسة.', 'A limerick has five lines; lines 1, 2 and 5 rhyme, as do lines 3 and 4.', [('limerick', 'قصيدة ليمريك'), ('rhyme', 'قافية'), ('line', 'سطر شعري'), ('Peru', 'بيرو'), ('Tibet', 'التبت'), ('faint', 'يُغمى عليه')], 'The lesson presents two humorous limericks and asks students to notice their five-line pattern and rhyme.', 'Listen and read the limericks, complete the rules and write a limerick for the school magazine.'),
    ],
    3: [
        ('The sports centre', '28', '40–41', 'يتعرف الطالب أسماء الرياضات المتاحة في مركز رياضي، ويتدرب على الأفعال do و go و play.', 'Play football; go swimming; do gymnastics.', [('sports centre', 'مركز رياضي'), ('gymnastics', 'جمباز'), ('athletics', 'ألعاب القوى'), ('karate', 'كاراتيه'), ('tennis', 'تنس'), ('volleyball', 'كرة طائرة')], 'Ashby Sports Centre offers lessons in gymnastics, athletics, karate, tennis and other sports.', 'Listen and repeat the sports, work out the do/go/play patterns and ask a partner what sport they would like to do.'),
        ('The timetable', '29', '42–43', 'يقرأ الطالب جدول حصص المركز الرياضي ورسالة هاتفية، ويستخرج أوقات المبتدئين والمتقدمين.', 'Ask and answer about class times: When is the beginners’ class? It is on Monday from five to seven.', [('timetable', 'جدول مواعيد'), ('beginner', 'مبتدئ'), ('advanced', 'متقدم'), ('team practice', 'تدريب الفريق'), ('weekday', 'يوم من أيام الأسبوع'), ('information', 'معلومات')], 'The sports-centre leaflet lists days and times for volleyball, tennis, basketball, karate, swimming and gymnastics.', 'Listen to the message, find the class time in the timetable and ask about sports you want to practise.'),
        ('Booking lessons', '30', '44–45', 'يمثل الطالب مكالمة لحجز درس رياضي، ويسأل عن القدرة والخبرة والرغبة في تعلم رياضة جديدة.', 'How good are you at …? / I would like to learn how to play …', [('book', 'يحجز'), ('lesson', 'درس'), ('available', 'متاح'), ('practice', 'يتدرب'), ('learn how to', 'يتعلم كيف'), ('preference', 'تفضيل')], 'Students phone the sports centre to ask about classes and make a booking.', 'Listen to the call, note the requested class and practise booking a lesson with a partner.'),
        ('The basketball game', '31', '46–47', 'يتابع الطالب مباراة كرة سلة ويرتب أحداثها، ثم يكتب قصة قصيرة عن منافسة رياضية.', 'Past simple verbs describe the sequence of a completed match.', [('basketball', 'كرة سلة'), ('match', 'مباراة'), ('team', 'فريق'), ('score', 'نتيجة'), ('competition', 'منافسة'), ('winner', 'فائز')], 'The lesson follows a basketball game and uses pictures to help students tell the story of a competition.', 'Listen and read, put the events in order and write a short account of a sports competition.'),
        ('The Olympic Games', '32', '48–49', 'يقرأ الطالب معلومات عن الألعاب الأولمبية القديمة والحديثة ويجيب عن أسئلة الفهم.', 'Past simple for historical events: The first modern Olympic Games were held in 1896.', [('Olympic Games', 'الألعاب الأولمبية'), ('athlete', 'رياضي'), ('stadium', 'ملعب'), ('medal', 'ميدالية'), ('ancient', 'قديم'), ('host', 'يستضيف')], 'The factual text describes the Olympic Games, their history and the sports included in the event.', 'Read the text for detail, find dates and facts, and answer questions about the Olympic Games.'),
        ('Olympic superstars', '33', '50–51', 'يتعرف الطالب رياضيين أولمبيين وأرقامهم القياسية، ويقارن بين الإنجازات والأزمنة.', 'Comparative adjectives and adverbs compare athletes, results and performances.', [('superstar', 'نجم مشهور'), ('runner', 'عدّاء'), ('race', 'سباق'), ('record', 'رقم قياسي'), ('champion', 'بطل'), ('seconds', 'ثوانٍ')], 'The lesson profiles Olympic athletes and compares their achievements and race times.', 'Read the profiles, scan for dates and records, and compare two athletes.'),
        ('Changes', '34', '52–53', 'يستمع الطالب إلى وصف التغير في الرياضة والحياة، ويقارن بين ما كان يحدث في الماضي وما يحدث الآن.', 'Used to describes a past habit or state that is different now.', [('change', 'تغيير'), ('used to', 'اعتاد أن'), ('nowadays', 'في الوقت الحاضر'), ('past', 'الماضي'), ('training', 'تدريب'), ('compare', 'يقارن')], 'Students compare past and present sports habits and use examples to explain changes.', 'Listen for details, compare the past with today and write sentences with used to.'),
        ('Have fun with words!', '35', '54–55', 'يتدرب الطالب على ألعاب لفظية وألغاز صوتية وقوافي مرتبطة بالرياضة.', 'Read tongue-twisters aloud and notice repeated sounds and syllable stress.', [('tongue-twister', 'جملة صعبة النطق'), ('sound', 'صوت'), ('syllable', 'مقطع صوتي'), ('stress', 'نبر'), ('word game', 'لعبة كلمات'), ('pronounce', 'يلفظ')], 'The lesson uses tongue-twisters and word games to practise clear pronunciation.', 'Listen, repeat the tongue-twisters and challenge a partner to say them clearly.'),
    ],
    4: [
        ('Listening', '43', '58', 'يراجع الطالب مهارات الاستماع واستخراج المعلومات الأساسية من تسجيل قصير.', 'Listen for gist and detail; note key information.', [('listen', 'يستمع'), ('gist', 'الفكرة العامة'), ('detail', 'تفصيل'), ('note', 'ملاحظة')], 'The review practises listening for the main idea and selected details.', 'Listen, compare answers with a partner and explain which detail supports each answer.'),
        ('Reading', '44', '59', 'يراجع الطالب القراءة السريعة للعثور على معلومات محددة وفهم النص من السياق.', 'Skim for the main idea and scan for names, dates and facts.', [('read', 'يقرأ'), ('scan', 'يمسح النص بحثاً عن معلومة'), ('paragraph', 'فقرة'), ('context', 'سياق')], 'The reading review combines short texts and questions about meaning and information.', 'Read the texts, find requested details and infer the meaning of unfamiliar words.'),
        ('Speaking', '45', '60', 'يراجع الطالب التحدث في أزواج وطرح الأسئلة وتبادل الرأي بأدب.', 'Ask follow-up questions and give a relevant response.', [('speak', 'يتحدث'), ('question', 'سؤال'), ('answer', 'إجابة'), ('opinion', 'رأي')], 'The speaking tasks revisit interviews, suggestions and short pair conversations.', 'Work with a partner, take turns asking questions and give complete answers.'),
        ('Writing', '46', '61', 'يراجع الطالب التخطيط للفكرة وترتيب الجمل ومراجعة علامات الترقيم قبل كتابة المسودة النهائية.', 'Plan, draft, check and improve a paragraph or short story.', [('write', 'يكتب'), ('plan', 'يخطط'), ('draft', 'مسودة'), ('punctuation', 'علامات الترقيم')], 'The writing review reminds students to make a text interesting and check it carefully.', 'Plan a short text, write a draft, check spelling and punctuation, then produce a final copy.'),
    ],
    5: [
        ('Old ways of sending information', '47', '66–67', 'يتعرف الطالب وسائل إرسال الرسائل قبل الهاتف والإنترنت، ويقارن سرعتها وموثوقيتها.', 'Past simple describes completed historical methods and events.', [('message', 'رسالة'), ('letter', 'رسالة مكتوبة'), ('send', 'يرسل'), ('deliver', 'يوصل'), ('telegraph', 'تلغراف'), ('carrier pigeon', 'حمامة زاجلة')], 'The lesson surveys old ways of sending information, including letters and early communication systems.', 'Read the information, match methods with descriptions and compare old and modern communication.'),
        ('Accessing information', '48', '68–69', 'يتدرب الطالب على استخدام الفهرس والمعجم والكتب المرجعية للوصول إلى معلومة بسرعة.', 'Use a dictionary entry, guide words and reference-book features to locate information.', [('dictionary', 'قاموس'), ('index', 'فهرس'), ('contents', 'المحتويات'), ('reference book', 'كتاب مرجعي'), ('entry', 'مدخل معجمي'), ('guide word', 'كلمة إرشادية')], 'The text explains how dictionaries and reference books help readers find information.', 'Use the dictionary and book sections to locate words and answer reference questions.'),
        ('Working out meanings', '49', '70–71', 'يستنتج الطالب معنى المفردة من الجملة والفقرة بدلاً من التوقف عند كل كلمة جديدة.', 'Use surrounding words, examples and context to work out meaning.', [('meaning', 'معنى'), ('definition', 'تعريف'), ('guess', 'يخمن'), ('surrounding', 'محيط'), ('example', 'مثال'), ('paragraph', 'فقرة')], 'Students use context and dictionary information to work out the meaning of unfamiliar words.', 'Read the examples, infer the word meanings and compare your evidence with a partner.'),
        ('From Cairo to Baghdad (Part A)', '50', '72–73', 'يقرأ الطالب بداية قصة رحلة بين القاهرة وبغداد، ويتابع الشخصيات والأحداث من خلال النص.', 'Past simple and past continuous show the main event and its background.', [('journey', 'رحلة'), ('gondola', 'قارب البندقية'), ('canal', 'قناة مائية'), ('crowded', 'مزدحم'), ('traveller', 'مسافر'), ('city', 'مدينة')], 'The story follows Jad, Johnny and their friends during a trip and introduces the journey’s setting.', 'Read for gist, identify the characters and note the order of events.'),
        ('From Cairo to Baghdad (Part B)', '51', '74–75', 'يكمل الطالب قصة الرحلة، ويرتب الأحداث ويجيب عن أسئلة التفاصيل والاستنتاج.', 'Past simple forms narrate the completed events; past continuous gives background.', [('arrive', 'يصل'), ('disappear', 'يختفي'), ('notice', 'يلاحظ'), ('search', 'يبحث'), ('telephone', 'هاتف'), ('event', 'حدث')], 'The second part continues the journey story and asks students to follow how the characters respond to events.', 'Reread the story, answer short questions and put the events in the correct order.'),
        ('Great inventions', '52', '76–77', 'يقرأ الطالب عن اختراعات غيرت التواصل، ومنها الراديو والتلفزيون والهاتف الذكي والإنترنت.', 'Present and past passive: The radio was invented by Marconi.', [('invention', 'اختراع'), ('inventor', 'مخترع'), ('radio', 'مذياع'), ('television', 'تلفاز'), ('smartphone', 'هاتف ذكي'), ('internet', 'إنترنت')], 'The factual lesson describes communication inventions and how they changed the way people share information.', 'Scan the text for invention names and dates, then answer questions using passive forms.'),
        ('Telephones', '53', '78–79', 'يتعرف الطالب تطور الهاتف ويقرأ معلومات عن المكالمات ووسائل الاتصال الحديثة.', 'Present passive with can: Information can be sent by telephone.', [('telephone', 'هاتف'), ('mobile phone', 'هاتف محمول'), ('call', 'مكالمة'), ('receiver', 'سماعة الهاتف'), ('line', 'خط هاتف'), ('communication', 'اتصال')], 'The lesson compares telephone technologies and explains how people use them to get and send information.', 'Read the factual text, find key changes and discuss how people communicate today.'),
        ('Making telephone calls', '54', '80–81', 'يتدرب الطالب على مكالمة هاتفية رسمية وطلب المعلومات وترك رسالة قصيرة.', 'Impersonal telephone language: Can I speak to …? / Could you take a message?', [('operator', 'عامل الهاتف'), ('extension', 'تحويلة'), ('busy', 'مشغول'), ('message', 'رسالة'), ('hold', 'ينتظر على الخط'), ('telephone call', 'مكالمة هاتفية')], 'Students practise formal telephone calls and useful expressions for asking for information.', 'Listen to the calls, complete a short message and role-play a polite telephone conversation.'),
    ],
    6: [
        ('What do they do?', '60', '84–85', 'يستنتج الطالب المهن من الأدوات والمهام ومكان العمل، ويتعلم أسماء مهن شائعة.', 'Use a or an before a singular job: She is a teacher; he is an engineer.', [('job', 'مهنة'), ('firefighter', 'رجل إطفاء'), ('engineer', 'مهندس'), ('nurse', 'ممرضة'), ('pilot', 'طيار'), ('uniform', 'زي رسمي')], 'Pictures and clues introduce occupations and the places where people work.', 'Match each job to its clues, describe a job and let a partner guess it.'),
        ('Two jobs', '61', '86–87', 'يقارن الطالب بين مهنتين من حيث المسؤوليات والمهارات والأدوات المستخدمة.', 'Ask and answer Wh- questions about a person’s work and responsibilities.', [('occupation', 'مهنة'), ('responsibility', 'مسؤولية'), ('workplace', 'مكان العمل'), ('tool', 'أداة'), ('skill', 'مهارة'), ('emergency', 'حالة طارئة')], 'Students read two job descriptions and practise asking questions about the work involved.', 'Choose a job, pretend to have it and answer a partner’s questions about your duties.'),
        ('A day in the life of a firefighter', '62', '88–89', 'يتتبع الطالب يوم رجل الإطفاء مازن ويرتب مراحل العمل والاستجابة للإنذار.', 'Sequence a routine with time expressions and the past simple.', [('fire station', 'مركز إطفاء'), ('fire engine', 'سيارة إطفاء'), ('alarm', 'إنذار'), ('rescue', 'إنقاذ'), ('hose', 'خرطوم'), ('firefighter', 'رجل إطفاء')], 'The lesson describes a firefighter’s day, from the station routine to responding to an emergency.', 'Put the sentences in the correct order, then use the pictures to retell the day.'),
        ("What's my job?", '63', '90–91', 'يلعب الطالب لعبة تخمين المهنة من وصف المهام والملابس ومكان العمل.', 'Form questions with do, does and question words.', [('guess', 'يخمن'), ('describe', 'يصف'), ('uniform', 'زي رسمي'), ('work', 'عمل'), ('question', 'سؤال'), ('answer', 'إجابة')], 'Students describe a job without naming it and ask questions to identify the occupation.', 'Play the job-guessing game in pairs and record useful question forms.'),
        ('A train timetable', '64', '92–93', 'يقرأ الطالب جدول قطارات لندن وكاليه وباريس ليختار الرحلة المناسبة حسب الوقت.', 'Read times and ask for the best train: Which train should I catch?', [('timetable', 'جدول مواعيد'), ('train', 'قطار'), ('station', 'محطة'), ('departure', 'مغادرة'), ('arrival', 'وصول'), ('platform', 'رصيف')], 'The timetable lists train times between London, Ashford, Calais and Paris.', 'Find a train that arrives before a stated time and explain why it is the best choice.'),
        ('What are they going to be?', '65', '94–95', 'يقرأ الطالب خطتي فراس وهالة المستقبلية ويتعرف طموحاتهما الدراسية والمهنية.', 'Be going to plus infinitive expresses a future plan: Firas is going to be a zoologist.', [('zoologist', 'عالم حيوان'), ('patient', 'صبور أو مريض'), ('university', 'جامعة'), ('exam', 'امتحان'), ('animal', 'حيوان'), ('future', 'مستقبل')], 'Firas plans to study animals and become a zoologist; Halla plans to become a doctor.', 'Read for details, use the clues and ask what each student is going to do after school.'),
        ('Career plans (Part A)', '66', '96–97', 'يقرأ الطالب خطتي سارة وعادل ويستنتج المهنة التي تناسب قدراتهما واهتماماتهما.', 'Talk about a future plan with be going to and give reasons from the text.', [('career', 'مسار مهني'), ('friendly', 'ودود'), ('hard-working', 'مجتهد'), ('patient', 'صبور'), ('language', 'لغة'), ('ability', 'قدرة')], 'Sara and Adel describe their strengths, school subjects and possible careers.', 'Read the plans, identify the qualities and subjects, then infer each student’s career choice.'),
        ('Career plans (Part B)', '67', '98–99', 'يقارن الطالب خطتي خالد ودانية ويكتب أهدافه المهنية بناء على اهتماماته وقدراته.', 'Use when plus present tense in a future sentence: When I finish school, I am going to …', [('woodwork', 'أعمال خشبية'), ('shelf', 'رف'), ('cupboard', 'خزانة'), ('spacecraft', 'مركبة فضائية'), ('university', 'جامعة'), ('career plan', 'خطة مهنية')], 'Khalid and Dania discuss their strengths, school subjects and ambitions for the future.', 'Read and compare the plans, then tell a partner what you are going to do when you finish school.'),
    ],
    7: [
        ('World problems', '71', '102–103', 'يقرأ الطالب عناوين صحفية عن مشكلات العالم ويستنتج الكلمات المحذوفة وأسباب المشكلة.', 'Newspaper headlines often omit verbs and articles.', [('rainforest', 'غابة مطيرة'), ('pollution', 'تلوث'), ('litter', 'نفايات مرمية'), ('population', 'سكان'), ('factory', 'مصنع'), ('destroy', 'يدمر')], 'Headlines report deforestation, air pollution, litter, waste and other problems around the world.', 'Match headlines to pictures, identify omitted words and discuss causes and possible actions.'),
        ('How can we help?', '72', '104–105', 'يناقش الطالب مبادرة لجمع المال لمساعدة الأطفال على الذهاب إلى المدرسة ويقترح عملاً جماعياً.', 'Should gives advice; must expresses a stronger obligation; will can offer help.', [('education', 'تعليم'), ('collect', 'يجمع'), ('advertise', 'يعلن'), ('sale', 'بيع'), ('donate', 'يتبرع'), ('playground', 'ساحة المدرسة')], 'Sara and her friends organise a bring-and-buy sale to help children receive an education.', 'Read the article and dialogue, identify the group’s plan and suggest another way to help.'),
        ('Animals in danger (Part A)', '73', '106–107', 'يقرأ الطالب معلومات عن حيوانات مهددة ويحدد أسباب تعرضها للخطر وطرق حمايتها.', 'Present passive describes facts: The animals are hunted for their fur.', [('ibex', 'وعل'), ('snow leopard', 'نمر الثلوج'), ('blue whale', 'حوت أزرق'), ('golden toad', 'علجوم ذهبي'), ('polar bear', 'دب قطبي'), ('habitat', 'موطن طبيعي')], 'The text describes the ibex, snow leopard, blue whale, golden toad and polar bear and explains threats to them.', 'Read each animal profile and find reasons why the animals are in danger.'),
        ('Animals in danger (Part B)', '74', '108–109', 'يربط الطالب الحيوانات بموائلها الطبيعية ويتدرب على إبداء الرأي والموافقة والاختلاف.', 'Agree and disagree politely: I agree. / I disagree. / I think you are wrong.', [('wetland', 'أرض رطبة'), ('desert', 'صحراء'), ('Arctic', 'القطب الشمالي'), ('mountain', 'جبل'), ('protect', 'يحمي'), ('agree', 'يوافق')], 'Students match animals to habitats such as wetlands, deserts, mountains and the Arctic.', 'Discuss where each animal lives and support your opinion with a reason.'),
        ('Please keep the rivers clean', '75', '110–111', 'يقرأ الطالب عن تلوث الأنهار في العراق ويقترح خطوات للتقليل من النفايات والمياه الملوثة.', 'Must and should state duties; passive forms describe pollution and its effects.', [('sewage', 'مياه الصرف الصحي'), ('industrial waste', 'نفايات صناعية'), ('wildlife', 'حياة برية'), ('volunteer', 'متطوع'), ('pollute', 'يلوث'), ('riverbank', 'ضفة النهر')], 'The text explains river pollution and proposes volunteer clean-ups and action to stop waste entering rivers.', 'Match paragraphs to topics, find words from definitions and list actions that keep rivers clean.'),
        ('A warmer world', '76', '112–113', 'يفهم الطالب أسباب الاحتباس الحراري وبعض آثاره المحتملة على الطقس ومستوى البحر.', 'May and might express possibility: The ice caps may melt; summers might be hotter.', [('atmosphere', 'غلاف جوي'), ('fuel', 'وقود'), ('coal', 'فحم'), ('ice cap', 'غطاء جليدي قطبي'), ('sea level', 'مستوى سطح البحر'), ('climate change', 'تغير المناخ')], 'A scientist explains that burning fuels traps heat and may cause melting ice, higher seas and changed weather.', 'Read the interview, identify possible results and discuss what people can do.'),
        ('Throwing things away', '77', '114–115', 'يناقش الطالب سلوكيات الهدر ويتعلم إعطاء أوامر ونصائح للمحافظة على الأماكن العامة.', 'Use imperatives for instructions: Do not drop litter in the street.', [('wasteful', 'مسرف'), ('rubbish', 'قمامة'), ('recycle', 'يعيد التدوير'), ('reuse', 'يعيد الاستخدام'), ('reduce', 'يقلل'), ('bin', 'سلة مهملات')], 'The pictures show wasteful behaviour and ask students to suggest more careful actions.', 'Listen to the examples, describe the problem and tell each person what to do.'),
        ('The moving desert', '78', '116–117', 'يقرأ الطالب عن التصحر وأسبابه في العراق ومشروعات الحزام الأخضر واستعادة الأهوار.', 'Use cause and result language; may and might discuss possible future outcomes.', [('desert', 'صحراء'), ('fertile', 'خصب'), ('sandstorm', 'عاصفة رملية'), ('rainfall', 'هطول المطر'), ('green belt', 'حزام أخضر'), ('marsh', 'هور أو مستنقع')], 'The article describes desert expansion, land loss, green-belt projects and improving conditions in some southern marshes.', 'Answer questions about causes and good news, then suggest other projects that can help.'),
    ],
    8: [
        ('Listening', '86', '120', 'يراجع الطالب الاستماع للفكرة العامة والتفاصيل في موضوعات الفصل الثاني.', 'Listen, identify the key point and check details against the context.', [('information', 'معلومات'), ('speaker', 'متحدث'), ('detail', 'تفصيل'), ('listen', 'يستمع')], 'The unit reviews listening strategies from Units 5–7.', 'Listen for the main idea, note key details and compare answers.'),
        ('Speaking', '87', '121', 'يراجع الطالب وصف المهن وطلب المعلومات وإبداء الرأي في قضايا البيئة.', 'Ask clear questions, respond politely and support an opinion with a reason.', [('speak', 'يتحدث'), ('opinion', 'رأي'), ('reason', 'سبب'), ('discuss', 'يناقش')], 'The speaking review revisits asking for information, describing jobs and discussing solutions.', 'Work in pairs and take turns asking and answering questions.'),
        ('Reading', '88', '122', 'يراجع الطالب القراءة السريعة والمسح بحثاً عن الأسماء والتواريخ والمعلومات المحددة.', 'Skim for gist and scan for key information.', [('headline', 'عنوان صحفي'), ('scan', 'يمسح بحثاً عن معلومة'), ('fact', 'حقيقة'), ('text', 'نص')], 'The reading review practises finding the main idea and locating facts in short texts.', 'Read the passages, locate requested information and explain your answers.'),
        ('Writing', '89', '123', 'يراجع الطالب تخطيط الفقرة وترتيب الأفكار والتدقيق قبل كتابة النسخة النهائية.', 'Plan, draft, revise and check a paragraph before writing the final copy.', [('paragraph', 'فقرة'), ('draft', 'مسودة'), ('revise', 'ينقح'), ('final copy', 'نسخة نهائية')], 'The writing review combines planning, paragraph organisation and checking language.', 'Plan a paragraph, write a draft, check it with a partner and prepare a final copy.'),
    ],
}

EXTRA_PAGES = {1: '62', 2: '63', 3: '64', 4: '65', 5: '124', 6: '125', 7: '126', 8: '127'}
# Student's Book appendix pages that contain extra-activity sections.
# Units share the printed pages: Units 1/3 on p.99, 5/6 on p.108, and 7 on p.109.
EXTRA_SB_PAGES = {1: '99', 3: '99', 5: '108', 6: '108', 7: '109'}

# The Student's Book back matter alternates between listening scripts and
# extra-practice pages. A few scanned pages contain two units in facing
# columns; the column assignment keeps each transcript with its unit.
TRANSCRIPT_UNITS = {
    90: (1,), 91: (1,), 92: (2,), 93: (2,), 94: (2, 3), 95: (3,),
    96: (3,), 97: (4,), 98: (4,), 99: (1, 3), 100: (5,), 101: (5, 6),
    102: (6,), 103: (6,), 104: (6, 7), 105: (7,), 106: (8,), 107: (8,),
    108: (5, 6), 109: (7,),
}
TRANSCRIPT_COLUMNS = {
    94: {2: 'left', 3: 'right'},
    99: {1: 'left', 3: 'right'},
    101: {5: 'left', 6: 'right'},
    104: {6: 'left', 7: 'right'},
    108: {5: 'left', 6: 'right'},
}
TRANSCRIPT_EXTRA_PAGES = {99, 108, 109}
GRAMMAR_PAGE_UNITS = {110: 1, 112: 2, 113: 3, 114: 3, 115: 5, 116: 5, 118: 6, 119: 7}
GRAMMAR_PAGE_SPLITS = {111: (1, 2), 117: (5, 6)}
ANSWER_NOTE_G2 = 'حلول نموذجية مقترحة وليست مفتاحاً رسمياً؛ لم يُقدَّم دليل مدرس للصف الثاني.'

# Answers are deliberately labelled as models: no second-grade answer key was
# supplied. `items` and `answers` stay in matching order in the lesson screen.
MODEL_ANSWERS = {
    'u1l1': {
        'pages': [4, 5],
        'items': [
            'How many sections are there in the Student’s Book notice?',
            'Choose the magazine section for each situation (a–h).',
            'Complete the five sentences with words from the box.',
            'Complete the possessive forms in the sentences on Activity Book page 5.',
        ],
        'answers': [
            'There are 11 sections.',
            'a problem page; b sports report; c town event; d school news; e puzzle; '
            'f joke; g poetry; h letter.',
            'a joke; b article; c team; d well-known; e poetry.',
            "a friend’s; b school’s; c girls’; d mum’s; e women’s; f boys’; g children’s; h child’s.",
        ],
    },
    'u1l2': {
        'pages': [6, 7],
        'items': [
            'Who is not interested in starting a magazine at first?',
            'Who does Layth suggest as the editor, and why?',
            'What jobs do Layth and Usama want?',
            'What job will Tariq have?',
            'Mark the strong syllable: photograph, interview, photographer, reporter, magazine.',
            'Define editor, reporter and photographer; give examples of other jobs ending in -er.',
            'Write a short model conversation suggesting a visit to the cinema.',
        ],
        'answers': [
            'Usama is not interested at first.',
            'Layth suggests Mazin because Mazin is good at English.',
            'They both want to be reporters.',
            'Tariq will be the photographer.',
            'PHO-to-graph; IN-ter-view; pho-TOG-ra-pher; re-POR-ter; maga-ZINE.',
            'An editor checks and selects writing; a reporter writes about events; a photographer takes photographs. '
            'Examples: teacher, driver, singer.',
            'A: Why don’t we go to the cinema? B: That’s a great idea. A: What shall we see? '
            'B: Let’s see a comedy.',
        ],
    },
    'u1l3': {
        'pages': [8, 9],
        'items': [
            'Answer the comprehension questions about Jack James.',
            'Answer the comprehension questions about Yahya Zeki.',
            'Choose the meaning of litter bin and identify the kind of programme Health for All.',
            'Give a model answer about favourite food and television.',
        ],
        'answers': [
            'a For ten years. b Since he was born. c Washing-up and gardening. '
            'd Because he always learns something. e He thinks a ring road will reduce traffic in the town centre.',
            'a He works at a high school in the city. b He dislikes paperwork and students who drop rubbish. '
            'c French. d His favourite food is Iraqi food. e He likes health programmes; Health for All is his favourite. '
            'f He likes the Corniche. g He suggests more parks and improved roads and bridges.',
            'A litter bin is a container for rubbish (option 3). Health for All is a programme about health.',
            'Example: My favourite food is Italian food. My favourite television programme is a nature programme.',
        ],
    },
    'u1l4': {
        'pages': [10, 11],
        'items': [
            'Give a model answer to the personal “How long have you …?” questions.',
            'Write three questions using watch, study and play.',
            'Complete the sentences with for or since.',
            'Rewrite the descriptions using a relative clause with who.',
        ],
        'answers': [
            'Example: I live in Basra. I have lived there for five years. I have been at this school since 2023. '
            'I like reading and dislike getting up early.',
            'a How long have you watched television? b How long have you studied English? '
            'c How long have you played football?',
            'a for half an hour; b since eight o’clock this morning; c since last night; d for two weeks.',
            'I like people who are kind. I don’t like people who are unfriendly. '
            'I like people who are happy. I don’t like people who are lazy.',
        ],
    },
    'u1l5': {
        'pages': [12, 13],
        'items': [
            'Find the words in Jill’s letter: speak with difficulty, the opposite of shy, frightened, and a friendly greeting.',
            'Decide whether the three pieces of advice are good or bad, then improve them.',
            'Give four model examples using very, very.',
            'Rewrite the beach conversation with correct speech marks and punctuation.',
            'Write a short model conversation giving Jill advice.',
        ],
        'answers': [
            'a stammer; b confident; c afraid; d Say “Hello” and smile.',
            'All three are bad. Better advice: make eye contact, smile and say hello, and start by speaking to one friendly person.',
            'I am very, very tired. The classroom is very, very bright. My friend is very, very kind. '
            'The book is very, very interesting.',
            'a “Are you coming to the beach?” my brother asked. b I answered, “I have to write an article.” '
            'c “What is the article about?” he asked. d “It’s about yesterday’s football match,” I said. '
            '“It’s for the magazine.” e He asked, “Can I read it?” f “Maybe when you get back from the beach,” I said.',
            'Jill: “I am very, very shy. Can you give me some advice?” Friend: “Be friendly, smile and say hello. '
            'Try speaking to one person at a time, and ask your teacher for a little time to answer.”',
        ],
    },
    'u1l6': {
        'pages': [14, 15],
        'items': [
            'Expand etc., h.w., v. and e.g.',
            'Match the time and measurement abbreviations on Activity Book page 14.',
            'Write Aunt Sally’s advice for the student worried about exams.',
            'Write Aunt Sally’s advice for the student whose friend copies homework.',
            'Give model advice for stammering, learning French words and eating junk food.',
        ],
        'answers': [
            'etc. = et cetera (and so on); h.w. = homework; v. = very; e.g. = for example.',
            'a kph; b cm (10 millimetres); c a.m.; d p.m.; e sec.; f min.; g m; h km; i hr.',
            'Work steadily during the semester, but do not work too hard just before the exam. Try not to worry. '
            'Read a story or listen to music before bed, and go to bed early.',
            'Do not give your friend your homework to copy. Explain that copying is not right and will not help her learn. '
            'Offer to help her do her own work.',
            'Example: Speak slowly and practise answers with your teacher. Review French words every day and use them '
            'in sentences. Choose more fruit and vegetables and eat fewer crisps and sweets.',
        ],
    },
    'u1l7': {
        'pages': [16, 17],
        'items': [
            'Put the sentences in the two embarrassing-moment stories in order.',
            'What does “I nearly died” mean in Liz’s story? What is a black eye?',
            'Choose the meanings of embarrassed, spilt and mug.',
            'Write a short model paragraph about an embarrassing moment.',
        ],
        'answers': [
            'Story 1: 1a, 2f, 3e, 4b, 5d, 6c, 7g. Story 2: 1a, 2g, 3b, 4e, 5c, 6d, 7f, 8h.',
            '“I nearly died” means Liz felt extremely embarrassed. A black eye is a dark bruise around the eye, '
            'which Wendy got when she ran into a mirror.',
            'Embarrassed = feel shy and silly; spilt = made a liquid flow out; mug = a big cup.',
            'Example: One day I waved at someone I thought I knew, but it was a stranger. My friend laughed, and I felt '
            'very embarrassed. We laughed about it later.',
        ],
    },
    'u1l8': {
        'pages': [18, 19],
        'items': [
            'Compare Jad, Johnny and Paolo: give things they have in common and things that differ.',
            'Would Johnny, Jad and Paolo become friends? Give a model reason.',
            'Complete a model GYM application form.',
        ],
        'answers': [
            'In common: all are boys interested in writing for magazines, meeting young people and understanding other '
            'countries; all know English. Differences: Jad is 15 and Iraqi, Johnny is 14 and English, and Paolo is 16 '
            'and Italian. They have different magazine experience, languages and hobbies.',
            'Yes. They are interested in writing, travel and learning about other people, so they have shared interests.',
            'Example: Name: Samir Ali. Age: 14. Address: Basra, Iraq. Experience: I write short reports for my school '
            'magazine. I want to join the GYM team to learn about young people in other countries. Countries: Jordan. '
            'Languages: Arabic and English. Spare time: reading and playing football.',
        ],
    },
    'u1ru': {
        'pages': [20],
        'items': [
            'Rewrite the statements using I like or I don’t like and a relative clause.',
            'Add capitals and punctuation to the paragraph about Noora and Dana.',
            'Expand the two abbreviated messages into full sentences.',
        ],
        'answers': [
            'a I like people who tell jokes. b I don’t like people who laugh at me. '
            'c I don’t like people who copy my homework. d I don’t like people who tell lies.',
            'Noora and Dana wrote stories for the class magazine. Both stories are very good, but the editor says she can '
            'only print one. Which of the girls’ stories will the team choose? “I think Noora’s is the best,” Sara said. '
            'Everyone agreed, so Noora’s story will be in the magazine.',
            'a Please go to the shop. I’m very hungry. b Do your homework. I’m very tired.',
        ],
    },
    'u1st': {
        'pages': [21],
        'items': [
            'Complete the story review for “Jad and Johnny — A tour of London”.',
            'Answer the Activity Book questions about the tour.',
        ],
        'answers': [
            'Title: A tour of London. Characters: Jad, Johnny and the tour driver. It is about two boys exploring London '
            'on a Duck Tour. Example opinion: I liked it because the bus turns into a boat and Johnny’s mistake is funny. '
            'New words may include hostel, minibus, Thames and tourist attraction.',
            'a London. b They are in London because they won a competition and are on a road trip. '
            'c They become friends and explore the city together. d The Duck Tour travels on roads as a bus and on the '
            'Thames as a boat. e The bus unexpectedly drove into the river, and Johnny later stepped out of the wrong '
            'door into the water. f He laughed at himself and had a funny story to write about.',
        ],
    },
}


def _pages_in_reference(reference):
    numbers = [int(value) for value in re.findall(r'\d+', str(reference))]
    if not numbers:
        return []
    if len(numbers) == 1:
        return numbers
    return list(range(numbers[0], numbers[1] + 1))


def _entry_id(unit_number, lesson):
    code = {'lesson': 'l', 'roundUp': 'ru', 'story': 'st', 'project': 'p', 'extra': 'x'}[lesson['kind']]
    suffix = lesson['number'] if lesson['kind'] in ('lesson', 'project') else ''
    return f'u{unit_number}{code}{suffix}'


def _page_text(book, page, column=None):
    source = STUDENT_BOOK_PAGES if book == 'SB' else ACTIVITY_BOOK_PAGES
    entry = source.get(page)
    if entry is None:
        raise ValueError(f'Missing OCR source text for {book} page {page}')
    if column and entry.get('columns') and entry['columns'].get(column):
        return entry['columns'][column].strip()
    return entry['text'].strip()


def _grammar_page_fragments(page):
    if page not in GRAMMAR_PAGE_SPLITS:
        return [(GRAMMAR_PAGE_UNITS[page], _page_text('SB', page))]
    first_unit, second_unit = GRAMMAR_PAGE_SPLITS[page]
    lines = _page_text('SB', page).splitlines()
    marker = re.compile(rf'^Unit\s*{second_unit}\s*$', re.IGNORECASE)
    boundary = next((i for i, line in enumerate(lines) if marker.fullmatch(line.strip())), None)
    if boundary is None:
        raise ValueError(f'Cannot split grammar appendix page {page} at Unit {second_unit}')
    return [
        (first_unit, '\n'.join(lines[:boundary]).strip()),
        (second_unit, '\n'.join(lines[boundary:]).strip()),
    ]


def _page_ref(book, pages):
    pages = sorted(set(pages))
    ranges = []
    start = previous = pages[0]
    for page in pages[1:]:
        if page == previous + 1:
            previous = page
            continue
        ranges.append((start, previous))
        start = previous = page
    ranges.append((start, previous))
    labels = [str(start) if start == end else f'{start}–{end}' for start, end in ranges]
    prefix = 'ص' if book == 'SB' else 'ص'
    return f'{book} {prefix} ' + '، '.join(labels)


def _append_transcriptions(unit_number, lessons):
    """Attach the full recognized page text to stable unit/lesson records."""
    extra = next((lesson for lesson in lessons if lesson['kind'] == 'extra'), None)
    if extra is None:
        raise ValueError(f'Unit {unit_number} has no extra-activities entry for appendices')
    groups = {}

    def add(lesson, book, kind, page, text):
        if not text.strip():
            raise ValueError(f'Empty OCR transcription for {book} page {page}')
        key = (_entry_id(unit_number, lesson), book, kind)
        groups.setdefault(key, []).append((page, text.strip()))

    for page in _pages_in_reference(UNIT_META[unit_number]['sb']):
        owners = [lesson for lesson in lessons
                  if lesson['kind'] != 'extra' and page in _pages_in_reference(lesson['sb'])]
        if not owners:
            raise ValueError(f'Student Book page {page} has no lesson mapping in Unit {unit_number}')
        for owner in owners:
            add(owner, 'SB', 'reading', page, _page_text('SB', page))

    activity_pages = set(_pages_in_reference(UNIT_META[unit_number]['ab']))
    activity_pages.update(_pages_in_reference(extra['ab']))
    for page in sorted(activity_pages):
        owners = [lesson for lesson in lessons if page in _pages_in_reference(lesson['ab'])]
        if not owners:
            raise ValueError(f'Activity Book page {page} has no lesson mapping in Unit {unit_number}')
        for owner in owners:
            add(owner, 'AB', 'exercise', page, _page_text('AB', page))

    for page, units in TRANSCRIPT_UNITS.items():
        if unit_number not in units:
            continue
        column = TRANSCRIPT_COLUMNS.get(page, {}).get(unit_number)
        kind = 'exercise' if page in TRANSCRIPT_EXTRA_PAGES else 'listening'
        add(extra, 'SB', kind, page, _page_text('SB', page, column))

    for page in GRAMMAR_PAGE_UNITS.keys() | GRAMMAR_PAGE_SPLITS.keys():
        for owner_unit, text in _grammar_page_fragments(page):
            if unit_number == owner_unit:
                add(extra, 'SB', 'grammar', page, text)

    titles = {
        ('SB', 'reading'): "Student's Book — full lesson text",
        ('AB', 'exercise'): 'Activity Book — exercises and activities',
        ('SB', 'exercise'): "Student's Book — extra activities",
        ('SB', 'listening'): "Student's Book — listening transcripts",
        ('SB', 'grammar'): 'Grammar and functions reference — full text',
    }
    for (lesson_id, book, kind), entries in groups.items():
        pages = [page for page, _ in entries]
        body = '\n\n'.join(f'[{book} ص {page}]\n{text}' for page, text in entries)
        lesson = next(item for item in lessons if _entry_id(unit_number, item) == lesson_id)
        lesson['sections'].append(S(
            kind,
            titles[(book, kind)],
            _page_ref(book, pages),
            body,
            source_book=book,
            source_pages=pages,
        ))

    for lesson in lessons:
        answer_data = MODEL_ANSWERS.get(_entry_id(unit_number, lesson))
        if not answer_data:
            continue
        lesson['sections'].append(S(
            'exercise',
            'Suggested model solutions (not an official key)',
            _page_ref('AB', answer_data['pages']),
            items=answer_data['items'],
            answers=answer_data['answers'],
            source_book='AB',
            source_pages=answer_data['pages'],
            answer_note=ANSWER_NOTE_G2,
        ))


SPECIALS = {
    1: {
        'story': ('A tour of London', '13–14', '21', 'يروي جوني رحلة فوزه إلى لندن وتعرفه على جاد، ثم يصفان جولة الحافلة البرمائية التي تنتهي بموقف محرج في نهر التيمز.', 'The story is narrated by Johnny and introduces Jad, London landmarks and the Duck Tour.', ['Who is telling the story?', 'Where are Jad and Johnny?', 'Why do people laugh at Johnny?']),
        'project': ('My first day at school', '15–16', '', 'ينظم الطالب أفكاره لكتابة قصة قصيرة عن يومه الأول في المدرسة ويشاركها مع زملائه.', 'Plan, draft, check and present a short personal story.', ['Write notes about the day, people, events and feelings.']),
    },
    2: {
        'story': ('Camping at Stonehenge', '26–27', '39', 'تدور القصة حول رحلة مجموعة من الفائزين إلى ستونهنج ومبيتهم هناك لمشاهدة شروق الشمس.', 'The story describes a visit to Stonehenge, a night-time noise and the sunrise.', ['Why are the boys camping at Stonehenge?', 'What made the strange noise?', 'What happens at sunrise?']),
    },
    3: {
        'story': ('The football match', '37–38', '57', 'يزور جاد وجوني وأصدقاؤهما ملعب بايرن ميونخ، ثم يشاركون في مباراة تدريبية مع فريق الفتيات.', 'Past simple narrates the match and its final score.', ['Is Bayern Munich a good team?', 'Who scores in the practice match?', 'Why do the boys laugh at Johnny?']),
        'project': ('Different sports and the sports survey', '39–42', '', 'يختار الطلاب رياضات مختلفة، ويعدون استبياناً ثم يعرضون نتائجه على الصف.', 'Conduct a class survey, record the results and report the most popular sports.', ['Ask classmates about the sports they play, like or want to learn.']),
    },
    5: {
        'story': ('The gondola trip', '56–57', '83', 'تستكشف المجموعة مدينة البندقية بالقارب، ويفقد ماركوس هاتفه ثم يختفي جاد قبل أن يجده الأصدقاء في مطعم بيتزا.', 'The story follows the group on a gondola trip through Venice.', ['What happens to Marcus’ phone?', 'Where does Jad go?', 'Why is Venice a water city?']),
        'project': ('A chat forum', '58–59', '', 'يصمم الطالب منتدى محادثة للتواصل مع الأصدقاء ونشر الرسائل بطريقة مناسبة.', 'Plan a simple online forum, choose topics and write clear, friendly posts.', ['Choose a forum name, sections and rules for safe, polite discussion.']),
    },
    6: {
        'story': ('The Alps', '69–70', '101', 'تدور القصة في جبال الألب؛ يضل جوني المسار السهل بالتزلج ويفوز بسباق لم يكن يعرف أنه يشارك فيه.', 'The story uses past simple to narrate a ski trip and an unexpected race.', ['What happens to Jad on the lift?', 'Who wins the race?', 'What does Jad think Johnny will be?']),
    },
    7: {
        'story': ('The Eiffel Tower', '80–81', '119', 'تزور المجموعة برج إيفل، ثم تتذكر القصص السابقة وتتفق على إنشاء مجموعة للتواصل بعد العودة إلى بلدانها.', 'The story revisits the friends and their magazine after their trip to Paris.', ['What does Jad want to do at the Eiffel Tower?', 'What happens to Johnny’s phone?', 'How will the friends keep in touch?']),
        'project': ('Recycling at home', '82–85', '', 'يراقب الطالب النفايات المنزلية ويقترح خطوات عملية لإعادة الاستخدام والتدوير وتقليل الهدر.', 'Observe household waste, sort materials and present a practical recycling plan.', ['Record what can be reduced, reused or recycled at home.']),
    },
}

# Terms are repeated only when their book context is useful in a different
# unit. Each entry carries an Arabic meaning and a specific lesson reference.

def _ref(unit_number, lesson, book, page):
    return f'{book} {page}' if page else ''


def _make_lesson(unit_number, number, row):
    title, sb, ab, summary, language, words, excerpt, exercise = row
    sections = [S('reading', 'Book text and comprehension', _ref(unit_number, number, 'SB', sb), excerpt)]
    if language:
        sections.append(S('grammar', 'Language focus', f'SB {sb}', language))
    if words:
        sections.append(S('vocabulary', 'Key vocabulary', f'SB {sb}', items=[word for word, _ in words]))
    if exercise:
        sections.append(S('exercise', 'Activity Book practice', f'AB {ab}', exercise))
    objectives = [
        f'أن يفهم الطالب موضوع درس {title} من كتاب الطالب.',
        'أن يستخدم المفردات والتراكيب المستهدفة في جمل ومواقف مناسبة.',
        'أن ينجز تدريباً من كتاب النشاط ويتحقق من فهم التعليمات.',
    ]
    return L(
        number, title, sb, ab,
        summary=summary,
        obj=objectives,
        lang=language,
        vocab=[word for word, _ in words],
        sections=sections,
    )


def _make_special(unit_number, kind, number, title, sb, ab, summary, language, items):
    book = 'SB' if sb else 'AB'
    page = sb or ab
    sections = [S('reading' if kind == 'story' else 'writing', title, f'{book} {page}', summary, items=items)]
    sections.append(S('exercise', 'Tasks and discussion', f'AB {ab}' if ab else f'SB {sb}', language))
    objectives = [
        f'أن ينجز الطالب نشاط {title} المرتبط بالوحدة.',
        'أن يتعاون مع زملائه ويعرض أفكاره بوضوح.',
    ]
    return L(number, title, sb, ab, kind=kind, summary=summary, obj=objectives, lang=language, sections=sections)


def build_units():
    built = []
    for number, meta in UNIT_META.items():
        lessons = [_make_lesson(number, i, row) for i, row in enumerate(LESSONS[number], start=1)]
        if number not in (4, 8):
            lessons.append(_make_special(
                number, 'roundUp', 0, 'Round up', str(int(meta['sb'].split('–')[0]) + 8),
                str(int(meta['ab'].split('–')[0]) + 16),
                f'مراجعة المفردات والوظائف والتراكيب التي تدرب عليها الطالب في الوحدة {number}.',
                'Review the unit language and skills with short listening, speaking, reading and writing tasks.',
                ['Review the key words and language from the unit.'],
            ))
            special = SPECIALS[number]
            story = special['story']
            lessons.append(_make_special(number, 'story', 0, story[0], story[1], story[2], story[3], story[4], story[5]))
            if 'project' in special:
                project = special['project']
                project_number = number // 2 if number == 3 else (number + 1) // 2
                # The printed project numbers are 1, 2, 3 and 4.
                project_number = {1: 1, 3: 2, 5: 3, 7: 4}[number]
                lessons.append(_make_special(number, 'project', project_number, project[0], project[1], project[2], project[3], project[4], project[5]))
        extra_page = EXTRA_PAGES[number]
        extra_sb_page = EXTRA_SB_PAGES.get(number, '')
        extra_books = 'كتاب الطالب وكتاب النشاط' if extra_sb_page else 'كتاب النشاط'
        extra_sections = []
        if extra_sb_page:
            extra_sections.append(S(
                'exercise', 'Student Book extra practice', f'SB {extra_sb_page}',
                'Use the extra practice for this unit in the Student’s Book appendix.',
            ))
        extra_sections.append(S(
            'exercise', 'Activity Book extra practice', f'AB {extra_page}',
            'Complete the extra activities for this unit and check your work against the lesson instructions.',
        ))
        lessons.append(L(
            0, 'Extra activities', extra_sb_page, extra_page, kind='extra',
            summary=f'تدريبات إضافية مرتبطة بمفردات ومهارات الوحدة {number} في {extra_books}.',
            obj=['أن يراجع الطالب مفردات الوحدة وتراكيبها من خلال نشاط إضافي.'],
            sections=extra_sections,
        ))
        _append_transcriptions(number, lessons)
        built.append(unit(
            number,
            meta['title'],
            review=number in (4, 8),
            sb=meta['sb'],
            ab=meta['ab'],
            lexical=meta['lexical'],
            communicative=meta['communicative'],
            skills=meta['skills'],
            grammar=meta['grammar'],
            pronunciation=meta['pronunciation'],
            objectives={
                'listening': f'فهم المعلومات الأساسية والتفاصيل في أنشطة الوحدة {number}.',
                'speaking': f'استخدام الإنكليزية للتفاعل في موضوعات الوحدة: {meta["title"]}.',
                'reading': f'قراءة نصوص الوحدة لاستخراج الفكرة والتفاصيل المطلوبة.',
                'writing': f'كتابة نص قصير مناسب لمهام الوحدة ومراجعته.',
                'mixed': f'دمج مهارات اللغة الأربع في أنشطة الوحدة {number}.',
            },
            overview=meta['overview'],
            lessons=lessons,
        ))
    return built


def build_curriculum():
    units = []
    for data in build_units():
        lessons = []
        for lesson in data['lessons']:
            kind = lesson['kind']
            code = {'lesson': 'l', 'roundUp': 'ru', 'story': 'st', 'project': 'p', 'extra': 'x'}[kind]
            suffix = lesson['number'] if kind in ('lesson', 'project') else ''
            lessons.append({'id': f'u{data["number"]}{code}{suffix}', **lesson})
        units.append({'id': f'u{data["number"]}', **data, 'lessons': lessons})
    return {
        'title': 'English for Iraq',
        'subtitle': "2nd Intermediate — Student's Book & Activity Book",
        'edition': "Student's Book / Activity Book revised edition 2021 · Teacher's Guide not supplied",
        'units': units,
    }


def build_glossary():
    terms = []
    seen = set()
    for unit_data in build_units():
        number = unit_data['number']
        for lesson in unit_data['lessons']:
            lesson_number = lesson['number'] if lesson['kind'] == 'lesson' else 0
            for raw in lesson['vocabulary']:
                word = raw
                # `LESSONS` rows retain translations; the unit-local map keeps
                # the section and glossary in exact agreement.
                row = next(
                    row for i, row in enumerate(LESSONS[number], start=1)
                    if i == lesson_number
                ) if lesson_number else None
                arabic = next((meaning for vocab, meaning in row[5] if vocab == word), '') if row else ''
                if not arabic:
                    # Extra/review vocabulary is defined in those lessons' own
                    # rows; any missing map is a build-time content error.
                    raise ValueError(f'Missing Arabic meaning for Unit {number}: {word}')
                key = (word.lower(), number, lesson_number)
                if key in seen:
                    continue
                seen.add(key)
                terms.append({'word': word, 'arabic': arabic, 'unit': number, 'lesson': lesson_number})
    terms.sort(key=lambda term: (term['word'].lower(), term['unit'], term['lesson']))
    return {'terms': terms}


GRAMMAR = [
    ('u1-possessive', 1, "Possessive apostrophe s", 'علامة الملكية', 'تضاف apostrophe-s إلى الاسم المفرد للدلالة على الملكية، وتضاف apostrophe بعد s إلى جمع الأسماء المنتهي بـ s.', ["the boy's bag", "the boys' bags", "the women's glasses"], [['Form', 'Example'], ['singular noun + ’s', "the girl's book"], ["plural noun ending in s + ’", "the girls' books"]]),
    ('u1-gerunds', 1, 'Like with nouns, -ing forms and adjective+noun', 'like مع الاسم وصيغة الفعل والصفة مع الاسم', 'تأتي بعد like أسماء مثل football، أو أفعال بصيغة ing مثل cooking، أو صفة يتبعها اسم مثل exciting sports. وتتبع أفعال مثل love و enjoy و dislike أنماطاً مشابهة بحسب المعنى.', ['I like football.', 'I like cooking.', 'He likes exciting sports.', 'She dislikes fast games.'], []),
    ('u1-relative-who', 1, 'Defining relative clauses with who', 'جملة الصلة مع who', 'تستخدم who لربط اسم الشخص بمعلومة تحدده أو تصفه.', ['I like people who are polite.', 'She is a teacher who helps students.'], []),
    ('u1-for-since', 1, 'For and since', 'for و since مع مدة الزمن', 'تستخدم for مع مدة زمنية، وتستخدم since مع نقطة بداية.', ['for ten years', 'since 2015', 'I have lived here since I was born.'], [['Use', 'Example'], ['for + length of time', 'for two weeks'], ['since + starting point', 'since Monday']]),
    ('u1-should', 1, 'Should and should not', 'النصيحة باستخدام should', 'تستخدم should للنصيحة و should not للنصيحة بعدم فعل شيء، ويتبعها الفعل بصيغته الأساسية.', ['You should get some exercise.', 'You should not go to bed late.'], []),
    ('u2-quantifiers', 2, 'Quantifiers: too much, too many, a little, a few and a lot of', 'أدوات الكمية', 'تستخدم too much و a little مع الأسماء غير المعدودة، و too many و a few مع جمع الأسماء المعدودة. وتستخدم a lot of مع المعدود وغير المعدود للدلالة على كمية كبيرة.', ['too much sugar', 'too many biscuits', 'a little salt', 'a few apples', 'a lot of friends', 'a lot of water'], [['Use', 'Countable plural', 'Uncountable'], ['Excessive amount', 'too many', 'too much'], ['Small amount', 'a few', 'a little'], ['Large amount', 'a lot of', 'a lot of']]),
    ('u2-have-got', 2, 'Have got with ailments', 'التعبير عن الألم', 'يمكن استخدام have got مع اسم المرض أو الألم، كما يمكن التعبير عنه بالفعل ache.', ['I have got a headache.', 'My head aches.', 'She has got a toothache.'], []),
    ('u2-want-infinitive', 2, 'Want with a noun, infinitive and object + infinitive', 'تركيب want مع الاسم والمصدر والمفعول', 'يتبع want مفعول مباشر مثل اسم، أو مصدر to مع الفعل للتعبير عما يريده الفاعل. وعندما يريد الفاعل من شخص آخر فعل شيء يأتي المفعول ثم to والمصدر: want + person + to + verb.', ['I want some help.', 'I want to ask for help.', 'I want you to help me win this competition.'], []),
    ('u2-imperatives', 2, 'Imperatives', 'صيغة الأمر', 'يستخدم الفعل بصيغته الأساسية للأوامر والتعليمات، ويمكن استخدام do not للنهي.', ['Drink some water.', 'Do not eat too many crisps.'], []),
    ('u3-sports-verbs', 3, 'Do, go and play with sports', 'الأفعال مع الرياضات', 'تستخدم play مع الألعاب، و go غالباً مع الأنشطة المنتهية بـ ing، و do مع بعض الرياضات والتمارين.', ['play football', 'go swimming', 'do gymnastics'], [['Verb', 'Examples'], ['play', 'football, tennis'], ['go', 'swimming, horse riding'], ['do', 'judo, karate']]),
    ('u3-would-like', 3, 'Would like', 'التعبير عن الرغبة', 'تستخدم would like للتعبير بأدب عن الرغبة، ويتبعها اسم أو to مع الفعل.', ['I would like to play volleyball.', 'Would you like to book a class?'], []),
    ('u3-ability', 3, 'How good are you at …?', 'السؤال عن القدرة', 'تأتي at قبل الاسم أو صيغة الفعل المنتهية بـ ing عند السؤال عن مستوى القدرة.', ['How good are you at volleyball?', 'I am good at swimming.'], []),
    ('u3-learn-how', 3, 'Learn how to', 'learn how to', 'يأتي how to مع الفعل الأساسي لذكر مهارة يريد الشخص تعلمها.', ['I would like to learn how to play tennis.'], []),
    ('u3-comparatives', 3, 'Comparative adjectives and adverbs', 'المقارنة بالصفات والظروف', 'تستخدم صيغة المقارنة للمفاضلة بين شخصين أو شيئين، وتأتي than بعدها عند ذكر الطرف الثاني.', ['She runs faster than me.', 'This game is more exciting than that one.'], []),
    ('u3-descriptions', 3, 'Adjectives and adverbs', 'الصفات والظروف', 'تصف الصفة اسماً أو شيئاً وتأتي غالباً قبله، أما الظرف فيصف فعلاً أو طريقة حدوثه ويأتي غالباً بعد الفعل. تتكون أكثر الظروف بإضافة -ly، لكن بعض الصيغ غير منتظمة مثل good و well.', ['a great film', 'a big, scary monster', 'We walked quickly.', 'We played well.'], []),
    ('u3-used-to', 3, 'Used to', 'العادات في الماضي', 'تستخدم used to مع الفعل الأساسي لوصف عادة أو حالة كانت في الماضي ولم تعد كما كانت.', ['We used to play in the park.', 'He used to train every day.'], []),
    ('u5-passive-present-past', 5, 'Present and past passive', 'المبني للمجهول في الحاضر والماضي', 'يتكون المبني للمجهول من الفعل be والتصريف الثالث، ويتغير be بحسب الزمن والفاعل الجديد. نستخدمه عندما يكون الحدث أو ما وقع عليه الفعل أهم من فاعله.', ['The radio was invented by Marconi.', 'Messages are sent by telephone.'], [['Tense', 'Form'], ['present', 'am / is / are + past participle'], ['past', 'was / were + past participle']]),
    ('u5-active-past', 5, 'Active forms and the past simple', 'صيغة المعلوم والماضي البسيط', 'في صيغة المعلوم يسبق الفاعل الفعل والمفعول. في الماضي البسيط نستخدم التصريف الماضي في الإثبات، وdid not أو did مع المصدر في النفي والسؤال. يوضح الجدول أفعالاً منتظمة وغير منتظمة وتصريفاتها.', ['We tidy the classroom after school.', 'He does his homework before dinner.', 'The teacher cleaned the classroom.', 'The teacher did not clean the classroom.', 'Did the teacher clean the classroom?'], [['Infinitive', 'Past simple', 'Past participle'], ['build', 'built', 'built'], ['clean', 'cleaned', 'cleaned'], ['eat', 'ate', 'eaten'], ['fix', 'fixed', 'fixed'], ['invent', 'invented', 'invented'], ['speak', 'spoke', 'spoken'], ['steal', 'stole', 'stolen'], ['think', 'thought', 'thought'], ['use', 'used', 'used'], ['write', 'wrote', 'written']]),
    ('u5-can-passive', 5, 'Can in the passive', 'المبني للمجهول مع can', 'يتبع can الفعل be ثم التصريف الثالث في المبني للمجهول.', ['Information can be sent quickly.', 'The message can be delivered today.'], []),
    ('u5-past-continuous', 5, 'Past simple and past continuous', 'الماضي البسيط والمستمر', 'يصف الماضي المستمر حدثاً كان جارياً، ويصف الماضي البسيط حدثاً مكتملاً أو حدثاً قاطعه.', ['I was reading when the telephone rang.', 'They were travelling at six o’clock.'], []),
    ('u5-imperatives-do', 5, 'Imperatives with do', 'التوكيد في الأمر', 'يستخدم do قبل الفعل الأساسي لتوكيد الطلب الإيجابي أو جعله أكثر إلحاحاً.', ['Do sit down.', 'Do listen carefully.'], []),
    ('u5-parts-of-speech', 5, 'Parts of speech', 'أقسام الكلام', 'توضح الاختصارات نوع الكلمة في القاموس، مثل n. للاسم و v. للفعل و adj. للصفة.', ['n. = noun', 'v. = verb', 'adj. = adjective', 'adv. = adverb'], []),
    ('u6-articles-jobs', 6, 'The indefinite article before jobs', 'a و an قبل المهن', 'يستخدم a أو an قبل اسم المهنة المفرد، بحسب الصوت الأول للكلمة.', ['She is a teacher.', 'He is an engineer.', 'Firas wants to be a zoologist.'], []),
    ('u6-questions', 6, 'Question formation', 'تكوين الأسئلة', 'تبدأ أسئلة المضارع البسيط غالباً بـ do أو does، وتبدأ أسئلة الماضي البسيط بـ did، مع إعادة الفعل إلى صيغته الأساسية.', ['What does he do?', 'Where does she work?', 'Did they travel by train?'], []),
    ('u6-good-at', 6, 'Be good at and not good at', 'التعبير عن المهارة باستخدام good at', 'نستخدم be good at أو not good at مع اسم أو فعل منتهٍ بـ ing لوصف مهارة الشخص. يتغير فعل be بحسب الفاعل، ويمكن تقديمه لتكوين السؤال.', ['I am good at English.', 'I am good at running.', 'My brother is not good at playing computer games.', 'Are you good at drawing?'], []),
    ('u6-going-to', 6, 'Future with be going to', 'المستقبل باستخدام be going to', 'تستخدم be going to مع الفعل الأساسي للتعبير عن خطة أو نية مستقبلية.', ['Firas is going to study animals.', 'They are going to travel.'], []),
    ('u6-when-future', 6, 'When with present tense for future time', 'الحاضر بعد when للمستقبل', 'يستخدم المضارع البسيط في جملة when حتى عندما تتحدث الجملة كلها عن المستقبل.', ['When I finish school, I am going to study science.'], []),
    ('u7-modals', 7, 'Must, should and will', 'must و should و will', 'تأتي الأفعال الناقصة قبل الفعل الأساسي. تدل must على الإلزام، و should على النصيحة، و will على المستقبل أو العرض.', ['We must stop littering.', 'You should help.', 'I will bring some plants.'], []),
    ('u7-offers', 7, 'Will in offers', 'العرض باستخدام will', 'تستخدم will لتقديم المساعدة أو عرض القيام بشيء.', ['I will carry those books.', 'I will help clean the river.'], []),
    ('u7-may-might', 7, 'May and might for possibility', 'احتمال باستخدام may و might', 'تستخدم may و might للتعبير عن احتمال في الحاضر أو المستقبل، وتدل might عادة على احتمال أقل.', ['The ice caps may melt.', 'It might rain tomorrow.'], []),
    ('u7-headlines', 7, 'Headlines with omitted verbs and articles', 'حذف الأفعال وأدوات التعريف في العناوين', 'تختصر العناوين الصحفية الجملة أحياناً بحذف فعل أو أداة، ويستنتج القارئ المعنى من السياق.', ['Air pollution a danger to young and old.', 'Litter drowns town!'], []),
]


def build_grammar():
    topics = []
    for identity, unit_number, title, arabic_title, explanation, examples, table in GRAMMAR:
        topics.append({
            'id': f'g2-{identity}',
            'unit': unit_number,
            'title': title,
            'arabicTitle': arabic_title,
            'explanation': explanation,
            'rules': [explanation],
            'examples': examples,
            'table': table,
            'tips': [],
        })
    return {'topics': topics}


PASSAGE_HASSAN = [
    'My name is Hassan. I study at a secondary school. I like it very much, but sometimes I get bored because of routine. My favourite subject is geography because we can learn about other nations in different countries. English, however, is the most useful subject which I need for my future career. My school is nice and modern. My friends and I really like and never forget especially the teaching staff.',
]

PASSAGES = [
    {
        'id': 'g2-pa-hassan', 'title': 'Hassan at school', 'units': [1],
        'paragraphs': PASSAGE_HASSAN,
        'questions': [
            ('Hassan is in a primary school. (True / False)', 'False. He studies at a secondary school.', 1),
            ('He dislikes his school. (True / False)', 'False. He likes it very much.', 1),
            ("Hassan's favourite subject is …", 'Geography.', 1),
            ('Is his school modern?', 'Yes, it is nice and modern.', 1),
            ('Does Hassan sometimes get bored?', 'Yes, he sometimes gets bored because of routine.', 1),
            ('Which is his most useful subject?', 'English.', 1),
        ],
    },
    {
        'id': 'g2-pa-health', 'title': "Nurse Janette's healthy-eating advice", 'units': [2],
        'paragraphs': [
            'We all need food and drink, but what kind and how much do we need? Fish, fruit and vegetables help keep us healthy. We should eat five pieces of fruit and vegetables every day and drink a lot of water. Meat and cheese are good too, but they contain fat, so we should not eat too much. Too much fat, salt or sugar can make us unhealthy.',
        ],
        'questions': [
            ('Which foods help keep us healthy?', 'Fish, fruit and vegetables.', 2),
            ('How many pieces of fruit and vegetables should we eat every day?', 'Five pieces.', 2),
            ('What should we drink a lot of?', 'Water.', 2),
            ('Why should we be careful about meat and cheese?', 'They contain a lot of fat.', 2),
            ('What can make us unhealthy?', 'Too much fat, salt or sugar.', 2),
            ('Should we never eat biscuits or sweets?', 'No. A few are all right, but too many are unhealthy.', 2),
        ],
    },
    {
        'id': 'g2-pa-careers', 'title': 'Firas and Halla’s career plans', 'units': [6],
        'paragraphs': [
            'Firas is seventeen. He loves animals and takes photographs at the zoo. If he passes his last school exam, he is going to study animals at university and become a zoologist. Halla is interested in helping people. She works hard at school and plans to become a doctor when she finishes school.',
        ],
        'questions': [
            ('How old is Firas?', 'He is seventeen.', 6),
            ('What does Firas love?', 'He loves animals.', 6),
            ('Where does Firas take photographs?', 'At the zoo.', 6),
            ('What is Firas going to study?', 'Animals.', 6),
            ('What does Halla want to do?', 'She wants to help people.', 6),
            ('What is Halla going to be?', 'A doctor.', 6),
        ],
    },
    {
        'id': 'g2-pa-rivers', 'title': 'Keeping Iraq’s rivers clean', 'units': [7],
        'paragraphs': [
            'Iraq has two great rivers running through the country, but sewage, rubbish and industrial waste pollute them. This harms wildlife and people. Volunteers can pick up rubbish along riverbanks, and people can ask the government to stop waste from factories and hospitals flowing into rivers. Everyone should do something to keep rivers clean.',
        ],
        'questions': [
            ('What pollutes the rivers?', 'Sewage, rubbish and industrial waste.', 7),
            ('How does pollution harm the rivers?', 'It harms wildlife and people.', 7),
            ('What can volunteers do?', 'They can pick up rubbish along the riverbanks.', 7),
            ('What should the government stop?', 'Waste from factories and hospitals flowing into rivers.', 7),
            ('Who should help keep the rivers clean?', 'Everyone should help.', 7),
            ('Name one thing that can pollute a river.', 'Sewage, rubbish or industrial waste.', 7),
        ],
    },
]

TEXTBOOK_ITEMS = [
    (1, 'How long has Mr James worked in the cafe?', 'For ten years.'),
    (1, 'What does Mr James enjoy doing in his spare time?', 'Painting.'),
    (1, 'What kind of people does Mr James dislike?', 'People who are impolite and shout.'),
    (1, 'Why does Mr James like the programme A Taste of the Sea?', 'He always learns something.'),
    (2, 'Why is it important to be fit?', 'Fit people enjoy life and do not get tired quickly.'),
    (2, 'Name two kinds of exercise mentioned in the lesson.', 'Swimming and cycling.'),
    (2, 'What should we drink a lot of?', 'Water.'),
    (2, 'What should you do if you have a toothache?', 'You should go to the dentist.'),
    (3, 'The first modern Olympic Games were held in 1896. (True / False)', 'True.'),
    (3, 'Which verbs are used with football, swimming and gymnastics?', 'Play football, go swimming and do gymnastics.'),
    (3, 'What does the sports centre offer?', 'Lessons in sports such as tennis, karate and gymnastics.'),
    (3, 'What is the final score of the practice basketball match?', 'The girls win 9–0.'),
    (5, 'John Baird invented television in (1926 / 1930 / 1935).', '1926.'),
    (5, 'Smartphones can access the internet. (True / False)', 'True.'),
    (5, 'Name one invention used to send information.', 'A telephone, radio or television.'),
    (5, 'What is one way to find the meaning of an unfamiliar word?', 'Use a dictionary or work it out from context.'),
    (6, 'What is Firas going to be?', 'A zoologist.'),
    (6, 'What is Halla going to be?', 'A doctor.'),
    (6, 'Which subjects does Firas like?', 'History, Geography and Art.'),
    (7, 'What can people do to help children go to school?', 'They can collect money and organise a bring-and-buy sale.'),
    (7, 'Why are some animals in danger?', 'They are hunted, lose their habitats or are affected by climate change.'),
    (7, 'Name one cause of the moving desert in Iraq.', 'Low rainfall, tree cutting or sandstorms.'),
]

GRAMMAR_ITEMS = [
    (2, 'We stayed in India ' + BLANK + ' two weeks. (for / since)', 'for', 'for and since'),
    (1, 'I like (cook) with my family. (Correct the verb)', 'I like cooking with my family.', 'gerunds'),
    (1, 'Noor has eaten an apple. (Make a question)', 'Has Noor eaten an apple?', 'question formation'),
    (3, 'I think we should (do / play) more gymnastics at school.', 'do', 'do, go and play'),
    (5, 'Marconi invented the radio. (Passive)', 'The radio was invented by Marconi.', 'past passive'),
    (2, "You shouldn't (watch / watching) TV all the time.", 'watch', 'should'),
    (2, 'My sister eats ' + BLANK + ' chocolate bars. (too many / too much)', 'too many', 'quantifiers'),
    (1, 'I have lived in Ashby ' + BLANK + ' I was born. (for / since)', 'since', 'for and since'),
    (2, 'You ' + BLANK + ' eat five pieces of fruit every day. (should / should not)', 'should', 'should'),
    (5, 'The telephone ' + BLANK + ' be used to send information. (can / was)', 'can', 'passive'),
    (6, 'When I finish school, I ' + BLANK + ' study science. (am going to / was)', 'am going to', 'future plans'),
    (6, 'Firas is ' + BLANK + ' zoologist. (a / an)', 'a', 'articles'),
    (7, 'The ice caps ' + BLANK + ' melt if the world gets warmer. (may / must)', 'may', 'possibility'),
    (7, 'We ' + BLANK + ' stop littering. (must / might)', 'must', 'modals'),
    (3, 'She runs ' + BLANK + ' than her brother. (fast / faster)', 'faster', 'comparatives'),
    (3, 'We ' + BLANK + ' play outside after school, but now we train indoors. (used to / use)', 'used to', 'used to'),
    (5, 'I ' + BLANK + ' reading when the telephone rang. (was / were)', 'was', 'past continuous'),
    (1, 'I like people ' + BLANK + ' are polite. (who / which)', 'who', 'relative clauses'),
    (7, 'You ' + BLANK + ' throw rubbish into the river. (should not / should)', 'should not', 'should'),
    (6, 'What ' + BLANK + ' Halla going to be? (is / are)', 'is', 'future plans'),
    (2, 'There is ' + BLANK + ' sugar in this tea. (too many / too much)', 'too much', 'quantifiers'),
]

VOCAB_ITEMS = [
    (1, 'Noora has written an ' + BLANK + ' for the school magazine.', 'article'),
    (6, 'My job is dangerous. I am a ' + BLANK + '.', 'firefighter'),
    (2, 'Food cooked under strong heat is ' + BLANK + '.', 'grilled'),
    (7, BLANK + ' warn ships of danger.', 'lighthouses'),
    (1, 'A building that has many hundreds of books is a ' + BLANK + '.', 'library'),
    (1, 'Arguing with my sister makes me feel ' + BLANK + '.', 'upset'),
    (2, 'A person who serves food in a restaurant is a ' + BLANK + '.', 'waiter'),
    (2, 'A meal cooked in an oven is ' + BLANK + '.', 'baked'),
    (3, 'A person who takes part in a race is a ' + BLANK + '.', 'runner'),
    (3, 'The best result ever achieved is a ' + BLANK + '.', 'record'),
    (5, 'A book that explains the meaning of words is a ' + BLANK + '.', 'dictionary'),
    (5, 'A device that can access the internet in your hand is a ' + BLANK + '.', 'smartphone'),
    (6, 'A person who studies animals is a ' + BLANK + '.', 'zoologist'),
    (6, 'The place where trains arrive and leave is a ' + BLANK + '.', 'station'),
    (7, 'A place where an animal lives is its ' + BLANK + '.', 'habitat'),
    (7, 'A person who works without pay to help is a ' + BLANK + '.', 'volunteer'),
    (7, 'A long period with little or no rain is a ' + BLANK + '.', 'drought'),
    (2, 'A small amount of something we cannot count is ' + BLANK + '.', 'a little'),
    (3, 'A place where people exercise and take sports lessons is a ' + BLANK + '.', 'sports centre'),
    (1, 'A person who checks and corrects writing is an ' + BLANK + '.', 'editor'),
    (5, 'The machine that sends sound over a distance is a ' + BLANK + '.', 'telephone'),
    (7, 'To use a material again instead of throwing it away is to ' + BLANK + '.', 'reuse'),
    (3, 'A group of players who compete together is a ' + BLANK + '.', 'team'),
    (6, 'A plan for the work someone hopes to do in the future is a ' + BLANK + '.', 'career plan'),
]

SPELLING_ITEMS = [
    ('make, making; go ' + BLANK, 'going', 'verb forms'),
    ('win X lose; fit X ' + BLANK, 'unfit', 'opposites'),
    ("he is, he's; I am " + BLANK, "I'm", 'contractions'),
    ('small, smaller; fine ' + BLANK, 'finer', 'comparatives'),
    ('n. = noun; v. = ' + BLANK, 'verb', 'parts of speech'),
    ('do, did; go ' + BLANK, 'went', 'past simple'),
    ('swim, swimming; run ' + BLANK, 'running', 'spelling'),
    ('polite, impolite; happy ' + BLANK, 'unhappy', 'prefixes'),
    ('teach, teacher; report ' + BLANK, 'reporter', 'suffixes'),
    ('take, took; write ' + BLANK, 'wrote', 'past simple'),
    ('child, children; person ' + BLANK, 'people', 'irregular plurals'),
    ('easy, easier; happy ' + BLANK, 'happier', 'comparatives'),
]

PUNCTUATION_ITEMS = [
    ('did tariq go to england last december', 'Did Tariq go to England last December?'),
    ('where does halla work', 'Where does Halla work?'),
    ('we should keep the rivers clean', 'We should keep the rivers clean.'),
    ('can i speak to mr james please', 'Can I speak to Mr James, please?'),
]

STORY_ITEMS = [
    (1, 'Who is telling the stories of Jad and Johnny?', 'Johnny.', 'A tour of London'),
    (2, 'Why are the boys camping at Stonehenge?', 'So they can see the sunrise the next morning.', 'Camping at Stonehenge'),
    (3, 'Bayern Munich is a good team. (True / False)', 'True.', 'The football match'),
    (5, 'Marcus does not fall into the water. (True / False)', 'True. He is on the gondola and his phone falls.', 'The gondola trip'),
    (6, 'Jad wants to be a bus driver. (True / False)', 'False. He suggests that Johnny could be a professional skier.', 'The Alps'),
    (6, 'Johnny was surprised because he (won / lost) the race.', 'Won.', 'The Alps'),
    (1, 'Where do Jad and Johnny go on the Duck Tour?', 'Along the River Thames in London.', 'A tour of London'),
    (1, 'Why do people laugh at Johnny during the tour?', 'He steps out of the bus-boat into the river.', 'A tour of London'),
    (2, 'What makes the strange noise outside the tent?', 'A sheep eating the boys’ marshmallows.', 'Camping at Stonehenge'),
    (2, 'What time does the sun start to rise at Stonehenge?', 'At exactly five o’clock.', 'Camping at Stonehenge'),
    (3, 'What is the score at the end of the practice match?', 'The girls win 9–0.', 'The football match'),
    (3, 'Why does Johnny laugh after the ball hits his face?', 'The other boys laugh at him and he joins in.', 'The football match'),
    (5, 'Where do the friends find Jad and Marcus?', 'In a pizza restaurant.', 'The gondola trip'),
    (5, 'What city are the friends visiting?', 'Venice, in northern Italy.', 'The gondola trip'),
    (6, 'What route does Johnny take by mistake?', 'The black ski route.', 'The Alps'),
    (6, 'What does Jad say Johnny may become?', 'A professional skier.', 'The Alps'),
    (7, 'Where are the friends at the end of the story?', 'They are back at home, chatting online.', 'The Eiffel Tower'),
    (7, 'What happens to Johnny’s phone?', 'He drops it on the floor.', 'The Eiffel Tower'),
]

WRITING_ITEMS = [
    ('Write a paragraph about your most embarrassing moment.', ''),
    ('Write a paragraph about your own career plan.', ''),
]


def _template_items(values):
    return [{'text': text, 'answer': answer} for text, answer in values]


def build_bank():
    items = {source: [] for source in ('textbook', 'grammar', 'vocabulary', 'spelling', 'punctuation', 'story', 'writing')}
    prefixes = {'textbook': 'g2t', 'grammar': 'g2g', 'vocabulary': 'g2v', 'spelling': 'g2s', 'punctuation': 'g2p', 'story': 'g2st', 'writing': 'g2w'}

    def add(source, unit_number, text, answer, tag='', word=''):
        item_id = f'{prefixes[source]}-{len(items[source]) + 1:03d}'
        entry = {'id': item_id, 'unit': unit_number, 'text': text}
        if answer:
            entry['answer'] = answer
        if tag:
            entry['tag'] = tag
        if word:
            entry['word'] = word
        items[source].append(entry)

    for unit_number, text, answer in TEXTBOOK_ITEMS:
        add('textbook', unit_number, text, answer)
    for unit_number, text, answer, tag in GRAMMAR_ITEMS:
        add('grammar', unit_number, text, answer, tag)
    for unit_number, text, word in VOCAB_ITEMS:
        add('vocabulary', unit_number, text, word, word=word)
    for text, answer, tag in SPELLING_ITEMS:
        add('spelling', 0, text, answer, tag)
    for text, answer in PUNCTUATION_ITEMS:
        add('punctuation', 0, text, answer)
    for unit_number, text, answer, tag in STORY_ITEMS:
        add('story', unit_number, text, answer, tag)
    for text, answer in WRITING_ITEMS:
        add('writing', 0, text, answer, 'examRequired')

    # The supplied second-grade 2nd-attempt paper has its own seven-question
    # layout. Do not derive it from the first-grade templates: the passage,
    # item counts, wording, role label and marks are specific to this paper.
    reference_textbook_items = [
        ('How long has Mr James worked in the cafe?', 'For ten years.'),
        ('Why is it important to be fit?', 'Fit people can enjoy life and do not get tired quickly.'),
        ('The first modern Olympic Games were held in 1896. (True / False)', 'True.'),
        ('John Baird invented television in (1926 / 1930 / 1935).', '1926.'),
        ('Smartphones can access the internet. (True / False)', 'True.'),
        ('Firas is going to be a ' + BLANK, 'Zoologist.'),
    ]
    reference_vocabulary_items = [
        ('Noora has written an ' + BLANK + ' for the school magazine.', 'article'),
        ('My job is dangerous. I wear a uniform. I am a ' + BLANK, 'firefighter'),
        (BLANK + ' is cooked under strong heat.', 'grilled'),
        (BLANK + ' warn ships of danger.', 'lighthouses'),
        ('A building that has many hundreds of books is a ' + BLANK, 'library'),
        ('Arguing with my sister makes me feel ' + BLANK, 'upset'),
    ]
    reference_story_items = [(text, answer) for _, text, answer, _ in STORY_ITEMS[:6]]
    reference_writing_items = list(WRITING_ITEMS)
    scope_units = [1, 2, 3, 5, 6, 7]
    paper_id = 'g2-final-2024-second-attempt'
    questions = [
        {
            'title': 'Read the passage carefully',
            'degree': 10,
            'parts': [{
                'source': 'passage',
                'instruction': 'Answer the following questions (5 only).',
                'chooseCount': 5,
                'passageTitle': '',
                'passage': PASSAGES[0]['paragraphs'],
                'passageId': PASSAGES[0]['id'],
                'items': _template_items([(text, answer) for text, answer, _ in PASSAGES[0]['questions']]),
            }],
        },
        {
            'title': 'Answer the following questions from your textbook (5 only)',
            'degree': 10,
            'parts': [{
                'source': 'textbook',
                'chooseCount': 5,
                'items': _template_items(reference_textbook_items),
            }],
        },
        {
            'heading': 'Grammar',
            'title': 'Do as required (5 only)',
            'degree': 10,
            'parts': [{
                'source': 'grammar',
                'instruction': '',
                'chooseCount': 5,
                'items': _template_items([(text, answer) for _, text, answer, _ in GRAMMAR_ITEMS[:7]]),
            }],
        },
        {
            'heading': 'Vocabulary',
            'title': 'Complete the following sentences with a word from the box (5 only)',
            'degree': 10,
            'parts': [{
                'source': 'vocabulary',
                'instruction': '',
                'chooseCount': 5,
                'wordBox': [word for _, word in reference_vocabulary_items],
                'items': _template_items(reference_vocabulary_items),
            }],
        },
        {
            'heading': 'Spelling and punctuation',
            'title': 'Write the missing word (5 only)',
            'degree': 10,
            'parts': [
                {
                    'label': 'A',
                    'source': 'spelling',
                    'degree': 5,
                    'instruction': '',
                    'chooseCount': 5,
                    'items': _template_items([(text, answer) for text, answer, _ in SPELLING_ITEMS[:6]]),
                },
                {
                    'label': 'B',
                    'source': 'punctuation',
                    'degree': 5,
                    'instruction': 'Punctuate the following sentence.',
                    'itemStyle': 'plainBold',
                    'items': _template_items([PUNCTUATION_ITEMS[0]]),
                },
            ],
        },
        {
            'heading': 'Story time',
            'title': 'Answer the following questions (5 only)',
            'degree': 10,
            'parts': [{
                'source': 'story',
                'instruction': '',
                'chooseCount': 5,
                'items': _template_items(reference_story_items),
            }],
        },
        {
            'heading': 'Writing',
            'title': 'Choose one of the following paragraphs (A or B)',
            'degree': 10,
            'parts': [{
                'source': 'writing',
                'instruction': '',
                'chooseCount': 1,
                'items': _template_items(reference_writing_items),
            }],
        },
    ]
    templates = [{
        'id': paper_id,
        'label': 'الامتحان النهائي — المحاولة الثانية — الثاني المتوسط',
        'description': 'نموذج الصف الثاني المتوسط المرفق: سبعة أسئلة، 70 درجة، ووقت ساعة ونصف.',
        'paper': {
            'templateId': paper_id,
            'units': scope_units,
            'header': {
                'schoolLabel': 'School :',
                'dateLabel': 'Date :',
                'examTitle': 'Final Examination in English',
                'academicYear': '(2025-2024)',
                'gradeLine': 'Second class',
                'roleLine': '2nd attempt',
                'timeLine': '1 : 30 H',
                'closingLine': 'Good Luck',
                'teacherTitle': 'Teacher',
                'teacherNames': [''],
            },
            'questions': questions,
            'style': {'font': 'Times New Roman', 'bodySizePt': 11.5},
        },
    }]
    return {
        'version': 1,
        'templates': templates,
        'passages': [
            {
                'id': passage['id'],
                'title': passage['title'],
                'units': passage['units'],
                'paragraphs': passage['paragraphs'],
                'questions': [
                    {'id': f"{passage['id']}-q{index}", 'unit': unit_number, 'text': text, 'answer': answer}
                    for index, (text, answer, unit_number) in enumerate(passage['questions'], start=1)
                ],
            }
            for passage in PASSAGES
        ],
        'items': items,
    }


def build_plans(curriculum):
    # Daily procedures are generated from the lesson metadata using the shared
    # 45-minute plan builder. The annual periods are proposed, not attributed
    # to a missing second-grade Teacher's Guide.
    import plans as plan_source

    source_units = {u['number']: u for u in build_units()}
    daily = []
    kind_code = {'lesson': 'l', 'roundUp': 'ru', 'story': 'st', 'project': 'p', 'extra': 'x'}
    for unit_data in curriculum['units']:
        previous = ''
        for lesson in unit_data['lessons']:
            raw = next(
                item for item in source_units[unit_data['number']]['lessons']
                if item['kind'] == lesson['kind'] and item['number'] == lesson['number'] and item['title'] == lesson['title']
            )
            lesson_id = f"u{unit_data['number']}{kind_code[lesson['kind']]}"
            if lesson['kind'] in ('lesson', 'project'):
                lesson_id += str(lesson['number'])
            daily.append(plan_source.daily_plan(unit_data, raw, lesson_id, previous))
            previous = lesson['title']
    annual = plan_source.annual({u['number']: u for u in curriculum['units']})
    annual['source'] = "Proposed pacing from the supplied second-grade Student's Book and Activity Book; periods are estimates."
    annual['notes'] = [
        'No second-grade Teacher’s Guide or official annual period schedule was supplied with the books.',
        'The annual rows follow the unit and lesson order in the Student’s Book and Activity Book; period totals are proposed estimates.',
        'The Week column is left blank for the teacher to set the local school calendar.',
    ]
    return {'daily': daily, 'annual': annual}


# Public aliases consumed by build_content.py.
UNITS = build_units()


def build_all():
    curriculum = build_curriculum()
    return {
        'curriculum_g2.json': curriculum,
        'glossary_g2.json': build_glossary(),
        'grammar_g2.json': build_grammar(),
        'exam_bank_g2.json': build_bank(),
        'plans_g2.json': build_plans(curriculum),
    }
