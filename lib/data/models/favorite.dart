class Favorite {
  final int wordId;

  const Favorite({required this.wordId});

  factory Favorite.fromJson(Map<String, dynamic> json) {
    return Favorite(wordId: json['wordId']);
  }

  Map<String, dynamic> toJson() {
    return {'wordId': wordId};
  }
}