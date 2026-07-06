class Statistics {
  final int learnedWords;
  final int completedLessons;
  final int streakDays;
  final double accuracy;

  const Statistics({
    required this.learnedWords,
    required this.completedLessons,
    required this.streakDays,
    required this.accuracy,
  });

  factory Statistics.fromJson(Map<String, dynamic> json) {
    return Statistics(
      learnedWords: json['learnedWords'],
      completedLessons: json['completedLessons'],
      streakDays: json['streakDays'],
      accuracy: (json['accuracy'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'learnedWords': learnedWords,
      'completedLessons': completedLessons,
      'streakDays': streakDays,
      'accuracy': accuracy,
    };
  }
}