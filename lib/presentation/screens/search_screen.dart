import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/empty_state.dart';
import '../../domain/services/search_engine.dart';
import '../state/app_state.dart';
import '../widgets/app_bar_title.dart';
import '../widgets/english_text.dart';
import '../widgets/study_mode_notice.dart';
import '../widgets/text_scale_controls.dart';
import 'glossary_screen.dart';
import 'grade2_reference_screen.dart';
import 'grammar_screen.dart';
import 'lesson_screen.dart';
import 'unit_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  SearchKind? _kind;
  bool _termOnly = false;

  static const List<String> _suggestions = <String>[
    'past simple',
    'present perfect',
    'going to',
    'comparative',
    'football',
    'Iraq',
    'the weather',
    'سوق',
    'رياضة',
    'Story time',
  ];

  void _suggest(String text) => setState(() => _controller.text = text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(SearchHit hit) {
    final state = AppScope.read(context);
    switch (hit.kind) {
      case SearchKind.unit:
        UnitScreen.open(context, hit.unit);
      case SearchKind.lesson:
      case SearchKind.content:
        LessonScreen.open(context, hit.lessonId);
      case SearchKind.grammar:
        final matches = state.studyCurriculum.grammar.where((g) => g.id == hit.grammarId).toList();
        if (matches.isEmpty) return;
        GrammarScreen.openTopic(context, matches.first);
      case SearchKind.word:
        GlossaryScreen.open(context, query: hit.word);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    if (!state.hasStudyContent) {
      return Scaffold(
        appBar: AppBar(
          title: const AppBarTitle(text: 'البحث'),
          actions: const <Widget>[TextScaleControls()],
        ),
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
              icon: Icons.manage_search,
              title: 'البحث غير متاح في هذا النطاق',
              message: 'البحث يعمل على محتوى المنهج المهيكل؛ اختر «كل المنهج» أو «المحتوى المخصص» من الإعدادات.',
            ),
          ],
        ),
      );
    }
    final terms = state.termUnitNumbers;
    final all = state.searchEngine.search(_controller.text, kind: _kind);
    final hits = _termOnly ? all.where((h) => h.unit == 0 || terms.contains(h.unit)).toList() : all;
    return Scaffold(
      appBar: AppBar(
        title: const AppBarTitle(text: 'البحث'),
        actions: const <Widget>[TextScaleControls()],
      ),
      body: Column(
        children: <Widget>[
          AppPage(
            maxWidth: AppLayout.readingMaxWidth,
            child: Column(
              children: <Widget>[
                TextField(
                  controller: _controller,
                  autofocus: false,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'ابحث في الدروس والقواعد والمفردات…',
                    suffixIcon: _controller.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(_controller.clear),
                          ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      ChoiceChip(
                        label: const Text('الكل'),
                        selected: _kind == null,
                        onSelected: (_) => setState(() => _kind = null),
                      ),
                      for (final k in SearchKind.values) ...<Widget>[
                        const SizedBox(width: 6),
                        ChoiceChip(
                          label: Text(k.label),
                          selected: _kind == k,
                          onSelected: (_) => setState(() => _kind = k),
                        ),
                      ],
                    ],
                  ),
                ),
                Row(
                  children: <Widget>[
                    FilterChip(
                      avatar: const Icon(Icons.filter_alt_outlined, size: 18),
                      label: Text('${state.termTitle} فقط'),
                      selected: _termOnly,
                      onSelected: (v) => setState(() => _termOnly = v),
                    ),
                    const Spacer(),
                    if (_controller.text.trim().isNotEmpty)
                      Text('${hits.length} نتيجة', style: theme.textTheme.labelLarge),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
          Expanded(
            child: _controller.text.trim().isEmpty
                ? ListView(
                    children: <Widget>[
                      const EmptyState(
                        icon: Icons.manage_search,
                        title: 'ابحث في المنهج',
                        message: 'اكتب كلمة إنكليزية أو عربية: عنوان درس، قاعدة مثل past simple، أو مفردة.',
                      ),
                      AppPage(
                        maxWidth: AppLayout.readingMaxWidth,
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 6,
                          runSpacing: 6,
                          children: <Widget>[
                            for (final s in _suggestions)
                              ActionChip(label: Text(s), onPressed: () => _suggest(s)),
                          ],
                        ),
                      ),
                    ],
                  )
                : hits.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off,
                        title: 'لا توجد نتائج',
                        message: 'جرّب كلمة أقصر أو أزل المرشّح.',
                      )
                    : ListView.builder(
                        itemCount: hits.length,
                        itemBuilder: (context, i) {
                          final hit = hits[i];
                          return AppPage(
                            maxWidth: AppLayout.readingMaxWidth,
                            child: Card(
                              margin: const EdgeInsets.only(bottom: 6),
                              child: ListTile(
                                leading: CircleAvatar(
                                  radius: 18,
                                  child: Text(hit.kind.label.substring(0, 1)),
                                ),
                                title: EnglishText(hit.title,
                                    style: theme.textTheme.titleSmall, textAlign: TextAlign.right, maxLines: 2),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    if (hit.snippet.isNotEmpty)
                                      Text(hit.snippet, maxLines: 2, overflow: TextOverflow.ellipsis),
                                    Text('${hit.kind.label} • ${hit.badge}', style: theme.textTheme.labelSmall),
                                  ],
                                ),
                                onTap: () => _open(hit),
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
