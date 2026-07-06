class Progress {
  final int wordId;
  final int level;
  final double easeFactor;
  final int intervalDays;
  final DateTime lastReviewed;
  final DateTime nextReview;

  const Progress({
    required this.wordId,
    required this.level,
    required this.easeFactor,
    required this.intervalDays,
    required this.lastReviewed,
    required this.nextReview,
  });

  factory Progress.fromJson(Map<String, dynamic> json) {
    return Progress(
      wordId: json['wordId'],
      level: json['level'],
      easeFactor: (json['easeFactor'] as num).toDouble(),
      intervalDays: json['intervalDays'],
      lastReviewed: DateTime.parse(json['lastReviewed']),
      nextReview: DateTime.parse(json['nextReview']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'wordId': wordId,
      'level': level,
      'easeFactor': easeFactor,
      'intervalDays': intervalDays,
      'lastReviewed': lastReviewed.toIso8601String(),
      'nextReview': nextReview.toIso8601String(),
    };
  }

  Progress copyWith({
    int? level,
    double? easeFactor,
    int? intervalDays,
    DateTime? lastReviewed,
    DateTime? nextReview,
  }) {
    return Progress(
      wordId: wordId,
      level: level ?? this.level,
      easeFactor: easeFactor ?? this.easeFactor,
      intervalDays: intervalDays ?? this.intervalDays,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      nextReview: nextReview ?? this.nextReview,
    );
  }
}