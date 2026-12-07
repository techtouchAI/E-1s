import 'package:flutter/material.dart';

import 'app_emblem.dart';

/// The app bar title shown on the main screens: the [AppEmblem] followed by the
/// screen name.
///
/// Keeping the emblem in every main screen's app bar (rather than only the home
/// screen) makes the brand emblem a deliberate, consistent design element instead
/// of an inconsistent detail that draws attention on its own.
class AppBarTitle extends StatelessWidget {
  const AppBarTitle({super.key, required this.text, this.maxLines = 1});

  final String text;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const AppEmblem(size: 34),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
