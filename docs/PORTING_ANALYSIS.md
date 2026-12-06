# تحليل نقل مشروع «بَيَان» (Arabic-1s) إلى مشروع اللغة الإنكليزية للصف الأول المتوسط (E-1s)

> الوثيقة المرجعية لمرحلة البناء. تعتمد على دراسة كاملة لمستودع `techtouchAI/Arabic-1s` (الشيفرة والمحتوى والأدوات والاختبارات وCI)،
> وعلى فحص المواد الرسمية الموجودة في `techtouchAI/E-1s`. خريطة الصفحات التفصيلية في [`SOURCE_MAP.md`](SOURCE_MAP.md).

---

## ٠. الخلاصة التنفيذية

1. **المشروع المصدر** تطبيق Flutter (Android + Windows) يعمل دون اتصال، طبقاته أربع (`core / domain / data / presentation`)، ومحتواه كله ملفات JSON
   تُولَّد بأدوات Python من الكتب والدليل ونماذج Word الرسمية، وتحرسها اختبارات صارمة. نحو **٤١٫٥ ألف سطر** (Dart + Python)، و**٣٧ ملف اختبار Dart** + ملف مساعد
   (~٢٢٠ اختباراً) و**١٣ ملف اختبار Python** (٦٤ اختباراً).
2. **البنية الهندسية قابلة لإعادة الاستعمال بنسبة كبيرة** (الحالة، التخزين، الحفظ التلقائي، أسئلتي المحفوظة، المعاينة، محرك Word، الطباعة، الخطط،
   البحث، الاختبار التفاعلي، CI والإصدار). لكن **طبقة المجال الخاصة بالعربية** (أقسام الامتحان: إنشاء/قواعد/إملاء، أنماط الإعراب، الجزأين، تقويم اللسان،
   الطريقة التكاملية، RTL في Word/PDF) يجب **إعادة كتابتها** لا ترجمتها.
3. **المواد الإنكليزية كلها ممسوحة ضوئياً بلا طبقة نصية** (SB 100 ص، AB 128 ص، TG 177 ص) → خط المحتوى يبدأ بـ **OCR + مراجعة بشرية**، لا باستخراج نصي كما في
   المشروع العربي. جُرّب `rapidocr_onnxruntime` في البيئة: يعمل (~٨ ث/صفحة عند 200dpi) لكنه يُسقط المسافات أحياناً ويخلط العمودين، فيلزم تقسيم هندسي للأعمدة ومراجعة.
4. **اكتشاف حرج:** الدليل المرفق **طبعة 2014** بينما كتابا الطالب والنشاط **طبعة منقحة 2021**. الوحدات 4 و6 و8 (وجزء كبير من 2 و7) متطابقة تقريباً، بينما
   الوحدات 1 و3 و5 تغيّرت دروسها وقصصها وأُضيفت 4 مشاريع (Projects). يجب ربط كل درس بالدليل بحالة صريحة: *مطابق / معدّل / جديد بلا دليل*.
5. **اكتشاف حرج ثانٍ:** من ملفات الأسئلة الأربعة، **اثنان فقط للأول المتوسط** (`sources/exams/final_2023_2024_role1_page{1,2}.jpg`)، أما `sources/exams/reference_2nd_int_2nd_role_page{1,2}.jpg` فهما
   **للصف الثاني المتوسط** (Mr James، Olympic games، John Baird، Jad and Johnny) — يمكن الاستفادة منهما لبنية الورقة فقط، لا للمحتوى.
6. **بنية الامتحان الرسمي للإنكليزي** مختلفة جذرياً: ٧ أسئلة × ١٠ درجات = **٧٠** (Unseen passage، Textbook questions، Grammar، Vocabulary،
   Spelling + Punctuation، Story time، Writing) مع نمط «اختر 5 من 6»، ويُسمح فيها بـ **True/False** الذي كان ممنوعاً في المشروع العربي.
7. **الدليل جُمِّع في ملف واحد**: `sources/teacher_guide.pdf` (١٧٧ صفحة، CRC سليم).

---

## ١. فهم المشروع المصدر (Arabic-1s / «بَيَان»)

### ١٫١ التقنية والمنصات
- Flutter (CI على `3.35.0`)، Dart `>=3.4`. الحزم: `flutter_svg`, `shared_preferences`, `pdf`, `printing`, `file_selector`, `share_plus`,
  `path_provider`, `url_launcher`, `ffi`. اختبارات: `archive`, `xml`.
- Android (`com.techtouchai.bayan`) وWindows (`bayan.exe`). Kotlin `MainActivity` بسيط.
- ستة خطوط عربية مضمّنة (Almarai, Amiri, Cairo, IBM Plex Sans Arabic, Noto Kufi Arabic, Tajawal) بترخيص OFL.
- `native/daily_plan_pdf` (Rust: parley + harfrust + krilla) — **مرشح بحثي غير مفعّل** لحل تشكيل العربية في PDF.

