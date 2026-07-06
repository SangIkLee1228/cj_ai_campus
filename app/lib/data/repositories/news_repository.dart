import '../models/issue.dart';
import '../models/notification_item.dart';
import '../models/scrap_entry.dart';
import '../models/user_stats.dart';

abstract class NewsRepository {
  Future<List<Issue>> fetchIssues();
  Future<List<NotificationItem>> fetchNotifications();
  Future<List<ScrapEntry>> fetchInitialScraps();
  Future<UserStats> fetchUserStats();
}
