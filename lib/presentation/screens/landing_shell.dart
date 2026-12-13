import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../state/app_state.dart';
import '../widgets/app_emblem.dart';
import 'home_screen.dart';
import 'index_screen.dart';
import 'plans_screen.dart';
import 'quiz_screen.dart';
import 'saved_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class LandingShell extends StatelessWidget {
  const LandingShell({super.key});

  static const List<(String, IconData, IconData)> destinations = <(String, IconData, IconData)>[
    ('الرئيسية', Icons.home_outlined, Icons.home),
    ('الفهرست', Icons.menu_book_outlined, Icons.menu_book),
    ('البحث', Icons.search_outlined, Icons.search),
    ('محفوظاتي', Icons.bookmarks_outlined, Icons.bookmarks),
    ('الاختبار', Icons.quiz_outlined, Icons.quiz),
    ('Plans', Icons.calendar_month_outlined, Icons.calendar_month),
  ];

  static const List<Widget> pages = <Widget>[
    HomeScreen(),
    IndexScreen(),
    SearchScreen(),
    SavedScreen(),
    QuizScreen(),
    PlansScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final useRail = MediaQuery.sizeOf(context).width >= AppLayout.railBreakpoint;
    final index = state.navIndex;
    final body = IndexedStack(index: index, children: pages);
    // Smaller label text so the bottom bar stays compact alongside the icons.
    final navLabelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      fontSize: 9,
      height: 1,
      letterSpacing: -0.25,
    );
    if (useRail) {
      return Scaffold(
        body: Row(
          children: <Widget>[
            NavigationRail(
              selectedIndex: index,
              onDestinationSelected: state.selectNav,
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Column(
                  children: <Widget>[
                    const AppEmblem(size: 42),
                    const SizedBox(height: 4),
                    Text(state.gradeShortName, style: Theme.of(context).textTheme.titleSmall),
                  ],
                ),
              ),
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: IconButton(
                      tooltip: 'الإعدادات',
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () => SettingsScreen.open(context),
                    ),
                  ),
                ),
              ),
              destinations: <NavigationRailDestination>[
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.$2),
                    selectedIcon: Icon(d.$3),
                    label: Text(d.$1, style: navLabelStyle),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          navigationBarTheme: Theme.of(context).navigationBarTheme.copyWith(
            labelTextStyle: WidgetStateProperty.all(navLabelStyle),
          ),
        ),
        child: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: state.selectNav,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: <NavigationDestination>[
            for (final d in destinations)
              NavigationDestination(
                icon: Icon(d.$2),
                selectedIcon: Icon(d.$3),
                label: d.$1,
              ),
          ],
        ),
      ),
    );
  }
}
