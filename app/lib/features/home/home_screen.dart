import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/issue.dart';
import '../../shared/category_pill_row.dart';
import '../../shared/issue_card.dart';
import '../../shared/skeleton.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

/// 데일리 이슈 탭에서 노출할 최대 순위.
const _kMaxRank = 99;

enum _SortMode { latest, popular }

String _sortLabel(_SortMode mode) =>
    mode == _SortMode.latest ? '최신순' : '인기순';

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _activeTab = '데일리 이슈';
  _SortMode _sortMode = _SortMode.latest;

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
            centerTitle: true,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.newspaper_rounded, size: 22, color: palette.accent),
                const SizedBox(width: 6),
                const Text(
                  '틀다',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                tooltip: '검색',
                onPressed: () => context.push('/search'),
              ),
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
              child: Row(
                children: [
                  // 카테고리 탭에서만 정렬 드롭다운을 왼쪽에 노출
                  if (!isDaily)
                    _SortDropdown(
                      value: _sortMode,
                      onChanged: (mode) => setState(() => _sortMode = mode),
                    ),
                  const Spacer(),
                  Text(
                    '${DateFormat('M월 d일 HH:mm').format(DateTime.now())} 기준',
                    style: TextStyle(fontSize: 11, color: palette.textMuted),
                  ),
                ],
              ),
            ),
          ),
          issuesAsync.when(
            loading: () => SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
              sliver: SliverToBoxAdapter(
                child: Shimmer(
                  child: Column(
                    children: List.generate(
                      6,
                      (i) => IssueCardSkeleton(showBottomBorder: i < 5),
                    ),
                  ),
                ),
              ),
            ),
            error: (err, _) => SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text('불러오기 실패: $err')),
            ),
            data: (issues) {
              final List<Issue> sorted;
              if (isDaily) {
                // 데일리 이슈: 많은 언론사가 다룬 이슈일수록 위로(동률이면 최신순),
                // 상위 99위까지만 노출
                sorted = [...issues]
                  ..sort((a, b) {
                    final bySources = b.sources.compareTo(a.sources);
                    return bySources != 0
                        ? bySources
                        : b.updatedAt.compareTo(a.updatedAt);
                  });
                if (sorted.length > _kMaxRank) {
                  sorted.removeRange(_kMaxRank, sorted.length);
                }
              } else {
                sorted = issues
                    .where((i) => i.category == _activeTab)
                    .toList();
                if (_sortMode == _SortMode.latest) {
                  // 최신순: 기사가 작성된 시간(가장 최근 사건 시각) 기준
                  sorted.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
                } else {
                  // 인기순: 많은 언론사가 보도한 이슈일수록 위로 (동률이면 최신순)
                  sorted.sort((a, b) {
                    final bySources = b.sources.compareTo(a.sources);
                    return bySources != 0
                        ? bySources
                        : b.updatedAt.compareTo(a.updatedAt);
                  });
                }
              }
              if (sorted.isEmpty) {
                return const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text('해당 카테고리의 뉴스가 없습니다')),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                sliver: SliverList.builder(
                  itemCount: sorted.length,
                  itemBuilder: (context, index) {
                    final issue = sorted[index];
                    return IssueCard(
                      issue: issue,
                      // 데일리 이슈 탭에서만 랭킹 번호 표시
                      rank: isDaily ? index + 1 : null,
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

/// 정렬 드롭다운의 표시/메뉴 글씨에 공통으로 쓰는 스타일.
/// 팝업 배경을 항상 흰색으로 고정하므로, 다크 모드에서도 잘 보이도록
/// 팔레트 색상 대신 고정 색을 쓴다.
const _kSortDropdownTextStyle = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w600,
  color: Color(0xFF555566),
);

/// 카테고리 탭의 정렬 방식(최신순 / 조회순)을 고르는 드롭다운.
class _SortDropdown extends StatelessWidget {
  final _SortMode value;
  final ValueChanged<_SortMode> onChanged;

  const _SortDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_SortMode>(
      initialValue: value,
      onSelected: onChanged,
      padding: EdgeInsets.zero,
      position: PopupMenuPosition.under,
      tooltip: '정렬 방식',
      color: Colors.white,
      constraints: const BoxConstraints(minWidth: 76),
      itemBuilder: (context) => [
        for (final mode in _SortMode.values)
          PopupMenuItem(
            value: mode,
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(_sortLabel(mode), style: _kSortDropdownTextStyle),
          ),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_sortLabel(value), style: _kSortDropdownTextStyle),
          const Icon(
            Icons.arrow_drop_down,
            size: 18,
            color: Color(0xFF555566),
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