### ١٫٢ الطبقات (`lib/`)
| الطبقة | الملفات الأساسية | الدور |
|---|---|---|
| `core/` | `theme/*`, `utils/arabic_text.dart`, `widgets/*` | الألوان والخطوط والسمات، الأرقام العربية، تطبيع البحث (تجاهل الحركات والهمزات)، محلل `_تسطير_` |
| `domain/models` | `library.dart` (StudyLibrary, Unit, Topic, Question, GrammarLesson, GlossaryTerm, TaqwimPair, TextbookExerciseSolution, CurriculumPart)، `exam_paper.dart` (ExamHeader, ExamCompositionSection, ExamBranch, ExamQuestionBlock, ExamQuestionSection, ExamSpacing, ExamTypography, ArabicExamPaper, *BankItem, OfficialExamTemplate, ExamBank)، `study_plan.dart`, `teacher_guide_plan.dart`, `daily_plan_document.dart`, `annual_plan_table.dart`, `saved_exam.dart`, `progress.dart`, `question_print_settings.dart`, `sheet_insert.dart` | نماذج غير قابلة للتغيير مع `fromJson/toJson/copyWith` وإصدارات |
| `domain/services` | `exam_bank_picker`, `exam_layout_plan`, `question_print_plan`, `search_engine`, `study_plan_service`, `pdf_page_balance`, `table_column_fit`, `textbook_review_plan` | منطق نقي قابل للاختبار |
| `data/` | `content_loader`, `progress_store`, `saved_exam_store`, `auto_backup_service`, `docx/*` (ExamDocxBuilder, StoredZipWriter, PrintDocumentDocx, TextbookReviewDocx, embedded fonts)، `question_pdf`, `study_plan_pdf`, `daily_plan_pdf`, `plan_sheet_composer`, `sheet_insert_painter` | تحميل المحتوى، التخزين المحلي (`bayan.progress.v1`, `bayan.saved_exams.v1`, `bayan.study_plans.v1`)، توليد Word وPDF |
| `presentation/` | `state/app_state`, `exam_composer_state` (٢٣١٩ سطراً)، `saved_exam_library`, `exam_autosaver`؛ ١٨ شاشة؛ ٢١ ودجت | الحالة عبر `InheritedNotifier`، واجهة متجاوبة (`NavigationBar` < 840px ≤ `NavigationRail`) |

### ١٫٣ الميزات الكاملة
1. **المنهج الكامل**: ١٩ وحدة (جزءان) + مقدمة + جامع الإملاء. كل وحدة ٨–١٠ مواضيع (`opener, reading, grammar, orthography, evaluative`) بأنواع
   `prose / rules / exercises / poetry`، مع رسوم SVG (١٦) وتقويم اللسان، و١٢ سؤالاً لكل وحدة (`choice` بثلاثة اختيارات أو `open` مع `quizOptions`).
2. **حلول تمرينات الكتاب من الدليل** (٤٤٦ جواباً) مربوطة بالمقطع الحرفي (`unitId/topicId/field/bulletIndex`) مع الصفحة و«ملاحظة تدقيق»، وتصدير Word/PDF لكل وحدة.
3. **مولّد امتحان Word (.docx) رسمي** مبني يدوياً (OOXML بلا مكتبات): ترويسة ثلاثية، أقسام (٣٠ + ٣٥ + ١٥ = ٨٠)، درجة على سطر السؤال، تسطير،
   ٤ قوالب مستوردة من Word الأصلي، مولد ذكي متوازن (نصف السنة / الفصل الثاني / نهاية السنة)، بنك لكل فرع مع أنماط تطبيق
   (إضافة نقطة / استبدال فرع / فرع جديد / سؤال جديد)، معاينة A4 حية مع تكبير، تحكم بالتباعد والخطوط.
4. **أسئلتي المحفوظة** + حفظ تلقائي مدمج للكتابات + نسخ احتياطي تلقائي واستيراد/تصدير ملف.
5. **طباعة بنك الأسئلة والأجوبة النموذجية PDF** وملخص للطالب، باختيار الوحدات والخط والحجم وإظهار/إخفاء الأجوبة.
6. **ملخصات القواعد** (١٩ درساً) تبدأ بالقاعدة كما في الدليل حرفياً.
7. **الخطة السنوية** = جدول الخطة الفصلية في الدليل كما هو (الوحدة | الدرس | الموضوع | عدد الدروس | الأسبوع فارغ)، و**الخطة اليومية** ورقة لكل حصة
   (٦٢ + ٥٦) بخطوات الخطة التدريسية لنوع الدرس من الدليل، مع اختيار طريقة تدريس القواعد، وتحرير كامل للورقة، وإدراج صور/أشكال (`SheetInsert`)،
   ومعاينة صفحات A4 وتصدير PDF/Word.
8. **المعجم والبحث الفوري والاختبار التفاعلي والمحفوظات** وإعدادات (الوضع الليلي، حجم الخط 85–140٪، بيانات المدرس والمدرسة، معلومات المطور/تيليجرام).

### ١٫٤ خط المحتوى (`tools/`)
`pdf_extractor.py` (إصلاح ToUnicode العربي وإعادة الترتيب RTL) → `curriculum_data.py` (٥٢٣١ سطراً: بيانات الوحدات والأسئلة والبنوك يدوياً)
→ `official_exam_importer.py` (قراءة نماذج `.docx`) → `build_content.py` → `assets/content/*.json`،
ثم `teacher_guide_solutions.py` و`teacher_guide_plan.py` (+ `guide_teaching_plans.py`, `guide_lesson_walkthrough.py`, `guide_grammar_rules.py`)
من النقل اليدوي للدليل في `docs/teacher-guide/*.md`، ثم `verify_content.py` (>١١ ألف فحص). كل الأدوات تدعم `--check` وCI يرفض أي فرق في `assets/`.

