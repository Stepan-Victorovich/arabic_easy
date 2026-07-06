import 'package:flutter/material.dart';

import '../../data/models/word.dart';

class ReviewFlashcard extends StatefulWidget {
  final Word word;
  final bool showAnswer;
  final VoidCallback onTap;

  const ReviewFlashcard({
    super.key,
    required this.word,
    required this.showAnswer,
    required this.onTap,
  });

  @override
  State<ReviewFlashcard> createState() => _ReviewFlashcardState();
}

class _ReviewFlashcardState extends State<ReviewFlashcard> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void didUpdateWidget(covariant ReviewFlashcard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showAnswer != widget.showAnswer) {
      if (widget.showAnswer) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final value = _controller.value;
          final rotation = value * 3.14159;
          final isFront = value <= 0.5;

          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(rotation),
            alignment: Alignment.center,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color.fromRGBO(0, 0, 0, 0.12),
                    blurRadius: 14,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(24),
              child: isFront ? _buildFront(context) : Transform(
                transform: Matrix4.identity()..rotateY(3.14159),
                alignment: Alignment.center,
                child: _buildBack(context),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFront(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(widget.word.arabic, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 12),
        Text(widget.word.transcription, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 24),
        Text('Tap to reveal', style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }

  Widget _buildBack(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(widget.word.translation, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        Text(widget.word.example, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
