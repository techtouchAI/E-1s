# بنية تطبيق 1st Int

تطبيق Flutter بثلاث طبقات. لا خادم ولا حساب؛ كل البيانات على الجهاز.

```
lib/
  core/            الثيم والألوان والمسافات وعناصر عامة (AppPage، SectionHeader، EmptyState)
  domain/
    models/        النماذج النقية: المنهج، الامتحان، الخطة، التقدم، الورقة المحفوظة، مستند الطباعة
    services/      منطق بلا واجهة: مولّد الامتحان، تخطيط الورقة، الاختبار، البحث، PrintPlans
  data/
    local/         قراءة المحتوى، المخازن (shared_preferences)، التصدير إلى ملف، النسخ التلقائي
    docx/          كتابة ملفات Word يدوياً (XML داخل ZIP بلا ضغط)
    pdf/           ملفات PDF عبر حزمة pdf بخطوط مضمّنة
  presentation/
    state/         AppState (الحالة العامة) و ExamComposer (جلسة تحرير ورقة)
    screens/       الشاشات
    widgets/       عناصر الواجهة المشتركة (التصدير، المعاينة، أزرار الخط…)
```

## الحالة

- **`AppState`** (`ChangeNotifier`) تُوزَّع عبر `AppScope` (`InheritedNotifier`):
  - `AppScope.of(context)` تشترك في التغييرات؛
  - `AppScope.read(context)` تقرأ فقط، وتصلح في `initState` وفي الاستدعاءات.
- **`StudyProgress`** يحفظ في `first_int.progress.v1`:
  - التقدم والمفضلة (الدروس والوحدات والكلمات)؛
  - الفصل الحالي (`activeTerm`)؛
  - الثيم والخط وحجم النص؛
  - بيانات المدرس والمدرسة؛
  - مفتاح النسخ التلقائي.
  
  كل الحقول الجديدة اختيارية ولها قيم افتراضية، فتُقرأ البيانات القديمة بلا ترحيل.
- **الأوراق المحفوظة** (`SavedExam`) في `first_int.saved_exams.v1`، ولكل ورقة `revision` يرتفع مع كل حفظ.
- **الخطط** (`StudyPlanState`) في `first_int.study_plans.v1`: ترويسة الخطة، والخطط اليومية المعدّلة، و`PlanSheetSettings`.

## الفصل الدراسي

- الوحدات 1–4 للفصل الأول، و5–8 للفصل الثاني (`Unit.term`).
- `AppState.termUnits` و`termUnitNumbers` تعطيان وحدات الفصل الحالي.
- تستعملها الرئيسية والاختبار والبحث («الفصل الحالي فقط») و«ملخص للطالب» قيمةً افتراضية.

## مولّد الامتحان

1. يُبنى `ExamComposer` من قالب (`fromTemplate`) أو من ورقة محفوظة (`fromSaved`).
2. كل تعديل يمرّ على `_commit`. يحفظ الحالة السابقة للتراجع (حتى 40 خطوة)، ويجدول `flush` بعد 700 ms.
3. `flush` يكتب الورقة في «أسئلتي المحفوظة» من أول تعديل. يُنشأ المعرّف عند أول حفظ، ثم يرتفع `revision` مع كل حفظ. يُستدعى أيضاً عند إغلاق الشاشة.
4. المعاينة (`ExamPaperPreview`) وWord (`ExamDocxBuilder`) وPDF (`ExamPdf`) تقرأ التخطيط نفسه من `ExamLayout`، فلا تختلف الأرقام بينها.

## الطباعة العامة

- `PrintDocument` = عنوان + أقسام + بنود (سؤال وجوابه، فقرة، ملاحظة عربية، جدول).
- `PrintPlans` يبني منه:
  - `studentQuestions`: أسئلة وأجوبة بترتيب الورقة الوزارية؛
  - `grammarSummary`: ملخص القواعد؛
  - `unitSolutions`: حلول الكتاب من دليل المدرس.
- يُصدَّر عبر `PrintDocumentDocx` و`PrintDocumentPdf`، وتعرضه `PrintDocumentPreviewScreen` للطباعة. الخيارات في `PrintOptions`: الأجوبة، والتباعد، والخطوط، والهوامش.

## النسخ الاحتياطي

- **يدوي:** `exportBackup()` يكتب JSON (`app: "1st Int"`، `version: 1`) فيه الأوراق والخطط.
- **استعادة:** `parseBackup` ثم `applyBackup(replace:)`:
  - الدمج يضيف الجديد، ويحدّث الأقدم فقط، ويعدّ ما لم يتغير؛
  - الاستبدال يضع محتوى النسخة مكان الحالي.
- **تلقائي:** `AutoBackupService`. بعد كل كتابة للأوراق أو الخطط، إن فعّله المدرس، يكتب النسخة نفسها في `Documents/1st Int backups/<kind>_<وقت>.json` ويبقي آخر 10 من كل نوع. لا يرمي استثناءً أبداً حتى لا يعطّل الحفظ الأصلي.

## التصدير إلى ملف

`FileExporter.save` يحفظ في التنزيلات على Android عبر قناة المنصة، ويفتح نافذة حفظ على سطح المكتب، ويرجع رسالة عربية بالنتيجة.

## الاختبارات وCI

- `test/content_test.dart`: المحتوى، والقالب الوزاري، والمولّد، وتصدير Word، والمخازن.
- `test/features_test.dart`: الفصل، والمفضلة، والحفظ التلقائي، والاستعادة، والتباعد، وإعدادات ورقة الخطة، والنسخ التلقائي، ومستندات الطباعة.
- `tools/verify_content.py` و`tools/test_content.py`: فحص JSON بلغة Python.
- CI على GitHub Actions:
  1. **المحتوى:** إعادة التوليد بلا فرق، والتحقق، واختبارات Python.
  2. **التحليل:** `dart analyze --fatal-infos` ثم `flutter test`، ويرفع عينات Word.
  3. **APK Android.**
