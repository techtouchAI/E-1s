import 'package:flutter/material.dart';

import '../../data/updates/app_update_service.dart';

Future<void> showAppUpdatePrompt(
  BuildContext context, {
  required AppUpdateInfo update,
  required AppUpdateService service,
}) =>
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        icon: const Icon(Icons.system_update_alt),
        title: const Text('يتوفر تحديث جديد'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480, maxHeight: 360),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(update.releaseName, style: Theme.of(dialogContext).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('الإصدار ${update.version}'),
                if (update.releaseNotes.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  const Text('ملاحظات الإصدار'),
                  const SizedBox(height: 4),
                  SelectableText(update.releaseNotes),
                ],
                const SizedBox(height: 12),
                const Text(
                  'سيُفتح رابط التنزيل في المتصفح. يتطلب تثبيت التحديث تأكيدك، '
                  'ولا يتم تنزيل البرامج أو تثبيتها تلقائياً.',
                ),
              ],
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('لاحقاً'),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.download_outlined),
            label: const Text('تنزيل التحديث'),
            onPressed: () async {
              final opened = await service.openUpdate(update);
              if (!dialogContext.mounted) return;
              if (opened) {
                Navigator.of(dialogContext).pop();
              } else {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(content: Text('تعذر فتح رابط التحديث. حاول مرة أخرى.')),
                );
              }
            },
          ),
        ],
      ),
    );
