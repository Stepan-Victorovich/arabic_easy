import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/statistics.dart';
import '../../data/repositories/json_loader.dart';
import '../../data/repositories/local_lesson_repository.dart';
import '../../data/repositories/local_statistics_repository.dart';
import '../../features/statistics/statistics_controller.dart';
import '../../features/statistics/statistics_service.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StatisticsController(
        service: StatisticsService(
          statisticsRepository: LocalStatisticsRepository(),
          lessonRepository: LocalLessonRepository(JsonLoader()),
        ),
      )..loadStatistics(),
      child: const _StatisticsScreenBody(),
    );
  }
}

class _StatisticsScreenBody extends StatelessWidget {
  const _StatisticsScreenBody();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<StatisticsController>();
    final statistics = controller.statistics;

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: controller.loading
            ? const Center(child: CircularProgressIndicator())
            : LayoutBuilder(
                builder: (context, constraints) {
                  final summaryWidth = constraints.maxWidth > 900
                      ? constraints.maxWidth / 3 - 24
                      : constraints.maxWidth > 600
                          ? constraints.maxWidth / 2 - 24
                          : constraints.maxWidth - 32;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _HeaderPanel(statistics: statistics),
                        const SizedBox(height: 24),
                        _SectionTitle(title: 'Quick Overview'),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _SummaryCard(
                              label: 'Learned Words',
                              value: statistics.learnedWords.toString(),
                              icon: Icons.auto_stories,
                              width: summaryWidth,
                            ),
                            _SummaryCard(
                              label: 'Review Sessions',
                              value: statistics.reviewCount.toString(),
                              icon: Icons.history_toggle_off,
                              width: summaryWidth,
                            ),
                            _SummaryCard(
                              label: 'Words Today',
                              value: statistics.wordsLearnedToday.toString(),
                              icon: Icons.new_releases,
                              width: summaryWidth,
                            ),
                            _SummaryCard(
                              label: 'Lesson Completion',
                              value: '${(statistics.lessonCompletionPercent * 100).toStringAsFixed(0)}%',
                              icon: Icons.checklist,
                              width: summaryWidth,
                            ),
                            _SummaryCard(
                              label: 'Current Streak',
                              value: statistics.currentStreak.toString(),
                              icon: Icons.whatshot,
                              width: summaryWidth,
                            ),
                            _SummaryCard(
                              label: 'Longest Streak',
                              value: statistics.longestStreak.toString(),
                              icon: Icons.star,
                              width: summaryWidth,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _SectionTitle(title: 'Activity Charts'),
                        const SizedBox(height: 12),
                        _StatChartCard(
                          title: 'Weekly Reviews',
                          subtitle: 'Last 7 days',
                          data: _buildWeeklySeries(statistics.dailyReviewCounts),
                          lineColor: Theme.of(context).colorScheme.primary,
                          labels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
                        ),
                        const SizedBox(height: 16),
                        _StatChartCard(
                          title: 'Monthly Reviews',
                          subtitle: 'Last 30 days',
                          data: _buildMonthlySeries(statistics.dailyReviewCounts),
                          lineColor: Theme.of(context).colorScheme.secondary,
                          labels: const ['Wk 1', 'Wk 2', 'Wk 3', 'Wk 4'],
                        ),
                        const SizedBox(height: 24),
                        _SectionTitle(title: 'Achievements'),
                        const SizedBox(height: 12),
                        _AchievementGrid(statistics: statistics),
                        const SizedBox(height: 24),
                        _SectionTitle(title: 'Category Breakdown'),
                        const SizedBox(height: 12),
                        _CategoryBreakdown(
                          reviewCounts: statistics.categoryReviewCounts,
                          learnedCounts: statistics.categoryLearnedCounts,
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  static List<int> _buildWeeklySeries(Map<String, int> counts) {
    final now = DateTime.now();
    return List.generate(
      7,
      (index) {
        final day = now.subtract(Duration(days: 6 - index));
        final key = DateTime(day.year, day.month, day.day).toIso8601String();
        return counts[key] ?? 0;
      },
    );
  }

  static List<int> _buildMonthlySeries(Map<String, int> counts) {
    final now = DateTime.now();
    return List.generate(4, (index) {
      final start = now.subtract(Duration(days: 27 - index * 7));
      final end = start.add(const Duration(days: 6));
      return counts.entries
          .where((entry) {
            final date = DateTime.tryParse(entry.key);
            return date != null &&
                !date.isBefore(DateTime(start.year, start.month, start.day)) &&
                !date.isAfter(DateTime(end.year, end.month, end.day));
          })
          .fold<int>(0, (sum, entry) => sum + entry.value);
    });
  }
}

class _HeaderPanel extends StatelessWidget {
  final Statistics statistics;

  const _HeaderPanel({required this.statistics});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Learning Dashboard', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Track progress, streaks, and study habits with a complete learning overview.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _PulseChip(
                  label: 'Accuracy',
                  value: '${(statistics.accuracy * 100).toStringAsFixed(0)}%',
                ),
                _PulseChip(
                  label: 'Reviews',
                  value: statistics.reviewCount.toString(),
                ),
                _PulseChip(
                  label: 'Completed Lessons',
                  value: '${statistics.completedLessons}/${statistics.totalLessons}',
                ),
                _PulseChip(
                  label: 'Progress',
                  value: '${(statistics.lessonCompletionPercent * 100).toStringAsFixed(0)}%',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PulseChip extends StatelessWidget {
  final String label;
  final String value;

  const _PulseChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          const SizedBox(width: 8),
          Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge,
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final double width;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width.clamp(180, 320),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 12),
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<int> data;
  final Color lineColor;
  final List<String> labels;

  const _StatChartCard({
    required this.title,
    required this.subtitle,
    required this.data,
    required this.lineColor,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = data.isNotEmpty ? data.reduce((a, b) => a > b ? a : b) : 1;
    final spots = data.asMap().entries
        .map((entry) => FlSpot(entry.key.toDouble(), entry.value.toDouble()))
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: maxValue < 5 ? 5 : maxValue.toDouble() + 2,
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: lineColor,
                      barWidth: 3,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: lineColor.withValues(alpha: 0.24),
                      ),
                    ),
                  ],
                  gridData: FlGridData(show: true, drawVerticalLine: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= labels.length) {
                            return const SizedBox.shrink();
                          }
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(labels[index], style: const TextStyle(fontSize: 10)),
                          );
                        },
                        interval: 1,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true, interval: 2),
                    ),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementGrid extends StatelessWidget {
  final Statistics statistics;

  const _AchievementGrid({required this.statistics});

  @override
  Widget build(BuildContext context) {
    final achievements = [
      _AchievementData(
        title: '7-Day Streak',
        unlocked: statistics.currentStreak >= 7,
      ),
      _AchievementData(
        title: '50 Reviews',
        unlocked: statistics.reviewCount >= 50,
      ),
      _AchievementData(
        title: '100 Words Learned',
        unlocked: statistics.learnedWords >= 100,
      ),
      _AchievementData(
        title: 'Lesson Completion',
        unlocked: statistics.lessonCompletionPercent >= 1.0,
      ),
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: achievements
          .map((achievement) => _AchievementBadge(achievement: achievement))
          .toList(),
    );
  }
}

