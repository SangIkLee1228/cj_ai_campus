import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsNotifierProvider);
    final unreadCount = notifications.where((n) => n.unread).length;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('알림'),
            if (unreadCount > 0) ...[
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 10,
                backgroundColor: AppColors.accent,
                child: Text(
                  '$unreadCount',
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(notificationsNotifierProvider.notifier).markAllRead(),
            child: const Text('모두 읽음'),
          ),
        ],
      ),
      body: notifications.isEmpty
          ? const Center(child: Text('새 알림이 없습니다.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              separatorBuilder: (_, _) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final item = notifications[index];
                return ListTile(
                  onTap: () {
                    ref
                        .read(notificationsNotifierProvider.notifier)
                        .markRead(item.id);
                    if (item.issueId != null) {
                      context.push('/issue/${item.issueId}');
                    }
                  },
                  leading: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: item.unread
                            ? AppColors.accent
                            : Colors.transparent,
                        border: item.unread
                            ? null
                            : Border.all(color: AppColors.borderStrong),
                      ),
                    ),
                  ),
                  title: Text(
                    item.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    item.body,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  trailing: Text(
                    formatRelativeTime(item.timestamp),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
