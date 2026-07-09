import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/issue_card.dart';
import '../../shared/skeleton.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final issuesAsync = ref.watch(issuesProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: '검색어를 입력하세요',
            border: InputBorder.none,
          ),
          onChanged: (value) => setState(() => _query = value.trim()),
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: '지우기',
              onPressed: () => setState(() {
                _controller.clear();
                _query = '';
              }),
            ),
        ],
      ),
      body: issuesAsync.when(
        loading: () => Shimmer(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: List.generate(
              6,
              (i) => IssueCardSkeleton(showBottomBorder: i < 5),
            ),
          ),
        ),
        error: (err, _) => Center(child: Text('불러오기 실패: $err')),
        data: (issues) {
          if (_query.isEmpty) {
            return Center(
              child: Text(
                '검색어를 입력해 뉴스를 찾아보세요.',
                style: TextStyle(color: palette.textMuted),
              ),
            );
          }
          final queryLower = _query.toLowerCase();
          final results = issues
              .where((issue) => issue.title.toLowerCase().contains(queryLower))
              .toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
          if (results.isEmpty) {
            return Center(
              child: Text(
                '"$_query"에 대한 검색 결과가 없습니다.',
                style: TextStyle(color: palette.textMuted),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: results.length,
            itemBuilder: (context, index) {
              final issue = results[index];
              return IssueCard(
                issue: issue,
                showBottomBorder: index < results.length - 1,
                onTap: () => context.push('/issue/${issue.id}'),
              );
            },
          );
        },
      ),
    );
  }
}
