import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/empty_state.dart';
import '../../domain/services/search_engine.dart';
import '../state/app_state.dart';
import '../widgets/study_mode_notice.dart';
import 'grade2_reference_screen.dart';

class GlossaryScreen extends StatefulWidget {
  const GlossaryScreen({super.key, this.unit, this.initialQuery = ''});

  final int? unit;
  final String initialQuery;

  static Future<void> open(BuildContext context, {int? unit, String query = ''}) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => GlossaryScreen(unit: unit, initialQuery: query),
      ));

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  late final TextEditingController _query = TextEditingController(text: widget.initialQuery);
  int? _unit;
  bool _onlySaved = false;

  @override
  void initState() {
    super.initState();
    _unit = widget.unit;
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    if (!state.hasStudyContent) {
      return Scaffold(
        appBar: AppBar(title: const Text('المعجم')),
        body: ListView(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          children: <Widget>[
            AppPage(
              maxWidth: AppLayout.readingMaxWidth,
              child: StudyModeNotice(
                onOpenReference: state.activeGrade == 2
                    ? () => Grade2ReferenceScreen.openHandout(context)
                    : null,
              ),
            ),
            const EmptyState(
              icon: Icons.translate,
              title: 'المعجم فارغ في هذا النطاق',
              message: 'المعجم يعرض مفردات المنهج المهيكل؛ اختر «كل المنهج» أو «المحتوى المخصص» من الإعدادات.',
            ),
          ],
        ),
      );
    }
    final q = normalizeForSearch(_query.text);
    final curriculum = state.studyCurriculum;
    final terms = curriculum.glossary.where((t) {
      if (_unit != null && t.unit != _unit) return false;
      if (_onlySaved && !state.isWordBookmarked(t.word)) return false;
      if (q.isEmpty) return true;
      return normalizeForSearch('${t.word} ${t.arabic}').contains(q);
    }).toList()
      ..sort((a, b) => a.word.toLowerCase().compareTo(b.word.toLowerCase()));

    return Scaffold(
      appBar: AppBar(title: const Text('المعجم')),
      body: Column(
        children: <Widget>[
          AppPage(
            maxWidth: AppLayout.readingMaxWidth,
            child: Column(
              children: <Widget>[
                TextField(
                  controller: _query,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'ابحث بالإنكليزي أو بالعربي…',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      FilterChip(
                        label: const Text('المحفوظة'),
                        selected: _onlySaved,
                        onSelected: (v) => setState(() => _onlySaved = v),
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: const Text('كل الوحدات'),
                        selected: _unit == null,
                        onSelected: (_) => setState(() => _unit = null),
                      ),
                      for (final u in state.studyUnits) ...<Widget>[
                        const SizedBox(width: 6),
                        ChoiceChip(
                          label: Text('Unit ${u.number}'),
                          selected: _unit == u.number,
                          onSelected: (_) => setState(() => _unit = u.number),
                        ),
                      ],
                    ],
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text('${terms.length} كلمة', style: theme.textTheme.bodySmall),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: terms.isEmpty
                ? const EmptyState(
                    icon: Icons.translate,
                    title: 'لا توجد نتائج',
                    message: 'جرّب كلمة أخرى أو غيّر الوحدة.',
                  )
                : ListView.builder(
                    itemCount: terms.length,
                    itemBuilder: (context, i) {
                      final t = terms[i];
                      final saved = state.isWordBookmarked(t.word);
                      return AppPage(
                        maxWidth: AppLayout.readingMaxWidth,
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 6),
                          child: ListTile(
                            title: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(t.arabic, style: theme.textTheme.bodyLarge),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    t.pos.isEmpty ? t.word : '${t.word} ${t.pos}',
                                    style: theme.textTheme.titleMedium?.copyWith(fontFamily: 'Arimo'),
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Text(
                              '${t.locationLabel}${t.testable ? '' : ' • لا تدخل في الامتحان'}',
                              style: theme.textTheme.bodySmall,
                            ),
                            trailing: IconButton(
                              icon: Icon(saved ? Icons.star : Icons.star_border),
                              tooltip: saved ? 'إزالة من المحفوظات' : 'حفظ الكلمة',
                              onPressed: () => state.toggleWordBookmark(t.word),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
