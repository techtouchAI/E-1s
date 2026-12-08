/// Vector drawing of the predefined sheet shapes on a Flutter canvas.
///
/// One painter serves the live A4 preview and the PNG rasterizer, and it
/// mirrors the identical shape routine of the PDF export, so a teacher's shape
/// looks the same on screen and in the printed file.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import '../domain/models/sheet_insert.dart';
import 'sheet_insert_image_cache.dart';

/// Ink colour of the drawn shapes (matches the body text of the sheets).
const ui.Color sheetInsertInk = ui.Color(0xff141c24);

/// Draws [insert]'s geometry inside the top-down [rect] on [canvas].
///
/// Pictures are drawn with a contain-fit; a missing file falls back to a
/// dashed placeholder box so the teacher sees where the element sits.
void drawSheetInsert(ui.Canvas canvas, ui.Rect rect, SheetInsert insert) {
  if (insert.kind == SheetInsertKind.image) {
    final photo = insertImage(insert);
    if (photo == null) {
      _placeholder(canvas, rect);
      return;
    }
    final fit = math.min(rect.width / photo.width, rect.height / photo.height);
    final width = photo.width * fit;
    final height = photo.height * fit;
    canvas.drawImageRect(
      photo,
      ui.Rect.fromLTWH(0, 0, photo.width.toDouble(), photo.height.toDouble()),
      ui.Rect.fromLTWH(
        rect.left + (rect.width - width) / 2,
        rect.top + (rect.height - height) / 2,
        width,
        height,
      ),
      ui.Paint()..filterQuality = ui.FilterQuality.medium,
    );
    return;
  }
  drawSheetShape(canvas, rect, insert.shape);
}

/// The decoded picture of [insert], or null while it is loading or missing.
ui.Image? insertImage(SheetInsert insert) => SheetInsertImageCache.lookup(insert.id);

