import 'package:cash_runway/src/recurring_item.dart';
import 'package:flutter_test/flutter_test.dart';

RecurringItem salary() => RecurringItem(
      name: 'Salary',
      amount: 14000,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 12, 1),
    );

RecurringItem rent() => RecurringItem(
      name: 'Rent',
      amount: -4500,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 12, 5),
    );

RecurringItem carLoan({DateTime? endsOn}) => RecurringItem(
      name: 'Car instalment',
      amount: -1200,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 12, 20),
      endsOn: endsOn,
    );

void main() {
  test('an item that has already ended is not counted in the bills', () {
    final items = [
      salary(),
      rent(),
      carLoan(endsOn: DateTime(2026, 8, 20)),
    ];
    // The instalment finished in August, so December's bills are the rent.
    expect(monthlyTotal(items, income: false, asOf: DateTime(2026, 12, 1)), 4500);
  });

  test('an item that ends during the projection still counts', () {
    final items = [
      rent(),
      carLoan(endsOn: DateTime(2027, 3, 20)),
    ];
    expect(monthlyTotal(items, income: false, asOf: DateTime(2026, 12, 1)), 5700);
  });

  test('an item ending on the start date still counts for that day', () {
    final items = [
      rent(),
      carLoan(endsOn: DateTime(2026, 12, 1)),
    ];
    expect(monthlyTotal(items, income: false, asOf: DateTime(2026, 12, 1)), 5700);
  });

  test('an item with no end date always counts', () {
    final items = [salary(), rent(), carLoan()];
    expect(monthlyTotal(items, income: true, asOf: DateTime(2030, 1, 1)), 14000);
    expect(monthlyTotal(items, income: false, asOf: DateTime(2030, 1, 1)), 5700);
  });

  test('an ended income item is left out of the income figure', () {
    final bonus = RecurringItem(
      name: 'Old allowance',
      amount: 800,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 1, 1),
      endsOn: DateTime(2026, 6, 1),
    );
    expect(
        monthlyTotal([salary(), bonus], income: true, asOf: DateTime(2026, 12, 1)),
        14000);
  });

  test('weekly items are still counted on a monthly basis', () {
    final groceries = RecurringItem(
      name: 'Groceries',
      amount: -900,
      frequency: Frequency.weekly,
      firstDate: DateTime(2026, 12, 1),
    );
    expect(
        monthlyTotal([groceries], income: false, asOf: DateTime(2026, 12, 1)),
        closeTo(900 * 52 / 12, 0.001));
  });

  test('a one off is not part of a monthly figure', () {
    final repair = RecurringItem(
      name: 'Car repair',
      amount: -2500,
      frequency: Frequency.once,
      firstDate: DateTime(2026, 12, 10),
    );
    expect(monthlyTotal([repair], income: false, asOf: DateTime(2026, 12, 1)), 0);
  });
}
