import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers.dart';
import '../core/theme/app_theme.dart';

/// Horizontal scrolling underline-tab row used at the top of the article
/// screen, matching the Figma prototype's category tabs. '데일리 이슈'는
/// 항상 맨 앞에 고정되고, 나머지 카테고리 순서는 마이페이지에서 사용자가
/// 바꿀 수 있다([categoryOrderProvider]).
class CategoryPillRow extends ConsumerWidget {
  final String active;
  final ValueChanged<String> onSelected;

  const CategoryPillRow({super.key, required this.active, required this.onSelected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final order = ref.watch(categoryOrderProvider);
    final tabs = ['데일리 이슈', ...order];

    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final tab = tabs[index];
          final selected = tab == active;
          return InkWell(
            onTap: () => onSelected(tab),
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 9),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: selected ? palette.accent : Colors.transparent,
                    width: 2.5,
                  ),
                ),
              ),
              child: Text(
                tab,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: selected ? palette.accent : palette.textMuted,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
