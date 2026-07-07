import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Rounded surface1-tinted container used for callout boxes and stat
/// cards throughout the app (issue detail, timeline detail, mypage).
class SurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: palette.surface1,
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }
}
