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
          final sorted = [...issues]
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                '내가 잠금 해제한 사건들',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              for (final issue in sorted)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      onTap: () => context.push('/issue/${issue.id}'),
                      leading: const ThumbPlaceholder(size: 48, radius: 8),
                      title: Text(
                        issue.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '타임라인 ${issue.stages}단계 · 최근 업데이트 ${formatMonthDay(issue.updatedAt)}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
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
