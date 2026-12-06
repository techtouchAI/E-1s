import 'package:flutter/material.dart';

import '../state/app_state.dart';

/// «تصغير الخط / تكبير الخط» buttons shown in the app bars of reading
/// screens; each tap changes the app-wide text scale by 0.08.
class TextScaleControls extends StatelessWidget {
  const TextScaleControls({super.key});

  static const double step = 0.08;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scale = state.textScale;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          tooltip: 'تصغير الخط',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.text_decrease, size: 19),
          onPressed: scale <= AppState.minTextScale + 0.01 ? null : () => state.adjustTextScale(-step),
        ),
        IconButton(
          tooltip: 'تكبير الخط',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.text_increase, size: 19),
          onPressed: scale >= AppState.maxTextScale - 0.02 ? null : () => state.adjustTextScale(step),
        ),
      ],
    );
  }
}
