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

/// 백엔드 API 주소. 로컬 개발 기본값은 localhost:8000.
/// mock 데이터로 실행: flutter run --dart-define=VS_API_URL=
/// (Android 에뮬레이터에서 로컬 백엔드에 붙이려면 http://10.0.2.2:8000)
const _apiUrl = String.fromEnvironment(
  'VS_API_URL',
  defaultValue: 'http://localhost:8000',
);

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

/// 사용자가 등록한 알림 키워드. 제목에 이 단어가 포함된 기사가 올라오면
/// 알림 목록에 알림이 추가된다.
class KeywordAlertsNotifier extends StateNotifier<List<String>> {
  KeywordAlertsNotifier() : super([]);

  void add(String keyword) {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty || state.contains(trimmed)) return;
    state = [...state, trimmed];
  }

  void remove(String keyword) {
    state = state.where((k) => k != keyword).toList();
  }
}

final keywordAlertsProvider =
    StateNotifierProvider<KeywordAlertsNotifier, List<String>>((ref) {
      return KeywordAlertsNotifier();
    });

/// 매일 아침 데일리 이슈 알림을 받을지 여부.
final dailyDigestEnabledProvider = StateProvider<bool>((ref) => true);

class NotificationsNotifier extends StateNotifier<List<NotificationItem>> {
  final NewsRepository _repository;
  final Ref _ref;

  // issueId|keyword 조합. 같은 기사·키워드 조합으로 중복 알림을 만들지
  // 않기 위한 기록.
  final Set<String> _keywordAlerted = {};
  DateTime? _lastDailyDigestDate;

  NotificationsNotifier(this._repository, this._ref) : super([]) {
    _init();

    _ref.listen<AsyncValue<List<Issue>>>(issuesProvider, (previous, next) {
      final issues = next.value;
      if (issues == null) return;
      _checkKeywordAlerts(issues);
      _maybeSendDailyDigest(issues);
    }, fireImmediately: true);

    _ref.listen<List<String>>(keywordAlertsProvider, (previous, next) {
      _checkKeywordAlerts(_ref.read(issuesProvider).value ?? const []);
    });

    _ref.listen<bool>(dailyDigestEnabledProvider, (previous, next) {
      if (next) _maybeSendDailyDigest(_ref.read(issuesProvider).value ?? const []);
    });
  }

  Future<void> _init() async {
    // fetch가 완료되기 전에 키워드/데일리 다이제스트 알림이 먼저 state에
    // 쌓일 수 있으므로, 덮어쓰지 않고 뒤에 이어 붙인다.
    final initial = await _repository.fetchNotifications();
    state = [...state, ...initial];
  }

  void _checkKeywordAlerts(List<Issue> issues) {
    final keywords = _ref.read(keywordAlertsProvider);
    if (keywords.isEmpty || issues.isEmpty) return;

    final newItems = <NotificationItem>[];
    for (final issue in issues) {
      for (final keyword in keywords) {
        final key = '${issue.id}|$keyword';
        if (_keywordAlerted.contains(key)) continue;
        if (!issue.title.contains(keyword)) continue;
        _keywordAlerted.add(key);
        newItems.add(
          NotificationItem(
            id: 'keyword-$key',
            issueId: issue.id,
            title: '"$keyword" 키워드 알림',
            body: issue.title,
            timestamp: DateTime.now(),
            unread: true,
          ),
        );
      }
    }
    if (newItems.isNotEmpty) {
      state = [...newItems, ...state];
    }
  }

  void _maybeSendDailyDigest(List<Issue> issues) {
    if (!_ref.read(dailyDigestEnabledProvider) || issues.isEmpty) return;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (_lastDailyDigestDate == today) return;
    _lastDailyDigestDate = today;

    state = [
      NotificationItem(
        id: 'daily-digest-${today.toIso8601String()}',
        issueId: null,
        title: '오늘의 데일리 이슈',
        body: '오늘의 이슈 TOP 10이 도착했어요. 지금 확인해보세요.',
        timestamp: now,
        unread: true,
      ),
      ...state,
    ];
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
      return NotificationsNotifier(ref.watch(newsRepositoryProvider), ref);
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

/// 기사 화면 카테고리 탭의 기본 순서('데일리 이슈' 제외).
const kReorderableCategories = ['정치', '경제', '사회', '생활/문화', 'IT', '스포츠', '국제'];

/// 기사 화면 카테고리 탭('데일리 이슈' 제외)의 사용자 지정 순서.
class CategoryOrderNotifier extends StateNotifier<List<String>> {
  CategoryOrderNotifier() : super(List.of(kReorderableCategories));

  void reorder(int oldIndex, int newIndex) {
    final list = [...state];
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    state = list;
  }
}

final categoryOrderProvider =
    StateNotifierProvider<CategoryOrderNotifier, List<String>>((ref) {
      return CategoryOrderNotifier();
    });
