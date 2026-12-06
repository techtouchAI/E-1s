/// Automatic on-device snapshots of the saved exam papers and the plans.
///
/// Every committed write of either store is handed to [AutoBackupService],
/// which keeps a bounded, timestamped history per kind and never lets a
/// failed backup break the write it follows. The layer is inert until the
/// teacher enables it in the settings screen.
library;

import 'dart:io';

import 'package:flutter/foundation.dart';

class AutoBackupService {
  AutoBackupService({
    required this.directory,
    this.enabled = false,
    this.maxPerKind = 10,
    DateTime Function() clock = DateTime.now,
  }) : _clock = clock;

  /// A service that never writes (tests, web).
  factory AutoBackupService.disabled() => AutoBackupService(directory: null);

  /// Folder holding the snapshots; null disables the layer.
  final Directory? directory;

  /// Toggled from the settings screen.
  bool enabled;

  /// Newest snapshots kept per kind.
  final int maxPerKind;

  final DateTime Function() _clock;

  static const String examsKind = 'exams';
  static const String plansKind = 'plans';

  bool get isActive => enabled && directory != null;

  /// Writes [json] as `<kind>_<timestamp>.json`, then prunes old snapshots.
  /// Never throws.
  Future<void> snapshot(String kind, String json) async {
    final dir = directory;
    if (!enabled || dir == null) return;
    try {
      await dir.create(recursive: true);
      final file = File('${dir.path}${Platform.pathSeparator}${kind}_${stamp(_clock())}.json');
      await file.writeAsString(json, flush: true);
      await _prune(dir, kind);
    } catch (error) {
      debugPrint('Auto-backup of $kind failed: $error');
    }
  }

  /// Snapshot files of [kind], newest first.
  Future<List<File>> list(String kind) async {
    final dir = directory;
    if (dir == null || !await dir.exists()) return const <File>[];
    final files = await dir
        .list()
        .where((e) => e is File && _name(e).startsWith('${kind}_') && _name(e).endsWith('.json'))
        .cast<File>()
        .toList();
    files.sort((a, b) => b.path.compareTo(a.path));
    return files;
  }

  static String _name(FileSystemEntity e) => e.uri.pathSegments.last;

  static String stamp(DateTime moment) {
    final local = moment.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    String three(int v) => v.toString().padLeft(3, '0');
    return '${local.year}${two(local.month)}${two(local.day)}_'
        '${two(local.hour)}${two(local.minute)}${two(local.second)}_${three(local.millisecond)}';
  }

  Future<void> _prune(Directory dir, String kind) async {
    final files = await list(kind);
    if (files.length <= maxPerKind) return;
    for (final stale in files.sublist(maxPerKind)) {
      try {
        await stale.delete();
      } catch (error) {
        debugPrint('Could not delete ${stale.path}: $error');
      }
    }
  }
}
