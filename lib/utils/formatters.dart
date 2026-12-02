import 'package:intl/intl.dart';

/// Helpers for turning dates and money into text, so every screen matches.
class Formatters {
  static final DateFormat _dbDateFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayDateFormat = DateFormat('EEE, MMM d, yyyy');
  static final NumberFormat _currencyFormat =
      NumberFormat.currency(symbol: '\$', decimalDigits: 2);

  /// Date as stored in the database (yyyy-MM-dd). This format sorts correctly
  /// as text, which is what lets ORDER BY plan_date DESC work.
  static String toDbDate(DateTime date) => _dbDateFormat.format(date);

  /// Turns a stored yyyy-MM-dd string back into a DateTime.
  static DateTime fromDbDate(String dbDate) => _dbDateFormat.parse(dbDate);

  /// Friendly date for the UI, e.g. "Mon, Dec 1, 2026".
  static String displayDate(DateTime date) => _displayDateFormat.format(date);

  /// Friendly date straight from a stored yyyy-MM-dd string.
  static String displayDbDate(String dbDate) =>
      displayDate(fromDbDate(dbDate));

  /// Money as text, e.g. "$12.49".
  static String money(double amount) => _currencyFormat.format(amount);

  /// Converts dollars to whole cents so totals don't pick up floating point
  /// errors (0.1 + 0.2 problem) when we compare against the target.
  static int toCents(double amount) => (amount * 100).round();
}
