import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';
import '../../data/models/issue.dart';
import '../../shared/skeleton.dart';
import '../../shared/surface_card.dart';

class TimelineDetailScreen extends ConsumerWidget {
  final String issueId;

  const TimelineDetailScreen({super.key, required this.issueId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final issueAsync = ref.watch(issueByIdProvider(issueId));

    return Scaffold(
      appBar: AppBar(
        title: const SizedBox.shrink(),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: '뒤로가기',
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/article'),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: palette.bgAccent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '잠금 해제됨',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: palette.accent,
                ),
              ),
            ),
          ),
        ],
      ),
      body: issueAsync.when(
        loading: () => Shimmer(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              const SkeletonBox(height: 12, width: 90),
              const SizedBox(height: 8),
              const SkeletonBox(height: 18, width: double.infinity),
              const SizedBox(height: 6),
              const SkeletonBox(height: 18, width: 180),
              const SizedBox(height: 24),
              const SkeletonBox(height: 13, width: 70),
              const SizedBox(height: 16),
              for (var i = 0; i < 3; i++) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SkeletonCircle(size: 11),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SkeletonBox(height: 10, width: 60),
                          const SizedBox(height: 5),
                          const SkeletonBox(height: 14, width: 150),
                          const SizedBox(height: 6),
                          const SkeletonBox(height: 12, width: double.infinity),
                        ],
                      ),
                    ),
                  ],
                ),
                if (i < 2) const SizedBox(height: 20),
              ],
              const SizedBox(height: 20),
              const SkeletonBox(height: 13, width: 60),
              const SizedBox(height: 12),
              const SkeletonBox(height: 100, width: double.infinity, radius: 14),
            ],
          ),
        ),
        error: (err, _) => Center(child: Text('불러오기 실패: $err')),
        data: (issue) {
          if (issue == null) {
            return const Center(child: Text('이슈를 찾을 수 없습니다.'));
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Text(
                '뉴스타임라인',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: palette.accent,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                issue.title,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                  color: palette.bodyText,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(Icons.access_time, size: 15, color: palette.accent),
                  const SizedBox(width: 6),
                  const Text(
                    '기사 흐름',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _TimelineEvents(events: issue.timelineEvents),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.auto_awesome, size: 15, color: palette.accent),
                  const SizedBox(width: 6),
                  const Text(
                    'AI 요약',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SurfaceCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Text(
                  issue.timelineSummary ?? '',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.8,
                    color: palette.bodyText,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TimelineEvents extends StatelessWidget {
  final List<TimelineEvent> events;

  const _TimelineEvents({required this.events});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(left: 24),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -19,
            top: 6,
            bottom: 6,
            child: Container(width: 1.5, color: palette.borderStrong),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < events.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i < events.length - 1 ? 20 : 0,
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: -24,
                        top: 3,
                        child: Container(
                          width: 11,
                          height: 11,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == events.length - 1
                                ? palette.accent
                                : palette.surface2,
                            border: i == events.length - 1
                                ? null
                                : Border.all(
                                    color: palette.borderStrong,
                                    width: 2.5,
                                  ),
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatDate(events[i].date),
                            style: TextStyle(
                              fontSize: 10.5,
                              color: palette.textMuted,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            events[i].title,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: palette.bodyText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            events[i].desc,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.6,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
