import 'package:cash_runway/src/recurring_item.dart';
import 'package:cash_runway/src/runway.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an item with a last payment stops after it', () {
    final loan = RecurringItem(
      name: 'Car loan',
      amount: -1500,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 12, 5),
      endsOn: DateTime(2027, 2, 5),
    );
    expect(loan.occursOn(DateTime(2026, 12, 5)), isTrue);
    expect(loan.occursOn(DateTime(2027, 1, 5)), isTrue);
    expect(loan.occursOn(DateTime(2027, 2, 5)), isTrue);
    expect(loan.occursOn(DateTime(2027, 3, 5)), isFalse);
  });

  test('the projection stops carrying an item after its last payment', () {
    final loan = RecurringItem(
      name: 'Car loan',
      amount: -1500,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 12, 5),
      endsOn: DateTime(2027, 1, 5),
    );
    final runway = project(
      startingBalance: 5000,
      items: [loan],
      start: DateTime(2026, 12, 1),
      horizonDays: 90,
    );
    // Two instalments inside the window: 5,000 - 3,000.
    expect(runway.endingBalance, 2000);
    final later =
        runway.days.firstWhere((d) => d.date == DateTime(2027, 2, 6));
    expect(later.balance, 2000);
  });

  test('a last payment before the first date pays nothing', () {
    final item = RecurringItem(
      name: 'Typo',
      amount: -100,
      frequency: Frequency.weekly,
      firstDate: DateTime(2026, 12, 10),
      endsOn: DateTime(2026, 12, 9),
    );
    expect(item.occursOn(DateTime(2026, 12, 10)), isFalse);
  });

  test('an item with no last payment keeps going', () {
    final item = RecurringItem(
      name: 'Rent',
      amount: -4500,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 12, 1),
    );
    expect(item.occursOn(DateTime(2030, 12, 1)), isTrue);
  });
}
