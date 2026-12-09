import '../../data/models/app_settings.dart';
import '../../data/models/gamification.dart';
import '../../data/models/statistics.dart';
import '../../data/repositories/app_settings_repository.dart';
import '../../data/repositories/local_gamification_repository.dart';
import '../../data/repositories/local_statistics_repository.dart';

class SettingsService {
  final AppSettingsRepository settingsRepository;
  final LocalGamificationRepository gamificationRepository;
  final LocalStatisticsRepository statisticsRepository;

  SettingsService({
    required this.settingsRepository,
    required this.gamificationRepository,
    required this.statisticsRepository,
  });

  Future<AppSettings> loadSettings() async {
    final settings = await settingsRepository.load();
    final gamification = await gamificationRepository.loadProfile();
    if (gamification.dailyGoal != settings.dailyGoalXp) {
      await gamificationRepository.setDailyGoal(settings.dailyGoalXp);
    }
    return settings;
  }

  Future<AppSettings> updateSettings(AppSettings settings) async {
    await settingsRepository.save(settings);
    await gamificationRepository.setDailyGoal(settings.dailyGoalXp);
    return settings;
  }

  Future<GamificationProfile> loadGamification() => gamificationRepository.loadProfile();
  Future<Statistics> loadStatistics() => statisticsRepository.loadStatistics();

  Future<void> resetLearningProgress() async {
    await settingsRepository.resetLearningProgress();
  }
}
