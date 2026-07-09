import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/issue.dart';
import '../../data/models/view_history_entry.dart';
import '../../shared/skeleton.dart';
import '../../shared/surface_card.dart';

enum _Period { oneMonth, threeMonths }

class MyPageScreen extends ConsumerStatefulWidget {
  const MyPageScreen({super.key});

  @override
  ConsumerState<MyPageScreen> createState() => _MyPageScreenState();
}

class _MyPageScreenState extends ConsumerState<MyPageScreen> {
  _Period _period = _Period.oneMonth;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final statsAsync = ref.watch(userStatsProvider);
    final history = ref.watch(viewHistoryProvider);
    final issues = ref.watch(issuesProvider).value ?? const <Issue>[];
    final themeMode = ref.watch(themeModeProvider);

    final report = _Report.build(
      history: history,
      issues: issues,
      days: _period == _Period.oneMonth ? 30 : 90,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('마이페이지'),
        automaticallyImplyLeading: false,
      ),
      body: statsAsync.when(
        loading: () => Shimmer(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            children: [
              const Row(
                children: [
                  SkeletonCircle(size: 48),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(height: 16, width: 100),
                        SizedBox(height: 6),
                        SkeletonBox(height: 12, width: 140),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const SkeletonBox(height: 180, width: double.infinity, radius: 14),
              const SizedBox(height: 12),
              const SkeletonBox(height: 140, width: double.infinity, radius: 14),
              const SizedBox(height: 24),
              const SkeletonBox(height: 14, width: 60),
              const SizedBox(height: 12),
              for (var i = 0; i < 4; i++) ...[
                const Row(
                  children: [
                    SkeletonCircle(size: 24),
                    SizedBox(width: 16),
                    Expanded(child: SkeletonBox(height: 14, width: double.infinity)),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
        error: (err, _) => Center(child: Text('불러오기 실패: $err')),
        data: (stats) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            children: [
              InkWell(
                onTap: () => _showStub(context),
                borderRadius: BorderRadius.circular(12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: palette.surface1,
                      child: Icon(Icons.person, color: palette.textMuted),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stats.nickname,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            stats.loginProvider,
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: palette.textMuted),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Text(
                    '뉴스 리포트',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  _PeriodPill(
                    label: '1개월',
                    selected: _period == _Period.oneMonth,
                    onTap: () => setState(() => _period = _Period.oneMonth),
                  ),
                  const SizedBox(width: 6),
                  _PeriodPill(
                    label: '3개월',
                    selected: _period == _Period.threeMonths,
                    onTap: () => setState(() => _period = _Period.threeMonths),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _ReportHeaderCard(nickname: stats.nickname, report: report),
              const SizedBox(height: 12),
              if (report.total == 0)
                SurfaceCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 28,
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.article_outlined,
                          size: 30, color: palette.textMuted),
                      const SizedBox(height: 10),
                      const Text(
                        '아직 열람한 뉴스가 없어요',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '홈에서 기사를 읽으면 리포트가 채워져요.',
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.textMuted,
                        ),
                      ),
                    ],
                  ),
                )
              else
                _ReportDetailCard(report: report),
              const SizedBox(height: 20),
              const Text(
                '설정',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              _SettingsRow(
                icon: Icons.tune,
                label: '선호 카테고리 편집',
                onTap: () => context.push('/category-order'),
              ),
              _SettingsRow(
                icon: Icons.notifications_none,
                label: '알림 설정',
                onTap: () => context.push('/notifications/settings'),
              ),
              _SettingsRow(
                icon: Icons.dark_mode_outlined,
                label: '다크모드',
                onTap: () {},
                trailing: Switch(
                  value: themeMode == ThemeMode.dark,
                  onChanged: (value) {
                    ref.read(themeModeProvider.notifier).state =
                        value ? ThemeMode.dark : ThemeMode.light;
                  },
                ),
              ),
              _SettingsRow(
                icon: Icons.logout,
                label: '로그아웃',
                onTap: () => _showStub(context),
                showDivider: false,
              ),
            ],
          );
        },
      ),
    );
  }

  void _showStub(BuildContext context) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('준비 중입니다.')));
  }
}

