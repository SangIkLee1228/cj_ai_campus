import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/category_pill_row.dart';
import '../../shared/issue_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _activeTab = '랭킹';

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final issuesAsync = ref.watch(issuesProvider);
    final notifications = ref.watch(notificationsNotifierProvider);
    final hasUnread = notifications.any((n) => n.unread);
    final isRanking = _activeTab == 'MY' || _activeTab == '랭킹';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '틀다',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none),
                tooltip: '알림',
                onPressed: () => context.push('/notifications'),
              ),
              if (hasUnread)
                Positioned(
                  top: 10,
                  right: 10,
                  child: IgnorePointer(
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: palette.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          CategoryPillRow(
            active: _activeTab,
            onSelected: (tab) => setState(() => _activeTab = tab),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 7, 16, 2),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${DateFormat('M월 d일 HH:mm').format(DateTime.now())} 기준',
                style: TextStyle(fontSize: 11, color: palette.textMuted),
              ),
            ),
          ),
          Expanded(
            child: issuesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('불러오기 실패: $err')),
              data: (issues) {
                final filtered = isRanking
                    ? issues
                    : issues.where((i) => i.category == _activeTab).toList();
                final sorted = [...filtered];
                if (isRanking) {
                  sorted.sort((a, b) => b.views.compareTo(a.views));
                } else {
                  sorted.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
                }
                if (sorted.isEmpty) {
                  return const Center(
                    child: Text('해당 카테고리의 뉴스가 없습니다'),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: sorted.length,
                  itemBuilder: (context, index) {
                    final issue = sorted[index];
                    return IssueCard(
                      issue: issue,
                      rank: index + 1,
                      showBottomBorder: index < sorted.length - 1,
                      onTap: () => context.push('/issue/${issue.id}'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
