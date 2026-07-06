import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';
import '../../data/models/issue.dart';
import '../../shared/bias_bar.dart';
import '../../shared/thumb_placeholder.dart';

class IssueDetailScreen extends ConsumerStatefulWidget {
  final String issueId;

  const IssueDetailScreen({super.key, required this.issueId});

  @override
  ConsumerState<IssueDetailScreen> createState() => _IssueDetailScreenState();
}

class _IssueDetailScreenState extends ConsumerState<IssueDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(viewHistoryProvider.notifier).recordView(widget.issueId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final issueAsync = ref.watch(issueByIdProvider(widget.issueId));
    final scraps = ref.watch(scrapNotifierProvider);
    final isScrapped = scraps.any((entry) => entry.issueId == widget.issueId);

    return Scaffold(
      appBar: AppBar(
        title: const SizedBox.shrink(),
        actions: [
          IconButton(
            icon: Icon(isScrapped ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () => ref
                .read(scrapNotifierProvider.notifier)
                .toggle(widget.issueId),
          ),
          IconButton(
            icon: const Icon(Icons.ios_share),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('공유 기능은 준비 중입니다.')),
              );
            },
          ),
        ],
      ),
      body: issueAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('불러오기 실패: $err')),
        data: (issue) {
          if (issue == null) {
            return const Center(child: Text('이슈를 찾을 수 없습니다.'));
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Text(
                issue.category,
                style: const TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                issue.title,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: AppColors.bodyText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${formatDate(issue.updatedAt)} · 언론사 ${issue.sources}곳 비교',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              const _SectionHeader(icon: Icons.description_outlined, title: '객관적 팩트'),
              const SizedBox(height: 12),
              _Surface(
                child: Text(
                  issue.objectiveFact,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.75,
                    color: AppColors.bodyText,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const _SectionHeader(icon: Icons.auto_awesome, title: '다각도 요약'),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.surface1,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      '원문 발췌',
                      style: TextStyle(fontSize: 10, color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Surface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < issue.biasQuotes.length; i++)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: i < issue.biasQuotes.length - 1 ? 14 : 0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${labelForSide(issue.biasQuotes[i].lean)} · ${issue.biasQuotes[i].outlet}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              issue.biasQuotes[i].quote,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.65,
                                color: AppColors.bodyText,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _SectionHeader(icon: Icons.bar_chart, title: '보도 비율'),
              const SizedBox(height: 12),
              BiasBar(
                left: issue.politicalDistribution.progressive,
                mid: issue.politicalDistribution.moderate,
                right: issue.politicalDistribution.conservative,
              ),
              const SizedBox(height: 24),
              for (final side in const [
                PoliticalSide.progressive,
                PoliticalSide.moderate,
                PoliticalSide.conservative,
              ])
                if ((issue.articlesBySide[side] ?? []).isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: _SideArticleGroup(
                      side: side,
                      articles: issue.articlesBySide[side]!,
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.accent),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _Surface extends StatelessWidget {
  final Widget child;

  const _Surface({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }
}

class _SideArticleGroup extends StatelessWidget {
  final PoliticalSide side;
  final List<SideArticle> articles;

  const _SideArticleGroup({required this.side, required this.articles});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${labelForSide(side)} 언론 기사',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        _Surface(
          child: Column(
            children: [
              for (var i = 0; i < articles.length; i++)
                Container(
                  padding: EdgeInsets.only(bottom: i < articles.length - 1 ? 14 : 0),
                  margin: EdgeInsets.only(bottom: i < articles.length - 1 ? 14 : 0),
                  decoration: i < articles.length - 1
                      ? const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: AppColors.border),
                          ),
                        )
                      : null,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ThumbPlaceholder(size: 52, radius: 10),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              articles[i].outlet,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              articles[i].headline,
                              style: const TextStyle(
                                fontSize: 13.5,
                                height: 1.45,
                                color: AppColors.bodyText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
