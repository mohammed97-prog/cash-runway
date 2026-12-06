import 'package:cash_runway/src/recurring_item.dart';
import 'package:cash_runway/src/report.dart';
import 'package:cash_runway/src/runway.dart';

void main() {
  final items = [
    RecurringItem(
      name: 'Salary',
      amount: 14000,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 1, 1),
    ),
    RecurringItem(
      name: 'Rent',
      amount: -4500,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 1, 5),
    ),
    RecurringItem(
      name: 'School fees',
      amount: -3200,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 1, 10),
    ),
  ];

  final runway = project(
    startingBalance: 6000,
    items: items,
    start: DateTime(2026, 1, 1),
    horizonDays: 90,
  );

  final shortfall = runway.firstShortfall;
  print('First day below zero: '
      '${shortfall == null ? 'none in 90 days' : isoDate(shortfall)}');
  print('Lowest balance: ${runway.lowestBalance.toStringAsFixed(2)}');
  print('Ending balance: ${runway.endingBalance.toStringAsFixed(2)}');
  print('Safe to spend per day with a 2000 buffer: '
      '${runway.dailySpendLimit(2000).toStringAsFixed(2)}');
  print('Overdraft interest at 18%: '
      '${runway.overdraftInterest(18).toStringAsFixed(2)}');
  print('');
  print(formatMonthlyReport(monthlyReport(
    startingBalance: 6000,
    items: items,
    start: DateTime(2026, 1, 1),
    horizonDays: 90,
  )));
}
