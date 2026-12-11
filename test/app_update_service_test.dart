import 'dart:convert';

import 'package:first_int/data/updates/app_update_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  Map<String, Object?> release({
    String tag = 'first-int-v1.1.0',
    Object? htmlUrl = 'https://github.com/techtouchAI/E-1s/releases/tag/first-int-v1.1.0',
    Object? assetUrl = 'https://github.com/techtouchAI/E-1s/releases/download/v1.1.0/first-int-android.apk',
    String assetName = 'first-int-android.apk',
  }) => <String, Object?>{
        'tag_name': tag,
        'name': '1st Int $tag',
        'body': 'تحسينات وإصلاحات',
        'html_url': htmlUrl,
        'assets': <Object?>[
          <String, Object?>{'name': assetName, 'browser_download_url': assetUrl},
        ],
      };

  AppUpdateService service({
    required String installed,
    required http.Response response,
    UpdatePlatform platform = UpdatePlatform.android,
    void Function(Object error, StackTrace stackTrace)? onError,
  }) =>
      AppUpdateService(
        client: MockClient((http.Request _) async => response),
        installedVersion: () async => installed,
        releaseEndpoint: Uri.parse('https://api.github.com/test/releases/latest'),
        platform: platform,
        onError: onError,
      );

  group('GitHub release update checks', () {
    test('finds a newer release and selects the Android APK asset', () async {
      Object? checkError;
      final checker = service(
        installed: '1.0.0',
        response: http.Response(jsonEncode(release()), 200),
        onError: (Object error, StackTrace _) => checkError = error,
      );

      final result = await checker.checkForUpdate();

      expect(
        result.status,
        UpdateCheckStatus.updateAvailable,
        reason: '$checkError; ${result.failureReason}',
      );
      expect(result.update!.version, '1.1.0');
      expect(result.update!.releaseNotes, 'تحسينات وإصلاحات');
      expect(result.update!.downloadUri.path, endsWith('first-int-android.apk'));
    });

    test('selects the portable Windows package on Windows', () async {
      final checker = service(
        installed: '1.0.0',
        platform: UpdatePlatform.windows,
        response: http.Response(
          jsonEncode(release(
            assetName: 'first-int-windows-x64.zip',
            assetUrl: 'https://github.com/techtouchAI/E-1s/releases/download/v1.1.0/first-int-windows-x64.zip',
          )),
          200,
        ),
      );

      final result = await checker.checkForUpdate();

      expect(result.status, UpdateCheckStatus.updateAvailable);
      expect(result.update!.downloadUri.path, endsWith('first-int-windows-x64.zip'));
    });

    test('treats the installed release as up to date', () async {
      final checker = service(
        installed: '1.1.0',
        response: http.Response(jsonEncode(release()), 200),
      );

      expect((await checker.checkForUpdate()).status, UpdateCheckStatus.upToDate);
    });

    test('stable release sorts newer than an installed prerelease', () async {
      final checker = service(
        installed: '1.1.0-rc.2',
        response: http.Response(jsonEncode(release(tag: 'v1.1.0')), 200),
      );

      expect((await checker.checkForUpdate()).status, UpdateCheckStatus.updateAvailable);
    });

    test('does not treat a prerelease as newer than the same stable version', () async {
      final checker = service(
        installed: '1.1.0',
        response: http.Response(jsonEncode(release(tag: 'v1.1.0-rc.1')), 200),
      );

      expect((await checker.checkForUpdate()).status, UpdateCheckStatus.upToDate);
    });

    test('uses the release page if the expected asset is missing or untrusted', () async {
      final checker = service(
        installed: '1.0.0',
        response: http.Response(
          jsonEncode(release(assetUrl: 'https://attacker.example/update.apk')),
          200,
        ),
      );

      final result = await checker.checkForUpdate();

      expect(result.status, UpdateCheckStatus.updateAvailable);
      expect(result.update!.downloadUri, result.update!.releasePage);
    });

    test('fails safely for missing releases, invalid JSON, and HTTP errors', () async {
      final responses = <http.Response>[
        http.Response('not json', 200),
        http.Response('{}', 404),
      ];
      for (final response in responses) {
        final checker = service(installed: '1.0.0', response: response);
        expect((await checker.checkForUpdate()).status, UpdateCheckStatus.failed);
      }
    });

    test('rejects release links outside GitHub', () async {
      final checker = service(
        installed: '1.0.0',
        response: http.Response(
          jsonEncode(release(htmlUrl: 'https://attacker.example/release')),
          200,
        ),
      );

      expect((await checker.checkForUpdate()).status, UpdateCheckStatus.failed);
    });
  });
}
