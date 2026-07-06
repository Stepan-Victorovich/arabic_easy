import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/statistics.dart';

class LocalStatisticsRepository {
  static const _statisticsKey = 'statistics_data';
  static const _streakKey = 'statistics_streak';

  Future<Statistics> loadStatistics() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_statisticsKey);
    if (jsonString == null) {
      final initial = Statistics(
        learnedWords: 0,
        completedLessons: 0,
        streakDays: 0,
        reviewCount: 0,
        correctReviews: 0,
        accuracy: 0.0,
      );
      await saveStatistics(initial);
      return initial;
    }
    return Statistics.fromJson(json.decode(jsonString) as Map<String, dynamic>);
  }

  Future<void> saveStatistics(Statistics statistics) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_statisticsKey, json.encode(statistics.toJson()));
  }

  Future<int> loadStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_streakKey) ?? 0;
  }

  Future<void> saveStreak(int streakDays) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_streakKey, streakDays);
  }
}
