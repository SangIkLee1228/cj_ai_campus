import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/time_format.dart';
import '../data/models/issue.dart';
import 'thumb_placeholder.dart';

class IssueCard extends StatelessWidget {
  final Issue issue;
  final VoidCallback onTap;
  final bool showViews;

  const IssueCard({
    super.key,
    required this.issue,
    required this.onTap,
    this.showViews = false,
  });

  @override
  Widget build(BuildContext context) {
    final meta = showViews
        ? '${formatDate(issue.updatedAt)} · 언론사 ${issue.sources}곳 비교 · 조회 ${issue.views}'
        : '${formatDate(issue.updatedAt)} · 언론사 ${issue.sources}곳 비교';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ThumbPlaceholder(size: 64, radius: 10),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      issue.category,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.bodyText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      issue.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.bodyText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      meta,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
