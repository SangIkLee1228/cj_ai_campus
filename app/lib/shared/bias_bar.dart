import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Horizontal three-segment gauge: progressive - moderate - conservative,
/// left to right, matching the prototype's BiasBar component.
class BiasBar extends StatelessWidget {
  final int left;
  final int mid;
  final int right;
  final bool compact;

  const BiasBar({
    super.key,
    required this.left,
    required this.mid,
    required this.right,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(compact ? 4 : 7),
      child: SizedBox(
        height: compact ? 7 : 14,
        child: Row(
          children: [
            if (left > 0) Expanded(flex: left, child: Container(color: palette.progressive)),
            if (mid > 0) Expanded(flex: mid, child: Container(color: palette.moderate)),
            if (right > 0) Expanded(flex: right, child: Container(color: palette.conservative)),
          ],
        ),
      ),
    );
    if (compact) return bar;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        bar,
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('진보 $left%', style: TextStyle(fontSize: 11, color: palette.textSecondary)),
            Text('중도 $mid%', style: TextStyle(fontSize: 11, color: palette.textSecondary)),
            Text('보수 $right%', style: TextStyle(fontSize: 11, color: palette.textSecondary)),
          ],
        ),
      ],
    );
  }
}
