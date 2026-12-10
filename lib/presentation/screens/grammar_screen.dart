import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/section_header.dart';
import '../../domain/models/curriculum.dart';
import '../state/app_state.dart';
import '../widgets/english_text.dart';

class GrammarScreen extends StatelessWidget {
  const GrammarScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const GrammarScreen()));

  static Future<void> openTopic(BuildContext context, GrammarTopic topic) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => GrammarTopicScreen(topic: topic)));

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final curriculum = state.studyCurriculum;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('القواعد')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: <Widget>[
          AppPage(
            maxWidth: AppLayout.readingMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final unit in curriculum.units)
                  if (curriculum.grammarFor(unit.number).isNotEmpty) ...<Widget>[
                    SectionHeader(title: 'الوحدة ${unit.number}', subtitle: unit.title),
                    for (final topic in curriculum.grammarFor(unit.number))
                      Card(
                        margin: const EdgeInsets.only(bottom: 6),
                        child: ListTile(
                          leading: const Icon(Icons.rule),
                          title: EnglishText(topic.title,
                              style: theme.textTheme.titleSmall, textAlign: TextAlign.right),
                          subtitle: Text(topic.arabicTitle),
                          trailing: const Icon(Icons.chevron_left),
                          onTap: () => openTopic(context, topic),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GrammarTopicScreen extends StatelessWidget {
  const GrammarTopicScreen({super.key, required this.topic});

  final GrammarTopic topic;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(topic.arabicTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: <Widget>[
          AppPage(
            maxWidth: AppLayout.readingMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                EnglishText(topic.title, style: theme.textTheme.headlineMedium),
                Text('الوحدة ${topic.unit}', style: theme.textTheme.bodySmall),
                const SizedBox(height: AppSpacing.md),
                Text(topic.explanation, style: theme.textTheme.bodyLarge),
                if (topic.rules.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeader(title: 'الصيغة'),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (final r in topic.rules)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: EnglishText(r, style: theme.textTheme.bodyMedium),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (topic.table.length > 1) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStatePropertyAll<Color>(theme.colorScheme.primaryContainer),
                        columns: <DataColumn>[
                          for (final h in topic.table.first)
                            DataColumn(label: Text(h, style: const TextStyle(fontFamily: 'Arimo', fontWeight: FontWeight.w700))),
                        ],
                        rows: <DataRow>[
                          for (final row in topic.table.skip(1))
                            DataRow(cells: <DataCell>[
                              for (var c = 0; c < topic.table.first.length; c++)
                                DataCell(Text(c < row.length ? row[c] : '',
                                    style: const TextStyle(fontFamily: 'Arimo'))),
                            ]),
                        ],
                      ),
                    ),
                  ),
                ],
                if (topic.examples.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeader(title: 'أمثلة'),
                  for (final e in topic.examples)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: EnglishText('• $e', style: theme.textTheme.bodyLarge),
                    ),
                ],
                if (topic.tips.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  Card(
                    color: theme.colorScheme.tertiaryContainer.withValues(alpha: 0.5),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(children: <Widget>[
                            Icon(Icons.lightbulb_outline, color: theme.colorScheme.tertiary),
                            const SizedBox(width: 6),
                            Text('نصائح للامتحان', style: theme.textTheme.titleSmall),
                          ]),
                          const SizedBox(height: 4),
                          for (final t in topic.tips) Text('• $t', style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
