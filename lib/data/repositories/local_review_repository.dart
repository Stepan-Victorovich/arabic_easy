import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/progress.dart';
import '../models/word.dart';
import '../repositories/review_repository.dart';
import '../repositories/word_repository.dart';
import 'local_statistics_repository.dart';
import 'local_gamification_repository.dart';

class LocalReviewRepository implements ReviewRepository {
  static const _progressKey = 'review_progress';

  final WordRepository wordRepository;
  final LocalStatisticsRepository statisticsRepository;
  final LocalGamificationRepository gamificationRepository;
  Map<int, Progress> _progressMap = {};

  LocalReviewRepository(
    this.wordRepository,
    this.statisticsRepository, {
    LocalGamificationRepository? gamificationRepository,
  }) : gamificationRepository = gamificationRepository ?? LocalGamificationRepository();

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_progressKey);
    if (jsonString == null) {
      _progressMap = {};
      return;
    }
    final data = json.decode(jsonString) as Map<String, dynamic>;
    _progressMap = data.map((key, value) => MapEntry(
          int.parse(key),
          Progress.fromJson(value as Map<String, dynamic>),
        ));
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = _progressMap.map((key, value) => MapEntry(key.toString(), value.toJson()));
    await prefs.setString(_progressKey, json.encode(payload));
  }

  @override
  Future<void> initialize() async {
    await _loadProgress();
  }

  @override
  Future<Word?> getWord(int wordId) async {
    final words = await wordRepository.getAllWords();
    final matches = words.where((word) => word.id == wordId);
    return matches.isEmpty ? null : matches.first;
  }

  @override
  Future<List<Word>> getDueWords() async {
    final now = DateTime.now();
    final words = await wordRepository.getAllWords();
    final due = <Word>[];
    for (final word in words) {
      final progress = _progressMap[word.id];
      if (progress == null || progress.nextReview.isBefore(now) || progress.nextReview.isAtSameMomentAs(now)) {
        due.add(word);
      }
    }
    return due;
  }

  @override
  Future<Progress> submitReview(int wordId, int rating) async {
    final now = DateTime.now();
    final oldProgress = _progressMap[wordId];
    final updated = _calculateProgress(oldProgress, now, rating, wordId);
    _progressMap[wordId] = updated;
    await _saveProgress();
    await _updateStatistics(wordId, oldProgress, rating);
    if (rating >= 3) {
      await gamificationRepository.addXp(
        LocalGamificationRepository.reviewXp,
        reviews: 1,
      );
    }
    return updated;
  }

  Progress _calculateProgress(Progress? previous, DateTime now, int rating, int wordId) {
    const minEase = 1.3;
    if (previous == null) {
      final easeFactor = 2.5;
      final intervalDays = rating == 0 ? 0 : (rating == 2 ? 3 : (rating == 3 ? 6 : 10));
      return Progress(
        wordId: wordId,
        level: 1,
        easeFactor: easeFactor,
        intervalDays: intervalDays,
        lastReviewed: now,
        nextReview: now.add(Duration(days: intervalDays)),
      );
    }

    if (rating == 0) {
      return previous.copyWith(
        level: 1,
        intervalDays: 1,
        lastReviewed: now,
        nextReview: now.add(const Duration(days: 1)),
      );
    }

    final easeFactor = (previous.easeFactor + (0.1 - (4 - rating) * (0.08 + (4 - rating) * 0.02))).clamp(minEase, 2.5);
    final intervalDays = (rating == 2)
        ? (previous.intervalDays * 1.2).ceil()
        : (rating == 3)
            ? (previous.intervalDays * easeFactor).ceil()
            : (previous.intervalDays * easeFactor * 1.3).ceil();

    return previous.copyWith(
      level: previous.level + 1,
      easeFactor: easeFactor,
      intervalDays: intervalDays,
      lastReviewed: now,
      nextReview: now.add(Duration(days: intervalDays)),
    );
  }

  Future<void> _updateStatistics(int wordId, Progress? previous, int rating) async {
    final stats = await statisticsRepository.loadStatistics();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = today.toIso8601String();

    final lastReview = stats.lastReviewDate.isNotEmpty
        ? DateTime.tryParse(stats.lastReviewDate)
        : null;
    final lastReviewOnly = lastReview != null
        ? DateTime(lastReview.year, lastReview.month, lastReview.day)
        : null;

    final yesterday = today.subtract(const Duration(days: 1));
    final currentStreak = lastReviewOnly == today
        ? stats.currentStreak
        : lastReviewOnly == yesterday
            ? stats.currentStreak + 1
            : 1;
    final longestStreak = currentStreak > stats.longestStreak ? currentStreak : stats.longestStreak;

    final dailyReviewCounts = Map<String, int>.from(stats.dailyReviewCounts);
    dailyReviewCounts[todayKey] = (dailyReviewCounts[todayKey] ?? 0) + 1;

    final dailyLearnedCounts = Map<String, int>.from(stats.dailyLearnedCounts);
    final isNewWord = previous == null && rating >= 3;
    if (isNewWord) {
      dailyLearnedCounts[todayKey] = (dailyLearnedCounts[todayKey] ?? 0) + 1;
    }

    final categoryReviewCounts = Map<String, int>.from(stats.categoryReviewCounts);
    final categoryLearnedCounts = Map<String, int>.from(stats.categoryLearnedCounts);
    final word = await getWord(wordId);
    final categoryKey = word != null ? 'Category ${word.categoryId}' : 'Uncategorized';
    categoryReviewCounts[categoryKey] = (categoryReviewCounts[categoryKey] ?? 0) + 1;
    if (isNewWord) {
      categoryLearnedCounts[categoryKey] = (categoryLearnedCounts[categoryKey] ?? 0) + 1;
    }

    final reviewCount = stats.reviewCount + 1;
    final correctReviews = stats.correctReviews + (rating >= 3 ? 1 : 0);
    final learnedWords = isNewWord ? stats.learnedWords + 1 : stats.learnedWords;
    final accuracy = reviewCount > 0 ? correctReviews / reviewCount : 0.0;

    await statisticsRepository.saveStatistics(
      stats.copyWith(
        learnedWords: learnedWords,
        reviewCount: reviewCount,
        correctReviews: correctReviews,
        accuracy: accuracy,
        currentStreak: currentStreak,
        longestStreak: longestStreak,
        lastReviewDate: now.toIso8601String(),
        wordsLearnedToday: isNewWord ? stats.wordsLearnedToday + 1 : stats.wordsLearnedToday,
        dailyReviewCounts: dailyReviewCounts,
        dailyLearnedCounts: dailyLearnedCounts,
        categoryReviewCounts: categoryReviewCounts,
        categoryLearnedCounts: categoryLearnedCounts,
      ),
    );
  }
}
