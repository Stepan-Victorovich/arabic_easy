import 'package:shared_preferences/shared_preferences.dart';

import '../models/lesson.dart';
import '../repositories/json_loader.dart';
import '../repositories/lesson_repository.dart';
import 'local_gamification_repository.dart';

class LocalLessonRepository implements LessonRepository {
  static const _completedLessonIdsKey = 'completed_lessons';

  final JsonLoader loader;
  final LocalGamificationRepository gamificationRepository;
  final Set<int> _completedLessonIds = {};
  List<Lesson> _lessons = [];
  bool _initialized = false;

  LocalLessonRepository(this.loader, {LocalGamificationRepository? gamificationRepository})
      : gamificationRepository = gamificationRepository ?? LocalGamificationRepository();

  Future<void> _initialize() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    final storedIds = prefs.getStringList(_completedLessonIdsKey) ?? [];
    _completedLessonIds.addAll(storedIds.map(int.parse));

    final rawLessons = await loader.load('assets/data/lessons.json');
    _lessons = rawLessons
        .map((item) => Lesson.fromJson(item as Map<String, dynamic>))
        .toList();
    _initialized = true;
  }

  Future<void> _saveCompletedIds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _completedLessonIdsKey,
      _completedLessonIds.map((id) => id.toString()).toList(),
    );
  }

  @override
  Future<List<Lesson>> getLessons() async {
    await _initialize();
    return _lessons
        .map((lesson) => lesson.copyWith(
              completed: _completedLessonIds.contains(lesson.id),
            ))
        .toList();
  }

  @override
  Future<Lesson?> getLesson(int id) async {
    final lessons = await getLessons();
    for (final lesson in lessons) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }

  @override
  Future<void> completeLesson(int id) async {
    await _initialize();
    if (_completedLessonIds.contains(id)) return;
    _completedLessonIds.add(id);
    await _saveCompletedIds();
    await gamificationRepository.addXp(
      LocalGamificationRepository.lessonXp,
      lessons: 1,
    );
  }
}
