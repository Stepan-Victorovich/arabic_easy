import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/local_gamification_repository.dart';
import '../../data/repositories/local_statistics_repository.dart';
import '../../shared/widgets/gamification_card.dart';
import 'gamification_controller.dart';
import 'gamification_service.dart';

class GamificationScreen extends StatelessWidget {
  const GamificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GamificationController(
        service: GamificationService(
          gamificationRepository: LocalGamificationRepository(),
          statisticsRepository: LocalStatisticsRepository(),
        ),
      )..load(),
      child: const _GamificationBody(),
    );
  }
}

class _GamificationBody extends StatelessWidget {
  const _GamificationBody();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GamificationController>();
    final profile = controller.profile;

    if (!controller.loading && profile.pendingNotificationIds.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!context.mounted) return;
        final achievementIds = profile.pendingNotificationIds;
        final names = achievementIds
            .map((id) => LocalGamificationRepository.achievements
                .where((achievement) => achievement.id == id)
                .map((achievement) => achievement.title)
                .firstOrNull)
            .whereType<String>()
            .join(', ');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Achievement unlocked: $names')),
        );
        await controller.acknowledgeNotifications();
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Gamification')),
      body: controller.loading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final tileWidth = constraints.maxWidth > 700
                    ? (constraints.maxWidth - 48) / 3
                    : (constraints.maxWidth - 40) / 2;
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Level ${profile.level}',
                                  style: Theme.of(context).textTheme.headlineMedium),
                              const SizedBox(height: 8),
                              Text('${profile.xp} XP total'),
                              const SizedBox(height: 12),
                              LinearProgressIndicator(value: controller.levelProgress),
                              const SizedBox(height: 8),
                              Text(
                                '${profile.xp - controller.xpForCurrentLevel} / '
                                '${controller.xpForNextLevel - controller.xpForCurrentLevel} XP to next level',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          SizedBox(
                            width: tileWidth,
                            child: GamificationCard(
                              title: 'Current streak',
                              value: '${profile.currentStreak} days',
                              icon: Icons.local_fire_department,
                            ),
                          ),
                          SizedBox(
                            width: tileWidth,
                            child: GamificationCard(
                              title: 'Longest streak',
                              value: '${profile.longestStreak} days',
                              icon: Icons.emoji_events,
                            ),
                          ),
                          SizedBox(
                            width: tileWidth,
                            child: GamificationCard(
                              title: 'Today',
                              value: '${profile.todayXp}/${profile.dailyGoal} XP',
                              icon: Icons.today,
                            ),
                          ),
                          SizedBox(
                            width: tileWidth,
                            child: GamificationCard(
                              title: 'Reviews',
                              value: '${profile.totalReviews}',
                              icon: Icons.repeat,
                            ),
                          ),
                          SizedBox(
                            width: tileWidth,
                            child: GamificationCard(
                              title: 'Lessons',
                              value: '${profile.totalLessons}',
                              icon: Icons.school,
                            ),
                          ),
                          SizedBox(
                            width: tileWidth,
                            child: GamificationCard(
                              title: 'Accuracy',
                              value: '${(controller.statistics.accuracy * 100).toStringAsFixed(0)}%',
                              icon: Icons.track_changes,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text('Daily learning goal',
                          style: Theme.of(context).textTheme.titleLarge),
                      Slider(
                        min: 10,
                        max: 200,
                        divisions: 19,
                        label: '${profile.dailyGoal} XP',
                        value: profile.dailyGoal.clamp(10, 200).toDouble(),
                        onChanged: (value) =>
                            controller.setDailyGoal(value.round()),
                      ),
                      LinearProgressIndicator(
                        value: (profile.todayXp / profile.dailyGoal).clamp(0.0, 1.0),
                      ),
                      const SizedBox(height: 24),
                      Text('Achievement badges',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, badgeConstraints) {
                          final badgeWidth = badgeConstraints.maxWidth > 700
                              ? (badgeConstraints.maxWidth - 24) / 3
                              : (badgeConstraints.maxWidth - 12) / 2;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: LocalGamificationRepository.achievements
                                .map((achievement) => SizedBox(
                                      width: badgeWidth,
                                      child: AchievementBadge(
                                        title: achievement.title,
                                        description: achievement.description,
                                        unlocked: profile.unlockedAchievementIds
                                            .contains(achievement.id),
                                      ),
                                    ))
                                .toList(),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
