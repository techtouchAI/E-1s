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
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;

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
    testWidgets('wraps the PDF preview in left-to-right directionality', (WidgetTester tester) async {
      // A minimal, valid one-page PDF so PdfPreview does not choke on bad bytes.
      final pw.Document document = pw.Document()
        ..addPage(pw.MultiPage(build: (context) => <pw.Widget>[]));
      final Uint8List pdfBytes = await document.save();
      await pumpShell(
        tester,
        child: PlanPreviewScreen(
          title: 'Daily Plan Preview',
          builder: () async => pdfBytes,
          fileName: 'plan',
        ),
      );
      final directionality = tester.widget(
        find.descendant(
          of: find.byType(PlanPreviewScreen),
          matching: find.byType(Directionality),
        ),
      ) as Directionality;
      expect(directionality.textDirection, TextDirection.ltr);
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
