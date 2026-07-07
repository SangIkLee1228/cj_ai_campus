import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Generic grey thumbnail box used wherever the prototype shows an
/// article/issue image placeholder.
class ThumbPlaceholder extends StatelessWidget {
  final double size;
  final double radius;

  const ThumbPlaceholder({super.key, this.size = 64, this.radius = 10});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: palette.surface1,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(
        Icons.image_outlined,
        size: size * 0.4,
        color: palette.textMuted,
      ),
    );
  }
}
