import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../database/database_helper.dart';
import '../models/food_item.dart';
import '../utils/formatters.dart';
import 'food_item_form_screen.dart';

/// Shows every food item and its cost from the database.
/// Tap an item to edit/delete it, or use the + button to add a new one.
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

  /// Opens the form (add when item is null, edit otherwise) and reloads the
  /// list if something was saved or deleted.
  Future<void> _openFoodItemForm([FoodItem? item]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FoodItemFormScreen(foodItem: item)),
    );
    if (changed == true) {
      _loadFoodItems();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Menu (${_foodItems.length} items)')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openFoodItemForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _foodItems.isEmpty
              ? const Center(child: Text('No food items yet.'))
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 88),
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
                      onTap: () => _openFoodItemForm(item),
                    );
                  },
                ),
    );
  }
}
