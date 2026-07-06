import '../datasource/json_loader.dart';
import '../models/word.dart';
import 'word_repository.dart';

class LocalWordRepository implements WordRepository {
  final JsonLoader loader;

  LocalWordRepository(this.loader);

  List<Word> _cache = [];

  @override
  Future<List<Word>> getAllWords() async {
    if (_cache.isNotEmpty) return _cache;

    final data = await loader.load("assets/data/words.json");

    _cache = data
        .map((e) => Word.fromJson(e as Map<String, dynamic>))
        .toList();

    return _cache;
  }

  @override
  Future<List<Word>> search(String query) async {
    final words = await getAllWords();

    return words.where((w) {
      return w.translation.toLowerCase().contains(query.toLowerCase()) ||
          w.arabic.contains(query) ||
          w.transcription.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  @override
  Future<List<Word>> byCategory(int categoryId) async {
    final words = await getAllWords();

    return words.where((e) => e.categoryId == categoryId).toList();
  }

  @override
  Future<void> toggleFavorite(int id) async {
    final index = _cache.indexWhere((e) => e.id == id);

    if (index == -1) return;

    _cache[index] =
        _cache[index].copyWith(favorite: !_cache[index].favorite);
  }

  @override
  Future<List<Word>> favorites() async {
    final words = await getAllWords();

    return words.where((e) => e.favorite).toList();
  }
}