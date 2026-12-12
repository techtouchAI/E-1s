import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

const String latestReleaseApi = 'https://api.github.com/repos/techtouchAI/E-1s/releases/latest';
const int _maxUpdateBytes = 300 * 1024 * 1024;
const String _updateChannelName = 'com.techtouchai.firstint/app_updates';

const MethodChannel _updateChannel = MethodChannel(_updateChannelName);

enum UpdateCheckStatus { updateAvailable, upToDate, noReleasePublished, failed }

enum UpdatePlatform {
  android,
  windows,
  other;

  static UpdatePlatform get current {
    if (Platform.isAndroid) return UpdatePlatform.android;
    if (Platform.isWindows) return UpdatePlatform.windows;
    return UpdatePlatform.other;
  }
}

enum UpdateInstallStatus {
  installerOpened,
  permissionRequired,
  restartScheduled,
  requiresWritableLocation,
  unsupported,
  failed,
}

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.version,
    required this.releaseName,
    required this.releaseNotes,
    required this.downloadUri,
    required this.sizeBytes,
    required this.sha256,
  });

  final String version;
  final String releaseName;
  final String releaseNotes;
  final Uri downloadUri;
  final int sizeBytes;
  final String sha256;
}

class UpdateDownloadProgress {
  const UpdateDownloadProgress({required this.receivedBytes, required this.totalBytes});

  final int receivedBytes;
  final int totalBytes;

  double get fraction => totalBytes == 0 ? 0 : receivedBytes / totalBytes;
}

class UpdateCheckResult {
  const UpdateCheckResult._(this.status, {this.update});

  const UpdateCheckResult.updateAvailable(AppUpdateInfo update)
      : this._(UpdateCheckStatus.updateAvailable, update: update);

  const UpdateCheckResult.upToDate() : this._(UpdateCheckStatus.upToDate);

  const UpdateCheckResult.noReleasePublished()
      : this._(UpdateCheckStatus.noReleasePublished);

  const UpdateCheckResult.failed() : this._(UpdateCheckStatus.failed);

  final UpdateCheckStatus status;
  final AppUpdateInfo? update;
}

/// Checks published release metadata and downloads verified update files inside
/// the application. The GitHub API/release URLs are used only for HTTPS data
/// transfer; this service never launches a browser or opens a release web page.
class AppUpdateService {
  AppUpdateService({
    http.Client? client,
    Future<String> Function()? installedVersion,
    Uri? releaseEndpoint,
    UpdatePlatform? platform,
    Directory? updateDirectory,
  })  : _client = client ?? http.Client(),
        _installedVersion = installedVersion ?? _readInstalledVersion,
        _releaseEndpoint = releaseEndpoint ?? Uri.parse(latestReleaseApi),
        _platform = platform ?? UpdatePlatform.current,
        _updateDirectory = updateDirectory;

  static final AppUpdateService instance = AppUpdateService();

  final http.Client _client;
  final Future<String> Function() _installedVersion;
  final Uri _releaseEndpoint;
  final UpdatePlatform _platform;
  final Directory? _updateDirectory;

  UpdatePlatform get platform => _platform;

  Future<UpdateCheckResult> checkForUpdate() async {
    try {
      final response = await _client
          .get(
            _releaseEndpoint,
            headers: const <String, String>{
              'Accept': 'application/vnd.github+json',
              'User-Agent': '1st-Int-Update-Checker',
              'X-GitHub-Api-Version': '2022-11-28',
            },
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == HttpStatus.notFound) {
        return const UpdateCheckResult.noReleasePublished();
      }
      if (response.statusCode != HttpStatus.ok) {
        return const UpdateCheckResult.failed();
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map) return const UpdateCheckResult.failed();
      final release = _parseRelease(Map<String, dynamic>.from(decoded));
      if (release == null) return const UpdateCheckResult.failed();

      final currentVersion = await _installedVersion();
      final current = _SemanticVersion.parse(currentVersion);
      final latest = _SemanticVersion.parse(release.version);
      if (current == null || latest == null) return const UpdateCheckResult.failed();
      if (latest.compareTo(current) <= 0) return const UpdateCheckResult.upToDate();
      return UpdateCheckResult.updateAvailable(release);
    } on Object {
      // Updates are optional: offline devices, API rate limits, or malformed
      // responses must never interrupt normal app startup.
      return const UpdateCheckResult.failed();
    }
  }

  Future<File> downloadUpdate(
    AppUpdateInfo update, {
    void Function(UpdateDownloadProgress progress)? onProgress,
  }) async {
    if (_platform == UpdatePlatform.other) {
      throw UnsupportedError('Updates are supported only on Android and Windows.');
    }
    if (update.sizeBytes <= 0 || update.sizeBytes > _maxUpdateBytes) {
      throw const HttpException('The update package size is invalid.');
    }

    final request = http.Request('GET', update.downloadUri)
      ..headers.addAll(const <String, String>{
        'Accept': 'application/octet-stream',
        'User-Agent': '1st-Int-In-App-Updater',
      });
    final response = await _client.send(request).timeout(const Duration(seconds: 30));
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('Update download returned HTTP ${response.statusCode}.');
    }
    if (response.contentLength != null && response.contentLength != update.sizeBytes) {
      throw const HttpException('The update package size does not match the release metadata.');
    }

