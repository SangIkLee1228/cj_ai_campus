import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';
import '../../data/models/issue.dart';
import '../../shared/skeleton.dart';
import '../../shared/thumb_placeholder.dart';

enum _ScrapTab { scrap, history }

class ScrapScreen extends ConsumerStatefulWidget {
  const ScrapScreen({super.key});

  @override
  ConsumerState<ScrapScreen> createState() => _ScrapScreenState();
}

class _ScrapScreenState extends ConsumerState<ScrapScreen> {
  _ScrapTab _tab = _ScrapTab.scrap;

  @override
  Widget build(BuildContext context) {
    final issuesAsync = ref.watch(issuesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('스크랩'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _TabChip(
                  label: '스크랩',
                  selected: _tab == _ScrapTab.scrap,
                  onTap: () => setState(() => _tab = _ScrapTab.scrap),
                ),
                const SizedBox(width: 8),
                _TabChip(
                  label: '히스토리',
                  selected: _tab == _ScrapTab.history,
                  onTap: () => setState(() => _tab = _ScrapTab.history),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: issuesAsync.when(
              loading: () => Shimmer(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                  children: List.generate(
                    6,
                    (i) => _FlatRowSkeleton(showBottomBorder: i < 5),
                  ),
                ),
              ),
              error: (err, _) => Center(child: Text('불러오기 실패: $err')),
              data: (issues) {
                final issueById = {for (final issue in issues) issue.id: issue};
                return _tab == _ScrapTab.scrap
                    ? _ScrapList(issueById: issueById)
                    : _HistoryList(issueById: issueById);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: selected ? palette.bgAccent : Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? palette.accent : palette.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _ScrapList extends ConsumerWidget {
  final Map<String, Issue> issueById;

  const _ScrapList({required this.issueById});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final scraps = ref.watch(scrapNotifierProvider);
    final entries = [...scraps]
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));

    if (entries.isEmpty) {
      return const Center(child: Text('저장한 이슈가 없습니다.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final issue = issueById[entry.issueId];
        if (issue == null) return const SizedBox.shrink();

        return _FlatRow(
          onTap: () => context.push('/issue/${issue.id}'),
          showBottomBorder: index < entries.length - 1,
          category: issue.category,
          title: issue.title,
          meta: '${formatDate(entry.savedAt)} 스크랩',
          trailing: IconButton(
            icon: Icon(Icons.bookmark, color: palette.accent),
            tooltip: '스크랩 해제',
            onPressed: () =>
                ref.read(scrapNotifierProvider.notifier).toggle(issue.id),
          ),
        );
      },
    );
  }
}

class _HistoryList extends ConsumerWidget {
  final Map<String, Issue> issueById;

  const _HistoryList({required this.issueById});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(viewHistoryProvider);

    if (history.isEmpty) {
      return const Center(child: Text('열람한 이슈가 없습니다.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final entry = history[index];
        final issue = issueById[entry.issueId];
        if (issue == null) return const SizedBox.shrink();

        return _FlatRow(
          onTap: () => context.push('/issue/${issue.id}'),
          showBottomBorder: index < history.length - 1,
          title: issue.title,
          meta: '${formatRelativeTime(entry.viewedAt)} 조회',
        );
      },
    );
  }
}

class _FlatRow extends StatelessWidget {
  final VoidCallback onTap;
  final bool showBottomBorder;
  final String? category;
  final String title;
  final String meta;
  final Widget? trailing;

  const _FlatRow({
    required this.onTap,
    required this.showBottomBorder,
    this.category,
    required this.title,
    required this.meta,
    this.trailing,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ThumbPlaceholder(size: 58, radius: 11),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (category != null) ...[
                    Text(
                      category!,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: palette.accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                      color: palette.bodyText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    meta,
                    style: TextStyle(fontSize: 10.5, color: palette.textMuted),
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// [_FlatRow]와 같은 모양의 로딩 placeholder.
class _FlatRowSkeleton extends StatelessWidget {
  final bool showBottomBorder;

  const _FlatRowSkeleton({required this.showBottomBorder});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        border: showBottomBorder
            ? Border(bottom: BorderSide(color: palette.border))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SkeletonBox(width: 58, height: 58, radius: 11),
          SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(height: 10.5, width: 50),
                SizedBox(height: 6),
                SkeletonBox(height: 14, width: double.infinity),
                SizedBox(height: 6),
                SkeletonBox(height: 10.5, width: 90),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
