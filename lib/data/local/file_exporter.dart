import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

enum ExportOutcomeKind { savedToFile, shared, cancelled }

class ExportOutcome {
  const ExportOutcome({required this.kind, this.filePath});

  final ExportOutcomeKind kind;
  final String? filePath;

  /// Arabic message for a snack bar.
  String get message {
    switch (kind) {
      case ExportOutcomeKind.savedToFile:
        return 'تم الحفظ: ${filePath ?? ''}';
      case ExportOutcomeKind.shared:
        return 'تم تجهيز الملف للمشاركة';
      case ExportOutcomeKind.cancelled:
        return 'أُلغي الحفظ';
    }
  }
}

enum ExportFormat {
  docx('docx', 'Microsoft Word (.docx)',
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'saveDocxToDownloads'),
  pdf('pdf', 'PDF', 'application/pdf', 'savePdfToDownloads'),
  png('png', 'PNG Image (.png)', 'image/png', 'saveImageToGallery'),
  json('json', '1st Int backup (.json)', 'application/json', '');

  const ExportFormat(this.extension, this.label, this.mime, this.androidMethod);

  final String extension;
  final String label;
  final String mime;
  final String androidMethod;
}

/// Saves generated files: a Save-As dialog on desktop, the public
/// Downloads/Pictures folder (`1st Int`) on Android, the share sheet elsewhere.
abstract final class FileExporter {
  static const MethodChannel mediaStoreChannel =
      MethodChannel('com.techtouchai.firstint/media_store');

  /// ASCII-only file name accepted by the Android MediaStore channel.
  static String safeBaseName(String raw, {String fallback = 'first_int'}) {
    final cleaned = raw
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    if (cleaned.isEmpty) return fallback;
    return cleaned.length > 80 ? cleaned.substring(0, 80) : cleaned;
  }

  static bool get _isDesktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS);

  static Future<ExportOutcome> save(
    Uint8List bytes, {
    required String baseName,
    required ExportFormat format,
    String subject = '1st Int',
  }) async {
    final fileName = '${safeBaseName(baseName)}.${format.extension}';
    if (_isDesktop) {
      final location = await getSaveLocation(
        suggestedName: fileName,
        acceptedTypeGroups: <XTypeGroup>[
          XTypeGroup(label: format.label, extensions: <String>[format.extension]),
        ],
      );
      if (location == null) return const ExportOutcome(kind: ExportOutcomeKind.cancelled);
      var path = location.path;
      if (!path.toLowerCase().endsWith('.${format.extension}')) {
        path = '$path.${format.extension}';
      }
      final file = File(path);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
      return ExportOutcome(kind: ExportOutcomeKind.savedToFile, filePath: file.path);
    }
    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        format.androidMethod.isNotEmpty) {
      try {
        final path = await mediaStoreChannel.invokeMethod<String>(
          format.androidMethod,
          <String, Object>{'bytes': bytes, 'fileName': fileName},
        );
        if (path == null || path.isEmpty) {
          return const ExportOutcome(kind: ExportOutcomeKind.cancelled);
        }
        return ExportOutcome(kind: ExportOutcomeKind.savedToFile, filePath: path);
      } on MissingPluginException {
        // Fall back to the share sheet.
      } on PlatformException {
        // Fall back to the share sheet.
      }
    }
    return share(bytes, fileName: fileName, format: format, subject: subject);
  }

  static Future<ExportOutcome> share(
    Uint8List bytes, {
    required String fileName,
    required ExportFormat format,
    String subject = '1st Int',
  }) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    await Share.shareXFiles(
      <XFile>[XFile(file.path, mimeType: format.mime, name: fileName)],
      subject: subject,
    );
    return ExportOutcome(kind: ExportOutcomeKind.shared, filePath: file.path);
  }

  /// Lets the user pick a backup file; returns its text or null.
  static Future<String?> openText({List<String> extensions = const <String>['json']}) async {
    final file = await openFile(
      acceptedTypeGroups: <XTypeGroup>[
        XTypeGroup(label: 'JSON', extensions: extensions),
      ],
    );
    if (file == null) return null;
    return file.readAsString();
  }
}
