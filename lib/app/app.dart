import 'package:flutter/material.dart';

import '../features/home/home_screen.dart';
import 'theme.dart';

class ArabicEasyApp extends StatelessWidget {
  const ArabicEasyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arabic Easy',
      theme: appTheme,
      home: const HomeScreen(),
    );
  }
}