/// Draws one of the predefined [shape]s inside the top-down [rect].
void drawSheetShape(ui.Canvas canvas, ui.Rect rect, SheetShape shape) {
  final paint = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 1.4
    ..strokeCap = ui.StrokeCap.round
    ..strokeJoin = ui.StrokeJoin.round
    ..color = sheetInsertInk;
  final left = rect.left;
  final right = rect.right;
  final top = rect.top;
  final bottom = rect.bottom;
  final cx = rect.center.dx;
  final cy = rect.center.dy;

  switch (shape) {
    case SheetShape.line:
      canvas.drawLine(ui.Offset(left, cy), ui.Offset(right, cy), paint);
    case SheetShape.rectangle:
    case SheetShape.flowProcess:
      canvas.drawRect(rect, paint);
    case SheetShape.ellipse:
      canvas.drawOval(rect, paint);
    case SheetShape.triangle:
      final path = ui.Path()
        ..moveTo(cx, top)
        ..lineTo(right, bottom)
        ..lineTo(left, bottom)
        ..close();
      canvas.drawPath(path, paint);
    case SheetShape.arrowRight:
      _arrowHead(canvas, paint,
          tip: ui.Offset(right, cy),
          from: ui.Offset(left, cy),
          axis: const ui.Offset(1, 0),
          size: math.min(rect.height * 0.45, rect.width * 0.3));
    case SheetShape.arrowLeft:
      _arrowHead(canvas, paint,
          tip: ui.Offset(left, cy),
          from: ui.Offset(right, cy),
          axis: const ui.Offset(-1, 0),
          size: math.min(rect.height * 0.45, rect.width * 0.3));
    case SheetShape.arrowUp:
      _arrowHead(canvas, paint,
          tip: ui.Offset(cx, top),
          from: ui.Offset(cx, bottom),
          axis: const ui.Offset(0, -1),
          size: math.min(rect.width * 0.45, rect.height * 0.3));
    case SheetShape.arrowDown:
      _arrowHead(canvas, paint,
          tip: ui.Offset(cx, bottom),
          from: ui.Offset(cx, top),
          axis: const ui.Offset(0, 1),
          size: math.min(rect.width * 0.45, rect.height * 0.3));
    case SheetShape.flowDecision:
      final path = ui.Path()
        ..moveTo(cx, top)
        ..lineTo(right, cy)
        ..lineTo(cx, bottom)
        ..lineTo(left, cy)
        ..close();
      canvas.drawPath(path, paint);
    case SheetShape.flowData:
      final skew = rect.width * 0.18;
      final path = ui.Path()
        ..moveTo(left + skew, top)
        ..lineTo(right, top)
        ..lineTo(right - skew, bottom)
        ..lineTo(left, bottom)
        ..close();
      canvas.drawPath(path, paint);
    case SheetShape.flowDocument:
      final path = ui.Path()
        ..moveTo(left, top)
        ..lineTo(right, top)
        ..lineTo(right, bottom - rect.height * 0.18)
        ..quadraticBezierTo(cx + rect.width * 0.25, bottom - rect.height * 0.34,
            cx, bottom - rect.height * 0.1)
        ..quadraticBezierTo(cx - rect.width * 0.25, bottom + rect.height * 0.12,
            left, bottom - rect.height * 0.18)
        ..close();
      canvas.drawPath(path, paint);
    case SheetShape.aidBook:
      canvas.drawRect(rect, paint);
      canvas.drawLine(ui.Offset(cx, top), ui.Offset(cx, bottom), paint);
      canvas.drawLine(
          ui.Offset(left + rect.width * 0.12, top + rect.height * 0.3),
          ui.Offset(cx - rect.width * 0.08, top + rect.height * 0.3),
          paint);
      canvas.drawLine(
          ui.Offset(cx + rect.width * 0.08, top + rect.height * 0.3),
          ui.Offset(right - rect.width * 0.12, top + rect.height * 0.3),
          paint);
    case SheetShape.aidBoard:
      final board = ui.Rect.fromLTRB(left, top, right, bottom - rect.height * 0.22);
      canvas.drawRect(board, paint);
      canvas.drawLine(ui.Offset(left, board.bottom), ui.Offset(right, board.bottom), paint);
      canvas.drawLine(ui.Offset(left + rect.width * 0.18, board.bottom),
          ui.Offset(left + rect.width * 0.1, bottom), paint);
      canvas.drawLine(ui.Offset(right - rect.width * 0.18, board.bottom),
          ui.Offset(right - rect.width * 0.1, bottom), paint);
    case SheetShape.aidScreen:
      final screen = ui.Rect.fromLTRB(left, top, right, bottom - rect.height * 0.3);
      canvas.drawRect(screen, paint);
      canvas.drawLine(ui.Offset(cx, screen.bottom),
          ui.Offset(cx, bottom - rect.height * 0.08), paint);
      canvas.drawLine(ui.Offset(cx - rect.width * 0.2, bottom),
          ui.Offset(cx + rect.width * 0.2, bottom), paint);
  }
}

void _placeholder(ui.Canvas canvas, ui.Rect rect) {
  final paint = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 0.8
    ..color = const ui.Color(0xff94a3b8);
  canvas.drawRect(rect, paint);
  final mid = ui.Offset(rect.center.dx, rect.center.dy);
  canvas.drawLine(ui.Offset(rect.left, mid.dy), ui.Offset(rect.right, mid.dy), paint);
  canvas.drawLine(ui.Offset(mid.dx, rect.top), ui.Offset(mid.dx, rect.bottom), paint);
}

void _arrowHead(
  ui.Canvas canvas,
  ui.Paint paint, {
  required ui.Offset tip,
  required ui.Offset from,
  required ui.Offset axis,
  required double size,
}) {
  canvas.drawLine(from, tip, paint);
  final barbA = tip - ui.Offset(axis.dx * size + axis.dy * size * 0.6,
      axis.dy * size - axis.dx * size * 0.6);
  final barbB = tip - ui.Offset(axis.dx * size - axis.dy * size * 0.6,
      axis.dy * size + axis.dx * size * 0.6);
  canvas.drawLine(tip, barbA, paint);
  canvas.drawLine(tip, barbB, paint);
}
