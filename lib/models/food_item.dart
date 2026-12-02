/// One item on the menu (a row in the food_items table).
class FoodItem {
  final int? id;
  final String name;
  final String category;
  final double cost;

  const FoodItem({
    this.id,
    required this.name,
    required this.category,
    required this.cost,
  });

  /// Converts the item into a map for sqflite insert/update.
  /// The id is left out when it is null so SQLite can autoincrement it.
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'category': category,
      'cost': cost,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  /// Builds a FoodItem from a row returned by a query.
  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      category: map['category'] as String,
      cost: (map['cost'] as num).toDouble(),
    );
  }
}
