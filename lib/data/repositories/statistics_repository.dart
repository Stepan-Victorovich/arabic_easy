import '../models/statistics.dart';

abstract class StatisticsRepository {
  Future<Statistics> loadStatistics();

  Future<void> saveStatistics(Statistics statistics);
}
