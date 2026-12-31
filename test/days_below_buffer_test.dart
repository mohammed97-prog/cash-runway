import 'package:cash_runway/src/recurring_item.dart';
import 'package:cash_runway/src/runway.dart';
import 'package:test/test.dart';

void main() {
  test('the days under the buffer are counted, not just the first', () {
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
    // 1000, 400, 400, 400: three days below a 500 buffer.
    expect(runway.daysBelowBuffer(500), 3);
    expect(runway.daysBelowBuffer(100), 0);
  });
}
