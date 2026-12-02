import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../database/database_helper.dart';
import '../models/food_item.dart';
import '../utils/formatters.dart';

/// Shows every food item and its cost from the database.
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  List<FoodItem> _foodItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFoodItems();
  }

  /// Reads the menu from the database and refreshes the list.
  Future<void> _loadFoodItems() async {
    final items = await DatabaseHelper.instance.getAllFoodItems();
    if (!mounted) return;
    setState(() {
      _foodItems = items;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Menu (${_foodItems.length} items)')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _foodItems.isEmpty
              ? const Center(child: Text('No food items yet.'))
              : ListView.separated(
                  itemCount: _foodItems.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = _foodItems[index];
                    return ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppTheme.subwayGreen,
                        child: Icon(Icons.lunch_dining,
                            color: AppTheme.subwayYellow),
                      ),
                      title: Text(item.name),
                      subtitle: Text(item.category),
                      trailing: Text(
                        Formatters.money(item.cost),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.subwayDarkGreen,
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
