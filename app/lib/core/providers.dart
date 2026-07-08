import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/issue.dart';
import '../data/models/notification_item.dart';
import '../data/models/scrap_entry.dart';
import '../data/models/user_stats.dart';
import '../data/models/view_history_entry.dart';
import '../data/repositories/api_news_repository.dart';
import '../data/repositories/mock_news_repository.dart';
import '../data/repositories/news_repository.dart';

/// 백엔드 API 주소. 비어 있으면 번들된 mock 데이터를 사용한다.
/// 실제 데이터로 실행: flutter run --dart-define=VS_API_URL=http://localhost:8000
/// (Android 에뮬레이터에서는 http://10.0.2.2:8000)
const _apiUrl = String.fromEnvironment('VS_API_URL');

final newsRepositoryProvider = Provider<NewsRepository>((ref) {
  if (_apiUrl.isNotEmpty) return ApiNewsRepository(_apiUrl);
  return MockNewsRepository();
});

final issuesProvider = FutureProvider<List<Issue>>((ref) {
  return ref.watch(newsRepositoryProvider).fetchIssues();
});

final issueByIdProvider = Provider.family<AsyncValue<Issue?>, String>((
  ref,
  issueId,
) {
  final issues = ref.watch(issuesProvider);
  return issues.whenData((list) {
    for (final issue in list) {
      if (issue.id == issueId) return issue;
    }
    return null;
  });
});

final userStatsProvider = FutureProvider<UserStats>((ref) {
  return ref.watch(newsRepositoryProvider).fetchUserStats();
});

class ScrapNotifier extends StateNotifier<List<ScrapEntry>> {
  final NewsRepository _repository;

  ScrapNotifier(this._repository) : super([]) {
    _init();
  }

  Future<void> _init() async {
    state = await _repository.fetchInitialScraps();
  }

  bool isScrapped(String issueId) =>
      state.any((entry) => entry.issueId == issueId);

  void toggle(String issueId) {
    if (isScrapped(issueId)) {
      state = state.where((entry) => entry.issueId != issueId).toList();
    } else {
      state = [
        ...state,
        ScrapEntry(issueId: issueId, savedAt: DateTime.now()),
      ];
    }
  }
}

final scrapNotifierProvider =
    StateNotifierProvider<ScrapNotifier, List<ScrapEntry>>((ref) {
      return ScrapNotifier(ref.watch(newsRepositoryProvider));
    });

class NotificationsNotifier extends StateNotifier<List<NotificationItem>> {
  final NewsRepository _repository;

  NotificationsNotifier(this._repository) : super([]) {
    _init();
  }

  Future<void> _init() async {
    state = await _repository.fetchNotifications();
  }

  void markRead(String id) {
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(unread: false) else item,
    ];
  }

  void markAllRead() {
    state = [for (final item in state) item.copyWith(unread: false)];
  }
}

final notificationsNotifierProvider =
    StateNotifierProvider<NotificationsNotifier, List<NotificationItem>>((
      ref,
    ) {
      return NotificationsNotifier(ref.watch(newsRepositoryProvider));
    });

class ViewHistoryNotifier extends StateNotifier<List<ViewHistoryEntry>> {
  ViewHistoryNotifier() : super([]);

  void recordView(String issueId) {
    final withoutIssue = state
        .where((entry) => entry.issueId != issueId)
        .toList();
    state = [
      ViewHistoryEntry(issueId: issueId, viewedAt: DateTime.now()),
      ...withoutIssue,
    ];
  }
}

final viewHistoryProvider =
    StateNotifierProvider<ViewHistoryNotifier, List<ViewHistoryEntry>>((ref) {
      return ViewHistoryNotifier();
    });

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);