### ١٫٥ الجودة وCI والإصدار
- `ci.yml`: Content fidelity (إعادة بناء + `git diff --exit-code assets/` + اختبارات Python + verify) ← Analyze & test (`dart analyze`, `flutter analyze --fatal-infos`,
  `flutter test`، قياس أداء المعاينة، ملفات PDF للمراجعة) ← فحوص بحثية (LibreOffice لعرض Word، مختبرات PDF العربية، Rust).
- `release.yml`: APK (توقيع اختياري) + حزمة Windows محمولة + GitHub Release.

---

## ٢. جرد المواد الإنكليزية في E-1s

| المادة | الوصف | ملاحظات للنقل |
|---|---|---|
| **Student's Book 2021** | 8 وحدات: 6 وحدات تعليمية (8 دروس + Round up + Story time) و**Unit 4 / Unit 8 Review** (4 دروس)، و4 مشاريع، وBook map، وTranscripts (80–96)، وGrammar reference (97–99) | كل درس يحمل مرجع صفحات AB (مثل `AB 4-5`)، ومسارات صوتية مرقمة، وتمارين A/B/C… |
| **Activity Book 2021** | تمارين كل درس (صفحتان غالباً) + Writing/Reading tips + Extra activities (62–65 للوحدات 1–4، و124–127 للوحدات 5–8) | لا توجد إجابات في AB؛ الإجابات في الدليل (لطبعة 2014) |
| **Teacher's Book 2014** | Section A–D (تعريف، القواعد، نصائح، **إجراءات التدريس TP L/S/V/R/W**)، لكل وحدة: Summary (جدول الدروس والمواد والأهداف واللغة) + Unit objectives (Listening, Speaking, Reading, Writing, Mixed skills) + صفحات الدروس (Objectives/Language/Vocabulary + خطوات + Answers + transcripts) + Word list؛ في النهاية Transcripts وWORDLIST كاملة بعلامة non-testable | مُجمَّع الآن في ملف واحد. طبعة مختلفة عن الكتابين (انظر §٤) |
| **نماذج الأسئلة** | ورقتان للأول المتوسط 2023–2024 (الدور الأول) + ورقتان للثاني المتوسط 2024–2025 | صور JPG، لا Word — فالقالب يُبنى يدوياً ويُطابق بصرياً |
| **غير متوفر** | الملفات الصوتية (Audio)، نماذج Word قابلة للتحرير، نموذج الخطة اليومية الرسمي للإنكليزي، الدليل المنقح 2021 | تؤثر على نطاق بعض الميزات (انظر §١٠) |

---

## ٣. الفروق الجوهرية بين المادتين وأثرها الهندسي

| البعد | العربية (المصدر) | الإنكليزية (الهدف) | الأثر |
|---|---|---|---|
| اتجاه المحتوى | RTL بالكامل، أرقام عربية-هندية | **LTR** وأرقام لاتينية | إعادة كتابة RTL في Word (`w:bidi`, `rtlGutter`, `bidiVisual`, منطق علامات الجدولة) وPDF وأوراق الخطط |
| الواجهة | عربية | قرار مطلوب (§١٠): واجهة عربية + محتوى LTR (موصى به) أو إنكليزية كاملة | `Directionality` لكل كتلة محتوى؛ حقول نص `textDirection: ltr` |
| تقسيم الكتاب | جزآن (`CurriculumPart` 10+9 وحدات) | كتاب واحد بـ 8 وحدات؛ نصف السنة = الوحدات 1–4، نهاية السنة = 5–8 (الدليل يصرّح بذلك في Unit 4 و8) | تحويل `CurriculumPart` إلى **Term/Semester** (term1: U1–4، term2: U5–8) أو إلغاؤه من الواجهة |
| بنية الوحدة | تمهيد ← مطالعة ← قواعد ← إملاء/تعبير ← نص تقويمي | Lessons 1–8 (مهارات متداخلة) ← Round up ← Story time ← Project؛ Review units | نموذج `Lesson` جديد بمكونات: reading/dialogue، grammar box، vocabulary، listening (transcript)، speaking، writing، pronunciation، tips |
| القواعد | ملخصات + إعراب + تقويم اللسان | Grammar boxes + Grammar & functions reference + Section B | `lessons.json` يصبح «Grammar reference» لكل وحدة (قاعدة، أمثلة، جداول Affirmative/Negative/Question، أفعال شاذة) |
| المعجم | ٥٦ مصطلحاً من هوامش النصوص | WORDLIST الدليل (مئات الكلمات، ص 172–175) مع رقم `unit.lesson` وعلامة **testable / non-testable** + ترجمة عربية مقترحة | مصدر قوي لبنك Vocabulary والبحث والاختبار |
| أنماط الأسئلة | `mcq` بثلاثة اختيارات، `irab`, `difference`, `apply`, `murab_mabni`, `ishara`, `extract`, `five_verbs`, `ortho`؛ **منع True/False** | `true_false`, `choose_bracket`, `complete`, `wh_question`, `correct_verb`, `transform` (negative/question/passive/past…), `reorder`, `word_box`, `spelling_pattern`, `opposite`, `comparative`, `contraction`, `nationality`, `punctuate`, `story_question`, `writing_topic` | إعادة كتابة المدقق والبنك والمولد؛ **السماح بـ True/False** |
| ورقة الامتحان | 3 أقسام: إنشاء 30 + قواعد 35 + إملاء 15 = 80، فروع أ/ب/ج | 7 أسئلة × 10 = **70**؛ Q5 فرعان A/B (5+5)؛ تعليمات «Choose 5» و«(10M)» | نموذج `EnglishExamPaper` عام: قائمة `ExamQuestion` لكل منها `kind`, `title`, `instruction`, `chooseCount`, `degree`, `passage?`, `wordBox?`, `items[]`, `branches[]` |
| الدليل | ممسوح، نُقل يدوياً إلى Markdown؛ خطط تدريسية لكل نوع درس + طرق القواعد الثلاث | ممسوح بالإنكليزية؛ **TP procedures** لكل مهارة + خطوات كل درس + Answers + Transcripts؛ **طبعة 2014** | إعادة توجيه `teacher_guide_plan` إلى «إجراءات المهارات» بدل «طرق القواعد»، وحالة تطابق لكل درس |
| الخطة السنوية | جدول الخطة الفصلية في الدليل (118 درساً) | الدليل لا يحوي «خطة فصلية» بعدد حصص؛ يحوي **Unit Summary** بأرقام دروس (بعضها `1/2` = حصتان) | تُبنى من Unit Summaries + تعديل لطبعة 2021 (قرار مطلوب لعدد الحصص الأسبوعية) |
| PDF | مشكلة تشكيل عربي معقدة (مختبرات + Rust) | نص لاتيني — مكتبة `pdf` تكفي | **حذف** `native/`، مختبرات `pdf_*_lab.py`، `probe_*`، وثائق `arabic-pdf-*` → تبسيط كبير |
| البحث | تطبيع الحركات والهمزات | case-insensitive، توحيد الفواصل العليا (`'` `’`)، الجمع البسيط، والبحث بالعربية في ترجمات المعجم | تعديل `search_engine` و`text utils` |

