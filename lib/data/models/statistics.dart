class Statistics {
  final int learnedWords;
  final int completedLessons;
  final int totalLessons;
  final double lessonCompletionPercent;
  final int currentStreak;
  final int longestStreak;
  final String lastReviewDate;
  final int reviewCount;
  final int correctReviews;
  final double accuracy;
  final int wordsLearnedToday;
  final Map<String, int> dailyReviewCounts;
  final Map<String, int> dailyLearnedCounts;
  final Map<String, int> categoryReviewCounts;
  final Map<String, int> categoryLearnedCounts;

  const Statistics({
    required this.learnedWords,
    required this.completedLessons,
    required this.totalLessons,
    required this.lessonCompletionPercent,
    required this.currentStreak,
    required this.longestStreak,
    required this.lastReviewDate,
    required this.reviewCount,
    required this.correctReviews,
    required this.accuracy,
    required this.wordsLearnedToday,
    required this.dailyReviewCounts,
    required this.dailyLearnedCounts,
    required this.categoryReviewCounts,
    required this.categoryLearnedCounts,
  });

  factory Statistics.initial() {
    return const Statistics(
      learnedWords: 0,
      completedLessons: 0,
      totalLessons: 0,
      lessonCompletionPercent: 0.0,
      currentStreak: 0,
      longestStreak: 0,
      lastReviewDate: '',
      reviewCount: 0,
      correctReviews: 0,
      accuracy: 0.0,
      wordsLearnedToday: 0,
      dailyReviewCounts: {},
      dailyLearnedCounts: {},
      categoryReviewCounts: {},
      categoryLearnedCounts: {},
    );
  }

  factory Statistics.fromJson(Map<String, dynamic> json) {
    return Statistics(
      learnedWords: json['learnedWords'] ?? 0,
      completedLessons: json['completedLessons'] ?? 0,
      totalLessons: json['totalLessons'] ?? 0,
      lessonCompletionPercent: (json['lessonCompletionPercent'] ?? 0.0) is num
          ? (json['lessonCompletionPercent'] as num).toDouble()
          : 0.0,
      currentStreak: json['currentStreak'] ?? 0,
      longestStreak: json['longestStreak'] ?? 0,
      lastReviewDate: json['lastReviewDate'] ?? '',
      reviewCount: json['reviewCount'] ?? 0,
      correctReviews: json['correctReviews'] ?? 0,
      accuracy: (json['accuracy'] ?? 0.0) is num
          ? (json['accuracy'] as num).toDouble()
          : 0.0,
      wordsLearnedToday: json['wordsLearnedToday'] ?? 0,
      dailyReviewCounts: Map<String, int>.from(
        (json['dailyReviewCounts'] ?? const {}) as Map<String, dynamic>,
      ),
      dailyLearnedCounts: Map<String, int>.from(
        (json['dailyLearnedCounts'] ?? const {}) as Map<String, dynamic>,
      ),
      categoryReviewCounts: Map<String, int>.from(
        (json['categoryReviewCounts'] ?? const {}) as Map<String, dynamic>,
      ),
      categoryLearnedCounts: Map<String, int>.from(
        (json['categoryLearnedCounts'] ?? const {}) as Map<String, dynamic>,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'learnedWords': learnedWords,
      'completedLessons': completedLessons,
      'totalLessons': totalLessons,
      'lessonCompletionPercent': lessonCompletionPercent,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'lastReviewDate': lastReviewDate,
      'reviewCount': reviewCount,
      'correctReviews': correctReviews,
      'accuracy': accuracy,
      'wordsLearnedToday': wordsLearnedToday,
      'dailyReviewCounts': dailyReviewCounts,
      'dailyLearnedCounts': dailyLearnedCounts,
      'categoryReviewCounts': categoryReviewCounts,
      'categoryLearnedCounts': categoryLearnedCounts,
    };
  }

  Statistics copyWith({
    int? learnedWords,
    int? completedLessons,
    int? totalLessons,
    int? currentStreak,
    int? longestStreak,
    String? lastReviewDate,
    int? reviewCount,
    int? correctReviews,
    double? accuracy,
    double? lessonCompletionPercent,
    int? wordsLearnedToday,
    Map<String, int>? dailyReviewCounts,
    Map<String, int>? dailyLearnedCounts,
    Map<String, int>? categoryReviewCounts,
    Map<String, int>? categoryLearnedCounts,
  }) {
    return Statistics(
      learnedWords: learnedWords ?? this.learnedWords,
      completedLessons: completedLessons ?? this.completedLessons,
      totalLessons: totalLessons ?? this.totalLessons,
      lessonCompletionPercent: lessonCompletionPercent ?? this.lessonCompletionPercent,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastReviewDate: lastReviewDate ?? this.lastReviewDate,
      reviewCount: reviewCount ?? this.reviewCount,
      correctReviews: correctReviews ?? this.correctReviews,
      accuracy: accuracy ?? this.accuracy,
      wordsLearnedToday: wordsLearnedToday ?? this.wordsLearnedToday,
      dailyReviewCounts: dailyReviewCounts ?? this.dailyReviewCounts,
      dailyLearnedCounts: dailyLearnedCounts ?? this.dailyLearnedCounts,
      categoryReviewCounts: categoryReviewCounts ?? this.categoryReviewCounts,
      categoryLearnedCounts: categoryLearnedCounts ?? this.categoryLearnedCounts,
    );
  }
}
