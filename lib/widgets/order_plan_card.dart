import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';

/// Small card that sums up one order plan (date, item count, total/target).
class OrderPlanCard extends StatelessWidget {
  final OrderPlan plan;
  final VoidCallback? onTap;

  const OrderPlanCard({super.key, required this.plan, this.onTap});

  @override
  Widget build(BuildContext context) {
    final itemNames = plan.items.map((item) => item.name).join(', ');
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(
          backgroundColor: AppTheme.subwayYellow,
          child: Icon(Icons.receipt_long, color: AppTheme.subwayDarkGreen),
        ),
        title: Text(
          Formatters.displayDbDate(plan.planDate),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${plan.items.length} item(s): $itemNames',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              Formatters.money(plan.totalCost),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.subwayDarkGreen,
              ),
            ),
            Text('of ${Formatters.money(plan.targetCost)}',
                style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
