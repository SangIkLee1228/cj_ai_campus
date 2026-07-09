import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';
import '../../data/models/issue.dart';
import '../../shared/news_thumb.dart';
import '../../shared/skeleton.dart';

/// 데일리 이슈 캐러셀에서 노출할 개수.
const _kTopN = 10;

class TimelineScreen extends ConsumerWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final issuesAsync = ref.watch(issuesProvider);
    final history = ref.watch(viewHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('타임라인'),
        automaticallyImplyLeading: false,
      ),
      body: issuesAsync.when(
        loading: () => Shimmer(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 90),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: SkeletonBox(height: 13, width: 120),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AspectRatio(
                  aspectRatio: 3 / 4,
                  child: SkeletonBox(radius: 18),
                ),
              ),
              const SizedBox(height: 28),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SkeletonBox(height: 12, width: 100),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: List.generate(
                    4,
                    (i) => _TimelineRowSkeleton(showBottomBorder: i < 3),
                  ),
                ),
              ),
            ],
          ),
        ),
        error: (err, _) => Center(child: Text('불러오기 실패: $err')),
        data: (issues) {
          final sorted = [...issues]
            ..sort((a, b) {
              final bySources = b.sources.compareTo(a.sources);
              return bySources != 0
                  ? bySources
                  : b.updatedAt.compareTo(a.updatedAt);
            });
          final top = sorted.take(_kTopN).toList();

          final byId = {for (final issue in issues) issue.id: issue};
          // 조회 히스토리는 최신순으로 쌓이며 issueId당 1건으로 유지된다.
          final viewed = [
            for (final entry in history)
              if (byId.containsKey(entry.issueId))
                (entry: entry, issue: byId[entry.issueId]!),
          ];

          return ListView(
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 90),
            children: [
              if (top.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    children: [
                      Text(
                        '오늘의 이슈 TOP ${top.length}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: palette.bodyText,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '좌우로 넘겨보세요',
                        style: TextStyle(fontSize: 11, color: palette.textMuted),
                      ),
                    ],
                  ),
                ),
                AspectRatio(
                  aspectRatio: 3 / 4,
                  child: PageView.builder(
                    controller: PageController(viewportFraction: 0.86),
                    itemCount: top.length,
                    itemBuilder: (context, index) {
                      final issue = top[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          left: index == 0 ? 16 : 0,
                          right: 12,
                        ),
                        child: _DailyIssueCard(
                          rank: index + 1,
                          issue: issue,
                          onTap: () => context.push('/timeline/${issue.id}'),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '내가 조회한 뉴스',
                  style: TextStyle(fontSize: 12.5, color: palette.textMuted),
                ),
              ),
              const SizedBox(height: 4),
              if (viewed.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
                  child: Column(
                    children: [
                      Icon(Icons.history, size: 36, color: palette.textMuted),
                      const SizedBox(height: 10),
                      const Text('아직 조회한 뉴스가 없어요.'),
                      const SizedBox(height: 4),
                      Text(
                        '홈에서 기사를 읽으면 타임라인이 여기에 쌓여요.',
                        style: TextStyle(fontSize: 12, color: palette.textMuted),
                      ),
                    ],
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      for (var i = 0; i < viewed.length; i++)
                        _TimelineRow(
                          onTap: () =>
                              context.push('/timeline/${viewed[i].issue.id}'),
                          title: viewed[i].issue.title,
                          imageUrl: viewed[i].issue.imageUrl,
                          subtitle:
                              '타임라인 ${viewed[i].issue.stages}단계 · ${formatMonthDay(viewed[i].entry.viewedAt)} 열람',
                          showBottomBorder: i < viewed.length - 1,
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _DailyIssueCard extends StatelessWidget {
  final int rank;
  final Issue issue;
  final VoidCallback onTap;

  const _DailyIssueCard({
    required this.rank,
    required this.issue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            NewsThumb(
              imageUrl: issue.imageUrl,
              width: double.infinity,
              height: double.infinity,
              radius: 0,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0),
                    Colors.black.withValues(alpha: 0.8),
                  ],
                  stops: const [0.35, 1],
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: context.palette.accent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$rank위',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    issue.category,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    issue.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${formatDate(issue.updatedAt)} · 언론사 ${issue.sources}곳',
                    style: const TextStyle(color: Colors.white70, fontSize: 10.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final VoidCallback onTap;
  final String title;
  final String? imageUrl;
  final String subtitle;
  final bool showBottomBorder;

  const _TimelineRow({
    required this.onTap,
    required this.title,
    this.imageUrl,
    required this.subtitle,
    required this.showBottomBorder,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          border: showBottomBorder
              ? Border(bottom: BorderSide(color: palette.border))
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            NewsThumb(imageUrl: imageUrl, size: 54, radius: 11),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: palette.bodyText,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: palette.textMuted),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 16, color: palette.textMuted),
          ],
        ),
      ),
    );
  }
}

/// [_TimelineRow]와 같은 모양의 로딩 placeholder.
class _TimelineRowSkeleton extends StatelessWidget {
  final bool showBottomBorder;

  const _TimelineRowSkeleton({required this.showBottomBorder});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        border: showBottomBorder
            ? Border(bottom: BorderSide(color: palette.border))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: const [
          SkeletonBox(width: 54, height: 54, radius: 11),
          SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(height: 14, width: double.infinity),
                SizedBox(height: 6),
                SkeletonBox(height: 14, width: 120),
                SizedBox(height: 7),
                SkeletonBox(height: 10, width: 90),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
