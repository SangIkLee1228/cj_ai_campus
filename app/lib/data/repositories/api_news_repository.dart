import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/issue.dart';
import '../models/notification_item.dart';
import '../models/scrap_entry.dart';
import '../models/user_stats.dart';
import 'mock_news_repository.dart';
import 'news_repository.dart';

/// Fetches issues from the ViewSpectrum backend (backend/api, FastAPI).
///
/// Only the issues endpoint exists on the backend so far; notifications,
/// scraps and user stats still come from the bundled mock data via
/// [MockNewsRepository] until those endpoints are built.
class ApiNewsRepository implements NewsRepository {
  ApiNewsRepository(this.baseUrl, {NewsRepository? fallback})
    : _fallback = fallback ?? MockNewsRepository();

  /// e.g. http://localhost:8000 (Android emulator: http://10.0.2.2:8000)
  final String baseUrl;
  final NewsRepository _fallback;

  @override
  Future<List<Issue>> fetchIssues() async {
    final resp = await http.get(Uri.parse('$baseUrl/issues'));
    if (resp.statusCode != 200) {
      throw Exception('GET /issues failed: HTTP ${resp.statusCode}');
    }
    final data = jsonDecode(utf8.decode(resp.bodyBytes)) as List<dynamic>;
    return data
        .map((e) => Issue.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<NotificationItem>> fetchNotifications() =>
      _fallback.fetchNotifications();

  @override
  Future<List<ScrapEntry>> fetchInitialScraps() =>
      _fallback.fetchInitialScraps();

  @override
  Future<UserStats> fetchUserStats() => _fallback.fetchUserStats();
}
