import 'package:cash_runway/src/pay_cycle.dart';
import 'package:cash_runway/src/recurring_item.dart';
import 'package:test/test.dart';

void main() {
  final items = [
    RecurringItem(
      name: 'Salary',
      amount: 3000,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 1, 1),
    ),
    RecurringItem(
      name: 'Rent',
      amount: -900,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 1, 5),
    ),
  ];

  group('payCycleReport', () {
    test('one cycle per salary payment plus the one in progress', () {
      final cycles = payCycleReport(
        startingBalance: 500,
        items: items,
        start: DateTime(2026, 1, 1),
        incomeName: 'Salary',
        horizonDays: 90,
      );
      expect(cycles, hasLength(3));
      expect(cycles[0].start, DateTime(2026, 1, 1));
      expect(cycles[0].end, DateTime(2026, 1, 31));
      expect(cycles[1].start, DateTime(2026, 2, 1));
      expect(cycles[1].end, DateTime(2026, 2, 28));
      expect(cycles[0].days, 31);
      expect(cycles[1].days, 28);
    });

    test('the salary counts as income of the cycle it opens', () {
      final cycles = payCycleReport(
        startingBalance: 500,
        items: items,
        start: DateTime(2026, 1, 1),
        incomeName: 'Salary',
        horizonDays: 60,
      );
      expect(cycles[0].totalIn, 3000);
      expect(cycles[0].totalOut, 900);
      expect(cycles[0].openingBalance, 500);
      expect(cycles[0].closingBalance, 2600);
      expect(cycles[1].openingBalance, 2600);
      expect(cycles[1].lowestBalance, 2600);
    });

    test('the last cycle is marked incomplete when the horizon cuts it', () {
      final cycles = payCycleReport(
        startingBalance: 0,
        items: items,
        start: DateTime(2026, 1, 1),
        incomeName: 'Salary',
        horizonDays: 45,
      );
      expect(cycles, hasLength(2));
      expect(cycles.first.complete, isTrue);
      expect(cycles.last.complete, isFalse);
      expect(cycles.last.end, DateTime(2026, 2, 14));
    });

    test('the cycles cover every projected day', () {
      final cycles = payCycleReport(
        startingBalance: 100,
        items: items,
        start: DateTime(2026, 3, 10),
        incomeName: 'Salary',
        horizonDays: 100,
      );
      final total = cycles.fold(0, (sum, c) => sum + c.days);
      expect(total, 100);
      expect(cycles.first.start, DateTime(2026, 3, 10));
    });

    test('unknown or outgoing item names are rejected', () {
      expect(
        () => payCycleReport(
          startingBalance: 0,
          items: items,
          start: DateTime(2026, 1, 1),
          incomeName: 'Bonus',
        ),
        throwsArgumentError,
      );
      expect(
        () => payCycleReport(
          startingBalance: 0,
          items: items,
          start: DateTime(2026, 1, 1),
          incomeName: 'Rent',
        ),
        throwsArgumentError,
      );
    });

    test('a zero horizon gives no cycles', () {
      expect(
        payCycleReport(
          startingBalance: 0,
          items: items,
          start: DateTime(2026, 1, 1),
          incomeName: 'Salary',
          horizonDays: 0,
        ),
        isEmpty,
      );
    });
  });

  test('formatPayCycleReport prints a row per cycle', () {
    final cycles = payCycleReport(
      startingBalance: 500,
      items: items,
      start: DateTime(2026, 1, 1),
      incomeName: 'Salary',
      horizonDays: 45,
    );
    final lines = formatPayCycleReport(cycles).trim().split('\n');
    expect(lines, hasLength(4));
    expect(lines.first, contains('Cycle start'));
    expect(lines[2], contains('2026-01-01'));
    expect(lines[2], contains('2600.00'));
    expect(lines[3], endsWith('*'));
  });
}
