class Progress {
  final int wordId;
  final int level;
  final DateTime lastReviewed;

  const Progress({
    required this.wordId,
    required this.level,
    required this.lastReviewed,
  });

  factory Progress.fromJson(Map<String, dynamic> json) {
    return Progress(
      wordId: json['wordId'],
      level: json['level'],
      lastReviewed: DateTime.parse(json['lastReviewed']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'wordId': wordId,
      'level': level,
      'lastReviewed': lastReviewed.toIso8601String(),
    };
  }
}