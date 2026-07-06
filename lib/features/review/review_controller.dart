import 'package:flutter/material.dart';

import '../../data/models/word.dart';
import '../../data/repositories/review_repository.dart';

class ReviewController extends ChangeNotifier {
  final ReviewRepository repository;

  bool _loading = true;
  bool get loading => _loading;

  List<Word> _queue = [];
  List<Word> get queue => List.unmodifiable(_queue);

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  bool _showAnswer = false;
  bool get showAnswer => _showAnswer;

  ReviewController(this.repository);

  Word? get currentWord => _queue.isEmpty || _currentIndex >= _queue.length ? null : _queue[_currentIndex];

  Future<void> loadQueue() async {
    _loading = true;
    notifyListeners();

    await repository.initialize();
    final words = await repository.getDueWords();
    _queue = words;
    _currentIndex = 0;
    _showAnswer = false;
    _loading = false;
    notifyListeners();
  }

  void revealAnswer() {
    _showAnswer = true;
    notifyListeners();
  }

  Future<void> submit(int rating) async {
    final word = currentWord;
    if (word == null) return;
    await repository.submitReview(word.id, rating);
    _showAnswer = false;
    _currentIndex++;
    notifyListeners();
  }
}