/// 조회 히스토리(viewHistoryProvider)를 기간으로 잘라 집계한 리포트 데이터.
class _Report {
  final int total;
  final DateTime since;
  final List<MapEntry<String, int>> categoryCounts; // 열람 수 내림차순

  const _Report({
    required this.total,
    required this.since,
    required this.categoryCounts,
  });

  String get topCategoryLabel {
    if (categoryCounts.isEmpty) return '-';
    final top = categoryCounts.first.key;
    final others = categoryCounts.length - 1;
    return others > 0 ? '$top 외 $others개' : top;
  }

  static _Report build({
    required List<ViewHistoryEntry> history,
    required List<Issue> issues,
    required int days,
  }) {
    final since = DateTime.now().subtract(Duration(days: days));
    final byId = {for (final issue in issues) issue.id: issue};
    final catCounts = <String, int>{};
    var total = 0;

    for (final entry in history) {
      if (entry.viewedAt.isBefore(since)) continue;
      final issue = byId[entry.issueId];
      if (issue == null) continue;
      total++;
      catCounts[issue.category] = (catCounts[issue.category] ?? 0) + 1;
    }

    final sortedCats = catCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return _Report(
      total: total,
      since: since,
      categoryCounts: sortedCats,
    );
  }
}

/// 토스 안심리포트 스타일 헤더 카드: 제목 + 설명 + 라벨/값 행.
class _ReportHeaderCard extends StatelessWidget {
  final String nickname;
  final _Report report;

  const _ReportHeaderCard({required this.nickname, required this.report});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '내가 본 뉴스\n열람 내역',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$nickname님이 열람한 뉴스를 바탕으로 집계한 리포트예요. '
            '어떤 분야의 뉴스를 얼마나 봤는지 확인해 보세요.',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.55,
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          _InfoRow(
            label: '기간',
            value:
                '${report.since.month}월 ${report.since.day}일 ~ 오늘',
          ),
          const SizedBox(height: 12),
          _InfoRow(label: '총 열람', value: '${report.total}건'),
          const SizedBox(height: 12),
          _InfoRow(label: '많이 본 카테고리', value: report.topCategoryLabel),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12.5, color: palette.textMuted),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// 토스 안심리포트 스타일 상세 카드: 누적 세그먼트 바 + 범례 행(라벨·건수).
class _ReportDetailCard extends StatelessWidget {
  final _Report report;

  const _ReportDetailCard({required this.report});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final catColors = [
      palette.sectionEconomy,
      palette.sectionPolitics,
      palette.sectionSociety,
      palette.sectionWorld,
      palette.sectionOther,
    ];
    final catItems = [
      for (var i = 0; i < report.categoryCounts.length; i++)
        _LegendItem(
          label: report.categoryCounts[i].key,
          count: report.categoryCounts[i].value,
          color: catColors[i % catColors.length],
        ),
    ];

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '카테고리별 열람',
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          _SegmentedBar(items: catItems),
          const SizedBox(height: 6),
          for (final item in catItems) _LegendRow(item: item),
        ],
      ),
    );
  }
}

class _LegendItem {
  final String label;
  final int count;
  final Color color;

  const _LegendItem({
    required this.label,
    required this.count,
    required this.color,
  });
}

class _SegmentedBar extends StatelessWidget {
  final List<_LegendItem> items;

  const _SegmentedBar({required this.items});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 8,
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              Expanded(
                flex: items[i].count,
                child: Container(color: items[i].color),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final _LegendItem item;

  const _LegendRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: item.color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            item.label,
            style: TextStyle(fontSize: 13, color: palette.bodyText),
          ),
          const Spacer(),
          Text(
            '${item.count}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _PeriodPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: selected ? palette.bgAccent : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? palette.accent : palette.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool showDivider;
  final Widget? trailing;

  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.showDivider = true,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: palette.textSecondary),
          title: Text(label),
          trailing:
              trailing ?? Icon(Icons.chevron_right, color: palette.textMuted),
          onTap: onTap,
        ),
        if (showDivider) Divider(height: 1, color: palette.border),
      ],
    );
  }
}
