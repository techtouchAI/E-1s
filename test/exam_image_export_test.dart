import 'package:first_int/data/local/file_exporter.dart';
import 'package:first_int/data/pdf/exam_image_export.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExamImageExport', () {
    test('renders at print-grade resolution', () {
      expect(ExamImageExport.defaultDpi, 300);
    });

    test('a single page keeps the plain name', () {
      expect(ExamImageExport.pageBaseName('English_1st_Int_final', 0, 1),
          'English_1st_Int_final');
    });

    test('several pages are numbered in reading order', () {
      expect(ExamImageExport.pageBaseName('paper', 0, 2), 'paper_page1');
      expect(ExamImageExport.pageBaseName('paper', 1, 2), 'paper_page2');
    });
  });

  group('FileExporter file names', () {
    test('PNG export keeps ASCII-only names', () {
      expect(FileExporter.safeBaseName('ورقة الأول المتوسط'), 'first_int');
      expect(FileExporter.safeBaseName('page 1/2'), 'page_1_2');
      expect(ExportFormat.png.extension, 'png');
      expect(ExportFormat.png.androidMethod, 'saveImageToGallery');
    });
  });
}
