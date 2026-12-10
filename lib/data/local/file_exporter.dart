import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

enum ExportOutcomeKind { savedToFile, shared, cancelled }

class ExportOutcome {
  const ExportOutcome({required this.kind, this.filePath, this.note});

  final ExportOutcomeKind kind;
  final String? filePath;

  /// Overrides the default Arabic message (used when several files are saved
  /// at once, where a single path would be misleading).
  final String? note;

  /// Arabic message for a snack bar.
  String get message {
    final custom = note;
    if (custom != null && custom.isNotEmpty) return custom;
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

  /// Saves several related files (for example one PNG per exam page).
  ///
  /// Desktop asks for a folder once, Android writes every image to the
  /// gallery, other platforms share all files in one go.
  static Future<ExportOutcome> saveAll(
    List<Uint8List> files, {
    required List<String> baseNames,
    required ExportFormat format,
    String subject = '1st Int',
  }) async {
    assert(files.length == baseNames.length, 'each file needs a name');
    if (files.isEmpty) return const ExportOutcome(kind: ExportOutcomeKind.cancelled);
    if (files.length == 1) {
      return save(files.single, baseName: baseNames.single, format: format, subject: subject);
    }
    final names = <String>[
      for (final base in baseNames) '${safeBaseName(base)}.${format.extension}',
    ];
    if (_isDesktop) {
      final directory = await getDirectoryPath(confirmButtonText: 'حفظ هنا');
      if (directory == null) return const ExportOutcome(kind: ExportOutcomeKind.cancelled);
      for (var i = 0; i < files.length; i++) {
        final file = File('$directory${Platform.pathSeparator}${names[i]}');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(files[i], flush: true);
      }
      return ExportOutcome(
        kind: ExportOutcomeKind.savedToFile,
        filePath: directory,
        note: 'تم حفظ ${files.length} صور في: $directory',
      );
    }
    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        format.androidMethod.isNotEmpty) {
      var saved = 0;
      String? lastPath;
      for (var i = 0; i < files.length; i++) {
        try {
          final path = await mediaStoreChannel.invokeMethod<String>(
            format.androidMethod,
            <String, Object>{'bytes': files[i], 'fileName': names[i]},
          );
          if (path == null || path.isEmpty) {
            return const ExportOutcome(kind: ExportOutcomeKind.cancelled);
          }
          saved++;
          lastPath = path;
        } on MissingPluginException {
          break;
        } on PlatformException {
          break;
        }
      }
      if (saved == files.length) {
        return ExportOutcome(
          kind: ExportOutcomeKind.savedToFile,
          filePath: lastPath,
          note: 'تم حفظ ${files.length} صور في المعرض',
        );
      }
    }
    final tempDir = await getTemporaryDirectory();
    final xfiles = <XFile>[];
    for (var i = 0; i < files.length; i++) {
      final file = File('${tempDir.path}/${names[i]}');
      await file.writeAsBytes(files[i], flush: true);
      xfiles.add(XFile(file.path, mimeType: format.mime, name: names[i]));
    }
    await Share.shareXFiles(xfiles, subject: subject);
    return ExportOutcome(
      kind: ExportOutcomeKind.shared,
      note: 'تم تجهيز ${files.length} صور للمشاركة',
    );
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
