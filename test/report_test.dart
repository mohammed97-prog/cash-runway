import 'package:cash_runway/src/recurring_item.dart';
import 'package:cash_runway/src/report.dart';
import 'package:test/test.dart';

void main() {
  final items = [
    RecurringItem(
      name: 'Salary',
      amount: 1000,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 1, 1),
    ),
    RecurringItem(
      name: 'Rent',
      amount: -400,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 1, 5),
    ),
  ];

  group('monthlyReport', () {
    test('splits the projection into calendar months', () {
      final report = monthlyReport(
        startingBalance: 500,
        items: items,
        start: DateTime(2026, 1, 15),
        horizonDays: 45,
      );
      expect(report.map((s) => '${s.year}-${s.month}'), ['2026-1', '2026-2']);
    });

    test('sums income and expenses per month', () {
      final report = monthlyReport(
        startingBalance: 500,
        items: items,
        start: DateTime(2026, 1, 1),
        horizonDays: 31,
      );
      final jan = report.single;
      expect(jan.openingBalance, 500);
      expect(jan.totalIncome, 1000);
      expect(jan.totalExpenses, 400);
      expect(jan.closingBalance, 1100);
      expect(jan.lowestBalance, 500);
    });

    test('carries the closing balance into the next opening balance', () {
      final report = monthlyReport(
        startingBalance: 500,
        items: items,
        start: DateTime(2026, 1, 1),
        horizonDays: 60,
      );
      expect(report[1].openingBalance, report[0].closingBalance);
    });

    test('returns an empty report for a zero horizon', () {
      expect(
        monthlyReport(
          startingBalance: 500,
          items: items,
          start: DateTime(2026, 1, 1),
          horizonDays: 0,
        ),
        isEmpty,
      );
    });
  });

  group('formatMonthlyReport', () {
    test('renders a row per month and flags shortfall months', () {
      final report = monthlyReport(
        startingBalance: 100,
        items: [items[1]],
        start: DateTime(2026, 1, 1),
        horizonDays: 10,
      );
      final text = formatMonthlyReport(report);
      final lines = text.trim().split('\n');
      expect(lines, hasLength(3));
      expect(lines[2], contains('2026-01'));
      expect(lines[2], contains('*'));
      expect(lines[2], contains('-300.00'));
    });
  });
}
