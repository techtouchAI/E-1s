import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/models/curriculum.dart';
import '../../domain/models/exam.dart';
import '../../domain/models/plan.dart';

class LoadedAppContent {
  const LoadedAppContent({
    required this.curriculum,
    required this.examBank,
    required this.plans,
  });

  final Curriculum curriculum;
  final ExamBank examBank;
  final PlanBook plans;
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

  Future<LoadedAppContent> loadAll() async {
    final raw = await Future.wait<String>(files.map(_bundle.loadString));
    final json = raw
        .map((text) => jsonDecode(text) as Map<String, dynamic>)
        .toList(growable: false);
    return LoadedAppContent(
      curriculum: Curriculum.fromJson(
        curriculum: json[0],
        glossary: json[1],
        grammar: json[2],
      ),
      examBank: ExamBank.fromJson(json[3]),
      plans: PlanBook.fromJson(json[4]),
    );
  }
}
