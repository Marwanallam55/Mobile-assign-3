import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../database/database_helper.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import 'plan_order_screen.dart';

/// Shows one saved order plan with buttons to edit or delete it.
class PlanDetailsScreen extends StatefulWidget {
  final OrderPlan plan;

  const PlanDetailsScreen({super.key, required this.plan});

  @override
  State<PlanDetailsScreen> createState() => _PlanDetailsScreenState();
}

class _PlanDetailsScreenState extends State<PlanDetailsScreen> {
  late OrderPlan _plan;

  @override
  void initState() {
    super.initState();
    _plan = widget.plan;
  }

  /// Opens the plan in the edit form and reloads it from the database after.
  Future<void> _editPlan() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PlanOrderScreen(existingPlan: _plan)),
    );
    if (changed != true) return;

    final updatedPlan = await DatabaseHelper.instance.getOrderPlanById(_plan.id!);
    if (!mounted || updatedPlan == null) return;
    setState(() => _plan = updatedPlan);
  }

  /// Confirms with the user, deletes the plan, then goes back.
  Future<void> _deletePlan() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete order plan?'),
        content: Text(
            'Delete the plan for ${Formatters.displayDbDate(_plan.planDate)}? This can\'t be undone.'),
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

    await DatabaseHelper.instance.deleteOrderPlan(_plan.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order plan deleted')),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _plan.targetCost - _plan.totalCost;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Plan'),
        actions: [
          IconButton(
            tooltip: 'Edit plan',
            icon: const Icon(Icons.edit),
            onPressed: _editPlan,
          ),
          IconButton(
            tooltip: 'Delete plan',
            icon: const Icon(Icons.delete),
            onPressed: _deletePlan,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: AppTheme.subwayGreen,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Formatters.displayDbDate(_plan.planDate),
                    style: const TextStyle(
                      color: AppTheme.subwayYellow,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _summaryLine('Target cost', Formatters.money(_plan.targetCost)),
                  _summaryLine('Total cost', Formatters.money(_plan.totalCost)),
                  _summaryLine('Left over', Formatters.money(remaining)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Items (${_plan.items.length})',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          ..._plan.items.map((item) => ListTile(
                dense: true,
                leading: const Icon(Icons.check_circle,
                    color: AppTheme.subwayGreen),
                title: Text(item.name),
                trailing: Text(Formatters.money(item.cost)),
              )),
        ],
      ),
    );
  }

  Widget _summaryLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white)),
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
