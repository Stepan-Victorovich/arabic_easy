enum AppLanguage { russian, english }

enum AppThemeChoice { ivory, sand, system }

class AppSettings {
  final AppLanguage language;
  final AppThemeChoice theme;
  final bool soundEnabled;
  final int dailyGoalXp;
  final String displayName;

  const AppSettings({
    required this.language,
    required this.theme,
    required this.soundEnabled,
    required this.dailyGoalXp,
    required this.displayName,
  });

  factory AppSettings.initial() => const AppSettings(
        language: AppLanguage.russian,
        theme: AppThemeChoice.ivory,
        soundEnabled: true,
        dailyGoalXp: 50,
        displayName: 'Learner',
      );

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      language: AppLanguage.values.byName(json['language'] ?? 'russian'),
      theme: AppThemeChoice.values.byName(json['theme'] ?? 'ivory'),
      soundEnabled: json['soundEnabled'] ?? true,
      dailyGoalXp: json['dailyGoalXp'] ?? 50,
      displayName: json['displayName'] ?? 'Learner',
    );
  }

  Map<String, dynamic> toJson() => {
        'language': language.name,
        'theme': theme.name,
        'soundEnabled': soundEnabled,
        'dailyGoalXp': dailyGoalXp,
        'displayName': displayName,
      };

  AppSettings copyWith({
    AppLanguage? language,
    AppThemeChoice? theme,
    bool? soundEnabled,
    int? dailyGoalXp,
    String? displayName,
  }) {
    return AppSettings(
      language: language ?? this.language,
      theme: theme ?? this.theme,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      dailyGoalXp: dailyGoalXp ?? this.dailyGoalXp,
      displayName: displayName ?? this.displayName,
    );
  }
}
