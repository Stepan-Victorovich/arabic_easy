import '../../data/models/gamification.dart';
import '../../data/models/statistics.dart';
import '../../data/repositories/local_gamification_repository.dart';
import '../../data/repositories/local_statistics_repository.dart';

class GamificationService {
  final LocalGamificationRepository gamificationRepository;
  final LocalStatisticsRepository statisticsRepository;

  GamificationService({
    required this.gamificationRepository,
    required this.statisticsRepository,
  });

  Future<GamificationProfile> loadProfile() => gamificationRepository.loadProfile();

  Future<Statistics> loadStatistics() => statisticsRepository.loadStatistics();

  Future<GamificationProfile> recordLessonCompletion() =>
      gamificationRepository.addXp(LocalGamificationRepository.lessonXp, lessons: 1);

  Future<GamificationProfile> recordSuccessfulReview() =>
      gamificationRepository.addXp(LocalGamificationRepository.reviewXp, reviews: 1);

  Future<GamificationProfile> setDailyGoal(int goal) =>
      gamificationRepository.setDailyGoal(goal);

  Future<void> acknowledgeNotifications() =>
      gamificationRepository.acknowledgeNotifications();

  int xpForCurrentLevel(GamificationProfile profile) =>
      LocalGamificationRepository.xpRequiredForLevel(profile.level);

  int xpForNextLevel(GamificationProfile profile) =>
      LocalGamificationRepository.xpRequiredForLevel(profile.level + 1);

  double levelProgress(GamificationProfile profile) {
    final start = xpForCurrentLevel(profile);
    final end = xpForNextLevel(profile);
    if (end <= start) return 1;
    return ((profile.xp - start) / (end - start)).clamp(0.0, 1.0);
  }
}
