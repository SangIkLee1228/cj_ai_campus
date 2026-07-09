import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Generic grey thumbnail box used wherever the prototype shows an
/// article/issue image placeholder.
class ThumbPlaceholder extends StatelessWidget {
  final double size;
  final double? width;
  final double? height;
  final double radius;

  const ThumbPlaceholder({
    super.key,
    this.size = 64,
    this.width,
    this.height,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final w = width ?? size;
    final h = height ?? size;
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: palette.surface1,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(
        Icons.image_outlined,
        size: (w < h ? w : h) * 0.4,
        color: palette.textMuted,
      ),
    );
  }
}
