import 'package:flutter/material.dart';

/// The app icon (navy square, gold border, «1st Int»).
class AppEmblem extends StatelessWidget {
  const AppEmblem({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: Image.asset(
        'assets/branding/app_icon_192.png',
        width: size,
        height: size,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
