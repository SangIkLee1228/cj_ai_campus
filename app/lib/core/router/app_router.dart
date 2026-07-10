import 'package:go_router/go_router.dart';

import '../../features/article/article_screen.dart';
import '../../features/issue_detail/issue_detail_screen.dart';
import '../../features/mypage/category_order_screen.dart';
import '../../features/mypage/mypage_screen.dart';
import '../../features/notifications/notification_settings_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/scrap/scrap_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/timeline/timeline_detail_screen.dart';
import '../../features/timeline/timeline_screen.dart';
import '../../features/youtube/youtube_screen.dart';
import '../../shared/bottom_nav_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/timeline',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          BottomNavShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/youtube', builder: (context, state) => const YoutubeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/article', builder: (context, state) => const ArticleScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/timeline', builder: (context, state) => const TimelineScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/scrap', builder: (context, state) => const ScrapScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/mypage', builder: (context, state) => const MyPageScreen()),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/notifications/settings',
      builder: (context, state) => const NotificationSettingsScreen(),
    ),
    GoRoute(
      path: '/category-order',
      builder: (context, state) => const CategoryOrderScreen(),
    ),
    GoRoute(
      path: '/search',
      builder: (context, state) => const SearchScreen(),
    ),
    GoRoute(
      path: '/issue/:issueId',
      builder: (context, state) => IssueDetailScreen(
        issueId: state.pathParameters['issueId']!,
      ),
    ),
    GoRoute(
      path: '/timeline/:issueId',
      builder: (context, state) => TimelineDetailScreen(
        issueId: state.pathParameters['issueId']!,
      ),
    ),
  ],
);
