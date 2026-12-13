import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/models/curriculum.dart';
import '../../domain/models/exam.dart';
import '../../domain/models/plan.dart';

/// The full content bundle of one grade: its curriculum (units, glossary and
/// grammar), its exam bank and its teaching plans.
class GradeContent {
  const GradeContent({
    required this.curriculum,
    required this.examBank,
    required this.plans,
  });

  final Curriculum curriculum;
  final ExamBank examBank;
  final PlanBook plans;
}

class LoadedAppContent {
  const LoadedAppContent({required this.grades});

  /// Content per grade: 1 = الأول المتوسط, 2 = الثاني المتوسط.
  final Map<int, GradeContent> grades;

  /// Grade 1 (الأول المتوسط) — the original content, kept as the default.
  GradeContent get grade1 => grades[1]!;

  /// Grade 2 (الثاني المتوسط), when bundled.
  GradeContent? get grade2 => grades[2];

  Curriculum get curriculum => grade1.curriculum;
  ExamBank get examBank => grade1.examBank;
  PlanBook get plans => grade1.plans;
}

class ContentLoader {
  ContentLoader({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  static const List<String> files = <String>[
    'assets/content/curriculum.json',
    'assets/content/glossary.json',
    'assets/content/grammar.json',
    'assets/content/exam_bank.json',
    'assets/content/plans.json',
  ];

  static const List<String> grade2Files = <String>[
    'assets/content/curriculum_g2.json',
    'assets/content/glossary_g2.json',
    'assets/content/grammar_g2.json',
    'assets/content/exam_bank_g2.json',
    'assets/content/plans_g2.json',
  ];

  Future<LoadedAppContent> loadAll() async {
    final raw = await Future.wait<String>(<String>[...files, ...grade2Files].map(_bundle.loadString));
    final json = raw
        .map((text) => jsonDecode(text) as Map<String, dynamic>)
        .toList(growable: false);
    GradeContent grade(int offset) => GradeContent(
          curriculum: Curriculum.fromJson(
            curriculum: json[offset],
            glossary: json[offset + 1],
            grammar: json[offset + 2],
          ),
          examBank: ExamBank.fromJson(json[offset + 3]),
          plans: PlanBook.fromJson(json[offset + 4]),
        );
    return LoadedAppContent(grades: <int, GradeContent>{1: grade(0), 2: grade(5)});
  }
}
