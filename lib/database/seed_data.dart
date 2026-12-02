import '../models/food_item.dart';

/// Menu items inserted the first time the database is created.
/// Names are generic Subway-style items and the prices are made up.
const List<FoodItem> seedFoodItems = [
  // Footlong subs
  FoodItem(name: 'Italian B.M.T. Footlong', category: 'Footlong Subs', cost: 12.49),
  FoodItem(name: 'Chicken Teriyaki Footlong', category: 'Footlong Subs', cost: 12.99),
  FoodItem(name: 'Steak & Cheese Footlong', category: 'Footlong Subs', cost: 13.49),
  FoodItem(name: 'Meatball Marinara Footlong', category: 'Footlong Subs', cost: 10.99),
  FoodItem(name: 'Tuna Footlong', category: 'Footlong Subs', cost: 11.49),
  FoodItem(name: 'Veggie Delite Footlong', category: 'Footlong Subs', cost: 8.99),
  // 6-inch subs
  FoodItem(name: 'Italian B.M.T. 6-inch', category: '6-inch Subs', cost: 7.49),
  FoodItem(name: 'Turkey Breast 6-inch', category: '6-inch Subs', cost: 7.29),
  FoodItem(name: 'Black Forest Ham 6-inch', category: '6-inch Subs', cost: 6.99),
  FoodItem(name: 'Spicy Italian 6-inch', category: '6-inch Subs', cost: 7.19),
  FoodItem(name: 'Rotisserie Chicken 6-inch', category: '6-inch Subs', cost: 7.99),
  // Wraps
  FoodItem(name: 'Chicken Caesar Wrap', category: 'Wraps', cost: 9.49),
  FoodItem(name: 'Turkey Bacon Wrap', category: 'Wraps', cost: 9.29),
  FoodItem(name: 'Veggie Wrap', category: 'Wraps', cost: 7.99),
  // Salads
  FoodItem(name: 'Chicken Salad Bowl', category: 'Salads', cost: 9.99),
  FoodItem(name: 'Veggie Delite Salad', category: 'Salads', cost: 7.49),
  // Sides
  FoodItem(name: 'Baked Chips', category: 'Sides', cost: 1.99),
  FoodItem(name: 'Soup of the Day', category: 'Sides', cost: 3.99),
  FoodItem(name: 'Apple Slices', category: 'Sides', cost: 1.49),
  // Drinks
  FoodItem(name: 'Fountain Drink (Medium)', category: 'Drinks', cost: 2.49),
  FoodItem(name: 'Bottled Water', category: 'Drinks', cost: 1.99),
  FoodItem(name: 'Iced Tea', category: 'Drinks', cost: 2.79),
  // Cookies
  FoodItem(name: 'Chocolate Chip Cookie', category: 'Cookies', cost: 1.29),
  FoodItem(name: 'Double Chocolate Cookie', category: 'Cookies', cost: 1.29),
  FoodItem(name: 'Oatmeal Raisin Cookie', category: 'Cookies', cost: 1.29),
];

/// Categories used by the add/edit food item dropdown.
const List<String> foodCategories = [
  'Footlong Subs',
  '6-inch Subs',
  'Wraps',
  'Salads',
  'Sides',
  'Drinks',
  'Cookies',
];
