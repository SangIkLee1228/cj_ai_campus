import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';
import '../../data/models/issue.dart';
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
              loading: () => const Center(child: CircularProgressIndicator()),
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.bgAccent : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? AppColors.accent : AppColors.textMuted,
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
    final scraps = ref.watch(scrapNotifierProvider);
    final entries = [...scraps]
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));

    if (entries.isEmpty) {
      return const Center(child: Text('저장한 이슈가 없습니다.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final issue = issueById[entry.issueId];
        if (issue == null) return const SizedBox.shrink();

        return Card(
          child: ListTile(
            onTap: () => context.push('/issue/${issue.id}'),
            leading: const ThumbPlaceholder(size: 48, radius: 8),
            title: Text(
              issue.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${issue.category} · ${formatDate(entry.savedAt)} 스크랩',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.bookmark, color: AppColors.accent),
              onPressed: () =>
                  ref.read(scrapNotifierProvider.notifier).toggle(issue.id),
            ),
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

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: history.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final entry = history[index];
        final issue = issueById[entry.issueId];
        if (issue == null) return const SizedBox.shrink();

        return Card(
          child: ListTile(
            onTap: () => context.push('/issue/${issue.id}'),
            leading: const ThumbPlaceholder(size: 48, radius: 8),
            title: Text(
              issue.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${issue.category} · ${formatRelativeTime(entry.viewedAt)} 열람',
            ),
          ),
        );
      },
    );
  }
}
