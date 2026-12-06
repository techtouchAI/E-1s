import 'package:flutter/material.dart';

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<void> runWithProgress(BuildContext context, Future<String?> Function() task) async {
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(const SnackBar(
    content: Text('جارٍ التجهيز…'),
    duration: Duration(seconds: 20),
  ));
  String? message;
  try {
    message = await task();
  } catch (error) {
    message = 'تعذّر إكمال العملية: $error';
  }
  messenger.hideCurrentSnackBar();
  if (message != null && message.isNotEmpty) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
