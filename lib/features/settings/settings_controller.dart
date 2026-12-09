import 'package:flutter/material.dart';

import '../../data/models/app_settings.dart';
import '../../data/models/gamification.dart';
import '../../data/models/statistics.dart';
import '../../app/theme.dart';
import 'settings_service.dart';

class SettingsController extends ChangeNotifier {
  final SettingsService service;

  AppSettings _settings = AppSettings.initial();
  GamificationProfile _gamification = GamificationProfile.initial();
  Statistics _statistics = Statistics.initial();
  bool _loading = true;

  SettingsController({required this.service});

  AppSettings get settings => _settings;
  GamificationProfile get gamification => _gamification;
  Statistics get statistics => _statistics;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _settings = await service.loadSettings();
    _gamification = await service.loadGamification();
    _statistics = await service.loadStatistics();
    _loading = false;
    notifyListeners();
  }

  Future<void> updateLanguage(AppLanguage language) async {
    _settings = await service.updateSettings(_settings.copyWith(language: language));
    notifyListeners();
  }

  Future<void> updateTheme(AppThemeChoice theme) async {
    _settings = await service.updateSettings(_settings.copyWith(theme: theme));
    appThemeChoice.value = theme;
    notifyListeners();
  }

  Future<void> updateSound(bool enabled) async {
    _settings = await service.updateSettings(_settings.copyWith(soundEnabled: enabled));
    notifyListeners();
  }

  Future<void> updateDailyGoal(int goal) async {
    final safeGoal = goal.clamp(10, 500);
    _settings = await service.updateSettings(_settings.copyWith(dailyGoalXp: safeGoal));
    _gamification = await service.loadGamification();
    notifyListeners();
  }

  Future<void> updateDisplayName(String name) async {
    final trimmed = name.trim();
    _settings = await service.updateSettings(
      _settings.copyWith(displayName: trimmed.isEmpty ? 'Learner' : trimmed),
    );
    notifyListeners();
  }

  Future<void> resetLearningProgress() async {
    await service.resetLearningProgress();
    _gamification = GamificationProfile.initial();
    _statistics = Statistics.initial();
    notifyListeners();
  }
}
