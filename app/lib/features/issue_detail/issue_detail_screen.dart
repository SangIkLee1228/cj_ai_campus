import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';
import '../../data/models/issue.dart';
import '../../shared/surface_card.dart';
import '../../shared/news_thumb.dart';
import '../../shared/skeleton.dart';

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
    final palette = context.palette;
    final issueAsync = ref.watch(issueByIdProvider(widget.issueId));
    final scraps = ref.watch(scrapNotifierProvider);
    final isScrapped = scraps.any((entry) => entry.issueId == widget.issueId);

    return Scaffold(
      appBar: AppBar(
        title: const SizedBox.shrink(),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: '뒤로가기',
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/article'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.view_timeline_outlined),
            tooltip: '타임라인 보기',
            onPressed: () => context.push('/timeline/${widget.issueId}'),
          ),
          IconButton(
            icon: Icon(isScrapped ? Icons.bookmark : Icons.bookmark_border),
            tooltip: isScrapped ? '스크랩 해제' : '스크랩',
            onPressed: () => ref
                .read(scrapNotifierProvider.notifier)
                .toggle(widget.issueId),
          ),
          IconButton(
            icon: const Icon(Icons.ios_share),
            tooltip: '공유',
            onPressed: () {
              final issue = issueAsync.value;
              if (issue == null) return;
              _shareIssue(context, issue);
            },
          ),
        ],
      ),
      body: issueAsync.when(
        loading: () => Shimmer(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              const SkeletonBox(height: 12, width: 50),
              const SizedBox(height: 8),
              const SkeletonBox(height: 20, width: double.infinity),
              const SizedBox(height: 6),
              const SkeletonBox(height: 20, width: 200),
              const SizedBox(height: 10),
              const SkeletonBox(height: 12, width: 140),
              const SizedBox(height: 16),
              AspectRatio(
                aspectRatio: 16 / 9,
                child: SkeletonBox(radius: 14),
              ),
              const SizedBox(height: 20),
              const SkeletonBox(height: 90, width: double.infinity, radius: 14),
              const SizedBox(height: 24),
              const SkeletonBox(height: 150, width: double.infinity, radius: 14),
            ],
          ),
        ),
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
                style: TextStyle(
                  color: palette.accent,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                issue.title,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: palette.bodyText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${formatDate(issue.updatedAt)} · 언론사 ${issue.sources}곳 비교',
                style: TextStyle(
                  fontSize: 12,
                  color: palette.textMuted,
                ),
              ),
              if (issue.imageUrl != null && issue.imageUrl!.isNotEmpty) ...[
                const SizedBox(height: 16),
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: NewsThumb(
                    imageUrl: issue.imageUrl,
                    width: double.infinity,
                    height: double.infinity,
                    radius: 14,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              const _SectionHeader(icon: Icons.description_outlined, title: '객관적 팩트'),
              const SizedBox(height: 12),
              SurfaceCard(
                child: Text(
                  issue.objectiveFact,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.75,
                    color: palette.bodyText,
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
                      color: palette.surface1,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '원문 발췌',
                      style: TextStyle(fontSize: 10, color: palette.textMuted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < issue.outletQuotes.length; i++)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: i < issue.outletQuotes.length - 1 ? 14 : 0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              issue.outletQuotes[i].outlet,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: palette.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              issue.outletQuotes[i].quote,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.65,
                                color: palette.bodyText,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (issue.articles.isNotEmpty) ...[
                const SizedBox(height: 24),
                const _SectionHeader(
                  icon: Icons.article_outlined,
                  title: '언론사별 원문 기사',
                ),
                const SizedBox(height: 12),
                _ArticleLinkList(articles: issue.articles),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// 이슈를 텍스트로 공유한다. 첫 번째 원문 기사 링크가 있으면 같이 붙인다.
/// OS 공유 시트를 지원하지 않는 환경(예: 보안 컨텍스트가 아닌 웹)에서는
/// 클립보드 복사로 대체한다.
Future<void> _shareIssue(BuildContext context, Issue issue) async {
  final link = issue.articles.isNotEmpty ? '\n\n${issue.articles.first.url}' : '';
  final text = '[${issue.category}] ${issue.title}$link';

  try {
    final result = await Share.share(text, subject: issue.title);
    if (result.status == ShareResultStatus.unavailable && context.mounted) {
      await _copyShareText(context, text);
    }
  } catch (_) {
    if (context.mounted) await _copyShareText(context, text);
  }
}

Future<void> _copyShareText(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('공유 내용을 클립보드에 복사했어요.')),
  );
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: palette.accent),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// 언론사별 원문 기사 목록. 각 행을 탭하면 원문 기사를 앱 내 브라우저로 연다.
class _ArticleLinkList extends StatelessWidget {
  final List<Article> articles;

  const _ArticleLinkList({required this.articles});

  Future<void> _open(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('원문을 열 수 없습니다.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SurfaceCard(
      child: Column(
        children: [
          for (var i = 0; i < articles.length; i++)
            InkWell(
              onTap: () => _open(context, articles[i].url),
              child: Container(
                padding: EdgeInsets.only(
                  top: i == 0 ? 0 : 14,
                  bottom: i < articles.length - 1 ? 14 : 0,
                ),
                decoration: i < articles.length - 1
                    ? BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: palette.border),
                        ),
                      )
                    : null,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    NewsThumb(
                      imageUrl: articles[i].imageUrl,
                      size: 52,
                      radius: 10,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            articles[i].outlet,
                            style: TextStyle(
                              fontSize: 11,
                              color: palette.textMuted,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            articles[i].headline,
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.45,
                              color: palette.bodyText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.open_in_new,
                      size: 16,
                      color: palette.textMuted,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
