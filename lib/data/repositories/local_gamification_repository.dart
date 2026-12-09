import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/gamification.dart';
import 'gamification_repository.dart';

class LocalGamificationRepository implements GamificationRepository {
  static const _profileKey = 'gamification_profile';

  static const lessonXp = 50;
  static const reviewXp = 10;

  static const achievements = <Achievement>[
    Achievement(id: 'first_lesson', title: 'First Steps', description: 'Complete your first lesson.', xpReward: 25),
    Achievement(id: 'first_review', title: 'Word Explorer', description: 'Complete your first successful review.', xpReward: 10),
    Achievement(id: 'ten_reviews', title: 'Review Regular', description: 'Complete 10 successful reviews.', xpReward: 50),
    Achievement(id: 'seven_day_streak', title: 'On Fire', description: 'Learn on 7 consecutive days.', xpReward: 100),
    Achievement(id: 'daily_goal', title: 'Goal Getter', description: 'Reach your daily learning goal.', xpReward: 30),
    Achievement(id: 'level_5', title: 'Arabic Apprentice', description: 'Reach level 5.', xpReward: 75),
  ];

  static int xpRequiredForLevel(int level) {
    if (level <= 1) return 0;
    var total = 0;
    for (var current = 1; current < level; current++) {
      total += 100 + (current - 1) * 50;
    }
    return total;
  }

  static int levelForXp(int xp) {
    var level = 1;
    while (xp >= xpRequiredForLevel(level + 1)) {
      level++;
    }
    return level;
  }

  @override
  Future<GamificationProfile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    var profile = raw == null
        ? GamificationProfile.initial()
        : GamificationProfile.fromJson(json.decode(raw) as Map<String, dynamic>);

    final now = DateTime.now();
    profile = _resetTodayIfNeeded(profile, now);
    await _save(profile);
    return profile;
  }

  @override
  Future<GamificationProfile> addXp(
    int amount, {
    int reviews = 0,
    int lessons = 0,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    var profile = await loadProfile();
    profile = _resetTodayIfNeeded(profile, timestamp);

    final today = _dayKey(timestamp);
    final lastActivity = profile.lastActivityDate.isEmpty
        ? null
        : DateTime.tryParse(profile.lastActivityDate);
    var currentStreak = profile.currentStreak;
    if (lastActivity == null || _dayKey(lastActivity) != today) {
      final yesterday = _dayKey(timestamp.subtract(const Duration(days: 1)));
      currentStreak = lastActivity != null && _dayKey(lastActivity) == yesterday
          ? currentStreak + 1
          : 1;
    }

    final longestStreak = currentStreak > profile.longestStreak
        ? currentStreak
        : profile.longestStreak;
    final xp = profile.xp + amount;
    final level = levelForXp(xp);

    profile = profile.copyWith(
      xp: xp,
      level: level,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      lastActivityDate: timestamp.toIso8601String(),
      todayXp: profile.todayXp + amount,
      todayReviews: profile.todayReviews + reviews,
      todayLessons: profile.todayLessons + lessons,
      totalReviews: profile.totalReviews + reviews,
      totalLessons: profile.totalLessons + lessons,
    );

    profile = _unlockAchievements(profile);
    await _save(profile);
    return profile;
  }

  @override
  Future<GamificationProfile> setDailyGoal(int goal) async {
    var profile = await loadProfile();
    profile = profile.copyWith(dailyGoal: goal.clamp(10, 500));
    await _save(profile);
    return profile;
  }

  @override
  Future<void> acknowledgeNotifications() async {
    var profile = await loadProfile();
    await _save(profile.copyWith(pendingNotificationIds: const []));
  }

  GamificationProfile _resetTodayIfNeeded(GamificationProfile profile, DateTime now) {
    final today = _dayKey(now);
    if (profile.lastActivityDate.isEmpty) {
      return profile.copyWith(todayXp: 0, todayReviews: 0, todayLessons: 0);
    }

    final last = DateTime.tryParse(profile.lastActivityDate);
    if (last == null || _dayKey(last) == today) return profile;

    var currentStreak = profile.currentStreak;
    final yesterday = _dayKey(now.subtract(const Duration(days: 1)));
    if (_dayKey(last) != yesterday) currentStreak = 0;

    return profile.copyWith(
      currentStreak: currentStreak,
      todayXp: 0,
      todayReviews: 0,
      todayLessons: 0,
    );
  }

  GamificationProfile _unlockAchievements(GamificationProfile profile) {
    final unlocked = Set<String>.from(profile.unlockedAchievementIds);
    final notifications = List<String>.from(profile.pendingNotificationIds);

    void unlock(String id) {
      if (unlocked.add(id)) notifications.add(id);
    }

    if (profile.totalLessons >= 1) unlock('first_lesson');
    if (profile.totalReviews >= 1) unlock('first_review');

    if (profile.totalReviews >= 10) unlock('ten_reviews');
    if (profile.currentStreak >= 7) unlock('seven_day_streak');
    if (profile.todayXp >= profile.dailyGoal) unlock('daily_goal');
    if (profile.level >= 5) unlock('level_5');

    return profile.copyWith(
      unlockedAchievementIds: unlocked,
      pendingNotificationIds: notifications,
    );
  }

  Future<void> _save(GamificationProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, json.encode(profile.toJson()));
  }

  static String _dayKey(DateTime date) =>
      DateTime(date.year, date.month, date.day).toIso8601String();
}
