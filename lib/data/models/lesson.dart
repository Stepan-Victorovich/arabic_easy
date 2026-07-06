class Lesson {
  final int id;
  final String title;
  final String description;
  final List<int> words;
  final bool completed;

  const Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.words,
    this.completed = false,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      words: List<int>.from(json['words']),
      completed: json['completed'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'words': words,
        'completed': completed,
      };

  Lesson copyWith({
    bool? completed,
  }) {
    return Lesson(
      id: id,
      title: title,
      description: description,
      words: words,
      completed: completed ?? this.completed,
    );
  }
}