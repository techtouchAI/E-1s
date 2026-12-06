import 'exam.dart';

/// An exam paper saved in «محفوظاتي».
class SavedExam {
  const SavedExam({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.paper,
    this.revision = 1,
  });

  factory SavedExam.fromJson(Map<String, dynamic> json) => SavedExam(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime(2025),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime(2025),
        paper: ExamPaper.fromJson(
          (json['paper'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
        ),
        revision: json['revision'] is num ? (json['revision'] as num).toInt().clamp(1, 1 << 30) : 1,
      );

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ExamPaper paper;

  /// Incremented on every autosave («النسخة»).
  final int revision;

  /// Title shown in lists; falls back to the exam title and units.
  String get displayTitle {
    if (title.trim().isNotEmpty) return title.trim();
    return '${paper.header.examTitle} — $unitsLabel';
  }

  String get unitsLabel {
    if (paper.units.isEmpty) return 'كل الوحدات';
    final sorted = List<int>.of(paper.units)..sort();
    return 'الوحدات: ${sorted.join('، ')}';
  }

  SavedExam copyWith({String? title, DateTime? updatedAt, ExamPaper? paper, int? revision}) =>
      SavedExam(
        id: id,
        title: title ?? this.title,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        paper: paper ?? this.paper,
        revision: revision ?? this.revision,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'revision': revision,
        'paper': paper.toJson(),
      };
}

/// `2026/12/05 • 14:30` — used for «آخر حفظ تلقائي».
String formatSavedTimestamp(DateTime moment) {
  final local = moment.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${local.year}/${two(local.month)}/${two(local.day)} • ${two(local.hour)}:${two(local.minute)}';
}
