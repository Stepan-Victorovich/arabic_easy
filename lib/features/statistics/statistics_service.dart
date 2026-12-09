import '../../data/models/statistics.dart';
import '../../data/repositories/local_lesson_repository.dart';
import '../../data/repositories/local_statistics_repository.dart';

class StatisticsService {
  final LocalStatisticsRepository statisticsRepository;
  final LocalLessonRepository lessonRepository;

  StatisticsService({
    required this.statisticsRepository,
    required this.lessonRepository,
  });

  Future<Statistics> loadStatistics() async {
    final statistics = await statisticsRepository.loadStatistics();
    final lessons = await lessonRepository.getLessons();
    final completedLessons = lessons.where((lesson) => lesson.completed).length;
    final totalLessons = lessons.length;
    final completionPercent = totalLessons == 0 ? 0.0 : completedLessons / totalLessons;

    return statistics.copyWith(
      completedLessons: completedLessons,
      totalLessons: totalLessons,
      lessonCompletionPercent: completionPercent,
    );
  }
}
