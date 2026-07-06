import '../models/progress.dart';
import '../models/word.dart';

abstract class ReviewRepository {
  Future<void> initialize();

  Future<List<Word>> getDueWords();

  Future<Progress> submitReview(int wordId, int rating);

  Future<Word?> getWord(int wordId);
}
