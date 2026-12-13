import 'package:cash_runway/src/recurring_item.dart';
import 'package:flutter_test/flutter_test.dart';

RecurringItem item(double amount, Frequency frequency) => RecurringItem(
      name: 'Item',
      amount: amount,
      frequency: frequency,
      firstDate: DateTime(2026, 12, 1),
    );

void main() {
  test('a monthly item is worth its own amount', () {
    expect(item(-4500, Frequency.monthly).monthlyEquivalent, -4500);
  });

  test('a weekly item is counted 52/12 times', () {
    expect(item(-900, Frequency.weekly).monthlyEquivalent,
        closeTo(-900 * 52 / 12, 0.0001));
  });

  test('a biweekly item is counted 26/12 times', () {
    expect(item(-450, Frequency.biweekly).monthlyEquivalent,
        closeTo(-450 * 26 / 12, 0.0001));
  });

  test('a one off is worth nothing in a monthly average', () {
    expect(item(-1200, Frequency.once).monthlyEquivalent, 0);
  });

  test('income keeps its sign', () {
    expect(item(14000, Frequency.monthly).monthlyEquivalent, 14000);
  });
}