---

## ٤. الاكتشافات الحرجة التي تغيّر خطة البناء

### ٤٫١ عدم تطابق طبعة الدليل
- الدليل: «First edition, copyright 2014». كتاب النشاط: «First edition 2014 / **Revised edition 2021**». كتاب الطالب 2021 (100 صفحة مقابل ~64 في 2014).
- الدليل يرقّم 10 دروس لكل وحدة (Round up = 9، القصة = 10) بأرقام صفحات قديمة (مثلاً Unit 2 تبدأ SB14، وفي 2021 تبدأ ص16).
- جدول المقارنة الكامل في `SOURCE_MAP.md §٤`. الخلاصة: **تغطية عالية** U4, U6, U8؛ **متوسطة–عالية** U2, U7؛ **متوسطة** U1؛ **منخفضة** U3, U5.
- **القرار المقترح:** لكل درس حقل `guideMatch: exact | adapted | new` و`guideRef` (صفحات الدليل)، وتُعرض للمدرس «ملاحظة تدقيق» كما في المشروع العربي.
  للدروس الجديدة تُبنى الخطة اليومية من **إجراءات Section D** العامة (TP L1/S1/V1/R1…) + أهداف Book map + محتوى الكتاب، مع وسم صريح «مُعدّ وفق إجراءات الدليل العامة».
  الإجابات للدروس الجديدة **لا تُنسب للدليل** بل تُعلَّم `source: "prepared"` وتحتاج مراجعة مدرس.
- **توصية:** إن توفر «Teacher's Book — Revised edition 2021» فهو يحل المشكلة جذرياً.

### ٤٫٢ نماذج الأسئلة
- صالحة للأول المتوسط: ورقة 2023–2024 الدور الأول فقط (صفحتان). ورقتا الثاني المتوسط تؤكدان أن **القالب الوزاري موحد** (7 أسئلة، اختر 5) لكن محتواهما من منهج آخر.
- لا توجد ملفات `.docx` → لا مستورد Word؛ القالب يُعرَّف في Python يدوياً ويُطابق بالصورة. يُفضّل الحصول على نماذج إضافية (نصف السنة، الدور الثاني).

### ٤٫٣ غياب الطبقة النصية
- خط المحتوى العربي كان يعتمد `pymupdf` لاستخراج النص؛ هنا كل الصفحات صور. التجربة:
  `rapidocr_onnxruntime` + `opencv-python-headless` (من PyPI، النماذج داخل الحزمة، لا حاجة لـ apt) → يعمل؛ ٨ ث/صفحة @200dpi (~٥٥ دقيقة لـ ٤٠٥ صفحات).
  المشاكل: دمج كلمات بلا مسافات عند الدقة المنخفضة، وخلط عمودي صفحات الدليل → قصّ هندسي للعمودين قبل OCR + دقة 250–300dpi + مراجعة يدوية لكل وحدة.
- **مبدأ مستمر من المشروع العربي:** OCR أداة مساعدة فقط؛ المصدر المعتمد هو **نقل نصي مُراجَع** يُحفظ في المستودع (`sources/sb/unit-N.md`، `sources/ab/…`،
  `docs/teacher-guide/unit-N.md`) وتُبنى منه JSON حتمياً، ولا يُشغَّل OCR في CI.

---

## ٥. خريطة النقل ملفاً ملفاً

الرموز: ✅ يُنقل كما هو (تغيير الاسم/العلامة فقط) · 🔧 يُكيَّف · ♻️ يُعاد كتابته · ❌ يُحذف

