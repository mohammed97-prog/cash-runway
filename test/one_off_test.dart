import 'package:cash_runway/src/recurring_item.dart';
import 'package:cash_runway/src/runway.dart';
import 'package:flutter_test/flutter_test.dart';

RecurringItem salary() => RecurringItem(
      name: 'Salary',
      amount: 5000,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 12, 1),
    );

void main() {
  test('a one off item only lands on its own day', () {
    final item = RecurringItem(
      name: 'Car repair',
      amount: -1200,
      frequency: Frequency.once,
      firstDate: DateTime(2026, 12, 15),
    );
    expect(item.occursOn(DateTime(2026, 12, 15)), isTrue);
    expect(item.occursOn(DateTime(2026, 12, 14)), isFalse);
    expect(item.occursOn(DateTime(2026, 12, 16)), isFalse);
    expect(item.occursOn(DateTime(2027, 1, 15)), isFalse);
  });

  test('the projection takes a one off out once and leaves it out after', () {
    final repair = RecurringItem(
      name: 'Car repair',
      amount: -1200,
      frequency: Frequency.once,
      firstDate: DateTime(2026, 12, 3),
    );
    final runway = project(
      startingBalance: 3000,
      items: [salary(), repair],
      start: DateTime(2026, 12, 1),
      horizonDays: 10,
    );

    final before = runway.days.firstWhere((d) => d.date == DateTime(2026, 12, 2));
    final on = runway.days.firstWhere((d) => d.date == DateTime(2026, 12, 3));
    final after = runway.days.firstWhere((d) => d.date == DateTime(2026, 12, 4));

    expect(on.balance, before.balance - 1200);
    expect(after.balance, on.balance);
  });

  test('a one off is not part of the monthly average', () {
    final repair = RecurringItem(
      name: 'Car repair',
      amount: -1200,
      frequency: Frequency.once,
      firstDate: DateTime(2026, 12, 3),
    );
    // Only the salary is monthly, so the month costs nothing beyond it.
    final runway = project(
      startingBalance: 3000,
      items: [salary(), repair],
      start: DateTime(2026, 12, 1),
      horizonDays: 31,
    );
    final days = runway.days.length;
    expect(days, 31);
    // One salary and one repair over the window: 5,000 in, 1,200 out.
    expect(runway.endingBalance, 3000 + 5000 - 1200);
  });
}
