import 'package:cash_runway/src/recurring_item.dart';
import 'package:cash_runway/src/runway.dart';
import 'package:test/test.dart';

void main() {
  test('the summary names the lowest balance, its day and the end', () {
    final runway = project(
      startingBalance: 1000,
      start: DateTime(2026, 3, 1),
      horizonDays: 3,
      items: [
        RecurringItem(
          name: 'Rent',
          amount: -400,
          frequency: Frequency.once,
          firstDate: DateTime(2026, 3, 2),
        ),
      ],
    );
    expect(runway.summaryText(),
        'Lowest 600.00 on 2026-03-02, ends at 600.00');
  });

  test('a projection that dips below zero says when', () {
    final runway = project(
      startingBalance: 100,
      start: DateTime(2026, 3, 1),
      horizonDays: 2,
      items: [
        RecurringItem(
          name: 'Rent',
          amount: -500,
          frequency: Frequency.once,
          firstDate: DateTime(2026, 3, 2),
        ),
      ],
    );
    expect(runway.summaryText(),
        'Lowest -400.00 on 2026-03-02, ends at -400.00, below zero from 2026-03-02');
  });
}
