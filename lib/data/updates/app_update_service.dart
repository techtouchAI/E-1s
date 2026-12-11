import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

const String latestReleaseApi = 'https://api.github.com/repos/techtouchAI/E-1s/releases/latest';

enum UpdateCheckStatus { updateAvailable, upToDate, failed }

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

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.version,
    required this.releaseName,
    required this.releaseNotes,
    required this.releasePage,
    required this.downloadUri,
  });

  final String version;
  final String releaseName;
  final String releaseNotes;
  final Uri releasePage;
  final Uri downloadUri;
}

class UpdateCheckResult {
  const UpdateCheckResult._(this.status, {this.update, this.failureReason});

  const UpdateCheckResult.updateAvailable(AppUpdateInfo update)
      : this._(UpdateCheckStatus.updateAvailable, update: update);

  const UpdateCheckResult.upToDate() : this._(UpdateCheckStatus.upToDate);

  const UpdateCheckResult.failed({String? reason})
      : this._(UpdateCheckStatus.failed, failureReason: reason);

  final UpdateCheckStatus status;
  final AppUpdateInfo? update;

  /// Safe diagnostic context for tests/logging; never shown in the UI.
  final String? failureReason;
}

/// Reads the installed app version and compares it with the latest published
/// GitHub Release. No files are downloaded or installed without user action.
class AppUpdateService {
  AppUpdateService({
    http.Client? client,
    Future<String> Function()? installedVersion,
    Uri? releaseEndpoint,
    UpdatePlatform? platform,
    void Function(Object error, StackTrace stackTrace)? onError,
  })  : _client = client ?? http.Client(),
        _installedVersion = installedVersion ?? _readInstalledVersion,
        _releaseEndpoint = releaseEndpoint ?? Uri.parse(latestReleaseApi),
        _platform = platform ?? UpdatePlatform.current,
        _onError = onError;

  static final AppUpdateService instance = AppUpdateService();

  final http.Client _client;
  final Future<String> Function() _installedVersion;
  final Uri _releaseEndpoint;
  final UpdatePlatform _platform;
  final void Function(Object error, StackTrace stackTrace)? _onError;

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
      if (response.statusCode != HttpStatus.ok) {
        return UpdateCheckResult.failed(reason: 'HTTP ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map) return const UpdateCheckResult.failed(reason: 'Invalid release JSON');
      final release = _parseRelease(Map<String, dynamic>.from(decoded));
      if (release == null) return const UpdateCheckResult.failed(reason: 'Invalid release metadata');

      final currentVersion = await _installedVersion();
      final current = _SemanticVersion.parse(currentVersion);
      final latest = _SemanticVersion.parse(release.version);
      if (current == null || latest == null) {
        return const UpdateCheckResult.failed(reason: 'Unsupported semantic version');
      }
      if (latest.compareTo(current) <= 0) return const UpdateCheckResult.upToDate();
      return UpdateCheckResult.updateAvailable(release);
    } on Object catch (error, stackTrace) {
      // Updates are optional: an offline device, API rate limit, malformed
      // response, or unsupported platform must never interrupt app startup.
      _onError?.call(error, stackTrace);
      return UpdateCheckResult.failed(reason: error.runtimeType.toString());
    }
  }

  Future<bool> openUpdate(AppUpdateInfo update) async {
    try {
      return await launchUrl(update.downloadUri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }

  AppUpdateInfo? _parseRelease(Map<String, dynamic> json) {
    final tag = json['tag_name'];
    final htmlUrl = _trustedGitHubUri(json['html_url']);
    if (tag is! String || htmlUrl == null) return null;
    final version = _versionFromTag(tag);
    if (version == null) return null;

    final assets = json['assets'];
    final expectedAsset = switch (_platform) {
      UpdatePlatform.android => 'first-int-android.apk',
      UpdatePlatform.windows => 'first-int-windows-x64.zip',
      UpdatePlatform.other => null,
    };
    Uri? assetUri;
    if (expectedAsset != null && assets is List) {
      for (final asset in assets) {
        if (asset is! Map || asset['name'] != expectedAsset) continue;
        assetUri = _trustedGitHubUri(asset['browser_download_url']);
        if (assetUri != null) break;
      }
    }

    final name = json['name'];
    final body = json['body'];
    return AppUpdateInfo(
      version: version,
      releaseName: name is String && name.trim().isNotEmpty ? name.trim() : 'الإصدار $version',
      releaseNotes: body is String ? body.trim() : '',
      releasePage: htmlUrl,
      downloadUri: assetUri ?? htmlUrl,
    );
  }

  static Future<String> _readInstalledVersion() async => (await PackageInfo.fromPlatform()).version;

  static String? _versionFromTag(String tag) {
    var version = tag.trim();
    if (version.startsWith('first-int-')) version = version.substring('first-int-'.length);
    if (version.startsWith('v')) version = version.substring(1);
    return _SemanticVersion.parse(version) == null ? null : version;
  }

  static Uri? _trustedGitHubUri(Object? value) {
    if (value is! String) return null;
    final uri = Uri.tryParse(value);
    if (uri == null ||
        uri.scheme != 'https' ||
        (uri.host != 'github.com' && uri.host != 'objects.githubusercontent.com') ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri;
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