class _AchievementData {
  final String title;
  final bool unlocked;

  const _AchievementData({required this.title, required this.unlocked});
}

class _AchievementBadge extends StatelessWidget {
  final _AchievementData achievement;

  const _AchievementBadge({required this.achievement});

  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: achievement.unlocked
          ? Theme.of(context).colorScheme.secondaryContainer
          : Theme.of(context).colorScheme.surfaceContainerHighest,
      avatar: Icon(
        achievement.unlocked ? Icons.emoji_events : Icons.lock,
        color: achievement.unlocked
            ? Theme.of(context).colorScheme.onSecondaryContainer
            : Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      label: Text(
        achievement.title,
        style: TextStyle(
          color: achievement.unlocked
              ? Theme.of(context).colorScheme.onSecondaryContainer
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  final Map<String, int> reviewCounts;
  final Map<String, int> learnedCounts;

  const _CategoryBreakdown({
    required this.reviewCounts,
    required this.learnedCounts,
  });

  @override
  Widget build(BuildContext context) {
    final categories = <String, Map<String, int>>{};

    for (final key in {
      ...reviewCounts.keys,
      ...learnedCounts.keys,
    }) {
      categories[key] = {
        'reviews': reviewCounts[key] ?? 0,
        'learned': learnedCounts[key] ?? 0,
      };
    }

    if (categories.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No category activity yet.'),
        ),
      );
    }

    final entries = categories.entries.toList()
      ..sort((a, b) => b.value['reviews']!.compareTo(a.value['reviews']!));

    return Column(
      children: entries.map((entry) {
        final reviews = entry.value['reviews'] ?? 0;
        final learned = entry.value['learned'] ?? 0;
        return Card(
          child: ListTile(
            title: Text(entry.key),
            subtitle: Text('$reviews reviews • $learned learned'),
          ),
        );
      }).toList(),
    );
  }
}
