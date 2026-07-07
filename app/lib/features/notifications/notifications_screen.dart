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
    final palette = context.palette;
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
                backgroundColor: palette.accent,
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
          ? const Center(child: Text('알림이 없습니다'))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final item = notifications[index];
                return InkWell(
                  onTap: () {
                    ref
                        .read(notificationsNotifierProvider.notifier)
                        .markRead(item.id);
                    if (item.issueId != null) {
                      context.push('/issue/${item.issueId}');
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      border: index < notifications.length - 1
                          ? Border(
                              bottom: BorderSide(color: palette.border),
                            )
                          : null,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: item.unread
                                  ? palette.accent
                                  : Colors.transparent,
                              border: item.unread
                                  ? null
                                  : Border.all(color: palette.borderStrong),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: item.unread
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: palette.bodyText,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    formatRelativeTime(item.timestamp),
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: palette.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.body,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  height: 1.55,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
