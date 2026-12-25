import 'package:cash_runway/src/recurring_item.dart';
import 'package:test/test.dart';

void main() {
  final asOf = DateTime(2026, 12, 25);

  RecurringItem item(String name, double amount, Frequency frequency,
          DateTime first) =>
      RecurringItem(
        name: name,
        amount: amount,
        frequency: frequency,
        firstDate: first,
      );

  test('the month leaves the income less the bills', () {
    final items = [
      item('Salary', 14000, Frequency.monthly, DateTime(2026, 1, 1)),
      item('Rent', -4500, Frequency.monthly, DateTime(2026, 1, 1)),
      item('Groceries', -900, Frequency.weekly, DateTime(2026, 1, 1)),
    ];
    // 14000 less 4500 less 900 * 52/12 (3900).
    expect(monthlyNet(items, asOf), closeTo(5600, 0.01));
  });

  test('bills larger than the income leave a negative figure', () {
    final items = [
      item('Salary', 2000, Frequency.monthly, DateTime(2026, 1, 1)),
      item('Rent', -4500, Frequency.monthly, DateTime(2026, 1, 1)),
    ];
    expect(monthlyNet(items, asOf), -2500);
  });

  test('an item that has ended is left out of both sides', () {
    final items = [
      item('Salary', 5000, Frequency.monthly, DateTime(2026, 1, 1)),
      RecurringItem(
        name: 'Loan',
        amount: -800,
        frequency: Frequency.monthly,
        firstDate: DateTime(2026, 1, 1),
        endsOn: DateTime(2026, 11, 1),
      ),
    ];
    expect(monthlyNet(items, asOf), 5000);
  });

  test('nothing entered leaves nothing', () {
    expect(monthlyNet([], asOf), 0);
  });
}
