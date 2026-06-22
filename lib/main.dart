import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const LoomShowcaseApp());
}

class LoomShowcaseApp extends StatelessWidget {
  const LoomShowcaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Loom showcase',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2D5A4A)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
