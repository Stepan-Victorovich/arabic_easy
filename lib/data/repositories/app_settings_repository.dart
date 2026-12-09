import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';

abstract class AppSettingsRepository {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
  Future<void> resetLearningProgress();
}

class LocalAppSettingsRepository implements AppSettingsRepository {
  static const _settingsKey = 'app_settings';

  @override
  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null) {
      final initial = AppSettings.initial();
      await save(initial);
      return initial;
    }
    return AppSettings.fromJson(json.decode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, json.encode(settings.toJson()));
  }

  @override
  Future<void> resetLearningProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('completed_lessons');
    await prefs.remove('review_progress');
    await prefs.remove('statistics_data');
    await prefs.remove('gamification_profile');
  }
}
