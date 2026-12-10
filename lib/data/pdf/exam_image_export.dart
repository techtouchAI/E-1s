/// Renders the exam paper to PNG images.
///
/// The images are produced by rasterizing the same PDF that «حفظ PDF» and the
/// print preview use, so the picture a teacher downloads is pixel-identical to
/// the printed paper — same fonts, spacing and pagination — only at a much
/// higher resolution than the screen.
library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:printing/printing.dart';

import '../../domain/models/exam.dart';
import 'exam_pdf.dart';

abstract final class ExamImageExport {
  /// 300 DPI is print quality: an A4 page becomes 2480×3508 pixels, which is
  /// roughly four times the linear resolution of a 1080p phone screenshot.
  static const double defaultDpi = 300;

  /// File-name stem of the image of page [index] (zero based) out of [total].
  ///
  /// A one-page paper keeps the plain name; longer papers get `_page1`,
  /// `_page2`… so the files stay in reading order.
  static String pageBaseName(String base, int index, int total) =>
      total <= 1 ? base : '${base}_page${index + 1}';

  /// One PNG per PDF page, rendered at [dpi].
  static Future<List<Uint8List>> pagePngs(Uint8List pdf, {double dpi = defaultDpi}) async {
    final images = <Uint8List>[];
    await for (final page in Printing.raster(pdf, dpi: dpi)) {
      images.add(await _pngOnWhite(page));
    }
    return images;
  }

  /// Builds the paper and returns the PNG of every page.
  static Future<List<Uint8List>> paperPngs(
    ExamPaper paper, {
    bool withAnswers = false,
    double dpi = defaultDpi,
  }) async {
    final pdf = await ExamPdf.build(paper, withAnswers: withAnswers);
    return pagePngs(pdf, dpi: dpi);
  }

  /// The rasterizer leaves the page background transparent on some platforms;
  /// drawing it on white keeps the saved picture looking like paper everywhere.
  static Future<Uint8List> _pngOnWhite(PdfRaster page) async {
    final image = await page.toImage();
    final width = image.width;
    final height = image.height;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final paint = ui.Paint()..color = const ui.Color(0xFFFFFFFF);
    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      paint,
    );
    canvas.drawImage(image, ui.Offset.zero, ui.Paint());
    final picture = recorder.endRecording();
    final flattened = await picture.toImage(width, height);
    final data = await flattened.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    flattened.dispose();
    picture.dispose();
    if (data == null) throw StateError('Unable to encode the exam page');
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}
