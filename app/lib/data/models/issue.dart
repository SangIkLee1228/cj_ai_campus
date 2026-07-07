class PoliticalDistribution {
  final int conservative;
  final int moderate;
  final int progressive;

  const PoliticalDistribution({
    required this.conservative,
    required this.moderate,
    required this.progressive,
  });

  factory PoliticalDistribution.fromJson(Map<String, dynamic> json) {
    return PoliticalDistribution(
      conservative: json['conservative'] as int,
      moderate: json['moderate'] as int,
      progressive: json['progressive'] as int,
    );
  }
}

enum PoliticalSide { conservative, moderate, progressive }

PoliticalSide politicalSideFromString(String value) {
  switch (value) {
    case 'conservative':
      return PoliticalSide.conservative;
    case 'progressive':
      return PoliticalSide.progressive;
    default:
      return PoliticalSide.moderate;
  }
}

/// One outlet's quote for a given political lean, shown in the
/// "다각도 요약" (multi-angle summary) section of the issue detail screen.
class BiasQuote {
  final PoliticalSide lean;
  final String outlet;
  final String quote;

  const BiasQuote({
    required this.lean,
    required this.outlet,
    required this.quote,
  });

  factory BiasQuote.fromJson(Map<String, dynamic> json) {
    return BiasQuote(
      lean: politicalSideFromString(json['lean'] as String),
      outlet: json['outlet'] as String,
      quote: json['quote'] as String,
    );
  }
}

/// One outlet's article shown in the per-side article list.
class SideArticle {
  final String outlet;
  final String headline;

  const SideArticle({required this.outlet, required this.headline});

  factory SideArticle.fromJson(Map<String, dynamic> json) {
    return SideArticle(
      outlet: json['outlet'] as String,
      headline: json['headline'] as String,
    );
  }
}

/// One dated stage in an issue's story arc, shown in the timeline detail
/// screen's "기사 흐름" vertical timeline.
class TimelineEvent {
  final DateTime date;
  final String title;
  final String desc;
  final PoliticalDistribution bias;

  const TimelineEvent({
    required this.date,
    required this.title,
    required this.desc,
    required this.bias,
  });

  factory TimelineEvent.fromJson(Map<String, dynamic> json) {
    return TimelineEvent(
      date: DateTime.parse(json['date'] as String),
      title: json['title'] as String,
      desc: json['desc'] as String,
      bias: PoliticalDistribution.fromJson(
        json['bias'] as Map<String, dynamic>,
      ),
    );
  }
}

class Issue {
  final String id;
  final String category;
  final String title;
  final DateTime updatedAt;
  final int sources;
  final int views;
  final int stages;
  final PoliticalDistribution politicalDistribution;
  final String objectiveFact;
  final List<BiasQuote> biasQuotes;
  final Map<PoliticalSide, List<SideArticle>> articlesBySide;
  final List<TimelineEvent> timelineEvents;
  final String? timelineSummary;

  const Issue({
    required this.id,
    required this.category,
    required this.title,
    required this.updatedAt,
    required this.sources,
    required this.views,
    required this.stages,
    required this.politicalDistribution,
    required this.objectiveFact,
    required this.biasQuotes,
    required this.articlesBySide,
    this.timelineEvents = const [],
    this.timelineSummary,
  });

  factory Issue.fromJson(Map<String, dynamic> json) {
    final articlesJson = json['articlesBySide'] as Map<String, dynamic>;
    return Issue(
      id: json['id'] as String,
      category: json['category'] as String,
      title: json['title'] as String,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      sources: json['sources'] as int,
      views: json['views'] as int,
      stages: json['stages'] as int,
      politicalDistribution: PoliticalDistribution.fromJson(
        json['politicalDistribution'] as Map<String, dynamic>,
      ),
      objectiveFact: json['objectiveFact'] as String,
      biasQuotes: (json['biasQuotes'] as List<dynamic>)
          .map((e) => BiasQuote.fromJson(e as Map<String, dynamic>))
          .toList(),
      articlesBySide: articlesJson.map(
        (key, value) => MapEntry(
          politicalSideFromString(key),
          (value as List<dynamic>)
              .map((e) => SideArticle.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      ),
      timelineEvents: (json['timelineEvents'] as List<dynamic>?)
              ?.map((e) => TimelineEvent.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      timelineSummary: json['timelineSummary'] as String?,
    );
  }
}