### ٥٫١ الجذر والمنصات
| المسار | القرار | التفاصيل |
|---|---|---|
| `pubspec.yaml` | 🔧 | `name`، `description`، الخطوط: إضافة خطوط لاتينية OFL (مقترح: **Noto Serif/Tinos** لطباعة شبيهة بـ Times New Roman، **Noto Sans/Arimo** شبيهة بـ Arial، **Lato/Open Sans** للواجهة) مع إبقاء خط عربي أو اثنين للواجهة العربية |
| `android/` | 🔧 | `applicationId/namespace` جديد (مثل `com.techtouchai.<name>`)، نقل `MainActivity.kt` لمسار الحزمة، `android:label`، الأيقونات |
| `windows/` | 🔧 | `project()` و`BINARY_NAME`، `Runner.rc` (اسم المنتج)، `app_icon.ico` |
| `.github/workflows/ci.yml` | 🔧 | إبقاء Content fidelity وAnalyze & test والقياس؛ **حذف** مختبرات PDF العربية وRust؛ إبقاء فحص LibreOffice لعرض Word (مفيد) |
| `.github/workflows/release.yml` | 🔧 | أسماء الحزم والإصدار |
| `README.md`, `docs/ARCHITECTURE.md`, `docs/CONTENT.md`, `docs/EXAM_LAYOUT.md` | ♻️ | تُكتب للمادة الجديدة |
| `docs/arabic-pdf-*`, `docs/pdf-visual-evidence/`, `docs/font-and-textbook-audit.md` | ❌ | خاصة بمشكلة التشكيل العربي |
| `native/daily_plan_pdf/`, `lib/data/daily_plan_native_pdf.dart` | ❌ | غير لازمة للنص اللاتيني |
| `demo/radial-menu/` | ✅/❌ | عرض تجريبي للقائمة الدائرية — اختياري |

### ٥٫٢ `lib/core`
| الملف | القرار | التفاصيل |
|---|---|---|
| `theme/app_colors.dart`, `app_theme.dart`, `dimens.dart` | 🔧 | هوية لونية جديدة؛ `fontFamily` حسب قرار لغة الواجهة |
| `theme/daily_plan_sheet_style.dart` | 🔧 | اتجاه الورقة وخطوطها |
| `utils/arabic_text.dart` | ♻️ → `text_utils.dart` | تطبيع إنكليزي للبحث، محلل `_underline_` يبقى، `toArabicDigits` يبقى للواجهة العربية فقط |
| `widgets/*` | ✅ | |

### ٥٫٣ `lib/domain`
| الملف | القرار | التفاصيل |
|---|---|---|
| `models/library.dart` | ♻️ | `Unit` (id, number, title, isReview, sbPages, abPages, objectives{listening,speaking,reading,writing,mixed}, lessons[], roundUp, story, project)؛ `Lesson` (id, kind: lesson/roundUp/story/project/review, title, sb, ab, tracks[], objectives, language, vocabulary[], sections[] {kind: reading/dialogue/grammarBox/vocabulary/listening/speaking/writing/pronunciation/tip/exercise, title, body/items})؛ `GlossaryTerm` (word, pos, arabic, unit.lesson, testable)؛ `GrammarTopic`؛ إزالة `TaqwimPair`؛ `CurriculumPart` → `Term` |
| `models/exam_paper.dart` | ♻️ | `EnglishExamPaper` (header + questions[] + typography + spacing)؛ `ExamQuestion` (number, kind, title, instruction, chooseCount, degree, passage, wordBox, items, subParts A/B)؛ `ExamHeader` بحقول إنكليزية (School, Date, Final Exam of English, academic year, class "1st intermediate", role "1st role", time (نموذج الثاني المتوسط يكتب "Time : 1:30 H")، Good Luck، توقيع المدرس) |
| `models/study_plan.dart`, `annual_plan_table.dart`, `daily_plan_document.dart` | 🔧 | تسميات الأعمدة والحقول (§٧)، إزالة منطق «الجزء الأول/الثاني» |
| `models/teacher_guide_plan.dart` | ♻️ | `GuideProcedure` (TP L1…/S1…/V1…/R1…/W…) بدل `GrammarTeachingMethod`؛ `GuideLessonPlan` (objectives, language, vocabulary, steps[] {title, ref: SB/AB Ex, guidance}, answers, transcript, guideMatch) |
| `models/saved_exam.dart`, `progress.dart`, `question_print_settings.dart`, `sheet_insert.dart` | ✅/🔧 | مفاتيح تخزين بمساحة اسم جديدة (`<app>.saved_exams.v1`…) لتفادي الخلط إذا ثُبّت التطبيقان |
| `services/exam_bank_picker.dart` | ♻️ | يعمل على أنواع الأسئلة الإنكليزية؛ أنماط التطبيق: إضافة عنصر، استبدال عنصر، استبدال السؤال، استبدال القطعة/الكلمات |
| `services/exam_layout_plan.dart` | ♻️ | خطة عرض LTR: عنوان السؤال `Q1/ …` يساراً و`(10M)` عند الهامش الأيمن، العناصر مرقمة `1.`، صندوق الكلمات بين قوسين، خطوط فاصلة بين الأسئلة كما في النموذج |
| `services/search_engine.dart`, `question_print_plan.dart`, `textbook_review_plan.dart`, `study_plan_service.dart` | 🔧 | |
| `services/pdf_page_balance.dart`, `table_column_fit.dart` | ✅ | |

