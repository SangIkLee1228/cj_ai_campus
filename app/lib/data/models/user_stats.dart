import 'package:flutter/material.dart';

class SectionStat {
  final String label;
  final int pct;
  final Color color;

  const SectionStat({
    required this.label,
    required this.pct,
    required this.color,
  });

  factory SectionStat.fromJson(Map<String, dynamic> json) {
    return SectionStat(
      label: json['label'] as String,
      pct: json['pct'] as int,
      color: Color(int.parse((json['color'] as String).substring(1), radix: 16) | 0xFF000000),
    );
  }
}

class DailyPoint {
  final String label;
  final int value;

  const DailyPoint({required this.label, required this.value});

  factory DailyPoint.fromJson(Map<String, dynamic> json) {
    return DailyPoint(
      label: json['label'] as String,
      value: json['value'] as int,
    );
  }
}

class UserStatsPeriod {
  final int totalViewed;
  final String description;
  final List<DailyPoint> dailyTrend;
  final List<SectionStat> sectionBreakdown;
  final List<int> hourlyBar;
  final String peakLabel;

  const UserStatsPeriod({
    required this.totalViewed,
    required this.description,
    required this.dailyTrend,
    required this.sectionBreakdown,
    required this.hourlyBar,
    required this.peakLabel,
  });

  factory UserStatsPeriod.fromJson(Map<String, dynamic> json) {
    return UserStatsPeriod(
      totalViewed: json['totalViewed'] as int,
      description: json['description'] as String,
      dailyTrend: (json['dailyTrend'] as List<dynamic>)
          .map((e) => DailyPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      sectionBreakdown: (json['sectionBreakdown'] as List<dynamic>)
          .map((e) => SectionStat.fromJson(e as Map<String, dynamic>))
          .toList(),
      hourlyBar: (json['hourlyBar'] as List<dynamic>).map((e) => e as int).toList(),
      peakLabel: json['peakLabel'] as String,
    );
  }
}

class UserStats {
  final String nickname;
  final String loginProvider;
  final UserStatsPeriod oneMonth;
  final UserStatsPeriod threeMonths;

  const UserStats({
    required this.nickname,
    required this.loginProvider,
    required this.oneMonth,
    required this.threeMonths,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      nickname: json['nickname'] as String,
      loginProvider: json['loginProvider'] as String,
      oneMonth: UserStatsPeriod.fromJson(json['oneMonth'] as Map<String, dynamic>),
      threeMonths: UserStatsPeriod.fromJson(json['threeMonths'] as Map<String, dynamic>),
    );
  }
}
