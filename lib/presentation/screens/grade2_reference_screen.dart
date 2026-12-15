import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

/// Reader for the complete page-by-page text transcribed from the supplied
/// second-intermediate PDFs. Pages are retained in source order.
///
/// The mode decides which documents are listed:
/// * «كل المنهج» — the four supplied references (the handout included);
/// * «المحتوى المخصص» — the three custom references (إنشاءات، Story time،
///   قطع الكتاب);
/// * «الملزمة» — the booklet only ([bookletOnly]).
class Grade2ReferenceScreen extends StatefulWidget {
  const Grade2ReferenceScreen({
    super.key,
    this.initialDocument,
    this.bookletOnly = false,
    this.includeHandout = false,
    this.initialUnit = 0,
  });

  final String? initialDocument;
  final bool bookletOnly;

  /// When [bookletOnly] is false, also list the handout next to the three
  /// custom references («كل المنهج»).
  final bool includeHandout;
  final int initialUnit;

  static Future<void> open(
    BuildContext context, {
    String? document,
    bool bookletOnly = false,
    bool includeHandout = false,
    int initialUnit = 0,
  }) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => Grade2ReferenceScreen(
          initialDocument: document,
          bookletOnly: bookletOnly,
          includeHandout: includeHandout,
          initialUnit: initialUnit,
        ),
      ));

  /// Opens the supplied booklet («الملزمة») of the 2nd grade on its own.
  static Future<void> openHandout(BuildContext context) =>
      open(context, document: 'handout', bookletOnly: true);

  /// Opens the reader for the current study mode of the 2nd grade.
  static Future<void> openForMode(BuildContext context, {bool includeHandout = false}) => open(
        context,
        bookletOnly: false,
        includeHandout: includeHandout,
      );

  @override
  State<Grade2ReferenceScreen> createState() => _Grade2ReferenceScreenState();
}

class _Grade2ReferenceScreenState extends State<Grade2ReferenceScreen> {
  late final Future<List<dynamic>> _documents = _load();
  String? _selectedId;
  int _selectedUnit = 0;

  @override
  void initState() {
    super.initState();
    _selectedUnit = widget.initialUnit;
  }

  Future<List<dynamic>> _load() async {
    final raw = await rootBundle.loadString('assets/content/grade2_references.json');
    final root = jsonDecode(raw) as Map<String, dynamic>;
    return root['documents'] as List<dynamic>;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('مراجع الثاني المتوسط كاملة')),
        body: FutureBuilder<List<dynamic>>(
          future: _documents,
          builder: (context, snapshot) {
            if (snapshot.hasError) return const Center(child: Text('تعذر تحميل المراجع.'));
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final documents = snapshot.data!.where((raw) {
              final doc = raw as Map<String, dynamic>;
              if (widget.bookletOnly) return doc['id'] == 'handout';
              return widget.includeHandout || doc['id'] != 'handout';
            }).toList(growable: false);
            final initial = widget.initialDocument;
            final selected = documents.cast<Map<String, dynamic>>().firstWhere(
              (doc) => doc['id'] == (_selectedId ?? initial),
              orElse: () => documents.first as Map<String, dynamic>,
            );
            _selectedId = selected['id'] as String;
            final sourcePages = selected['pages'] as List<dynamic>;
            var activeUnit = 0;
            final pages = <Map<String, dynamic>>[];
            for (final rawPage in sourcePages) {
              final page = rawPage as Map<String, dynamic>;
              activeUnit = _unitFromPage(page['text'] as String) ?? activeUnit;
              if (_selectedUnit == 0 || activeUnit == _selectedUnit || activeUnit == 0) {
                pages.add(<String, dynamic>{...page, 'unit': activeUnit});
              }
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Text('النص المستخرج كاملاً حسب ترتيب صفحات ملفات المصدر؛ رقم كل صفحة مطبوع موضح أدناه. ولعرض الرسوم والصور الأصلية، افتح نسخة PDF المرفقة.',
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      final source = await rootBundle.load('2ssfile/${selected['source']}');
                      await Printing.sharePdf(
                        bytes: source.buffer.asUint8List(source.offsetInBytes, source.lengthInBytes),
                        filename: selected['source'] as String,
                      );
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تعذر فتح ملف PDF الأصلي.')),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('عرض / مشاركة ملف PDF الأصلي'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedId,
                  decoration: const InputDecoration(labelText: 'المحتوى الدراسي'),
                  items: documents.map((raw) {
                    final doc = raw as Map<String, dynamic>;
                    return DropdownMenuItem<String>(
                      value: doc['id'] as String,
                      child: Text('${doc['title']} · ${doc['pageCount']} صفحة'),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() {
                    _selectedId = value;
                    _selectedUnit = 0;
                  }),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  key: ValueKey<String>('grade2-unit-filter-${_selectedId ?? ''}'),
                  initialValue: _selectedUnit,
                  decoration: const InputDecoration(labelText: 'القسم حسب الوحدة'),
                  items: <DropdownMenuItem<int>>[
                    const DropdownMenuItem<int>(value: 0, child: Text('كل الوحدات')),
                    for (var unit = 1; unit <= 8; unit++)
                      DropdownMenuItem<int>(value: unit, child: Text('الوحدة $unit')),
                  ],
                  onChanged: (value) => setState(() => _selectedUnit = value ?? 0),
                ),
                const SizedBox(height: 12),
                for (final page in pages) _ReferencePage(page: page),
              ],
            );
          },
        ),
      );
}

int? _unitFromPage(String text) {
  final english = RegExp(
    r'\bunit\s+(one|two|three|four|five|six|seven|eight|[1-8])\b',
    caseSensitive: false,
  ).firstMatch(text);
  if (english != null) {
    const words = <String, int>{
      'one': 1, 'two': 2, 'three': 3, 'four': 4,
      'five': 5, 'six': 6, 'seven': 7, 'eight': 8,
    };
    return int.tryParse(english.group(1)!) ?? words[english.group(1)!.toLowerCase()];
  }
  const arabic = <String, int>{
    'الأولى': 1, 'الاولى': 1, 'الثانية': 2, 'الثانيه': 2,
    'الثالثة': 3, 'الثالثه': 3, 'الرابعة': 4, 'الرابعه': 4,
    'الخامسة': 5, 'الخامسه': 5, 'السادسة': 6, 'السادسه': 6,
    'السابعة': 7, 'السابعه': 7, 'الثامنة': 8, 'الثامنه': 8,
  };
  final match = RegExp(r'الوحدة\s+(الأولى|الاولى|الثانية|الثانيه|الثالثة|الثالثه|الرابعة|الرابعه|الخامسة|الخامسه|السادسة|السادسه|السابعة|السابعه|الثامنة|الثامنه)')
      .firstMatch(text);
  return match == null ? null : arabic[match.group(1)];
}

class _ReferencePage extends StatelessWidget {
  const _ReferencePage({required this.page});

  final Map<String, dynamic> page;

  @override
  Widget build(BuildContext context) {
    final text = page['text'] as String;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('صفحة المصدر ${page['page']}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const Divider(),
            SelectableText(text.trim().isEmpty ? 'لا يوجد نص قابل للاستخراج في هذه الصفحة.' : text.trim()),
          ],
        ),
      ),
    );
  }
}
