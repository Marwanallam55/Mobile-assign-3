import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../database/database_helper.dart';
import '../models/food_item.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import 'plan_details_screen.dart';

/// Lets the user enter a target cost, pick a date and tick food items.
/// An item can't be ticked if it would push the total over the target.
/// The same screen is reused to edit an existing plan.
class PlanOrderScreen extends StatefulWidget {
  final OrderPlan? existingPlan; // null means we are making a new plan

  const PlanOrderScreen({super.key, this.existingPlan});

  @override
  State<PlanOrderScreen> createState() => _PlanOrderScreenState();
}

class _PlanOrderScreenState extends State<PlanOrderScreen> {
  final _targetCostController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  List<FoodItem> _menuItems = [];
  final Set<int> _selectedItemIds = {};
  bool _isLoading = true;

  bool get _isEditing => widget.existingPlan != null;

  @override
  void initState() {
    super.initState();
    final plan = widget.existingPlan;
    if (plan != null) {
      _targetCostController.text = plan.targetCost.toStringAsFixed(2);
      _selectedDate = Formatters.fromDbDate(plan.planDate);
    }
    _loadMenu();
  }

  @override
  void dispose() {
    _targetCostController.dispose();
    super.dispose();
  }

  /// Loads the menu from the database. When editing, it also ticks the
  /// items that are already in the plan.
  Future<void> _loadMenu() async {
    final items = await DatabaseHelper.instance.getAllFoodItems();
    final menuIds = items.map((item) => item.id).toSet();
    var missingCount = 0;

    if (widget.existingPlan != null) {
      for (final planItem in widget.existingPlan!.items) {
        if (planItem.id != null && menuIds.contains(planItem.id)) {
          _selectedItemIds.add(planItem.id!);
        } else {
          missingCount++;
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _menuItems = items;
      _isLoading = false;
    });

    if (missingCount > 0) {
      _showMessage(
          '$missingCount item(s) in this plan are no longer on the menu and were left out.');
    }
  }

  /// The target typed by the user, or null if the box isn't a valid number.
  double? get _targetCost {
    final value = double.tryParse(_targetCostController.text.trim());
    if (value == null || value <= 0) return null;
    return value;
  }

  List<FoodItem> get _selectedItems =>
      _menuItems.where((item) => _selectedItemIds.contains(item.id)).toList();

  /// Running total of the ticked items, in cents.
  int get _totalCents => _selectedItems.fold(
      0, (runningTotal, item) => runningTotal + Formatters.toCents(item.cost));

  bool get _isOverBudget {
    final target = _targetCost;
    return target != null && _totalCents > Formatters.toCents(target);
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : null,
      ));
  }

  /// Opens the date picker and stores the chosen date.
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  /// Called when a checkbox is tapped. Unticking is always allowed. Ticking
  /// is blocked if there is no target yet or if the new total would go over.
  void _onItemToggled(FoodItem item, bool? isChecked) {
    if (isChecked != true) {
      setState(() => _selectedItemIds.remove(item.id));
      return;
    }

    final target = _targetCost;
    if (target == null) {
      _showMessage('Enter a target cost first.', isError: true);
      return;
    }

    final newTotalCents = _totalCents + Formatters.toCents(item.cost);
    if (newTotalCents > Formatters.toCents(target)) {
      final remaining = (Formatters.toCents(target) - _totalCents) / 100;
      _showMessage(
        "Can't add ${item.name} (${Formatters.money(item.cost)}). "
        'Only ${Formatters.money(remaining)} left of your '
        '${Formatters.money(target)} target.',
        isError: true,
      );
      return;
    }

    setState(() => _selectedItemIds.add(item.id!));
  }

  /// Checks everything, then inserts a new plan or updates the existing one.
  Future<void> _saveOrderPlan() async {
    final target = _targetCost;
    if (target == null) {
      _showMessage('Enter a valid target cost.', isError: true);
      return;
    }
    if (_selectedItemIds.isEmpty) {
      _showMessage('Pick at least one food item.', isError: true);
      return;
    }
    if (_isOverBudget) {
      _showMessage('Your items are over the target cost. Remove some first.',
          isError: true);
      return;
    }

    final planDate = Formatters.toDbDate(_selectedDate);

    // Only one plan is allowed per date (plan_date is UNIQUE in the table).
    final planOnSameDate =
        await DatabaseHelper.instance.getOrderPlanByDate(planDate);
    if (planOnSameDate != null && planOnSameDate.id != widget.existingPlan?.id) {
      _showMessage(
          'There is already a plan for ${Formatters.displayDate(_selectedDate)}. '
          'Edit that one from Order Plans instead.',
          isError: true);
      return;
    }

    final plan = OrderPlan(
      id: widget.existingPlan?.id,
      planDate: planDate,
      targetCost: target,
      items: _selectedItems,
    );

    if (_isEditing) {
      await DatabaseHelper.instance.updateOrderPlan(plan);
      if (!mounted) return;
      _showMessage('Order plan updated');
      Navigator.pop(context, true);
    } else {
      final newId = await DatabaseHelper.instance.insertOrderPlan(plan);
      if (!mounted) return;
      _showMessage('Order plan saved');
      // Show the saved plan in place of this form.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PlanDetailsScreen(
            plan: OrderPlan(
              id: newId,
              planDate: plan.planDate,
              targetCost: plan.targetCost,
              items: plan.items,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(_isEditing ? 'Edit Order Plan' : 'Plan an Order')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildPlanInputs(),
                _buildBudgetSummary(),
                const Divider(height: 1),
                Expanded(child: _buildItemList()),
              ],
            ),
      bottomNavigationBar: _isLoading
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: ElevatedButton.icon(
                  onPressed: _saveOrderPlan,
                  icon: const Icon(Icons.save),
                  label: Text(_isEditing ? 'Update Order Plan' : 'Save Order Plan'),
                ),
              ),
            ),
    );
  }

  /// Target cost box and date button.
  Widget _buildPlanInputs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _targetCostController,
              decoration: const InputDecoration(
                labelText: 'Target cost per day',
                prefixText: '\$ ',
                isDense: true,
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              // Rebuild so the summary and over-budget warning update live.
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text(Formatters.displayDate(_selectedDate)),
            ),
          ),
        ],
      ),
    );
  }

  /// Card that shows total vs target with a progress bar.
  Widget _buildBudgetSummary() {
    final target = _targetCost;
    final total = _totalCents / 100;
    final progress = target == null ? 0.0 : (total / target).clamp(0.0, 1.0);

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      color: _isOverBudget ? Colors.red.shade50 : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                    child: Text('${_selectedItemIds.length} item(s) selected')),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    target == null
                        ? 'Total: ${Formatters.money(total)}'
                        : 'Total: ${Formatters.money(total)} / ${Formatters.money(target)}',
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              color: _isOverBudget ? Colors.red : AppTheme.subwayGreen,
              backgroundColor: AppTheme.subwayYellow,
            ),
            if (_isOverBudget) ...[
              const SizedBox(height: 8),
              const Text(
                'Over your target cost. Untick some items before saving.',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Menu items with checkboxes.
  Widget _buildItemList() {
    if (_menuItems.isEmpty) {
      return const Center(child: Text('The menu is empty. Add items first.'));
    }
    return ListView.builder(
      itemCount: _menuItems.length,
      itemBuilder: (context, index) {
        final item = _menuItems[index];
        return CheckboxListTile(
          value: _selectedItemIds.contains(item.id),
          onChanged: (isChecked) => _onItemToggled(item, isChecked),
          title: Text(item.name),
          subtitle: Text(item.category),
          secondary: Text(
            Formatters.money(item.cost),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          activeColor: AppTheme.subwayGreen,
        );
      },
    );
  }
}
