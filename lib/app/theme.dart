import 'package:flutter/material.dart';

import '../data/models/app_settings.dart';

final ValueNotifier<AppThemeChoice> appThemeChoice =
    ValueNotifier<AppThemeChoice>(AppThemeChoice.ivory);

final ThemeData ivoryTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFFB56F45),
    brightness: Brightness.light,
    surface: const Color(0xFFFFFBF2),
  ),
  scaffoldBackgroundColor: const Color(0xFFFFFBF2),
  appBarTheme: const AppBarTheme(
    centerTitle: true,
    backgroundColor: Color(0xFFFFFBF2),
  ),
);

final ThemeData sandTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFFC49A6C),
    brightness: Brightness.light,
    surface: const Color(0xFFF5EBDD),
  ),
  scaffoldBackgroundColor: const Color(0xFFF5EBDD),
  appBarTheme: const AppBarTheme(
    centerTitle: true,
    backgroundColor: Color(0xFFF5EBDD),
  ),
);

final ThemeData darkIvoryTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFFB56F45),
    brightness: Brightness.dark,
  ),
);

final ThemeData appTheme = ivoryTheme;
