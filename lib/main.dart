import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const SubwayOrderApp());
}

/// Root widget of the app. Sets the Subway theme and opens the home screen.
class SubwayOrderApp extends StatelessWidget {
  const SubwayOrderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Subway Order Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(),
      home: const HomeScreen(),
    );
  }
}
