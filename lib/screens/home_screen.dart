import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../widgets/subway_logo.dart';

/// First screen of the app. For now it just shows the logo and tagline.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subway Order Planner')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              const Center(child: SubwayLogo(fontSize: 44)),
              const SizedBox(height: 16),
              const Text(
                'Plan your daily Subway order and stay on budget.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppTheme.subwayDarkGreen),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
