/// One outlet's take shown in the "다각도 요약" (multi-angle summary) section.
/// 성향(진보/보수) 구분 없이 언론사별 대표 문장만 담는다.
class OutletQuote {
  final String outlet;
  final String quote;

  const OutletQuote({required this.outlet, required this.quote});

  factory OutletQuote.fromJson(Map<String, dynamic> json) {
    return OutletQuote(
      outlet: json['outlet'] as String,
      quote: json['quote'] as String,
    );
  }
}

/// One outlet's article with a link to the original source, shown in the
/// "언론사별 원문 기사" section of the issue detail screen.
class Article {
  final String outlet;
  final String headline;
  final String url;
  final String? imageUrl;

  const Article({
    required this.outlet,
    required this.headline,
    required this.url,
    this.imageUrl,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      outlet: json['outlet'] as String,
      headline: json['headline'] as String,
      url: json['url'] as String,
      imageUrl: json['imageUrl'] as String?,
    );
  }
}

/// One dated stage in an issue's story arc, shown in the timeline detail
/// screen's "기사 흐름" vertical timeline.
class TimelineEvent {
  final DateTime date;
  final String title;
  final String desc;

  const TimelineEvent({
    required this.date,
    required this.title,
    required this.desc,
  });

  factory TimelineEvent.fromJson(Map<String, dynamic> json) {
    return TimelineEvent(
      date: DateTime.parse(json['date'] as String),
      title: json['title'] as String,
      desc: json['desc'] as String,
    );
  }
}

class Issue {
  final String id;
  final String category;
  final String? imageUrl;
  final String title;
  final DateTime updatedAt;
  final int sources;
  final int views;
  final int stages;
  final String objectiveFact;
  final List<OutletQuote> outletQuotes;
  final List<Article> articles;
  final List<TimelineEvent> timelineEvents;
  final String? timelineSummary;

  const Issue({
    required this.id,
    required this.category,
    this.imageUrl,
    required this.title,
    required this.updatedAt,
    required this.sources,
    required this.views,
    required this.stages,
    required this.objectiveFact,
    required this.outletQuotes,
    required this.articles,
    this.timelineEvents = const [],
    this.timelineSummary,
  });

  factory Issue.fromJson(Map<String, dynamic> json) {
    return Issue(
      id: json['id'] as String,
      category: json['category'] as String,
      imageUrl: json['imageUrl'] as String?,
      title: json['title'] as String,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      sources: json['sources'] as int,
      views: json['views'] as int,
      stages: json['stages'] as int,
      objectiveFact: json['objectiveFact'] as String,
      outletQuotes: (json['outletQuotes'] as List<dynamic>? ?? const [])
          .map((e) => OutletQuote.fromJson(e as Map<String, dynamic>))
          .toList(),
      articles: (json['articles'] as List<dynamic>? ?? const [])
          .map((e) => Article.fromJson(e as Map<String, dynamic>))
          .toList(),
      timelineEvents: (json['timelineEvents'] as List<dynamic>?)
              ?.map((e) => TimelineEvent.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      timelineSummary: json['timelineSummary'] as String?,
    );
  }
}
