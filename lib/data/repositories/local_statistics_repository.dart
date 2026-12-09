import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/statistics.dart';
import 'statistics_repository.dart';

class LocalStatisticsRepository implements StatisticsRepository {
  static const _statisticsKey = 'statistics_data';

  @override
  Future<Statistics> loadStatistics() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_statisticsKey);
    if (jsonString == null) {
      final initial = Statistics.initial();
      await saveStatistics(initial);
      return initial;
    }
    return Statistics.fromJson(json.decode(jsonString) as Map<String, dynamic>);
  }

  @override
  Future<void> saveStatistics(Statistics statistics) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_statisticsKey, json.encode(statistics.toJson()));
  }
}
