import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

const kCategories = ['데일리이슈', '정치', '경제', '사회', '국제', 'IT', '스포츠'];

class CategoryPillRow extends StatelessWidget {
  final String active;
  final ValueChanged<String> onSelected;

  const CategoryPillRow({super.key, required this.active, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kCategories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final category = kCategories[index];
          final selected = category == active;
          return GestureDetector(
            onTap: () => onSelected(category),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? AppColors.bgAccent : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: Text(
                category,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? AppColors.accent : AppColors.textMuted,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
