import 'recurring_item.dart';

/// Totals for one calendar month of a projection.
class MonthlySummary {
  MonthlySummary({
    required this.year,
    required this.month,
    required this.openingBalance,
    required this.totalIncome,
    required this.totalExpenses,
    required this.closingBalance,
    required this.lowestBalance,
  });

  final int year;
  final int month;

  /// Balance at the start of the month (or at [start] for the first month).
  final double openingBalance;

  final double totalIncome;

  /// Expenses as a positive total.
  final double totalExpenses;

  /// Balance at the end of the last projected day of the month.
  final double closingBalance;

  final double lowestBalance;
}

/// Groups the projection into a monthly summary, like an account statement:
/// opening balance, money in, money out and closing balance per month.
List<MonthlySummary> monthlyReport({
  required double startingBalance,
  required List<RecurringItem> items,
  required DateTime start,
  int horizonDays = 90,
}) {
  final summaries = <MonthlySummary>[];
  var balance = startingBalance;
  var opening = balance;
  var income = 0.0;
  var expenses = 0.0;
  var lowest = balance;
  var year = start.year;
  var month = start.month;

  void closeMonth() {
    summaries.add(MonthlySummary(
      year: year,
      month: month,
      openingBalance: opening,
      totalIncome: income,
      totalExpenses: expenses,
      closingBalance: balance,
      lowestBalance: lowest,
    ));
  }

  for (var i = 0; i < horizonDays; i++) {
    final date = DateTime(start.year, start.month, start.day + i);
    if (date.year != year || date.month != month) {
      closeMonth();
      year = date.year;
      month = date.month;
      opening = balance;
      income = 0;
      expenses = 0;
      lowest = balance;
    }
    for (final item in items) {
      if (!item.occursOn(date)) continue;
      balance += item.amount;
      if (item.amount >= 0) {
        income += item.amount;
      } else {
        expenses -= item.amount;
      }
    }
    if (balance < lowest) lowest = balance;
  }
  if (horizonDays > 0) closeMonth();
  return summaries;
}

/// Renders the report as a fixed-width text table. Months where the balance
/// dipped below zero are marked with an asterisk.
String formatMonthlyReport(List<MonthlySummary> summaries) {
  final buffer = StringBuffer()
    ..writeln('Month    Opening      Income     Expenses     Closing')
    ..writeln('-------  -----------  ---------  -----------  -----------');
  for (final s in summaries) {
    final label = '${s.year}-${s.month.toString().padLeft(2, '0')}';
    final mark = s.lowestBalance < 0 ? '*' : ' ';
    buffer.writeln(
      '${label.padRight(6)}$mark  '
      '${_money(s.openingBalance)}  '
      '${_money(s.totalIncome)}  '
      '${_money(s.totalExpenses)}  '
      '${_money(s.closingBalance)}',
    );
  }
  return buffer.toString();
}

String _money(double value) => value.toStringAsFixed(2).padLeft(10);
