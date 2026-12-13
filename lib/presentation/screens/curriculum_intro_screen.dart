import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/section_header.dart';
import '../../domain/models/exam.dart';
import '../state/app_state.dart';
import '../widgets/english_text.dart';
import '../widgets/text_scale_controls.dart';
import 'unit_screen.dart';

/// «مقدمة المنهج وتوزيع الدرجات»: the books, the units of each term, and the
/// question order / marks of each paper model (from the exam templates).
class CurriculumIntroScreen extends StatelessWidget {
  const CurriculumIntroScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const CurriculumIntroScreen()),
      );

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final curriculum = state.curriculum;
    final lessons = state.totalLessons;
    final reviewUnits = curriculum.units.where((unit) => unit.isReview).map((unit) => unit.number).toList();
    final booksDescription = state.activeGrade == 2
        ? 'يتكوّن المنهج من كتاب الطالب (Student\'s Book) وكتاب النشاط (Activity Book). '
            'يضم ${curriculum.units.length} وحدات و$lessons محطة، '
            'وتُعرض ملخصات الدروس وأرقام الصفحات ومادة مراجعة مرتبطة بالمنهج، لا تفريغاً كاملاً للكتابين. '
            'لا يتوفر دليل مدرّس للثاني المتوسط ضمن الملفات؛ ودليل المدرّس المتاح للمشروع خاص بالأول المتوسط، لذلك فترات الخطة السنوية تقديرية.'
        : 'يتكوّن المنهج من كتاب الطالب (Student\'s Book) وكتاب النشاط (Activity Book) '
            'ودليل المدرس (Teacher\'s Guide). يضم ${curriculum.units.length} وحدات و$lessons محطة، '
            'والوحدات ${reviewUnits.join(' و')} للمراجعة. يعرض التطبيق الدروس بترتيب الكتاب مع أرقام الصفحات، '
            'وحلول التمارين من دليل المدرس، والقواعد بشرح عربي، ومعجماً بـ ${curriculum.glossary.length} كلمة.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('مقدمة المنهج وتوزيع الدرجات'),
        actions: const <Widget>[TextScaleControls()],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: <Widget>[
          AppPage(
            maxWidth: AppLayout.readingMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SectionHeader(title: 'عن المنهج'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        EnglishText(curriculum.title.isEmpty ? 'English for Iraq' : curriculum.title,
                            style: theme.textTheme.titleLarge, textAlign: TextAlign.right),
                        if (curriculum.subtitle.isNotEmpty) Text(curriculum.subtitle),
                        if (curriculum.edition.isNotEmpty)
                          Text(curriculum.edition, style: theme.textTheme.bodySmall),
                        const SizedBox(height: AppSpacing.sm),
                        Text(booksDescription, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
                for (final term in const <int>[1, 2]) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  SectionHeader(title: 'الفصل الدراسي ${term == 1 ? 'الأول' : 'الثاني'}', subtitle: state.termRange(term)),
                  for (final unit in state.unitsOfTerm(term))
                    Card(
                      child: ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          backgroundColor: AppColors.unitAccent(unit.number, theme.brightness).withValues(alpha: 0.15),
                          child: Text('${unit.number}'),
                        ),
                        title: EnglishText(unit.displayTitle, style: theme.textTheme.titleSmall, textAlign: TextAlign.right),
                        subtitle: Text(<String>[
                          if (unit.isReview) 'مراجعة',
                          '${unit.lessons.length} محطة',
                          if (unit.grammar.isNotEmpty) 'القواعد: ${unit.grammar.take(2).join('، ')}',
                        ].join(' • ')),
                        onTap: () => UnitScreen.open(context, unit.number),
                      ),
                    ),
                ],
                for (final template in state.examBank.templates) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(title: template.label, subtitle: template.description),
                  _MarksTable(paper: template.paper),
                ],
                const SizedBox(height: AppSpacing.md),
                Text(
                  state.activeGrade == 2
                      ? 'توزيع الدرجات مستند إلى نموذج الامتحان الرسمي للثاني المتوسط، ومولّد الأسئلة يتبع ترتيب الأسئلة والدرجات الظاهرة في النموذج.'
                      : 'توزيع الدرجات مأخوذ من نموذج الامتحان الرسمي للأول المتوسط 2023–2024، ومولّد الأسئلة يلتزم بالترتيب والدرجات نفسها.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MarksTable extends StatelessWidget {
  const _MarksTable({required this.paper});

  final ExamPaper paper;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    TableRow row(List<String> cells, {bool header = false}) => TableRow(
          decoration: header ? BoxDecoration(color: theme.colorScheme.primaryContainer) : null,
          children: <Widget>[
            for (final c in cells)
              Padding(
                padding: const EdgeInsets.all(6),
                child: Text(c,
                    style: header ? theme.textTheme.titleSmall : theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center),
              ),
          ],
        );
    return Table(
      border: TableBorder.all(color: theme.colorScheme.outlineVariant),
      columnWidths: const <int, TableColumnWidth>{
        0: FixedColumnWidth(54),
        1: FlexColumnWidth(3),
        2: FlexColumnWidth(3),
        3: FixedColumnWidth(64),
      },
      children: <TableRow>[
        row(const <String>['السؤال', 'المحور', 'الأنماط', 'الدرجة'], header: true),
        for (var i = 0; i < paper.questions.length; i++)
          row(<String>[
            'Q${i + 1}',
            paper.questions[i].heading.isEmpty ? paper.questions[i].title : paper.questions[i].heading,
            paper.questions[i].parts.map((p) => p.source.label.split(' (').first).toSet().join(' + '),
            '${paper.questions[i].degree}',
          ]),
        row(<String>['', 'المجموع', '', '${paper.totalDegree}'], header: true),
      ],
    );
  }
}
