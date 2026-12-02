import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../database/database_helper.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import '../widgets/order_plan_card.dart';
import 'plan_details_screen.dart';
import 'plan_order_screen.dart';

/// Query a plan by date at the top, and see every saved plan below
/// (newest date first).
class OrderPlansScreen extends StatefulWidget {
  const OrderPlansScreen({super.key});

  @override
  State<OrderPlansScreen> createState() => _OrderPlansScreenState();
}

class _OrderPlansScreenState extends State<OrderPlansScreen> {
  List<OrderPlan> _allPlans = [];
  bool _isLoading = true;

  DateTime _queryDate = DateTime.now();
  bool _hasSearched = false;
  OrderPlan? _queryResult;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  /// Loads the full list (ORDER BY plan_date DESC) and re-runs the last query
  /// so both parts of the screen stay in sync after an edit or delete.
  Future<void> _loadPlans() async {
    final plans = await DatabaseHelper.instance.getAllOrderPlans();
    OrderPlan? queryResult;
    if (_hasSearched) {
      queryResult = await DatabaseHelper.instance
          .getOrderPlanByDate(Formatters.toDbDate(_queryDate));
    }
    if (!mounted) return;
    setState(() {
      _allPlans = plans;
      _queryResult = queryResult;
      _isLoading = false;
    });
  }

  /// Picks the date to search for.
  Future<void> _pickQueryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _queryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _queryDate = picked);
    }
  }

  /// Looks up the plan saved for the chosen date.
  Future<void> _searchByDate() async {
    final result = await DatabaseHelper.instance
        .getOrderPlanByDate(Formatters.toDbDate(_queryDate));
    if (!mounted) return;
    setState(() {
      _hasSearched = true;
      _queryResult = result;
    });
  }

  /// Opens a plan's details, then refreshes in case it was edited or deleted.
  Future<void> _openPlan(OrderPlan plan) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PlanDetailsScreen(plan: plan)),
    );
    _loadPlans();
  }

  Future<void> _createPlan() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PlanOrderScreen()),
    );
    _loadPlans();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Plans')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createPlan,
        icon: const Icon(Icons.add),
        label: const Text('New Plan'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 88),
              children: [
                _buildQuerySection(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    'All order plans (${_allPlans.length}) - newest first',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (_allPlans.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No order plans saved yet.'),
                  ),
                ..._allPlans.map((plan) => OrderPlanCard(
                      plan: plan,
                      onTap: () => _openPlan(plan),
                    )),
              ],
            ),
    );
  }

  /// Date picker, search button and the result of the query.
  Widget _buildQuerySection() {
    return Container(
      color: AppTheme.subwayGreen.withAlpha(25),
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('Find a plan by date',
                style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickQueryDate,
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(Formatters.displayDate(_queryDate)),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _searchByDate,
                  icon: const Icon(Icons.search),
                  label: const Text('Search'),
                ),
              ],
            ),
          ),
          if (_hasSearched) ...[
            const SizedBox(height: 8),
            if (_queryResult != null)
              OrderPlanCard(
                plan: _queryResult!,
                onTap: () => _openPlan(_queryResult!),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'No order plan found for ${Formatters.displayDate(_queryDate)}.',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
