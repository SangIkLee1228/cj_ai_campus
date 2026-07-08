import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';
import '../../shared/news_thumb.dart';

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
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('불러오기 실패: $err')),
        data: (issues) {
          final byId = {for (final issue in issues) issue.id: issue};
          // 조회 히스토리는 최신순으로 쌓이며 issueId당 1건으로 유지된다.
          final viewed = [
            for (final entry in history)
              if (byId.containsKey(entry.issueId))
                (entry: entry, issue: byId[entry.issueId]!),
          ];
          if (viewed.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            children: [
              Text(
                '내가 조회한 뉴스',
                style: TextStyle(fontSize: 12.5, color: palette.textMuted),
              ),
              const SizedBox(height: 4),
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
          );
        },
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
