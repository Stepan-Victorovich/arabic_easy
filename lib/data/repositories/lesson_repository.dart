import '../models/lesson.dart';

abstract class LessonRepository {
  Future<List<Lesson>> getLessons();

  Future<Lesson?> getLesson(int id);

  Future<void> completeLesson(int id);
}