    final baseDirectory = _updateDirectory ?? await getTemporaryDirectory();
    final directory = Directory('${baseDirectory.path}${Platform.pathSeparator}updates');
    await directory.create(recursive: true);
    final extension = _platform == UpdatePlatform.android ? 'apk' : 'zip';
    final safeVersion = update.version.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final file = File('${directory.path}${Platform.pathSeparator}first-int-update-$safeVersion.$extension');
    final sink = file.openWrite();
    var receivedBytes = 0;
    var closed = false;
    final reportThrottle = Stopwatch()..start();
    onProgress?.call(UpdateDownloadProgress(receivedBytes: 0, totalBytes: update.sizeBytes));

    try {
      await for (final chunk in response.stream.timeout(const Duration(seconds: 60))) {
        receivedBytes += chunk.length;
        if (receivedBytes > update.sizeBytes || receivedBytes > _maxUpdateBytes) {
          throw const HttpException('The downloaded update exceeds its expected size.');
        }
        sink.add(chunk);
        if (reportThrottle.elapsedMilliseconds >= 120) {
          onProgress?.call(
            UpdateDownloadProgress(receivedBytes: receivedBytes, totalBytes: update.sizeBytes),
          );
          reportThrottle.reset();
        }
      }
      await sink.flush();
      await sink.close();
      closed = true;

      if (receivedBytes != update.sizeBytes) {
        throw const HttpException('The downloaded update is incomplete.');
      }
      final actualDigest = await sha256.bind(file.openRead()).first;
      if (actualDigest.toString().toLowerCase() != update.sha256.toLowerCase()) {
        throw const HttpException('The update package failed its SHA-256 check.');
      }
      onProgress?.call(
        UpdateDownloadProgress(receivedBytes: receivedBytes, totalBytes: update.sizeBytes),
      );
      return file;
    } on Object {
      if (!closed) {
        try {
          await sink.close();
        } on Object {
          // Preserve the original download/verification error.
        }
      }
      try {
        if (await file.exists()) await file.delete();
      } on Object {
        // A stale partial package is never offered to the installer.
      }
      rethrow;
    }
  }

  Future<UpdateInstallStatus> installUpdate(File package) async {
    if (!await package.exists()) return UpdateInstallStatus.failed;
    try {
      switch (_platform) {
        case UpdatePlatform.android:
          final result = await _updateChannel.invokeMethod<String>('installApk', package.path);
          return switch (result) {
            'installer_opened' => UpdateInstallStatus.installerOpened,
            'permission_required' => UpdateInstallStatus.permissionRequired,
            _ => UpdateInstallStatus.failed,
          };
        case UpdatePlatform.windows:
          return _scheduleWindowsInstall(package);
        case UpdatePlatform.other:
          return UpdateInstallStatus.unsupported;
      }
    } on Object {
      return UpdateInstallStatus.failed;
    }
  }

  AppUpdateInfo? _parseRelease(Map<String, dynamic> json) {
    final version = _versionFromTag(json['tag_name']);
    if (version == null) return null;

    final expectedAsset = switch (_platform) {
      UpdatePlatform.android => 'first-int-android.apk',
      UpdatePlatform.windows => 'first-int-windows-x64.zip',
      UpdatePlatform.other => null,
    };
    if (expectedAsset == null) return null;

    final assets = json['assets'];
    if (assets is! List) return null;
    Map? selectedAsset;
    for (final asset in assets) {
      if (asset is Map && asset['name'] == expectedAsset) {
        selectedAsset = asset;
        break;
      }
    }
    if (selectedAsset == null) return null;

    final downloadUri = _trustedDownloadUri(selectedAsset['browser_download_url']);
    final size = selectedAsset['size'];
    final digestValue = selectedAsset['digest'];
    if (downloadUri == null || size is! num || digestValue is! String) return null;
    final digestMatch = RegExp(r'^sha256:([a-fA-F0-9]{64})$').firstMatch(digestValue);
    if (digestMatch == null || size <= 0 || size > _maxUpdateBytes) return null;

    final name = json['name'];
    final body = json['body'];
    return AppUpdateInfo(
      version: version,
      releaseName: name is String && name.trim().isNotEmpty ? name.trim() : 'الإصدار $version',
      releaseNotes: body is String ? body.trim() : '',
      downloadUri: downloadUri,
      sizeBytes: size.toInt(),
      sha256: digestMatch[1]!,
    );
  }

  static Future<String> _readInstalledVersion() async => (await PackageInfo.fromPlatform()).version;

  static String? _versionFromTag(Object? value) {
    if (value is! String) return null;
    var version = value.trim();
    if (version.startsWith('first-int-')) version = version.substring('first-int-'.length);
    if (version.startsWith('v')) version = version.substring(1);
    return _SemanticVersion.parse(version) == null ? null : version;
  }

  static Uri? _trustedDownloadUri(Object? value) {
    if (value is! String) return null;
    final uri = Uri.tryParse(value);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host != 'github.com' ||
        uri.userInfo.isNotEmpty ||
        !uri.path.startsWith('/techtouchAI/E-1s/releases/download/')) {
      return null;
    }
    return uri;
  }

  Future<UpdateInstallStatus> _scheduleWindowsInstall(File archive) async {
    final executable = File(Platform.resolvedExecutable);
    final installDirectory = executable.parent;
    final writeProbe = File(
      '${installDirectory.path}${Platform.pathSeparator}.first-int-update-check-$pid',
    );
    try {
      await writeProbe.writeAsString('');
      await writeProbe.delete();
    } on Object {
      return UpdateInstallStatus.requiresWritableLocation;
    }

    String psLiteral(String value) => "'${value.replaceAll("'", "''")}'";
    final logFile = File('${archive.parent.path}${Platform.pathSeparator}first-int-update.log');
    final script = '''
\$ErrorActionPreference = 'Stop'
\$targetPid = $pid
\$archive = ${psLiteral(archive.path)}
\$installDirectory = ${psLiteral(installDirectory.path)}
\$executable = ${psLiteral(executable.path)}
\$logFile = ${psLiteral(logFile.path)}
try {
  while (Get-Process -Id \$targetPid -ErrorAction SilentlyContinue) { Start-Sleep -Milliseconds 400 }
  Expand-Archive -LiteralPath \$archive -DestinationPath \$installDirectory -Force
  Remove-Item -LiteralPath \$archive -Force
  Start-Process -FilePath \$executable -WorkingDirectory \$installDirectory
} catch {
  \$_ | Out-File -LiteralPath \$logFile -Encoding utf8 -Append
}
''';
    final encodedScript = base64.encode(_utf16Le(script));
    await Process.start(
      'powershell.exe',
      <String>[
        '-NoProfile',
        '-NonInteractive',
        '-WindowStyle',
        'Hidden',
        '-ExecutionPolicy',
        'Bypass',
        '-EncodedCommand',
        encodedScript,
      ],
      mode: ProcessStartMode.detached,
    );
    // The detached helper waits for this process to close before replacing the
    // portable package, then starts the updated executable again.
    exit(0);
  }

  static List<int> _utf16Le(String value) {
    final bytes = <int>[];
    for (final unit in value.codeUnits) {
      bytes
        ..add(unit & 0xff)
        ..add((unit >> 8) & 0xff);
    }
    return bytes;
  }
}

