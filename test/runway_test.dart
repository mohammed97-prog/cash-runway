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
}
