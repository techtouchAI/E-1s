import 'dart:convert';

import 'package:first_int/data/updates/app_update_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response jsonResponse(Object value, {int statusCode = 200}) => http.Response(
      jsonEncode(value),
      statusCode,
      headers: const <String, String>{'content-type': 'application/json; charset=utf-8'},
    );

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
  }) =>
      AppUpdateService(
        client: MockClient((http.Request _) async => response),
        installedVersion: () async => installed,
        releaseEndpoint: Uri.parse('https://api.github.com/test/releases/latest'),
        platform: platform,
      );

  group('GitHub release update checks', () {
    test('finds a newer release and selects the Android APK asset', () async {
      final checker = service(
        installed: '1.0.0',
        response: jsonResponse(release()),
      );

      final result = await checker.checkForUpdate();

      expect(result.status, UpdateCheckStatus.updateAvailable);
      expect(result.update!.version, '1.1.0');
      expect(result.update!.releaseNotes, 'تحسينات وإصلاحات');
      expect(result.update!.downloadUri.path, endsWith('first-int-android.apk'));
    });

    test('selects the portable Windows package on Windows', () async {
      final checker = service(
        installed: '1.0.0',
        platform: UpdatePlatform.windows,
        response: jsonResponse(release(
          assetName: 'first-int-windows-x64.zip',
          assetUrl: 'https://github.com/techtouchAI/E-1s/releases/download/v1.1.0/first-int-windows-x64.zip',
        )),
      );

      final result = await checker.checkForUpdate();

      expect(result.status, UpdateCheckStatus.updateAvailable);
      expect(result.update!.downloadUri.path, endsWith('first-int-windows-x64.zip'));
    });

    test('treats the installed release as up to date', () async {
      final checker = service(
        installed: '1.1.0',
        response: jsonResponse(release()),
      );

      expect((await checker.checkForUpdate()).status, UpdateCheckStatus.upToDate);
    });

    test('stable release sorts newer than an installed prerelease', () async {
      final checker = service(
        installed: '1.1.0-rc.2',
        response: jsonResponse(release(tag: 'v1.1.0')),
      );

      expect((await checker.checkForUpdate()).status, UpdateCheckStatus.updateAvailable);
    });

    test('does not treat a prerelease as newer than the same stable version', () async {
      final checker = service(
        installed: '1.1.0',
        response: jsonResponse(release(tag: 'v1.1.0-rc.1')),
      );

      expect((await checker.checkForUpdate()).status, UpdateCheckStatus.upToDate);
    });

    test('uses the release page if the expected asset is missing or untrusted', () async {
      final checker = service(
        installed: '1.0.0',
        response: jsonResponse(release(assetUrl: 'https://attacker.example/update.apk')),
      );

      final result = await checker.checkForUpdate();

      expect(result.status, UpdateCheckStatus.updateAvailable);
      expect(result.update!.downloadUri, result.update!.releasePage);
    });

    test('reports that no release has been published for a GitHub 404', () async {
      final checker = service(
        installed: '1.0.0',
        response: http.Response('{}', 404),
      );

      expect((await checker.checkForUpdate()).status, UpdateCheckStatus.noReleasePublished);
    });

    test('fails safely for malformed JSON and other HTTP errors', () async {
      final responses = <http.Response>[
        http.Response('not json', 200),
        http.Response('{}', 503),
      ];
      for (final response in responses) {
        final checker = service(installed: '1.0.0', response: response);
        expect((await checker.checkForUpdate()).status, UpdateCheckStatus.failed);
      }
    });

    test('rejects release links outside GitHub', () async {
      final checker = service(
        installed: '1.0.0',
        response: jsonResponse(release(htmlUrl: 'https://attacker.example/release')),
      );

      expect((await checker.checkForUpdate()).status, UpdateCheckStatus.failed);
    });
  });
}
