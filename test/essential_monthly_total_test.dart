import 'package:cash_runway/src/recurring_item.dart';
import 'package:flutter_test/flutter_test.dart';

RecurringItem bill(String name, double amount,
        {bool essential = false, DateTime? endsOn}) =>
    RecurringItem(
      name: name,
      amount: amount,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 12, 5),
      essential: essential,
      endsOn: endsOn,
    );

void main() {
  final asOf = DateTime(2026, 12, 1);

  test('only the essential bills are counted', () {
    final items = [
      bill('Rent', -4500, essential: true),
      bill('Gym', -600),
      bill('Insurance', -300, essential: true),
    ];
    expect(monthlyTotal(items, income: false, asOf: asOf), 5400);
    expect(
        monthlyTotal(items, income: false, asOf: asOf, essentialsOnly: true),
        4800);
  });

  test('an essential bill that has ended is left out of both figures', () {
    final items = [
      bill('Rent', -4500, essential: true),
      bill('Old loan', -1200, essential: true, endsOn: DateTime(2026, 8, 20)),
    ];
    expect(monthlyTotal(items, income: false, asOf: asOf), 4500);
    expect(
        monthlyTotal(items, income: false, asOf: asOf, essentialsOnly: true),
        4500);
  });

  test('with no essential bills the figure is zero', () {
    final items = [bill('Gym', -600), bill('Streaming', -200)];
    expect(
        monthlyTotal(items, income: false, asOf: asOf, essentialsOnly: true), 0);
  });

  test('the flag does not touch the income figure', () {
    final salary = RecurringItem(
      name: 'Salary',
      amount: 14000,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 12, 1),
    );
    expect(
        monthlyTotal([salary], income: true, asOf: asOf, essentialsOnly: true),
        14000);
  });
}