### ٥٫٤ `lib/data`
| الملف | القرار | التفاصيل |
|---|---|---|
| `local/content_loader.dart`, `progress_store.dart`, `saved_exam_store.dart`, `saved_exam_backup_file.dart`, `auto_backup_service.dart`, `pdf_file_exporter.dart` | ✅/🔧 | أسماء ملفات ومفاتيح |
| `local/docx/stored_zip_writer.dart`, `embedded_docx_fonts.dart` | ✅ | |
| `local/docx/exam_docx_builder.dart` | ♻️ | **حذف كل خصائص bidi**؛ علامة جدولة يمنى عند حافة السطر للدرجة؛ ترويسة 3 أعمدة LTR؛ صندوق كلمات؛ فقرة القطعة؛ خط فاصل `w:pBdr bottom` بين الأسئلة |
| `local/docx/print_document_docx.dart`, `textbook_review_docx.dart` | 🔧 | LTR |
| `local/question_pdf.dart`, `study_plan_pdf.dart`, `daily_plan_pdf.dart`, `daily_plan_shaped_pdf.dart`, `plan_sheet_composer.dart` | 🔧 | `TextDirection.ltr` للمحتوى، خطوط لاتينية، أعمدة الجداول من اليسار |

### ٥٫٥ `lib/presentation`
| الملف | القرار | التفاصيل |
|---|---|---|
| `state/app_state.dart`, `exam_autosaver.dart`, `saved_exam_library.dart`, `bootstrap.dart` | 🔧 | |
| `state/exam_composer_state.dart` (٣٠٦ نصاً عربياً) | ♻️ | منطق تحرير 7 أسئلة، توازن الدرجات (70)، «اختر N من M»، المولد الذكي (midyear: U1–4 / final: U1–8 بوزن أكبر لـ 5–8 / custom) |
| `screens/exam_composer_screen.dart` | ♻️ | محرر الأسئلة السبعة + المعاينة |
| `screens/unit_screen.dart`, `widgets/units/unit_sections.dart`, `lesson_screen.dart` | ♻️ | عرض الدروس بالمهارات + transcripts + الحلول |
| `screens/home, index, search, bookmarks, quiz, glossary, settings, onboarding, saved_exams, question_print, study_plan, daily_topic_sheet, landing_shell` | 🔧 | النصوص والأقسام |
| `widgets/bayan_emblem.dart`, `developer_info.dart` | 🔧 | الهوية الجديدة |
| `widgets/plan_*`, `daily_*`, `sheet_*`, `radial_actions`, `text_scale_controls`, `underline_rich_text`, `illustration_figure` | ✅/🔧 | اتجاه المحتوى |

### ٥٫٦ `assets/`
| المسار | القرار |
|---|---|
| `content/curriculum.json` | ♻️ 8 وحدات × دروس (انظر §٦) |
| `content/exam_bank.json` | ♻️ بنوك: `passages`, `textbookQuestions`, `grammarItems`, `vocabularyItems`, `spellingItems`, `punctuationItems`, `storyQuestions`, `writingTopics`, `officialTemplates` |
| `content/glossary.json` | ♻️ من WORDLIST الدليل |
| `content/lessons.json` | ♻️ Grammar reference |
| `content/teacher_guide_plan.json` | ♻️ |
| `content/textbook_exercise_solutions.json` | ♻️ مفتاح الإجابات (SB + AB) |
| `illustrations/*.svg` | ♻️ مخططات جديدة (جداول الأزمنة، Comparatives، Present perfect timeline، If-clauses، Frequency adverbs pie كما في SB ص8) |
| `fonts/` | 🔧 |
| `branding/` | ♻️ |

### ٥٫٧ `tools/` و`test/`
| المسار | القرار |
|---|---|
| `build_content.py`, `verify_content.py`, `teacher_guide_plan.py`, `teacher_guide_solutions.py`, `ci_report.py`, `generate_illustrations.py` | ♻️ بنفس الفلسفة (حتمي + `--check`) |
| `curriculum_data.py` | ♻️ يُقسَّم: `english_curriculum/unit_1.py …` بدل ملف واحد ٥٠٠٠ سطر |
| `pdf_extractor.py`, `official_exam_importer.py`, `guide_grammar_rules.py`, `guide_lesson_walkthrough.py`, `guide_teaching_plans.py` | ♻️/❌ (لا Word ولا نص PDF) |
| **جديد** `ocr_sources.py` | تحويل صفحات PDF إلى نص مساعد (rapidocr، تقسيم أعمدة الدليل) — تشغيل يدوي لا في CI |
| `pdf_*_lab.py`, `probe_*.py`, `inspect_*`, `analyze_*`, `evaluate_pdf_engine.py`, `pdf_reader_audit.py` | ❌ (خاصة بالعربية) |
| `test/*.dart` (38) | 🔧 معظمها يتكيف (تخطيط، حفظ، تصدير، خطط)؛ ♻️ اختبارات الامتحان والمحتوى |

---

## ٦. نموذج المحتوى المقترح (`curriculum.json` الإصدار 1)

