import 'package:flutter/material.dart';

import '../dictionary/dictionary_screen.dart';
import '../lessons/lessons_screen.dart';
import '../review/review_screen.dart';
import '../settings/settings_screen.dart';
import '../statistics/statistics_screen.dart';
import '../gamification/gamification_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Arabic Easy')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          _FeatureTile(
            title: 'Review',
            subtitle: 'Practice due flashcards with spaced repetition.',
            icon: Icons.repeat,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReviewScreen()),
              );
            },
          ),
          _FeatureTile(
            title: 'Dictionary',
            subtitle: 'Search and browse Arabic vocabulary.',
            icon: Icons.book,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DictionaryScreen()),
              );
            },
          ),
          _FeatureTile(
            title: 'Lessons',
            subtitle: 'Learn words grouped by lesson.',
            icon: Icons.school,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LessonsScreen()),
              );
            },
          ),
          _FeatureTile(
            title: 'Statistics',
            subtitle: 'View learning progress and streaks.',
            icon: Icons.bar_chart,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StatisticsScreen()),
              );
            },
          ),
          _FeatureTile(
            title: 'Gamification',
            subtitle: 'XP, levels, streaks, goals, and achievements.',
            icon: Icons.emoji_events,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GamificationScreen()),
              );
            },
          ),
          _FeatureTile(
            title: 'Settings',
            subtitle: 'App preferences and storage.',
            icon: Icons.settings,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _FeatureTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
