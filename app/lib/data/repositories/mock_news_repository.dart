import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/issue.dart';
import '../models/notification_item.dart';
import '../models/scrap_entry.dart';
import '../models/user_stats.dart';
import 'news_repository.dart';

/// Reads mock data bundled under assets/mock/*.json.
/// Swap this implementation for a real API client in a later phase —
/// the [NewsRepository] interface stays the same.
class MockNewsRepository implements NewsRepository {
  Future<dynamic> _loadJson(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    return jsonDecode(raw);
  }

  @override
  Future<List<Issue>> fetchIssues() async {
    final data = await _loadJson('assets/mock/issues.json') as List<dynamic>;
    return data
        .map((e) => Issue.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<NotificationItem>> fetchNotifications() async {
    final data =
        await _loadJson('assets/mock/notifications.json') as List<dynamic>;
    return data
        .map((e) => NotificationItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<ScrapEntry>> fetchInitialScraps() async {
    final data = await _loadJson('assets/mock/scraps.json') as List<dynamic>;
    return data
        .map((e) => ScrapEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<UserStats> fetchUserStats() async {
    final data =
        await _loadJson('assets/mock/user_stats.json') as Map<String, dynamic>;
    return UserStats.fromJson(data);
  }
}
