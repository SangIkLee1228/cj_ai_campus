import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/time_format.dart';
import '../data/models/issue.dart';
import 'news_thumb.dart';

class IssueCard extends StatelessWidget {
  final Issue issue;

  /// 랭킹 번호. null이면 번호 없이(카테고리 탭 등) 표시한다.
  final int? rank;
  final VoidCallback onTap;
  final bool showBottomBorder;

  const IssueCard({
    super.key,
    required this.issue,
    this.rank,
    required this.onTap,
    this.showBottomBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final meta = '${formatDate(issue.updatedAt)} · 언론사 ${issue.sources}곳';

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          border: showBottomBorder
              ? Border(bottom: BorderSide(color: palette.border))
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (rank != null) ...[
              SizedBox(
                width: 26,
                child: Text(
                  '$rank',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: rank! <= 3 ? palette.accent : palette.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    issue.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: palette.bodyText,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    meta,
                    style: TextStyle(fontSize: 11, color: palette.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            NewsThumb(imageUrl: issue.imageUrl, size: 58, radius: 8),
          ],
        ),
      ),
    );
  }
}
