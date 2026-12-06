import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../state/app_state.dart';
import '../widgets/english_text.dart';
import 'lesson_screen.dart';
import 'unit_screen.dart';

/// «الفهرست»: every unit and lesson with book pages.
class IndexScreen extends StatelessWidget {
  const IndexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('الفهرست')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: <Widget>[
          AppPage(
            maxWidth: AppLayout.readingMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final unit in state.curriculum.units)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: ExpansionTile(
                        shape: const Border(),
                        leading: CircleAvatar(
                          backgroundColor:
                              AppColors.unitAccent(unit.number, theme.brightness).withValues(alpha: 0.15),
                          child: Text('${unit.number}',
                              style: TextStyle(color: AppColors.unitAccent(unit.number, theme.brightness))),
                        ),
                        title: EnglishText(unit.displayTitle,
                            style: theme.textTheme.titleSmall, textAlign: TextAlign.right),
                        subtitle: Text(
                          '${unit.isReview ? 'مراجعة • ' : ''}SB ${unit.sbPages} • AB ${unit.abPages}',
                          style: theme.textTheme.bodySmall,
                        ),
                        children: <Widget>[
                          ListTile(
                            dense: true,
                            leading: const Icon(Icons.info_outline),
                            title: const Text('نظرة عامة على الوحدة'),
                            onTap: () => UnitScreen.open(context, unit.number),
                          ),
                          for (final lesson in unit.lessons)
                            ListTile(
                              dense: true,
                              leading: Icon(
                                state.isCompleted(lesson.id) ? Icons.check_circle : Icons.circle_outlined,
                                size: 18,
                                color: state.isCompleted(lesson.id) ? AppColors.green : null,
                              ),
                              title: EnglishText(lesson.displayTitle,
                                  style: theme.textTheme.bodyMedium, textAlign: TextAlign.right, maxLines: 2),
                              trailing: Text(lesson.pagesLabel, style: theme.textTheme.labelSmall),
                              onTap: () => LessonScreen.open(context, lesson.id),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
