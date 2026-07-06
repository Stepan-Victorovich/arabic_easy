class Word {
  final int id;
  final String arabic;
  final String transcription;
  final String translation;
  final String example;
  final int categoryId;
  final bool favorite;

  const Word({
    required this.id,
    required this.arabic,
    required this.transcription,
    required this.translation,
    required this.example,
    required this.categoryId,
    this.favorite = false,
  });

  factory Word.fromJson(Map<String, dynamic> json) {
    return Word(
      id: json['id'],
      arabic: json['arabic'],
      transcription: json['transcription'],
      translation: json['translation'],
      example: json['example'] ?? '',
      categoryId: json['categoryId'],
      favorite: json['favorite'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'arabic': arabic,
        'transcription': transcription,
        'translation': translation,
        'example': example,
        'categoryId': categoryId,
        'favorite': favorite,
      };

  Word copyWith({
    bool? favorite,
  }) {
    return Word(
      id: id,
      arabic: arabic,
      transcription: transcription,
      translation: translation,
      example: example,
      categoryId: categoryId,
      favorite: favorite ?? this.favorite,
    );
  }
}