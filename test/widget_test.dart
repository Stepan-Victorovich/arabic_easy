// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arabic_easy/app/app.dart';
import 'package:arabic_easy/data/models/word.dart';
import 'package:arabic_easy/features/review/review_flashcard.dart';

//import 'package:arabic_easy/main.dart';

void main() {
  testWidgets('Home screen shows feature tiles', (WidgetTester tester) async {
    await tester.pumpWidget(const ArabicEasyApp());

    expect(find.text('Arabic Easy'), findsOneWidget);
    expect(find.text('Review'), findsOneWidget);
    expect(find.text('Dictionary'), findsOneWidget);
    expect(find.text('Lessons'), findsOneWidget);
    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('Gamification'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('Review flashcard flips and reveals answer', (WidgetTester tester) async {
    var showAnswer = false;
    const word = Word(
      id: 1,
      arabic: 'سَلام',
      transcription: 'salaam',
      translation: 'peace',
      example: 'السَلامُ عَلَيْكُم',
      categoryId: 1,
      favorite: false,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (BuildContext context, void Function(void Function()) setState) {
            return Scaffold(
              body: Center(
                child: ReviewFlashcard(
                  word: word,
                  showAnswer: showAnswer,
                  onTap: () => setState(() {
                    showAnswer = true;
                  }),
                ),
              ),
            );
          },
        ),
      ),
    );

    expect(find.text('سَلام'), findsOneWidget);
    expect(find.text('Tap to reveal'), findsOneWidget);
    expect(find.text('peace'), findsNothing);

    await tester.tap(find.byType(ReviewFlashcard));
    await tester.pumpAndSettle();

    expect(find.text('peace'), findsOneWidget);
    expect(find.text('السَلامُ عَلَيْكُم'), findsOneWidget);
  });
}
