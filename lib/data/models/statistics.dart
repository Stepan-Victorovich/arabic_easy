class Statistics {
  final int learnedWords;
  final int completedLessons;
  final int streakDays;
  final int reviewCount;
  final int correctReviews;
  final double accuracy;

  const Statistics({
    required this.learnedWords,
    required this.completedLessons,
    required this.streakDays,
    required this.reviewCount,
    required this.correctReviews,
    required this.accuracy,
  });

  factory Statistics.fromJson(Map<String, dynamic> json) {
    return Statistics(
      learnedWords: json['learnedWords'],
      completedLessons: json['completedLessons'],
      streakDays: json['streakDays'],
      reviewCount: json['reviewCount'] ?? 0,
      correctReviews: json['correctReviews'] ?? 0,
      accuracy: (json['accuracy'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'learnedWords': learnedWords,
      'completedLessons': completedLessons,
      'streakDays': streakDays,
      'reviewCount': reviewCount,
      'correctReviews': correctReviews,
      'accuracy': accuracy,
    };
  }

  Statistics copyWith({
    int? learnedWords,
    int? completedLessons,
    int? streakDays,
    int? reviewCount,
    int? correctReviews,
    double? accuracy,
  }) {
    return Statistics(
      learnedWords: learnedWords ?? this.learnedWords,
      completedLessons: completedLessons ?? this.completedLessons,
      streakDays: streakDays ?? this.streakDays,
      reviewCount: reviewCount ?? this.reviewCount,
      correctReviews: correctReviews ?? this.correctReviews,
      accuracy: accuracy ?? this.accuracy,
    );
  }
}