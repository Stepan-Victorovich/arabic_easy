import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arabic_easy/data/models/app_settings.dart';
import 'package:arabic_easy/data/repositories/app_settings_repository.dart';
import 'package:arabic_easy/features/settings/about_screen.dart';
import 'package:arabic_easy/features/settings/settings_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('settings persist with Ivory and Russian defaults', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = LocalAppSettingsRepository();

    final initial = await repository.load();
    expect(initial.language, AppLanguage.russian);
    expect(initial.theme, AppThemeChoice.ivory);
    expect(initial.soundEnabled, isTrue);
    expect(initial.dailyGoalXp, 50);

    final updated = initial.copyWith(
      language: AppLanguage.english,
      theme: AppThemeChoice.sand,
      soundEnabled: false,
      dailyGoalXp: 80,
      displayName: 'Mira',
    );
    await repository.save(updated);

    final restored = await repository.load();
    expect(restored.language, AppLanguage.english);
    expect(restored.theme, AppThemeChoice.sand);
    expect(restored.soundEnabled, isFalse);
    expect(restored.dailyGoalXp, 80);
    expect(restored.displayName, 'Mira');
  });

  test('reset learning progress removes existing progress stores', () async {
    SharedPreferences.setMockInitialValues({
      'completed_lessons': ['1'],
      'review_progress': '{}',
      'statistics_data': '{}',
      'gamification_profile': '{}',
      'app_settings': '{"theme":"sand"}',
    });
    final repository = LocalAppSettingsRepository();

    await repository.resetLearningProgress();
    final prefs = await SharedPreferences.getInstance();

    expect(prefs.getStringList('completed_lessons'), isNull);
    expect(prefs.getString('review_progress'), isNull);
    expect(prefs.getString('statistics_data'), isNull);
    expect(prefs.getString('gamification_profile'), isNull);
    expect(prefs.getString('app_settings'), isNotNull);
  });

  testWidgets('settings screen shows personalization sections', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      const MaterialApp(home: SettingsScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Local profile'), findsOneWidget);
    expect(find.text('Interface language'), findsOneWidget);
    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Sounds'), findsOneWidget);
    expect(find.text('Daily learning goal'), findsOneWidget);
  });

  testWidgets('about screen shows app name and version', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AboutScreen()),
    );

    expect(find.text('First Arabic'), findsOneWidget);
    expect(find.text('Version 1.0'), findsOneWidget);
  });
}
