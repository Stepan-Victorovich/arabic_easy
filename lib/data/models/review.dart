class Review {
  final int wordId;
  final bool correct;
  final DateTime date;

  const Review({
    required this.wordId,
    required this.correct,
    required this.date,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      wordId: json['wordId'],
      correct: json['correct'],
      date: DateTime.parse(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'wordId': wordId,
      'correct': correct,
      'date': date.toIso8601String(),
    };
  }
}