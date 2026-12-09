import 'package:flutter/material.dart';

import '../../data/repositories/json_loader.dart';
import '../../data/repositories/local_lesson_repository.dart';

class LessonsScreen extends StatefulWidget {
  const LessonsScreen({super.key});

  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> {
  late final LocalLessonRepository _repository;
  Future<List<dynamic>>? _future;

  @override
  void initState() {
    super.initState();
    _repository = LocalLessonRepository(JsonLoader());
    _reload();
  }

  void _reload() {
    _future = _repository.getLessons();
  }

  Future<void> _complete(int id) async {
    await _repository.completeLesson(id);
    if (!mounted) return;
    setState(_reload);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Lesson complete! +50 XP')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lessons')),
      body: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Could not load lessons: ${snapshot.error}'));
          }
          final lessons = snapshot.data ?? const [];
          if (lessons.isEmpty) return const Center(child: Text('No lessons available.'));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: lessons.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final lesson = lessons[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: lesson.completed
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Icon(lesson.completed ? Icons.check : Icons.school),
                  ),
                  title: Text(lesson.title),
                  subtitle: Text(lesson.description),
                  trailing: lesson.completed
                      ? const Text('Completed')
                      : FilledButton(
                          onPressed: () => _complete(lesson.id),
                          child: const Text('Complete'),
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
