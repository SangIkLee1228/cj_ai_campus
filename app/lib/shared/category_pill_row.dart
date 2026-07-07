import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

const kHomeTabs = [
  'MY',
  '랭킹',
  '정치',
  '경제',
  '사회',
  '생활/문화',
  'IT',
  '스포츠',
  '국제',
];

/// Horizontal scrolling underline-tab row used at the top of the home
/// screen, matching the Figma prototype's category tabs.
class CategoryPillRow extends StatelessWidget {
  final String active;
  final ValueChanged<String> onSelected;

  const CategoryPillRow({super.key, required this.active, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: kHomeTabs.length,
        itemBuilder: (context, index) {
          final tab = kHomeTabs[index];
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
