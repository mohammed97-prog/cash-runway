import 'package:cash_runway/src/recurring_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the CSV has a header and one line per item', () {
    final csv = itemsCsv([
      RecurringItem(
        name: 'Salary',
        amount: 14000,
        frequency: Frequency.monthly,
        firstDate: DateTime(2026, 12, 1),
      ),
      RecurringItem(
        name: 'Groceries',
        amount: -900,
        frequency: Frequency.weekly,
        firstDate: DateTime(2026, 12, 1),
        essential: true,
      ),
    ]);
    final lines = csv.trim().split('\n');
    expect(lines.first,
        'name,amount,frequency,first_date,last_date,essential,'
        'monthly_equivalent');
    expect(lines.length, 3);
    expect(lines[1], '"Salary",14000.00,monthly,2026-12-01,,no,14000.00');
    expect(lines[2], startsWith('"Groceries",-900.00,weekly,2026-12-01,,yes,'));
  });

  test('a last payment date is carried', () {
    final csv = itemsCsv([
      RecurringItem(
        name: 'Car instalment',
        amount: -1200,
        frequency: Frequency.monthly,
        firstDate: DateTime(2026, 1, 20),
        endsOn: DateTime(2026, 8, 20),
      ),
    ]);
    expect(csv, contains('2026-01-20,2026-08-20,no,'));
  });

  test('a name with a comma is quoted', () {
    final csv = itemsCsv([
      RecurringItem(
        name: 'Rent, flat 3',
        amount: -4500,
        frequency: Frequency.monthly,
        firstDate: DateTime(2026, 12, 5),
      ),
    ]);
    expect(csv, contains('"Rent, flat 3"'));
  });

  test('the monthly equivalent matches the item getter', () {
    final weekly = RecurringItem(
      name: 'Groceries',
      amount: -900,
      frequency: Frequency.weekly,
      firstDate: DateTime(2026, 12, 1),
    );
    expect(itemsCsv([weekly]),
        contains(weekly.monthlyEquivalent.toStringAsFixed(2)));
  });

  test('no items is just the header', () {
    expect(itemsCsv([]).trim().split('\n').length, 1);
  });
}
