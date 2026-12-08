import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:first_int/data/local/stores.dart';
import 'package:first_int/domain/models/curriculum.dart';
import 'package:first_int/domain/models/exam.dart';
import 'package:first_int/domain/models/plan.dart';
import 'package:first_int/presentation/screens/landing_shell.dart';
import 'package:first_int/presentation/screens/plans_screen.dart';
import 'package:first_int/presentation/state/app_state.dart';
import 'package:first_int/presentation/widgets/app_bar_title.dart';
import 'package:first_int/presentation/widgets/app_emblem.dart';
import 'package:first_int/presentation/widgets/plan_page_viewer.dart';
import 'package:first_int/presentation/widgets/plan_sheet_composer.dart';
import 'package:first_int/presentation/widgets/radial_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String name) =>
    jsonDecode(File('assets/content/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  late Curriculum curriculum;
  late ExamBank bank;
  late PlanBook plans;
  late AppState app;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    curriculum = Curriculum.fromJson(
      curriculum: _json('curriculum.json'),
      glossary: _json('glossary.json'),
      grammar: _json('grammar.json'),
    );
    bank = ExamBank.fromJson(_json('exam_bank.json'));
    plans = PlanBook.fromJson(_json('plans.json'));
    app = AppState(curriculum: curriculum, examBank: bank, plans: plans, storage: MemoryKeyValueStore());
  });

  Future<void> pumpShell(WidgetTester tester, {Widget? child}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(
          state: app,
          child: child ?? const LandingShell(),
        ),
      ),
    );
    await tester.pump();
  }

  group('plan preview direction', () {
    testWidgets('the A4 preview is left-to-right while its chrome stays Arabic', (WidgetTester tester) async {
      final LessonPlan plan = plans.daily.first;
      await pumpShell(
        tester,
        child: PlanPreviewScreen(
          title: 'معاينة الخطة',
          annual: false,
          fileName: 'plan',
          compose: () => PlanSheetComposer.daily(
            <LessonPlan>[plan],
            const PlanHeader(),
            const PlanSheetSettings(),
          ),
          inputs: Object.hash(plan, DateTime(2026)),
          builder: () async => Uint8List(0),
        ),
      );
      final Directionality directionality = tester.widget<Directionality>(
        find.descendant(
          of: find.byType(PlanPreviewScreen),
          matching: find.byType(Directionality),
        ).first,
      );
      expect(directionality.textDirection, TextDirection.ltr);
      // The zoom control is part of the sheet, not of the Arabic chrome.
      expect(find.byType(PlanZoomBar), findsOneWidget);
      expect(find.byType(PlanPageViewer), findsOneWidget);
    });

    testWidgets('the plans screen itself is Arabic (right-to-left)', (WidgetTester tester) async {
      await pumpShell(tester, child: const PlansScreen());
      final Directionality directionality = tester.widget<Directionality>(
        find.descendant(of: find.byType(PlansScreen), matching: find.byType(Directionality)).first,
      );
      expect(directionality.textDirection, TextDirection.rtl);
      expect(find.text('الخطة اليومية'), findsOneWidget);
      expect(find.text('الخطة السنوية'), findsOneWidget);
    });
  });

  group('app bar emblem', () {
    testWidgets('app bar title renders the emblem next to the screen name', (WidgetTester tester) async {
      await pumpShell(
        tester,
        child: Scaffold(
          appBar: AppBar(title: const AppBarTitle(text: 'الخطط')),
        ),
      );
      expect(find.byType(AppBarTitle), findsOneWidget);
      expect(find.byType(AppEmblem), findsOneWidget);
      expect(find.text('الخطط'), findsOneWidget);
    });
  });

  group('radial sheet actions', () {
    testWidgets('the actions stay hidden and untappable until the «+» opens', (WidgetTester tester) async {
      var zoomed = 0;
      await pumpShell(
        tester,
        child: Scaffold(
          body: const Center(child: Text('sheet')),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
          floatingActionButton: RadialActions(
            heroTag: null,
            actions: <RadialAction>[
              RadialAction(label: 'Zoom to fit', icon: Icons.fit_screen_outlined,
                  onPressed: () => zoomed++),
            ],
          ),
        ),
      );
      // The Scaffold scales its floating action button in, so let that
      // entrance animation finish before tapping anything.
      await tester.pumpAndSettle();
      final Finder sheet = find.byType(RadialActions);
      final Finder action = find.byTooltip('Zoom to fit');
      // The gate closest to the action decides whether a tap reaches it.
      IgnorePointer gate() => tester.widget<IgnorePointer>(
            find.ancestor(of: action, matching: find.byType(IgnorePointer)).first,
          );
      // Closed: the action is painted, but its node ignores pointers.
      expect(action, findsOneWidget);
      expect(gate().ignoring, isTrue);
      // Open: the «+» makes the action tappable and runs it.
      await tester.tap(find.descendant(of: sheet, matching: find.byType(FloatingActionButton)));
      await tester.pumpAndSettle();
      expect(gate().ignoring, isFalse);
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(zoomed, 1);
    });
  });

  group('bottom bar label size', () {
    testWidgets('navigation bar labels use compact single-line text', (WidgetTester tester) async {
      // Default test surface (800 px) is below the rail breakpoint, so the
      // mobile NavigationBar is shown.
      await tester.binding.setSurfaceSize(const Size(800, 600));
      await pumpShell(tester);
      // The smaller labelMedium style is applied through a wrapping Theme.
      final navTheme = (find
              .ancestor(
                of: find.byType(NavigationBar),
                matching: find.byType(Theme),
              )
              .evaluate()
              .first.widget)
          as Theme;
      final labelStyle = navTheme.data.navigationBarTheme.labelTextStyle
          ?.resolve(<WidgetState>{WidgetState.selected});
      expect(labelStyle, isNotNull);
      // labelMedium is 12 px, smaller than the default labelLarge (13.5 px).
      expect(labelStyle!.fontSize, lessThan(13.0));
    });
  });
}
