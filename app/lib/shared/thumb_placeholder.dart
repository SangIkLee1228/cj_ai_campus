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
    // width/height로 double.infinity가 넘어올 수 있다(예: Stack.expand 안에서
    // 부모가 실제 크기를 정해주는 경우). 아이콘 크기는 항상 유한해야 하므로
    // 무한대 값은 기본 size로 대체한다.
    final finiteW = w.isFinite ? w : size;
    final finiteH = h.isFinite ? h : size;
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: palette.surface1,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(
        Icons.image_outlined,
        size: (finiteW < finiteH ? finiteW : finiteH) * 0.4,
        color: palette.textMuted,
      ),
    );
  }
}
