import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../database/seed_data.dart';
import '../models/food_item.dart';

/// One form for adding a new food item or editing/deleting an existing one.
/// Pops with true when the database was changed so the menu can reload.
class FoodItemFormScreen extends StatefulWidget {
  final FoodItem? foodItem; // null means we are adding a new item

  const FoodItemFormScreen({super.key, this.foodItem});

  @override
  State<FoodItemFormScreen> createState() => _FoodItemFormScreenState();
}

class _FoodItemFormScreenState extends State<FoodItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _costController = TextEditingController();
  String _selectedCategory = foodCategories.first;

  bool get _isEditing => widget.foodItem != null;

  @override
  void initState() {
    super.initState();
    // Fill in the boxes when editing an existing item.
    final item = widget.foodItem;
    if (item != null) {
      _nameController.text = item.name;
      _costController.text = item.cost.toStringAsFixed(2);
      if (foodCategories.contains(item.category)) {
        _selectedCategory = item.category;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _costController.dispose();
    super.dispose();
  }

  /// Checks the cost box: it must be a number greater than 0.
  String? _validateCost(String? value) {
    final cost = double.tryParse(value?.trim() ?? '');
    if (cost == null) {
      return 'Enter a cost, e.g. 7.49';
    }
    if (cost <= 0) {
      return 'Cost must be more than \$0';
    }
    return null;
  }

  /// Validates the form, then inserts or updates the item in the database.
  Future<void> _saveFoodItem() async {
    if (!_formKey.currentState!.validate()) return;

    final item = FoodItem(
      id: widget.foodItem?.id,
      name: _nameController.text.trim(),
      category: _selectedCategory,
      cost: double.parse(_costController.text.trim()),
    );

    if (_isEditing) {
      await DatabaseHelper.instance.updateFoodItem(item);
    } else {
      await DatabaseHelper.instance.insertFoodItem(item);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(_isEditing ? 'Updated ${item.name}' : 'Added ${item.name}'),
    ));
    Navigator.pop(context, true);
  }

  /// Asks the user to confirm, then deletes the item from the database.
  Future<void> _deleteFoodItem() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete item?'),
        content: Text(
            'Remove "${widget.foodItem!.name}" from the menu? Saved order plans will keep their copy.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await DatabaseHelper.instance.deleteFoodItem(widget.foodItem!.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted ${widget.foodItem!.name}')),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Food Item' : 'Add Food Item'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete item',
              icon: const Icon(Icons.delete),
              onPressed: _deleteFoodItem,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Item name'),
              textCapitalization: TextCapitalization.words,
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Enter a name'
                  : null,
            ),
            const SizedBox(height: 16),
            InputDecorator(
              decoration: const InputDecoration(labelText: 'Category'),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  isExpanded: true,
                  isDense: true,
                  items: foodCategories
                      .map((category) => DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedCategory = value);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _costController,
              decoration: const InputDecoration(
                labelText: 'Cost',
                prefixText: '\$ ',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: _validateCost,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _saveFoodItem,
              icon: const Icon(Icons.save),
              label: Text(_isEditing ? 'Update Item' : 'Add Item'),
            ),
          ],
        ),
      ),
    );
  }
}
