import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/category_pill_row.dart';
import '../../shared/issue_card.dart';

enum _SortMode { latest, mostViewed }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _activeCategory = '데일리이슈';
  _SortMode _sortMode = _SortMode.latest;

  @override
  Widget build(BuildContext context) {
    final issuesAsync = ref.watch(issuesProvider);
    final notifications = ref.watch(notificationsNotifierProvider);
    final hasUnread = notifications.any((n) => n.unread);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '뷰스펙트럼',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none),
                onPressed: () => context.push('/notifications'),
              ),
              if (hasUnread)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CategoryPillRow(
              active: _activeCategory,
              onSelected: (cat) => setState(() => _activeCategory = cat),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _SortChip(
                  icon: Icons.access_time,
                  label: '최신순',
                  selected: _sortMode == _SortMode.latest,
                  onTap: () => setState(() => _sortMode = _SortMode.latest),
                ),
                const SizedBox(width: 8),
                _SortChip(
                  icon: Icons.trending_up,
                  label: '많이 본 순',
                  selected: _sortMode == _SortMode.mostViewed,
                  onTap: () =>
                      setState(() => _sortMode = _SortMode.mostViewed),
                ),
                const Spacer(),
                Text(
                  '${DateFormat('M월 d일 HH:mm').format(DateTime.now())} 기준',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: issuesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('불러오기 실패: $err')),
              data: (issues) {
                final filtered = _activeCategory == '데일리이슈'
                    ? issues
                    : issues
                          .where((i) => i.category == _activeCategory)
                          .toList();
                final sorted = [...filtered];
                if (_sortMode == _SortMode.latest) {
                  sorted.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
                } else {
                  sorted.sort((a, b) => b.views.compareTo(a.views));
                }
                if (sorted.isEmpty) {
                  return const Center(child: Text('표시할 이슈가 없습니다.'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: sorted.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final issue = sorted[index];
                    return IssueCard(
                      issue: issue,
                      showViews: _sortMode == _SortMode.mostViewed,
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

class _SortChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SortChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.bgAccent : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? AppColors.accent : AppColors.textMuted,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? AppColors.accent : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
