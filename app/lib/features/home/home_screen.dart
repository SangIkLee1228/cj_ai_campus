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
  String _activeTab = '데일리 이슈';

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final issuesAsync = ref.watch(issuesProvider);
    final notifications = ref.watch(notificationsNotifierProvider);
    final hasUnread = notifications.any((n) => n.unread);
    final isDaily = _activeTab == '데일리 이슈';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // 스크롤을 내리면 사라지고, 올리면 바로 다시 나타나는 플로팅 타이틀 바
          SliverAppBar(
            floating: true,
            snap: true,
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
          // 카테고리 탭은 상단에 고정
          SliverPersistentHeader(
            pinned: true,
            delegate: _PinnedCategoryHeader(
              background: Theme.of(context).scaffoldBackgroundColor,
              child: CategoryPillRow(
                active: _activeTab,
                onSelected: (tab) => setState(() => _activeTab = tab),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 7, 16, 2),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${DateFormat('M월 d일 HH:mm').format(DateTime.now())} 기준',
                  style: TextStyle(fontSize: 11, color: palette.textMuted),
                ),
              ),
            ),
          ),
          issuesAsync.when(
            loading: () => const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text('불러오기 실패: $err')),
            ),
            data: (issues) {
              final filtered = isDaily
                  ? issues
                  : issues.where((i) => i.category == _activeTab).toList();
              final sorted = [...filtered];
              if (isDaily) {
                // 많은 언론사가 다룬 이슈일수록 위로 (동률이면 최신순)
                sorted.sort((a, b) {
                  final bySources = b.sources.compareTo(a.sources);
                  return bySources != 0
                      ? bySources
                      : b.updatedAt.compareTo(a.updatedAt);
                });
              } else {
                sorted.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
              }
              if (sorted.isEmpty) {
                return const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text('해당 카테고리의 뉴스가 없습니다')),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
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
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// 카테고리 탭을 스크롤 상단에 고정하는 헤더. 뒤 콘텐츠가 비치지 않도록
/// 배경색을 깔아 준다.
class _PinnedCategoryHeader extends SliverPersistentHeaderDelegate {
  final Color background;
  final Widget child;

  const _PinnedCategoryHeader({required this.background, required this.child});

  static const _height = 44.0;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: background,
      elevation: overlapsContent ? 1 : 0,
      child: child,
    );
  }

  @override
  bool shouldRebuild(_PinnedCategoryHeader oldDelegate) =>
      oldDelegate.child != child || oldDelegate.background != background;
}
