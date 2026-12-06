import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/section_header.dart';
import '../state/app_state.dart';
import '../widgets/app_emblem.dart';
import 'exam_composer_screen.dart';
import 'glossary_screen.dart';
import 'grammar_screen.dart';
import 'lesson_screen.dart';
import 'settings_screen.dart';
import 'unit_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final curriculum = state.curriculum;
    final last = state.progress.lastLessonId.isEmpty ? null : state.findLesson(state.progress.lastLessonId);
    final done = state.progress.completedLessons.length;
    final total = state.totalLessons;
    final wide = MediaQuery.sizeOf(context).width >= 720;

    final actions = <(IconData, String, String, VoidCallback)>[
      (Icons.description_outlined, 'مولّد الأسئلة', 'ورقة بنمط الوزاري', () => ExamComposerScreen.openNew(context)),
      (Icons.translate, 'المعجم', 'المفردات بالعربي', () => GlossaryScreen.open(context)),
      (Icons.rule, 'القواعد', 'شرح بالعربي وأمثلة', () => GrammarScreen.open(context)),
      (Icons.quiz_outlined, 'اختبر نفسك', 'أسئلة تفاعلية', () => state.selectNav(4)),
      (Icons.calendar_month_outlined, 'الخطط', 'يومية وسنوية', () => state.selectNav(5)),
      (Icons.bookmarks_outlined, 'محفوظاتي', 'الأوراق والمفضلة', () => state.selectNav(3)),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('1st Int'),
        actions: <Widget>[
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => SettingsScreen.open(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: <Widget>[
          AppPage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: <Color>[AppColors.navy, Color(0xFF0E3557)],
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      const AppEmblem(size: 64),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text('اللغة الإنكليزية — الأول المتوسط',
                                style: theme.textTheme.titleLarge?.copyWith(color: Colors.white)),
                            Text(curriculum.subtitle,
                                style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70)),
                            const SizedBox(height: AppSpacing.sm),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: total == 0 ? 0 : done / total,
                                minHeight: 7,
                                color: AppColors.gold,
                                backgroundColor: Colors.white24,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('أنجزت $done من $total درساً',
                                style: theme.textTheme.labelMedium?.copyWith(color: Colors.white)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (last != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.play_circle_outline),
                      title: const Text('تابع من حيث توقفت'),
                      subtitle: Text('Unit ${last.unit.number} • ${last.lesson.displayTitle}',
                          textDirection: TextDirection.ltr, textAlign: TextAlign.right),
                      trailing: const Icon(Icons.chevron_left),
                      onTap: () => LessonScreen.open(context, last.lesson.id),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'أدوات سريعة'),
                GridView.count(
                  crossAxisCount: wide ? 3 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  childAspectRatio: wide ? 2.8 : 2.0,
                  children: <Widget>[
                    for (final a in actions)
                      Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          onTap: a.$4,
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Row(
                              children: <Widget>[
                                Icon(a.$1, color: theme.colorScheme.primary),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(a.$2, style: theme.textTheme.titleSmall, maxLines: 1),
                                      Text(a.$3, style: theme.textTheme.bodySmall, maxLines: 1,
                                          overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                for (final term in const <int>[1, 2]) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(
                    title: term == 1 ? 'الفصل الدراسي الأول' : 'الفصل الدراسي الثاني',
                    subtitle: term == 1 ? 'الوحدات 1 – 4' : 'الوحدات 5 – 8',
                  ),
                  for (final unit in curriculum.units.where((u) => u.term == term))
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: UnitCard(unit: unit),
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
