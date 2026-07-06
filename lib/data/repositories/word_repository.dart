import '../models/word.dart';

abstract class WordRepository {
  Future<List<Word>> getAllWords();

  Future<List<Word>> search(String query);

  Future<List<Word>> byCategory(int categoryId);

  Future<void> toggleFavorite(int id);

  Future<List<Word>> favorites();
}