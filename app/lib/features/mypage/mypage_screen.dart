import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/user_stats.dart';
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
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('마이페이지'),
        automaticallyImplyLeading: false,
      ),
      body: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('불러오기 실패: $err')),
        data: (stats) {
          final period = _period == _Period.oneMonth
              ? stats.oneMonth
              : stats.threeMonths;
          return ListView(
            padding: const EdgeInsets.all(16),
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
              SurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${period.totalViewed}건',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      period.description,
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 90,
                      child: _DailyTrendChart(points: period.dailyTrend),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SurfaceCard(
                      padding: const EdgeInsets.all(13),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '섹션별 통계',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 58,
                            width: 58,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 1,
                                centerSpaceRadius: 0,
                                sections: [
                                  for (final section
                                      in period.sectionBreakdown)
                                    PieChartSectionData(
                                      value: section.pct.toDouble(),
                                      color: section.color,
                                      showTitle: false,
                                      radius: 29,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          for (final section in period.sectionBreakdown)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: section.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    '${section.label} ${section.pct}%',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SurfaceCard(
                      padding: const EdgeInsets.all(13),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '시간대별 통계',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 58,
                            child: _HourlyBarChart(bars: period.hourlyBar),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            period.peakLabel,
                            style: TextStyle(
                              fontSize: 11,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                '설정',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              _SettingsRow(
                icon: Icons.tune,
                label: '선호 카테고리 편집',
                onTap: () => _showStub(context),
              ),
              _SettingsRow(
                icon: Icons.notifications_none,
                label: '알림 설정',
                onTap: () => _showStub(context),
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

class _DailyTrendChart extends StatelessWidget {
  final List<DailyPoint> points;

  const _DailyTrendChart({required this.points});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 20,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if (index < 0 ||
                    index >= points.length ||
                    index != value) {
                  return const SizedBox.shrink();
                }
                return Text(
                  points[index].label,
                  style: TextStyle(
                    fontSize: 9,
                    color: palette.textMuted,
                  ),
                );
              },
            ),
          ),
        ),
        minX: 0,
        maxX: (points.length - 1).toDouble(),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < points.length; i++)
                FlSpot(i.toDouble(), points[i].value.toDouble()),
            ],
            isCurved: true,
            color: palette.accent,
            barWidth: 2.5,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: palette.accent.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }
}

class _HourlyBarChart extends StatelessWidget {
  final List<int> bars;

  const _HourlyBarChart({required this.bars});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final maxValue = bars.reduce((a, b) => a > b ? a : b);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final value in bars)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FractionallySizedBox(
                heightFactor: value / maxValue,
                alignment: Alignment.bottomCenter,
                child: Container(
                  decoration: BoxDecoration(
                    color: value == maxValue
                        ? palette.accent
                        : palette.borderStrong,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
      ],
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
