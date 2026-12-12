import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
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
    Object? assetUrl = 'https://github.com/techtouchAI/E-1s/releases/download/v1.1.0/first-int-android.apk',
    String assetName = 'first-int-android.apk',
    String digest = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
    int size = 128,
  }) => <String, Object?>{
        'tag_name': tag,
        'name': '1st Int $tag',
        'body': 'تحسينات وإصلاحات',
        'assets': <Object?>[
          <String, Object?>{
            'name': assetName,
            'browser_download_url': assetUrl,
            'digest': 'sha256:$digest',
            'size': size,
          },
        ],
      };

  AppUpdateService service({
    required String installed,
    required http.Client client,
    UpdatePlatform platform = UpdatePlatform.android,
    Directory? updateDirectory,
  }) =>
      AppUpdateService(
        client: client,
        installedVersion: () async => installed,
        releaseEndpoint: Uri.parse('https://api.github.com/test/releases/latest'),
        platform: platform,
        updateDirectory: updateDirectory,
      );

  group('in-app release updates', () {
    test('finds a newer release and selects the verified Android APK asset', () async {
      final checker = service(
        installed: '1.0.0',
        client: MockClient((http.Request _) async => jsonResponse(release())),
      );

      final result = await checker.checkForUpdate();

      expect(result.status, UpdateCheckStatus.updateAvailable);
      expect(result.update!.version, '1.1.0');
      expect(result.update!.releaseNotes, 'تحسينات وإصلاحات');
      expect(result.update!.downloadUri.path, endsWith('first-int-android.apk'));
      expect(result.update!.sha256, 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa');
      expect(result.update!.sizeBytes, 128);
    });

    test('selects the portable Windows package on Windows', () async {
      final checker = service(
        installed: '1.0.0',
        platform: UpdatePlatform.windows,
        client: MockClient((http.Request _) async => jsonResponse(release(
          assetName: 'first-int-windows-x64.zip',
          assetUrl: 'https://github.com/techtouchAI/E-1s/releases/download/v1.1.0/first-int-windows-x64.zip',
        ))),
      );

      final result = await checker.checkForUpdate();

      expect(result.status, UpdateCheckStatus.updateAvailable);
      expect(result.update!.downloadUri.path, endsWith('first-int-windows-x64.zip'));
    });

    test('downloads the package inside app storage and reports progress', () async {
      final payload = utf8.encode('synthetic signed apk payload');
      final digest = sha256.convert(payload).toString();
      final tempDirectory = await Directory.systemTemp.createTemp('first-int-update-test-');
      addTearDown(() => tempDirectory.delete(recursive: true));
      final client = MockClient((http.Request request) async {
        if (request.url.path == '/test/releases/latest') {
          return jsonResponse(release(digest: digest, size: payload.length));
        }
        return http.Response.bytes(
          payload,
          200,
          headers: <String, String>{'content-length': '${payload.length}'},
        );
      });
      final updater = service(
        installed: '1.0.0',
        client: client,
        updateDirectory: tempDirectory,
      );
      final info = (await updater.checkForUpdate()).update!;
      final progress = <UpdateDownloadProgress>[];

      final file = await updater.downloadUpdate(info, onProgress: progress.add);

      expect(file.path, contains('${Platform.pathSeparator}updates${Platform.pathSeparator}'));
      expect(await file.readAsBytes(), payload);
      expect(progress.last.receivedBytes, payload.length);
      expect(progress.last.fraction, 1);
    });

    test('rejects a downloaded package with a bad SHA-256 and removes it', () async {
      final payload = utf8.encode('tampered update');
      final tempDirectory = await Directory.systemTemp.createTemp('first-int-update-test-');
      addTearDown(() => tempDirectory.delete(recursive: true));
      final client = MockClient((http.Request request) async {
        if (request.url.path == '/test/releases/latest') {
          return jsonResponse(release(digest: 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb', size: payload.length));
        }
        return http.Response.bytes(
          payload,
          200,
          headers: <String, String>{'content-length': '${payload.length}'},
        );
      });
      final updater = service(
        installed: '1.0.0',
        client: client,
        updateDirectory: tempDirectory,
      );
      final info = (await updater.checkForUpdate()).update!;

      await expectLater(updater.downloadUpdate(info), throwsA(isA<HttpException>()));
      final updates = Directory('${tempDirectory.path}${Platform.pathSeparator}updates');
      expect(await updates.list().toList(), isEmpty);
    });

    test('treats the installed release as up to date', () async {
      final checker = service(
        installed: '1.1.0',
        client: MockClient((http.Request _) async => jsonResponse(release())),
      );

      expect((await checker.checkForUpdate()).status, UpdateCheckStatus.upToDate);
    });

    test('stable release sorts newer than an installed prerelease', () async {
      final checker = service(
        installed: '1.1.0-rc.2',
        client: MockClient((http.Request _) async => jsonResponse(release(tag: 'v1.1.0'))),
      );

      expect((await checker.checkForUpdate()).status, UpdateCheckStatus.updateAvailable);
    });

    test('does not treat a prerelease as newer than the same stable version', () async {
      final checker = service(
        installed: '1.1.0',
        client: MockClient((http.Request _) async => jsonResponse(release(tag: 'v1.1.0-rc.1'))),
      );

      expect((await checker.checkForUpdate()).status, UpdateCheckStatus.upToDate);
    });

    test('rejects untrusted download hosts rather than opening a release page', () async {
      final checker = service(
        installed: '1.0.0',
        client: MockClient((http.Request _) async => jsonResponse(
          release(assetUrl: 'https://attacker.example/update.apk'),
        )),
      );

      expect((await checker.checkForUpdate()).status, UpdateCheckStatus.failed);
    });

    test('rejects GitHub URLs outside this repository release-asset path', () async {
      final checker = service(
        installed: '1.0.0',
        client: MockClient((http.Request _) async => jsonResponse(
          release(assetUrl: 'https://github.com/attacker/other/releases/latest'),
        )),
      );

      expect((await checker.checkForUpdate()).status, UpdateCheckStatus.failed);
    });

    test('reports that no release has been published for a GitHub 404', () async {
      final checker = service(
        installed: '1.0.0',
        client: MockClient((http.Request _) async => http.Response('{}', 404)),
      );

      expect((await checker.checkForUpdate()).status, UpdateCheckStatus.noReleasePublished);
    });

    test('fails safely for malformed JSON and other HTTP errors', () async {
      final responses = <http.Response>[
        http.Response('not json', 200),
        http.Response('{}', 503),
      ];
      for (final response in responses) {
        final checker = service(
          installed: '1.0.0',
          client: MockClient((http.Request _) async => response),
        );
        expect((await checker.checkForUpdate()).status, UpdateCheckStatus.failed);
      }
    });
  });
}
