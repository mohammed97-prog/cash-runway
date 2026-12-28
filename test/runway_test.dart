import 'package:cash_runway/src/recurring_item.dart';
import 'package:cash_runway/src/runway.dart';
import 'package:test/test.dart';

void main() {
  group('RecurringItem', () {
    test('weekly item repeats every 7 days', () {
      final item = RecurringItem(
        name: 'Gym',
        amount: -10,
        frequency: Frequency.weekly,
        firstDate: DateTime(2026, 1, 1),
      );
      expect(item.occursOn(DateTime(2026, 1, 8)), isTrue);
      expect(item.occursOn(DateTime(2026, 1, 9)), isFalse);
      expect(item.occursOn(DateTime(2025, 12, 25)), isFalse);
    });

    test('monthly item on the 31st moves to the last day of short months', () {
      final item = RecurringItem(
        name: 'Rent',
        amount: -500,
        frequency: Frequency.monthly,
        firstDate: DateTime(2026, 1, 31),
      );
      expect(item.occursOn(DateTime(2026, 2, 28)), isTrue);
      expect(item.occursOn(DateTime(2026, 2, 27)), isFalse);
      expect(item.occursOn(DateTime(2026, 4, 30)), isTrue);
    });
  });

  group('project', () {
    test('finds the first shortfall', () {
      final runway = project(
        startingBalance: 100,
        start: DateTime(2026, 1, 1),
        horizonDays: 30,
        items: [
          RecurringItem(
            name: 'Rent',
            amount: -150,
            frequency: Frequency.monthly,
            firstDate: DateTime(2026, 1, 10),
          ),
        ],
      );
      expect(runway.firstShortfall, DateTime(2026, 1, 10));
      expect(runway.lowestBalance, -50);
    });

    test('returns null when income covers the bills', () {
      final runway = project(
        startingBalance: 0,
        start: DateTime(2026, 1, 1),
        horizonDays: 60,
        items: [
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
        ],
      );
      expect(runway.firstShortfall, isNull);
    });
  });

  group('runway helpers', () {
    test('firstDayBelow works with a safety buffer', () {
      final runway = project(
        startingBalance: 300,
        start: DateTime(2026, 3, 1),
        horizonDays: 10,
        items: [
          RecurringItem(
            name: 'Rent',
            amount: -250,
            frequency: Frequency.monthly,
            firstDate: DateTime(2026, 3, 5),
          ),
        ],
      );
      expect(runway.firstShortfall, isNull);
      expect(runway.firstDayBelow(0), isNull);
      expect(runway.firstDayBelow(100), DateTime(2026, 3, 5));
    });

    test('toCsv writes a header and one line per day', () {
      final runway = project(
        startingBalance: 100,
        start: DateTime(2026, 3, 1),
        horizonDays: 3,
        items: [
          RecurringItem(
            name: 'Gym',
            amount: -10,
            frequency: Frequency.weekly,
            firstDate: DateTime(2026, 3, 1),
          ),
        ],
      );
      final lines = runway.toCsv().trim().split('\n');
      expect(lines.length, 4);
      expect(lines.first, 'date,balance,change');
      expect(lines[1], '2026-03-01,90.00,');
      expect(lines[3], '2026-03-03,90.00,0.00');
    });
  });

  test('biggestFall is the largest drop and the day it lands on', () {
    final runway = project(
      startingBalance: 1000,
      start: DateTime(2026, 3, 1),
      horizonDays: 4,
      items: [
        RecurringItem(
          name: 'Rent',
          amount: -400,
          frequency: Frequency.once,
          firstDate: DateTime(2026, 3, 2),
        ),
        RecurringItem(
          name: 'Repair',
          amount: -150,
          frequency: Frequency.once,
          firstDate: DateTime(2026, 3, 3),
        ),
      ],
    );
    expect(runway.biggestFall, 400);
    expect(runway.biggestFallDay?.date, DateTime(2026, 3, 2));
  });

  test('a balance that never falls has no biggest fall', () {
    final runway = project(
        startingBalance: 500,
        items: const [],
        start: DateTime(2026, 3, 1),
        horizonDays: 3);
    expect(runway.biggestFall, 0);
    expect(runway.biggestFallDay, isNull);
  });

  test('changeAt is the difference from the day before', () {
    final runway = project(
      startingBalance: 100,
      start: DateTime(2026, 3, 1),
      horizonDays: 3,
      items: [
        RecurringItem(
          name: 'Gym',
          amount: -10,
          frequency: Frequency.once,
          firstDate: DateTime(2026, 3, 2),
        ),
      ],
    );
    expect(runway.changeAt(0), isNull);
    expect(runway.changeAt(1), -10);
    expect(runway.changeAt(2), 0);
  });

  test('endingBalance is the balance on the last day', () {
    final runway = project(
      startingBalance: 100,
      start: DateTime(2026, 3, 1),
      horizonDays: 10,
      items: [
        RecurringItem(
          name: 'Gym',
          amount: -10,
          frequency: Frequency.weekly,
          firstDate: DateTime(2026, 3, 1),
        ),
      ],
    );
    expect(runway.endingBalance, 80);
  });

  test('daysBelow counts the days under a threshold', () {
    final runway = project(
      startingBalance: 100,
      start: DateTime(2026, 3, 1),
      horizonDays: 6,
      items: [
        RecurringItem(
          name: 'Fee',
          amount: -60,
          frequency: Frequency.weekly,
          firstDate: DateTime(2026, 3, 3),
        ),
      ],
    );
    expect(runway.daysBelow(50), 4);
    expect(runway.daysBelow(0), 0);
  });

  test('debitBalanceDays adds up the days the balance is below zero', () {
    final runway = project(
      startingBalance: 100,
      start: DateTime(2026, 1, 1),
      horizonDays: 40,
      items: [
        RecurringItem(
          name: 'Rent',
          amount: -150,
          frequency: Frequency.monthly,
          firstDate: DateTime(2026, 1, 10),
        ),
      ],
    );
    expect(runway.debitBalanceDays, 1550);
  });

  test('debitBalanceDays is zero while the balance stays positive', () {
    final runway = project(
      startingBalance: 500,
      start: DateTime(2026, 1, 1),
      horizonDays: 30,
      items: [
        RecurringItem(
          name: 'Rent',
          amount: -150,
          frequency: Frequency.monthly,
          firstDate: DateTime(2026, 1, 10),
        ),
      ],
    );
    expect(runway.debitBalanceDays, 0);
  });

  test('dailySpendLimit spreads the room above the buffer over the days', () {
    final runway = project(
      startingBalance: 100,
      start: DateTime(2026, 3, 1),
      horizonDays: 10,
      items: [],
    );
    expect(runway.dailySpendLimit(0), closeTo(10, 0.001));
    expect(runway.dailySpendLimit(50), closeTo(5, 0.001));
  });

  test('dailySpendLimit follows the tightest day of the projection', () {
    final runway = project(
      startingBalance: 100,
      start: DateTime(2026, 3, 1),
      horizonDays: 10,
      items: [
        RecurringItem(
          name: 'Rent',
          amount: -50,
          frequency: Frequency.monthly,
          firstDate: DateTime(2026, 3, 5),
        ),
      ],
    );
    expect(runway.dailySpendLimit(0), closeTo(5, 0.001));
  });

  test('dailySpendLimit is zero when the buffer is already broken', () {
    final runway = project(
      startingBalance: 10,
      start: DateTime(2026, 3, 1),
      horizonDays: 5,
      items: [],
    );
    expect(runway.dailySpendLimit(50), 0);
  });
}
