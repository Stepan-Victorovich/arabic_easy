import 'package:flutter/material.dart';

import '../../data/models/gamification.dart';
import '../../data/models/statistics.dart';
import 'gamification_service.dart';

class GamificationController extends ChangeNotifier {
  final GamificationService service;

  GamificationProfile _profile = GamificationProfile.initial();
  Statistics _statistics = Statistics.initial();
  bool _loading = true;

  GamificationController({required this.service});

  GamificationProfile get profile => _profile;
  Statistics get statistics => _statistics;
  bool get loading => _loading;

  double get levelProgress => service.levelProgress(_profile);
  int get xpForCurrentLevel => service.xpForCurrentLevel(_profile);
  int get xpForNextLevel => service.xpForNextLevel(_profile);

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _profile = await service.loadProfile();
    _statistics = await service.loadStatistics();
    _loading = false;
    notifyListeners();
  }

  Future<void> setDailyGoal(int goal) async {
    _profile = await service.setDailyGoal(goal);
    notifyListeners();
  }

  Future<void> acknowledgeNotifications() async {
    await service.acknowledgeNotifications();
    _profile = await service.loadProfile();
    notifyListeners();
  }
}
