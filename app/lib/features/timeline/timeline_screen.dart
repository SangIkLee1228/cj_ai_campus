import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';
import '../../shared/thumb_placeholder.dart';

class TimelineScreen extends ConsumerWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final issuesAsync = ref.watch(issuesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('타임라인'),
        automaticallyImplyLeading: false,
      ),
      body: issuesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('불러오기 실패: $err')),
        data: (issues) {
          final sorted = issues.where((i) => i.stages > 1).toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
          if (sorted.isEmpty) {
            return const Center(child: Text('잠금 해제한 사건이 없습니다.'));
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            children: [
              Text(
                '내가 잠금 해제한 사건들',
                style: TextStyle(fontSize: 12.5, color: palette.textMuted),
              ),
              const SizedBox(height: 4),
              for (var i = 0; i < sorted.length; i++)
                _TimelineRow(
                  onTap: () => context.push('/timeline/${sorted[i].id}'),
                  title: sorted[i].title,
                  subtitle:
                      '타임라인 ${sorted[i].stages}단계 · 최근 업데이트 ${formatMonthDay(sorted[i].updatedAt)}',
                  showBottomBorder: i < sorted.length - 1,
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
  final String subtitle;
  final bool showBottomBorder;

  const _TimelineRow({
    required this.onTap,
    required this.title,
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
            const ThumbPlaceholder(size: 54, radius: 11),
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
