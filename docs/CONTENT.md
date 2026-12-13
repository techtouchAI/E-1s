# المحتوى: من المصدر إلى التطبيق

كل المحتوى الإنكليزي مكتوب بلغة Python في `tools/content/`. يولّد منه `tools/build_content.py` ملفات JSON في `assets/content/`. **لا تُعدَّل ملفات JSON يدوياً.**

| الملف المولَّد | المصدر | ما فيه |
|---|---|---|
| `curriculum.json` | `tools/content/unit1.py` … `unit8.py` | الوحدات الثماني، ولكل وحدة: صفحات SB وAB، والأهداف من الدليل، والمحطات (74)، وأقسام كل محطة (قراءة، حوار، تمرين، مفردات…) وأجوبتها |
| `grammar.json` | `tools/content/grammar.py` | موضوعات القواعد: العنوان الإنكليزي والعربي، والشرح بالعربي، والقواعد، والأمثلة، والجداول، والتنبيهات |
| `glossary.json` | `tools/content/glossary.py` + `tg_wordlist.json` | أكثر من 680 كلمة بمعناها العربي ووحدتها ودرسها |
| `exam_bank.json` | `tools/content/templates.py`، `tools/build_content.py`، `spelling.py`، وأقسام البنك في ملفات الوحدات | قوالب الامتحان الثلاثة، والقطع الست المحددة، وبنود الأسئلة حسب النمط |
| `plans.json` | `tools/content/plans.py` | English 45-minute daily plans for every first-grade lesson and the annual schedule from the Teacher’s Guide |
| `curriculum_g2.json` | `tools/content/grade2.py` | Second-grade SB/AB map, 80 lesson entries with OCR-checked page ranges, objectives and sourced book content; no teacher-guide answers |
| `grammar_g2.json` | `tools/content/grade2.py` | 28 second-grade grammar topics with Arabic titles, explanations, rules and examples |
| `glossary_g2.json` | `tools/content/grade2.py` | 319 second-grade terms with Arabic meanings and lesson references |
| `exam_bank_g2.json` | `tools/content/grade2.py` | The supplied second-attempt exam template, passages and grade-specific question bank |
| `plans_g2.json` | `tools/content/grade2.py` | 80 daily plans and an annual plan; periods are marked as estimates because no second-grade Teacher’s Guide was supplied |

## بنك الأسئلة

نطاق الأول المتوسط موثق في [`docs/EXAM_SCOPE.md`](EXAM_SCOPE.md). أما بنك الثاني المتوسط فيتبع نموذج المحاولة الثانية المرفق ويغطي الوحدات 1 و2 و3 و5 و6 و7؛ لا يضم جدولا موثقا للدرس المطلوب في كل وحدة، لذلك يعرض النطاق المركز جميع دروس هذه الوحدات. عند نقص أسئلة الوحدة المختارة، يكمل مولّد الامتحان من البنك المتاح للصف (مع احترام نطاق المحتوى الحالي).

البنود مجمّعة حسب النمط: `textbook`، `grammar`، `vocabulary`، `spelling`، `punctuation`، `story`، `writing`. لكل بند:
- `id`؛
- `unit`: القيمة **0** تعني «لكل الوحدات»، مثل الإملاء؛
- `text` و`answer`؛
- اختيارياً `tag` و`word`.

قطع الكتاب المحددة (`passages`) لها `units` وفقرات وأسئلة.

**من يستعمل البنك:**
- مولّد الامتحان؛
- «أسئلة المراجعة» في شاشة الوحدة (القطع، الكتاب، القواعد، المفردات، القصة)؛
- «ملخص للطالب»: بنود الوحدة 0 تظهر في قسم «أسئلة عامة لكل الوحدات»؛
- الاختبار التفاعلي.

## حلول الكتاب

كل قسم في محطة يمكن أن يحمل `items` و`answers`.
- إذا تساوى عددهما تُطبع الحلول سؤالاً سؤالاً.
- وإلا تُطبع البنود سطراً واحداً ثم الأجوبة.

هذا ما يبنيه `PrintPlans.unitSolutions` في «حلول الكتاب (دليل المدرس)» للأول المتوسط. لم يُقدَّم دليل مدرّس للثاني المتوسط؛ لذلك لا تُضاف إجابات غير موثقة إلى محتواه.

## خطوات التعديل

```bash
# عدّل ملفات tools/content/*.py ثم:
python3 tools/build_content.py        # يولّد assets/content/*.json
python3 tools/verify_content.py       # الأشكال والمراجع والقالب الرسمي
python3 -m unittest discover -s tools -p 'test_content.py' -v
flutter test
```

يفشل CI إذا لم تُعَد ملفات JSON بعد تعديل المصدر، إذ يعيد التوليد ثم يشغّل `git diff --exit-code assets/`.

## ما يفحصه `tools/test_content.py`

- **الصفان:** 74 مدخلاً دراسياً للأول و80 للثاني، مع تحقق صفحات الكتب والروابط بين الدروس والخطط.
- **كل وحدة:** تُراجع المحطات والمفردات والقواعد؛ تُضاف حلول دليل المدرس للأول فقط.
- **البنود:** لكل سؤال بنك إجابة موثقة، ما عدا موضوعات الكتابة المفتوحة.
- **القوالب:** قالب الأول 7 أسئلة و70 درجة، وقالب الثاني من نموذج المحاولة الثانية المرفق (7 أسئلة و70 درجة).
- **المعجم:** كل كلمة لها معنى عربي ووحدة صحيحة، ومعجم الثاني يضم 319 مصطلحاً.
- **الخطط:** تغطي كل محطات المنهج؛ فترات الخطة السنوية للثاني معلّمة كتقديرات.
- **مادة العربي:** لا يوجد في `lib/` ولا في `assets/content/` أي شيء خاص بها، مثل الإعراب أو تقويم اللسان.

## المصادر

راجع `docs/SOURCE_MAP.md` لربط كل وحدة بصفحات الكتاب والدليل، و`sources/` للملفات الأصلية: كتاب الطالب، وكتاب النشاط، والدليل المجمَّع، وورقة امتحان 2023–2024.
