import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../widgets/subway_logo.dart';
import 'menu_screen.dart';
import 'order_plans_screen.dart';
import 'plan_order_screen.dart';

/// First screen of the app: the logo and buttons to the three main features.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Pushes a new screen on top of the home screen.
  void _openScreen(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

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
              const SizedBox(height: 40),
              _HomeButton(
                icon: Icons.add_shopping_cart,
                label: 'Plan an Order',
                onPressed: () => _openScreen(context, const PlanOrderScreen()),
              ),
              const SizedBox(height: 16),
              _HomeButton(
                icon: Icons.restaurant_menu,
                label: 'Menu',
                onPressed: () => _openScreen(context, const MenuScreen()),
              ),
              const SizedBox(height: 16),
              _HomeButton(
                icon: Icons.event_note,
                label: 'Order Plans',
                onPressed: () => _openScreen(context, const OrderPlansScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A large green button with an icon, used for the home screen options.
class _HomeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _HomeButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: AppTheme.subwayYellow),
      label: Text(label, style: const TextStyle(fontSize: 18)),
    );
  }
}
