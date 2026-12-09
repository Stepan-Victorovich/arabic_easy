import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/app_settings.dart';
import '../../data/repositories/app_settings_repository.dart';
import '../../data/repositories/local_gamification_repository.dart';
import '../../data/repositories/local_statistics_repository.dart';
import 'about_screen.dart';
import 'settings_controller.dart';
import 'settings_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SettingsController(
        service: SettingsService(
          settingsRepository: LocalAppSettingsRepository(),
          gamificationRepository: LocalGamificationRepository(),
          statisticsRepository: LocalStatisticsRepository(),
        ),
      )..load(),
      child: const _SettingsBody(),
    );
  }
}

class _SettingsBody extends StatefulWidget {
  const _SettingsBody();

  @override
  State<_SettingsBody> createState() => _SettingsBodyState();
}

class _SettingsBodyState extends State<_SettingsBody> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset learning progress?'),
        content: const Text(
          'This removes lesson, review, statistics, streak, XP, and achievement progress. App preferences stay saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await context.read<SettingsController>().resetLearningProgress();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Learning progress reset')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SettingsController>();
    final settings = controller.settings;

    if (_nameController.text.isEmpty && !controller.loading) {
      _nameController.text = settings.displayName;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: controller.loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Local profile',
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Display name',
                            border: OutlineInputBorder(),
                          ),
                          onSubmitted: controller.updateDisplayName,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Chip(label: Text('Level ${controller.gamification.level}')),
                            Chip(label: Text('${controller.gamification.xp} XP')),
                            Chip(label: Text('${controller.statistics.learnedWords} words learned')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.language),
                        title: const Text('Interface language'),
                        subtitle: const Text('Russian'),
                        trailing: DropdownButton<AppLanguage>(
                          value: settings.language,
                          onChanged: (value) {
                            if (value != null) controller.updateLanguage(value);
                          },
                          items: const [
                            DropdownMenuItem(
                              value: AppLanguage.russian,
                              child: Text('Русский'),
                            ),
                            DropdownMenuItem(
                              value: AppLanguage.english,
                              child: Text('English'),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Theme', style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 8),
                            SegmentedButton<AppThemeChoice>(
                              segments: const [
                                ButtonSegment(value: AppThemeChoice.ivory, label: Text('Ivory'), icon: Icon(Icons.light_mode)),
                                ButtonSegment(value: AppThemeChoice.sand, label: Text('Sand'), icon: Icon(Icons.palette)),
                                ButtonSegment(value: AppThemeChoice.system, label: Text('System'), icon: Icon(Icons.settings_brightness)),
                              ],
                              selected: {settings.theme},
                              onSelectionChanged: (selection) =>
                                  controller.updateTheme(selection.first),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        secondary: const Icon(Icons.volume_up),
                        title: const Text('Sounds'),
                        subtitle: const Text('Interface and learning sounds'),
                        value: settings.soundEnabled,
                        onChanged: controller.updateSound,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Daily learning goal',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text('${settings.dailyGoalXp} XP per day'),
                        Slider(
                          min: 10,
                          max: 200,
                          divisions: 19,
                          label: '${settings.dailyGoalXp} XP',
                          value: settings.dailyGoalXp.clamp(10, 200).toDouble(),
                          onChanged: (value) =>
                              controller.updateDailyGoal(value.round()),
                        ),
                        LinearProgressIndicator(
                          value: (controller.gamification.todayXp /
                                  settings.dailyGoalXp)
                              .clamp(0.0, 1.0),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.info_outline),
                        title: const Text('About app'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AboutScreen()),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.restart_alt,
                            color: Theme.of(context).colorScheme.error),
                        title: Text(
                          'Reset learning progress',
                          style: TextStyle(color: Theme.of(context).colorScheme.error),
                        ),
                        onTap: () => _confirmReset(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
