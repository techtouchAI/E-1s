import 'package:flutter/material.dart';

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<void> runWithProgress(
  BuildContext context,
  Future<String?> Function() task, {
  String preparingMessage = 'جارٍ التجهيز…',
  String Function(Object error)? errorMessage,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(SnackBar(
    content: Text(preparingMessage),
    duration: const Duration(seconds: 20),
  ));
  String? message;
  try {
    message = await task();
  } catch (error) {
    message = errorMessage?.call(error) ?? 'تعذّر إكمال العملية: $error';
  }
  messenger.hideCurrentSnackBar();
  if (message != null && message.isNotEmpty) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
