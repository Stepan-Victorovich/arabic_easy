class Achievement {
  final String id;
  final String title;
  final String description;
  final int xpReward;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.xpReward,
  });
}

class GamificationProfile {
  final int xp;
  final int level;
  final int currentStreak;
  final int longestStreak;
  final String lastActivityDate;
  final int dailyGoal;
  final int todayXp;
  final int todayReviews;
  final int todayLessons;
  final int totalReviews;
  final int totalLessons;
  final Set<String> unlockedAchievementIds;
  final List<String> pendingNotificationIds;

  const GamificationProfile({
    required this.xp,
    required this.level,
    required this.currentStreak,
    required this.longestStreak,
    required this.lastActivityDate,
    required this.dailyGoal,
    required this.todayXp,
    required this.todayReviews,
    required this.todayLessons,
    required this.totalReviews,
    required this.totalLessons,
    required this.unlockedAchievementIds,
    required this.pendingNotificationIds,
  });

  factory GamificationProfile.initial() {
    return const GamificationProfile(
      xp: 0,
      level: 1,
      currentStreak: 0,
      longestStreak: 0,
      lastActivityDate: '',
      dailyGoal: 50,
      todayXp: 0,
      todayReviews: 0,
      todayLessons: 0,
      totalReviews: 0,
      totalLessons: 0,
      unlockedAchievementIds: {},
      pendingNotificationIds: [],
    );
  }

  factory GamificationProfile.fromJson(Map<String, dynamic> json) {
    return GamificationProfile(
      xp: json['xp'] ?? 0,
      level: json['level'] ?? 1,
      currentStreak: json['currentStreak'] ?? 0,
      longestStreak: json['longestStreak'] ?? 0,
      lastActivityDate: json['lastActivityDate'] ?? '',
      dailyGoal: json['dailyGoal'] ?? 50,
      todayXp: json['todayXp'] ?? 0,
      todayReviews: json['todayReviews'] ?? 0,
      todayLessons: json['todayLessons'] ?? 0,
      totalReviews: json['totalReviews'] ?? 0,
      totalLessons: json['totalLessons'] ?? 0,
      unlockedAchievementIds: Set<String>.from(json['unlockedAchievementIds'] ?? const <String>[]),
      pendingNotificationIds: List<String>.from(json['pendingNotificationIds'] ?? const <String>[]),
    );
  }

  Map<String, dynamic> toJson() => {
        'xp': xp,
        'level': level,
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'lastActivityDate': lastActivityDate,
        'dailyGoal': dailyGoal,
        'todayXp': todayXp,
        'todayReviews': todayReviews,
        'todayLessons': todayLessons,
        'totalReviews': totalReviews,
        'totalLessons': totalLessons,
        'unlockedAchievementIds': unlockedAchievementIds.toList(),
        'pendingNotificationIds': pendingNotificationIds,
      };

  GamificationProfile copyWith({
    int? xp,
    int? level,
    int? currentStreak,
    int? longestStreak,
    String? lastActivityDate,
    int? dailyGoal,
    int? todayXp,
    int? todayReviews,
    int? todayLessons,
    int? totalReviews,
    int? totalLessons,
    Set<String>? unlockedAchievementIds,
    List<String>? pendingNotificationIds,
  }) {
    return GamificationProfile(
      xp: xp ?? this.xp,
      level: level ?? this.level,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastActivityDate: lastActivityDate ?? this.lastActivityDate,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      todayXp: todayXp ?? this.todayXp,
      todayReviews: todayReviews ?? this.todayReviews,
      todayLessons: todayLessons ?? this.todayLessons,
      totalReviews: totalReviews ?? this.totalReviews,
      totalLessons: totalLessons ?? this.totalLessons,
      unlockedAchievementIds: unlockedAchievementIds ?? this.unlockedAchievementIds,
      pendingNotificationIds: pendingNotificationIds ?? this.pendingNotificationIds,
    );
  }
}
