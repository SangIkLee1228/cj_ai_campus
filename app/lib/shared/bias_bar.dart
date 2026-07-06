import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Horizontal three-segment gauge: progressive - moderate - conservative,
/// left to right, matching the prototype's BiasBar component.
class BiasBar extends StatelessWidget {
  final int left;
  final int mid;
  final int right;

  const BiasBar({super.key, required this.left, required this.mid, required this.right});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: SizedBox(
            height: 14,
            child: Row(
              children: [
                if (left > 0) Expanded(flex: left, child: Container(color: AppColors.progressive)),
                if (mid > 0) Expanded(flex: mid, child: Container(color: AppColors.moderate)),
                if (right > 0) Expanded(flex: right, child: Container(color: AppColors.conservative)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('진보 $left%', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            Text('중도 $mid%', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            Text('보수 $right%', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ],
    );
  }
}