```json
{
  "schemaVersion": 1,
  "title": "…",
  "subtitle": "English for Iraq — 1st Intermediate",
  "edition": {"studentBook": "Revised 2021", "activityBook": "Revised 2021", "teacherGuide": "First edition 2014"},
  "terms": [{"id": "term1", "units": ["u1","u2","u3","u4"]}, {"id": "term2", "units": ["u5","u6","u7","u8"]}],
  "units": [{
    "id": "u1", "number": 1, "title": "My spare time", "isReview": false,
    "sbPages": "4–15", "abPages": "4–21",
    "lexicalAreas": ["The holidays", "Spare-time activities and hobbies", "Routine activities"],
    "grammar": ["Past and present simple tense", "Past continuous tense", "…"],
    "pronunciation": ["Syllable stress", "Sounds /s/ /ʃ/", "Reading aloud"],
    "objectives": {"listening": "…", "speaking": "…", "reading": "…", "writing": "…", "mixed": "…"},
    "lessons": [{
      "id": "u1-l1", "kind": "lesson", "number": 1, "title": "The holidays",
      "sb": "4", "ab": "4–5", "tracks": [1, 2],
      "guide": {"match": "exact", "pages": "28–29", "objectives": ["Read and match to complete conversations", "…"],
                "language": "Past simple tense; questions and short answers", "vocabulary": ["by (the river)", "village"]},
      "sections": [
        {"kind": "dialogue", "ref": "SB A", "title": "Read and choose.", "lines": [{"speaker": "Ahmed", "text": "Did you go away in the holidays?"}]},
        {"kind": "exercise", "ref": "AB Ex 1", "prompt": "…", "items": ["…"]},
        {"kind": "grammarBox", "title": "…", "body": "…"}
      ]
    }],
    "roundUp": {"sb": "12", "ab": "20", "canDo": ["Talk about holidays", "…"]},
    "story": {"title": "My new friend, the swift", "sb": "13", "ab": "21", "characters": ["…"], "text": "…"},
    "project": {"number": 1, "title": "Me and my holidays", "sb": "14–15"},
    "questions": [{"id": "u1-q1", "style": "true_false", "prompt": "…", "answer": true}]
  }]
}
```

مبادئ مستمرة من المشروع العربي: معرفات ثابتة، نص الكتاب حرفي مع المرجع (SB/AB + رقم التمرين)، لا محتوى خارج الكتب إلا بوسم صريح،
وتدقيق آلي يمنع: وحدة ناقصة، درس بلا صفحة، تمرين بلا مرجع، سؤال بنمط غير معتمد، قصة بلا أسئلة، درجات ورقة ≠ 70.

---

## ٧. الامتحان الرسمي — المواصفات الجديدة

**القالب الرسمي (من نموذج 2023–2024):**

```
School :                 Final Exam of English            1st intermediate
Date :                       (2023-2024)                  1st role
──────────────────────────────────────────────────────────────────────
Unseen passage
Q1/ Read the following passage and answer (5) of the questions below:   (10M)
<passage>
(Choose 5)   1. …  2. … (True / False)  3. … (25 - 20)  …  6.
──────────────────────────────────────────────────────────────────────
Q2/ Answer the following questions : (Choose 5)                         (10M)
Q3/ Grammar: Do as required: (Choose 10)                                (10M)
Q4/ Vocabulary — Complete the following sentences with the suitable words: (sun – huge – …)  (10M)
Q5/ A/ Spelling and punctuation. (5M)    B/ Re-write … using Capital letters and punctuation marks: (5M)
Q6/ Story time: (Choose 5)                                              (10M)
Q7/ Writing: Write (one) of the paragraph: 1. …  2. …                   (10M)
                              Good Luck
                    مدرس/ة المادة …
```

- **قوالب مقترحة:** نهاية السنة الدور الأول (مطابق للنموذج)، الدور الثاني، نصف السنة (U1–4)، اختبار شهري قصير (اختياري) — تُعتمد الأخيرة بعد موافقتك.
- **المولد الذكي:** Q1 قطعة غير مقررة من بنك قطع مكتوبة بمستوى المنهج + 6 أسئلة متنوعة الأنماط؛ Q2 من نصوص دروس الوحدات المشمولة؛ Q3 11 بنداً موزعاً على قواعد الوحدات؛
  Q4 5 كلمات testable + جمل؛ Q5 5 أنماط إملائية + جملة ترقيم؛ Q6 6 أسئلة من قصص Story time المشمولة؛ Q7 موضوعان (فقرة/رسالة) من Writing في الكتاب.
- **قاعدة «اختر N من M»** في النموذج: `chooseCount` و`items.length`، والدرجة لكل بند = degree / chooseCount (تُعرض في الإجابة النموذجية).
- **Word:** LTR، A4، هوامش 720 dxa، Times New Roman/Arial (اسم الخط في Word مع تضمين بديل OFL كما في المشروع الحالي)، درجة السؤال بعلامة جدولة يمنى على سطر العنوان،
  خط أفقي بين الأسئلة، تسطير الكلمات المطلوبة (المحلل `_…_` يبقى)، وأقواس الاختيارات **غامقة** كما في النموذج.

---

## ٨. الخطط الدراسية

### ٨٫١ الخطة السنوية
- لا يوجد في الدليل جدول «خطة فصلية» بالأسابيع، بل **Unit Summary** (Lesson | Materials | Topic area | Activities | Language) بترقيم حصص (`1/2` = حصتان).
- المقترح: الأعمدة **Unit | Lesson | Topic | SB/AB pages | Periods | Week (فارغ للمدرس)**، الفصل الأول U1–U4، الثاني U5–U8.
- عدد الحصص: يؤخذ من الدليل للدروس المطابقة، وللدروس الجديدة حصة واحدة افتراضياً — **أو** يُعتمد عدد حصص أسبوعي تحدده أنت (§١٠).

