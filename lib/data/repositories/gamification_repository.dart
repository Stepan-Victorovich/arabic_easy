import '../models/gamification.dart';

abstract class GamificationRepository {
  Future<GamificationProfile> loadProfile();
  Future<GamificationProfile> addXp(int amount, {int reviews = 0, int lessons = 0, DateTime? now});
  Future<GamificationProfile> setDailyGoal(int goal);
  Future<void> acknowledgeNotifications();
}
