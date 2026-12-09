import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arabic_easy/data/repositories/local_gamification_repository.dart';
import 'package:arabic_easy/shared/widgets/gamification_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('progressive levels are calculated from cumulative XP', () {
    expect(LocalGamificationRepository.levelForXp(0), 1);
    expect(LocalGamificationRepository.levelForXp(100), 2);
    expect(LocalGamificationRepository.levelForXp(250), 3);
  });

  test('lesson and review XP persist and unlock achievements', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = LocalGamificationRepository();

    var profile = await repository.addXp(
      LocalGamificationRepository.lessonXp,
      lessons: 1,
    );
    expect(profile.xp, 50);
    expect(profile.totalLessons, 1);
    expect(profile.unlockedAchievementIds, contains('first_lesson'));

    for (var i = 0; i < 10; i++) {
      profile = await repository.addXp(
        LocalGamificationRepository.reviewXp,
        reviews: 1,
      );
    }

    expect(profile.totalReviews, 10);
    expect(profile.xp, 150);
    expect(profile.unlockedAchievementIds, contains('first_review'));
    expect(profile.unlockedAchievementIds, contains('ten_reviews'));
  });

  test('daily goal can be updated and persists', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = LocalGamificationRepository();

    await repository.setDailyGoal(80);
    final profile = await repository.loadProfile();

    expect(profile.dailyGoal, 80);
  });

  testWidgets('GamificationCard is reusable in Material 3', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GamificationCard(
            title: 'Current streak',
            value: '7 days',
            icon: Icons.local_fire_department,
          ),
        ),
      ),
    );

    expect(find.text('Current streak'), findsOneWidget);
    expect(find.text('7 days'), findsOneWidget);
    expect(find.byIcon(Icons.local_fire_department), findsOneWidget);
  });
}
