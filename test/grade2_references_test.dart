import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all supplied second-grade references are bundled page by page', () {
    final data = jsonDecode(File('assets/content/grade2_references.json').readAsStringSync())
        as Map<String, dynamic>;
    final docs = data['documents'] as List<dynamic>;
    expect(docs.map((raw) => (raw as Map<String, dynamic>)['title']), <String>[
      'إنشاءات',
      'Story time',
      'قطع الكتاب',
      'الملزمة',
    ]);
    expect(docs.map((raw) => (raw as Map<String, dynamic>)['pageCount']), <int>[10, 30, 50, 135]);
    for (final raw in docs) {
      final doc = raw as Map<String, dynamic>;
      expect(File('2ssfile/${doc['source']}').existsSync(), isTrue,
          reason: '${doc['source']} original PDF must remain bundled with the extracted transcript');
      final pages = doc['pages'] as List<dynamic>;
      expect(pages, hasLength(doc['pageCount'] as int));
      for (var index = 0; index < pages.length; index++) {
        final page = pages[index] as Map<String, dynamic>;
        expect(page['page'], index + 1);
        expect((page['text'] as String).trim(), isNotEmpty,
            reason: '${doc['title']} source page ${index + 1} must not be omitted');
      }
    }
  });
}
