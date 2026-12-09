import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About app')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 48,
                child: Icon(Icons.auto_stories, size: 48),
              ),
              const SizedBox(height: 20),
              Text('First Arabic', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              const Text('Version 1.0'),
              const SizedBox(height: 24),
              const Text(
                'A calm, focused Arabic learning app.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