### ٨٫٢ الخطة اليومية (ورقة لكل حصة)
حقول مقترحة بالإنكليزية (شائعة لدى مدرسي الإنكليزي في العراق) مع إمكانية عرض عناوين عربية:
`Day/Date · Class (1st Intermediate) · Unit · Lesson/Title · SB/AB pages · Objectives (behavioural) · Language · Vocabulary · Aids (board, flashcards, audio) ·
Procedure: Warm-up → Presentation → Practice → Production (أو خطوات الدليل حرفياً) · Assessment · Homework · Notes`.
- «Procedure» يُملأ من خطوات الدليل للدرس (المطابق) أو من إجراءات Section D حسب نوع النشاط (Listening TP L1، Reading TP R1، Vocabulary TP V1، Speaking TP S1، Writing).
- **طريقة التدريس** (بديل اختيار طريقة القواعد): Guide steps (الافتراضي) / PPP / Skills-based — قرار مطلوب.

---

## ٩. خطة التنفيذ المرحلية

| المرحلة | العمل | المخرجات | معيار القبول |
|---|---|---|---|
| **0 — التهيئة** ✅ (هذه الجلسة) | دراسة المشروعين، تجميع الدليل، خريطة المصادر، هذا التحليل | `sources/teacher_guide.pdf`، `docs/SOURCE_MAP.md`، `docs/PORTING_ANALYSIS.md` | موافقتك على القرارات في §١٠ |
| **1 — الهيكل** | نسخ شيفرة Arabic-1s إلى E-1s، إعادة التسمية والهوية والحزم، حذف الأجزاء العربية الخاصة (§٥)، إعداد CI | تطبيق يُبنى ويعمل بمحتوى تجريبي لوحدة واحدة | `flutter analyze` و`flutter test` خضراء، CI يعمل |
| **2 — نقل المصادر نصياً** | OCR مساعد + مراجعة: SB (8 وحدات + transcripts + grammar reference)، AB، الدليل (Section A–D + الوحدات + wordlist) | `sources/sb/*.md`، `sources/ab/*.md`، `docs/teacher-guide/*.md` | مراجعة كل وحدة مقابل الصفحة؛ صفر كلمات ملتصقة في فحص آلي |
| **3 — المحتوى** | `build_content.py` جديد → curriculum/glossary/grammar/solutions/guide plan؛ `verify_content.py` | ملفات JSON حتمية | `--check` نظيف، تدقيق شامل |
| **4 — الامتحان** | النماذج والبنوك والمولد ومحرر الأسئلة السبعة وWord/PDF LTR | تصدير مطابق للنموذج | اختبارات OOXML + مقارنة بصرية (LibreOffice) مع الصورة |
| **5 — الخطط** | السنوية واليومية والطباعة | 8 وحدات × حصص | العدد يطابق الجدول المعتمد |
| **6 — الواجهة والبحث والاختبار التفاعلي والمعجم** | تكييف الشاشات واتجاه المحتوى | | اختبارات تخطيط الهاتف وسطح المكتب |
| **7 — الإصدار** | APK + Windows | GitHub Release | تثبيت فعلي |

---

## ١٠. قرارات مطلوبة منك قبل المرحلة 1

1. **اسم التطبيق ومعرّف الحزمة** (مثال: «Bayan English» / `com.techtouchai.bayan_english`).
2. **لغة الواجهة:** عربية مع محتوى إنكليزي LTR (موصى به لمدرسي العراق) أم إنكليزية بالكامل أم ثنائية قابلة للتبديل؟
3. **التعامل مع طبعة الدليل 2014:** هل يتوفر دليل 2021؟ وإن لم يتوفر: هل توافق على وسم الدروس الجديدة «مُعدّ وفق إجراءات الدليل العامة» وإجاباتها «مُعدّة — تحتاج مراجعة»؟
4. **درجة الامتحان:** 70 كما في النموذج (7 × 10)؟ وما قوالب نصف السنة والدور الثاني المعتمدة لديكم؟ أي نماذج إضافية للأول المتوسط (Word إن أمكن) ستحسن المطابقة.
5. **لغة الخطة اليومية وحقولها**، وعدد الحصص الأسبوعية لمادة الإنكليزي للأول المتوسط (لحساب الخطة السنوية).
6. **ترجمة المعجم للعربية:** هل تُضاف ترجمة عربية لكلمات WORDLIST (مُعدّة وتحتاج مراجعة) أم يبقى إنكليزياً فقط؟
7. **ملفات الثاني المتوسط** (`sources/exams/reference_2nd_int_2nd_role_page{1,2}.jpg`): إبقاؤها مرجعاً للبنية أم حذفها من المستودع؟ وكذلك أجزاء `.zip.00x` بعد التجميع.

---

## ١١. ما تم التحقق منه في هذه الجلسة
- استنساخ وقراءة Arabic-1s كاملاً: README، `docs/ARCHITECTURE.md`، `CONTENT.md`، `EXAM_LAYOUT.md`، النماذج والخدمات، بنية كل ملف JSON، CI والإصدار، العدّ الكمي للشيفرة والاختبارات والنصوص العربية المضمنة (١٣٣٣ نصاً في ٢٥+ ملفاً).
- تجميع الدليل (`cat` للأجزاء الثلاثة → zip → فحص CRC `OK` → PDF ١٧٧ صفحة تُعرض كلها).
- OCR لرؤوس كل صفحات الكتب الثلاثة (405 صفحة) وجداول Unit Summary في الدليل للوحدات الثماني، ومراجعة بصرية لعينات من كل كتاب.
- قراءة صور الامتحانات الأربع وتحديد صفّ كل منها.
- **لم يُنفَّذ بعد:** OCR كامل للنصوص، أي شيفرة Flutter في E-1s (بانتظار قراراتك في §١٠).
