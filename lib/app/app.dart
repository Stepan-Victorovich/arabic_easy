import 'package:flutter/material.dart';

import '../data/models/app_settings.dart';
import '../data/repositories/app_settings_repository.dart';
import '../features/home/home_screen.dart';
import 'theme.dart';

class ArabicEasyApp extends StatefulWidget {
  const ArabicEasyApp({super.key});

  @override
  State<ArabicEasyApp> createState() => _ArabicEasyAppState();
}

class _ArabicEasyAppState extends State<ArabicEasyApp> {
  @override
  void initState() {
    super.initState();
    appThemeChoice.addListener(_onThemeChoiceChanged);
    _loadSettings();
  }

  void _onThemeChoiceChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadSettings() async {
    final settings = await LocalAppSettingsRepository().load();
    if (!mounted) return;
    appThemeChoice.value = settings.theme;
  }

  @override
  void dispose() {
    appThemeChoice.removeListener(_onThemeChoiceChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedTheme = appThemeChoice.value;
    final lightTheme = selectedTheme == AppThemeChoice.sand
        ? sandTheme
        : ivoryTheme;
    final themeMode = selectedTheme == AppThemeChoice.system
        ? ThemeMode.system
        : ThemeMode.light;

    return MaterialApp(
      title: 'First Arabic',
      theme: lightTheme,
      darkTheme: darkIvoryTheme,
      themeMode: themeMode,
      home: const HomeScreen(),
    );
  }
}
