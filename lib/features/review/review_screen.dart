import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/json_loader.dart';
import '../../data/repositories/local_review_repository.dart';
import '../../data/repositories/local_statistics_repository.dart';
import '../../data/repositories/local_word_repository.dart';
import '../../features/review/review_controller.dart';
import '../../features/review/review_flashcard.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ReviewController(
        LocalReviewRepository(
          LocalWordRepository(JsonLoader()),
          LocalStatisticsRepository(),
        ),
      )..loadQueue(),
      child: const _ReviewScreenBody(),
    );
  }
}

class _ReviewScreenBody extends StatelessWidget {
  const _ReviewScreenBody();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ReviewController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Review')),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: controller.loading
            ? const Center(child: CircularProgressIndicator())
            : controller.currentWord == null
                ? const Center(child: Text('No words due for review.'))
                : Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Card ${controller.currentIndex + 1} of ${controller.queue.length}',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: ReviewFlashcard(
                            word: controller.currentWord!,
                            showAnswer: controller.showAnswer,
                            onTap: controller.revealAnswer,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _ReviewButtons(
                          showAnswer: controller.showAnswer,
                          onRating: controller.submit,
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}

class _ReviewButtons extends StatelessWidget {
  final bool showAnswer;
  final Future<void> Function(int rating) onRating;

  const _ReviewButtons({
    required this.showAnswer,
    required this.onRating,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!showAnswer)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Tap the card to reveal the answer.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        if (showAnswer) ...[
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => onRating(0),
                  child: const Text('Again'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => onRating(2),
                  child: const Text('Hard'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => onRating(3),
                  child: const Text('Good'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => onRating(4),
                  child: const Text('Easy'),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
