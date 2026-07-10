import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';

/// 기사 화면 카테고리 탭의 순서를 드래그해서 바꾸는 화면.
/// '데일리 이슈' 탭은 정렬 기준 등 특수한 의미를 가지므로 항상 맨 앞에
/// 고정되고, 순서 변경 대상에서 제외된다.
class CategoryOrderScreen extends ConsumerWidget {
  const CategoryOrderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final order = ref.watch(categoryOrderProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('선호 카테고리 편집')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 14, color: palette.textMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '오른쪽 손잡이를 눌러 드래그하면 기사 화면 카테고리 탭 순서가 바뀌어요. "데일리 이슈"는 항상 맨 앞에 고정돼요.',
                    style: TextStyle(fontSize: 12, color: palette.textMuted),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _PinnedTabTile(label: '데일리 이슈'),
          ),
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: order.length,
              onReorderItem: (oldIndex, newIndex) => ref
                  .read(categoryOrderProvider.notifier)
                  .reorder(oldIndex, newIndex),
              itemBuilder: (context, index) {
                final category = order[index];
                return _ReorderableTabTile(
                  key: ValueKey(category),
                  label: category,
                  index: index,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PinnedTabTile extends StatelessWidget {
  final String label;

  const _PinnedTabTile({required this.label});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: palette.surface1,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.push_pin_outlined, size: 16, color: palette.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: palette.textSecondary,
              ),
            ),
          ),
          Text('고정', style: TextStyle(fontSize: 11, color: palette.textMuted)),
        ],
      ),
    );
  }
}

class _ReorderableTabTile extends StatelessWidget {
  final String label;
  final int index;

  const _ReorderableTabTile({super.key, required this.label, required this.index});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      key: ValueKey(label),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: palette.surface2,
        border: Border.all(color: palette.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: palette.bodyText,
              ),
            ),
          ),
          ReorderableDragStartListener(
            index: index,
            child: Icon(Icons.drag_handle, color: palette.textMuted),
          ),
        ],
      ),
    );
  }
}
