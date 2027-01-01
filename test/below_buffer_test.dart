import 'package:cash_runway/src/recurring_item.dart';
import 'package:cash_runway/src/runway.dart';
import 'package:test/test.dart';

void main() {
  test('the first day under the buffer is the day the cushion goes', () {
    final runway = project(
      startingBalance: 1000,
      start: DateTime(2026, 3, 1),
      horizonDays: 4,
      items: [
        RecurringItem(
          name: 'Rent',
          amount: -600,
          frequency: Frequency.once,
          firstDate: DateTime(2026, 3, 2),
        ),
      ],
    );
    expect(runway.firstBelowBuffer(500)?.date, DateTime(2026, 3, 2));
    expect(runway.firstBelowBuffer(100), isNull);
  });

  test('a balance already under the buffer is below it on the first day', () {
    final runway = project(
        startingBalance: 100,
        items: const [],
        start: DateTime(2026, 3, 1),
        horizonDays: 2);
    expect(runway.firstBelowBuffer(500)?.date, DateTime(2026, 3, 1));
  });

  test('the first shortfall after a date is the one still ahead', () {
    final runway = project(
      startingBalance: 1000,
      start: DateTime(2026, 3, 1),
      horizonDays: 6,
      items: [
        RecurringItem(
          name: 'Rent',
          amount: -1200,
          frequency: Frequency.once,
          firstDate: DateTime(2026, 3, 3),
        ),
      ],
    );
    expect(runway.firstShortfallAfter(DateTime(2026, 3, 1)),
        DateTime(2026, 3, 3));
    // Past the end of the projection there is nothing ahead to report.
    expect(runway.firstShortfallAfter(DateTime(2026, 3, 7)), isNull);
  });
}
