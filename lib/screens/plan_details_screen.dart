import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';

/// Shows one saved order plan.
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

  @override
  Widget build(BuildContext context) {
    final remaining = _plan.targetCost - _plan.totalCost;

    return Scaffold(
      appBar: AppBar(title: const Text('Order Plan')),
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
