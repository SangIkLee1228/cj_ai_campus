import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addKeyword() {
    ref.read(keywordAlertsProvider.notifier).add(_controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final keywords = ref.watch(keywordAlertsProvider);
    final dailyDigestEnabled = ref.watch(dailyDigestEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('알림 설정')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          const Text(
            '데일리 이슈 알림',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '매일 아침 오늘의 데일리 이슈 TOP 10을 알림으로 받아요.',
            style: TextStyle(fontSize: 12, color: palette.textMuted),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('매일 아침 알림 받기'),
            value: dailyDigestEnabled,
            onChanged: (value) =>
                ref.read(dailyDigestEnabledProvider.notifier).state = value,
          ),
          const SizedBox(height: 20),
          Divider(height: 1, color: palette.border),
          const SizedBox(height: 20),
          const Text(
            '키워드 알림',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '등록한 단어가 제목에 포함된 기사가 올라오면 알림을 보내드려요.',
            style: TextStyle(fontSize: 12, color: palette.textMuted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: '알림받을 단어 입력',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: palette.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: palette.accent),
                    ),
                  ),
                  onSubmitted: (_) => _addKeyword(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _addKeyword,
                child: const Text('추가'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (keywords.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  '등록된 키워드가 없어요.',
                  style: TextStyle(fontSize: 12.5, color: palette.textMuted),
                ),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final keyword in keywords)
                  Chip(
                    label: Text(keyword),
                    backgroundColor: palette.surface1,
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () =>
                        ref.read(keywordAlertsProvider.notifier).remove(keyword),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
