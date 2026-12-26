import 'package:cash_runway/src/recurring_item.dart';
import 'package:cash_runway/src/runway.dart';
import 'package:test/test.dart';

void main() {
  final item = RecurringItem(
    name: 'Rent',
    amount: -100,
    frequency: Frequency.once,
    firstDate: DateTime(2026, 12, 26),
  );

  test('the file carries the day balance and its change', () {
    final runway = project(
      startingBalance: 1000,
      items: [item],
      start: DateTime(2026, 12, 25),
      horizonDays: 3,
    );
    final lines = runway.toCsv().trim().split('\n');
    expect(lines.first, 'date,balance,change');
    expect(lines[1], '2026-12-25,1000.00,');
    expect(lines[2], '2026-12-26,900.00,-100.00');
    expect(lines[3], '2026-12-27,900.00,0.00');
  });

  test('an empty projection is the header alone', () {
    final runway = project(
        startingBalance: 0, items: [], start: DateTime(2026, 12, 25), horizonDays: 0);
    expect(runway.toCsv().trim(), 'date,balance,change');
  });
}
