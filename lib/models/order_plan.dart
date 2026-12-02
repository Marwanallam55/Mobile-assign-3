import 'food_item.dart';

/// A saved order plan: a date, the target cost for that day and the items
/// picked. The plan row lives in order_plans and its items in order_plan_items.
class OrderPlan {
  final int? id;
  final String planDate; // stored as yyyy-MM-dd
  final double targetCost;
  final List<FoodItem> items;

  const OrderPlan({
    this.id,
    required this.planDate,
    required this.targetCost,
    required this.items,
  });

  /// Total of all the item costs in this plan.
  double get totalCost =>
      items.fold(0.0, (runningTotal, item) => runningTotal + item.cost);

  /// Map for the order_plans table (items are saved separately).
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'plan_date': planDate,
      'target_cost': targetCost,
      'total_cost': totalCost,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  /// Builds a plan from an order_plans row plus its list of items.
  factory OrderPlan.fromMap(Map<String, dynamic> map, List<FoodItem> items) {
    return OrderPlan(
      id: map['id'] as int?,
      planDate: map['plan_date'] as String,
      targetCost: (map['target_cost'] as num).toDouble(),
      items: items,
    );
  }
}