/// Small SemVer 2.0 comparator so version ordering is explicit and tested.
class _SemanticVersion implements Comparable<_SemanticVersion> {
  const _SemanticVersion(this.major, this.minor, this.patch, this.prerelease);

  static final RegExp _pattern = RegExp(
    r'^(0|[1-9][0-9]*)[.](0|[1-9][0-9]*)[.](0|[1-9][0-9]*)'
    r'(?:-([0-9A-Za-z.-]+))?(?:[+]([0-9A-Za-z.-]+))?$',
  );

  final int major;
  final int minor;
  final int patch;
  final String? prerelease;

  static _SemanticVersion? parse(String raw) {
    final match = _pattern.firstMatch(raw.trim());
    if (match == null) return null;

    bool validIdentifiers(String? value, {required bool prerelease}) {
      if (value == null) return true;
      final identifiers = value.split('.');
      return identifiers.every((identifier) =>
          identifier.isNotEmpty &&
          (!prerelease ||
              !RegExp(r'^[0-9]+$').hasMatch(identifier) ||
              identifier.length == 1 ||
              !identifier.startsWith('0')));
    }

    if (!validIdentifiers(match[4], prerelease: true) ||
        !validIdentifiers(match[5], prerelease: false)) {
      return null;
    }
    return _SemanticVersion(
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3]!),
      match[4],
    );
  }

  @override
  int compareTo(_SemanticVersion other) {
    final core = major.compareTo(other.major);
    if (core != 0) return core;
    final minorComparison = minor.compareTo(other.minor);
    if (minorComparison != 0) return minorComparison;
    final patchComparison = patch.compareTo(other.patch);
    if (patchComparison != 0) return patchComparison;

    if (prerelease == null) return other.prerelease == null ? 0 : 1;
    if (other.prerelease == null) return -1;
    final left = prerelease!.split('.');
    final right = other.prerelease!.split('.');
    for (var index = 0; index < left.length && index < right.length; index++) {
      final a = left[index];
      final b = right[index];
      final aNumeric = RegExp(r'^\d+$').hasMatch(a);
      final bNumeric = RegExp(r'^\d+$').hasMatch(b);
      final comparison = aNumeric && bNumeric
          ? int.parse(a).compareTo(int.parse(b))
          : aNumeric
              ? -1
              : bNumeric
                  ? 1
                  : a.compareTo(b);
      if (comparison != 0) return comparison;
    }
    return left.length.compareTo(right.length);
  }
}
