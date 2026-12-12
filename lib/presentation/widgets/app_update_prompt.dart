import 'dart:io';

import 'package:flutter/material.dart';

import '../../data/updates/app_update_service.dart';

Future<void> showAppUpdatePrompt(
  BuildContext context, {
  required AppUpdateInfo update,
  required AppUpdateService service,
}) =>
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        bool busy = false;
        File? downloadedPackage;
        UpdateDownloadProgress? progress;
        String? message;

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) => AlertDialog(
            icon: const Icon(Icons.system_update_alt),
            title: const Text('يتوفر تحديث جديد'),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480, maxHeight: 420),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(update.releaseName, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text('الإصدار ${update.version}'),
                    if (update.releaseNotes.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 12),
                      const Text('ملاحظات الإصدار'),
                      const SizedBox(height: 4),
                      SelectableText(update.releaseNotes),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      service.platform == UpdatePlatform.android
                          ? 'سيُنزل التحديث داخل التطبيق، ثم يطلب Android تأكيد تثبيته.'
                          : 'سيُنزل التحديث داخل التطبيق، ثم يُغلق التطبيق ويعيد تشغيل نفسه بعد التحديث.',
                    ),
                    if (progress != null) ...<Widget>[
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: progress!.totalBytes > 0 ? progress!.fraction.clamp(0, 1).toDouble() : null,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${_formatBytes(progress!.receivedBytes)} من ${_formatBytes(progress!.totalBytes)}',
                        textAlign: TextAlign.center,
                      ),
                    ],
                    if (message != null) ...<Widget>[
                      const SizedBox(height: 12),
                      Text(message!, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ],
                ),
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: busy ? null : () => Navigator.of(dialogContext).pop(),
                child: const Text('لاحقاً'),
              ),
              FilledButton.icon(
                icon: busy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(downloadedPackage == null ? Icons.download_outlined : Icons.install_mobile),
                label: Text(
                  busy
                      ? 'جارٍ المعالجة…'
                      : downloadedPackage == null
                          ? 'تنزيل داخل التطبيق'
                          : 'تثبيت التحديث',
                ),
                onPressed: busy
                    ? null
                    : () async {
                        setDialogState(() {
                          busy = true;
                          message = null;
                        });
                        try {
                          if (downloadedPackage == null) {
                            downloadedPackage = await service.downloadUpdate(
                              update,
                              onProgress: (UpdateDownloadProgress value) {
                                if (dialogContext.mounted) {
                                  setDialogState(() => progress = value);
                                }
                              },
                            );
                            if (!dialogContext.mounted) return;
                            setDialogState(() {
                              message = 'اكتمل التنزيل والتحقق من سلامة الملف. اضغط «تثبيت التحديث» للمتابعة.';
                            });
                          } else {
                            final result = await service.installUpdate(downloadedPackage!);
                            if (!dialogContext.mounted) return;
                            switch (result) {
                              case UpdateInstallStatus.installerOpened:
                                Navigator.of(dialogContext).pop();
                                return;
                              case UpdateInstallStatus.permissionRequired:
                                setDialogState(() {
                                  message = 'اسمح لهذا التطبيق بتثبيت التطبيقات من إعدادات Android، ثم ارجع واضغط «تثبيت التحديث» مرة أخرى.';
                                });
                                break;
                              case UpdateInstallStatus.restartScheduled:
                                Navigator.of(dialogContext).pop();
                                return;
                              case UpdateInstallStatus.requiresWritableLocation:
                                setDialogState(() {
                                  message = 'مجلد التطبيق لا يسمح بالتحديث تلقائياً. انقل التطبيق إلى مجلد تملكه ثم أعد المحاولة.';
                                });
                                break;
                              case UpdateInstallStatus.unsupported:
                                setDialogState(() {
                                  message = 'التحديث غير مدعوم على هذا الجهاز.';
                                });
                                break;
                              case UpdateInstallStatus.failed:
                                setDialogState(() {
                                  message = 'تعذر بدء تثبيت التحديث. لم يُفتح أي موقع خارجي.';
                                });
                                break;
                            }
                          }
                        } on Object {
                          if (dialogContext.mounted) {
                            setDialogState(() {
                              message = 'تعذر تنزيل التحديث أو التحقق من سلامته. تحقق من الاتصال وحاول مجدداً.';
                            });
                          }
                        } finally {
                          if (dialogContext.mounted) setDialogState(() => busy = false);
                        }
                      },
              ),
            ],
          ),
        );
      },
    );

String _formatBytes(int bytes) {
  final megabytes = bytes / (1024 * 1024);
  return '${megabytes.toStringAsFixed(1)} MB';
}
