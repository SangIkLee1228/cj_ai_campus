import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';

class _YoutubeNewsItem {
  final String channel;
  final String title;
  final String duration;

  const _YoutubeNewsItem({
    required this.channel,
    required this.title,
    required this.duration,
  });
}

/// 임시 목업 데이터. 실제 유튜브 데이터 연동 전까지 임시로 채워 둔 목록.
const _mockMainNews = [
  _YoutubeNewsItem(
    channel: 'YTN',
    title: '코스피 5%대 폭락...시장 전문가 긴급 진단',
    duration: '8:12',
  ),
  _YoutubeNewsItem(
    channel: 'SBS 뉴스',
    title: "'프랑스 극우' 르펜, 피선거권 족쇄 풀렸다",
    duration: '5:40',
  ),
  _YoutubeNewsItem(
    channel: 'KBS 뉴스',
    title: '2028년부터 기후 공시 의무화...무엇이 달라지나',
    duration: '6:03',
  ),
  _YoutubeNewsItem(
    channel: 'JTBC 뉴스',
    title: '호르무즈 해협 긴장 고조...유가 향방은',
    duration: '7:25',
  ),
  _YoutubeNewsItem(
    channel: 'MBC 뉴스',
    title: "'광주일고 선처' 배재고 재심 청구 파문",
    duration: '4:58',
  ),
  _YoutubeNewsItem(
    channel: '연합뉴스TV',
    title: '특검, 김태효 구속영장 청구 배경은',
    duration: '9:47',
  ),
];

/// 크랩·1사에프·스브스뉴스 등 디지털 브랜드 채널의 임시 목업 데이터.
const _mockDigitalNews = [
  _YoutubeNewsItem(
    channel: '크랩',
    title: '코스피 5% 폭락, 이게 실화냐?',
    duration: '4:21',
  ),
  _YoutubeNewsItem(
    channel: '스브스뉴스',
    title: "프랑스 대선까지 남은 건 '이것'뿐?",
    duration: '3:47',
  ),
  _YoutubeNewsItem(
    channel: '1사에프',
    title: '기후 공시 의무화, 기업들 발등에 불',
    duration: '6:15',
  ),
  _YoutubeNewsItem(
    channel: '크랩',
    title: '호르무즈 해협에 무슨 일이?',
    duration: '5:02',
  ),
  _YoutubeNewsItem(
    channel: '스브스뉴스',
    title: '고3인데 프로 데뷔? 배재고 사건 총정리',
    duration: '4:40',
  ),
  _YoutubeNewsItem(
    channel: '1사에프',
    title: '특검 수사, 그래서 뭐가 문제인데',
    duration: '7:03',
  ),
];

class YoutubeScreen extends StatefulWidget {
  const YoutubeScreen({super.key});

  @override
  State<YoutubeScreen> createState() => _YoutubeScreenState();
}

class _YoutubeScreenState extends State<YoutubeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        title: const Text('영상'),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: palette.accent,
          unselectedLabelColor: palette.textMuted,
          indicatorColor: palette.accent,
          tabs: const [
            Tab(text: '뉴스'),
            Tab(text: '정보'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _YoutubeList(items: _mockMainNews),
          _YoutubeList(items: _mockDigitalNews),
        ],
      ),
    );
  }
}

class _YoutubeList extends StatelessWidget {
  final List<_YoutubeNewsItem> items;

  const _YoutubeList({required this.items});

  Future<void> _open(BuildContext context, _YoutubeNewsItem item) async {
    final uri = Uri.https('www.youtube.com', '/results', {
      'search_query': '${item.channel} ${item.title}',
    });
    final ok = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('영상을 열 수 없습니다.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return InkWell(
          onTap: () => _open(context, item),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              border: index < items.length - 1
                  ? Border(bottom: BorderSide(color: palette.border))
                  : null,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _YoutubeThumb(duration: item.duration),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.channel,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: palette.accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: palette.bodyText,
                          height: 1.4,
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
    );
  }
}

class _YoutubeThumb extends StatelessWidget {
  final String duration;

  const _YoutubeThumb({required this.duration});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Stack(
      children: [
        Container(
          width: 96,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: palette.surface1,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.smart_display_rounded,
            color: Colors.redAccent,
            size: 28,
          ),
        ),
        Positioned(
          right: 4,
          bottom: 4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(3),
            ),
            child: Text(
              duration,
              style: const TextStyle(color: Colors.white, fontSize: 9.5),
            ),
          ),
        ),
      ],
    );
  }
}
