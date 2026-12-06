import 'exam.dart';

/// An exam paper saved in «محفوظاتي».
class SavedExam {
  const SavedExam({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.paper,
  });

  factory SavedExam.fromJson(Map<String, dynamic> json) => SavedExam(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime(2025),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime(2025),
        paper: ExamPaper.fromJson(
          (json['paper'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
        ),
      );

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ExamPaper paper;

  String get unitsLabel {
    if (paper.units.isEmpty) return 'كل الوحدات';
    final sorted = List<int>.of(paper.units)..sort();
    return 'الوحدات: ${sorted.join('، ')}';
  }

  SavedExam copyWith({String? title, DateTime? updatedAt, ExamPaper? paper}) =>
      SavedExam(
        id: id,
        title: title ?? this.title,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        paper: paper ?? this.paper,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'paper': paper.toJson(),
      };
}
