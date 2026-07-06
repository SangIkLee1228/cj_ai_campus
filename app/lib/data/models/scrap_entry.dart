class ScrapEntry {
  final String issueId;
  final DateTime savedAt;

  const ScrapEntry({required this.issueId, required this.savedAt});

  factory ScrapEntry.fromJson(Map<String, dynamic> json) {
    return ScrapEntry(
      issueId: json['issueId'] as String,
      savedAt: DateTime.parse(json['savedAt'] as String),
    );
  }
}
