import 'package:flutter/material.dart';

import '../../data/models/statistics.dart';
import 'statistics_service.dart';

class StatisticsController extends ChangeNotifier {
  final StatisticsService service;

  Statistics? _statistics;
  bool _loading = true;

  StatisticsController({required this.service});

  bool get loading => _loading;
  Statistics get statistics => _statistics ?? Statistics.initial();

  Future<void> loadStatistics() async {
    _loading = true;
    notifyListeners();

    _statistics = await service.loadStatistics();
    _loading = false;
    notifyListeners();
  }
}
