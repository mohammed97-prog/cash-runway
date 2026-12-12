import 'package:cash_runway/src/recurring_item.dart';
import 'package:cash_runway/src/runway.dart';
import 'package:flutter_test/flutter_test.dart';

RecurringItem salary() => RecurringItem(
      name: 'Salary',
      amount: 5000,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 12, 1),
    );

RecurringItem rent({bool essential = true}) => RecurringItem(
      name: 'Rent',
      amount: -4500,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 12, 5),
      essential: essential,
    );

RecurringItem gym() => RecurringItem(
      name: 'Gym',
      amount: -600,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 12, 8),
    );

void main() {
  test('an item is discretionary unless it is marked essential', () {
    expect(salary().essential, isFalse);
    expect(rent().essential, isTrue);
  });

  test('dropping the discretionary bills leaves the essentials and income', () {
    final items = [salary(), rent(), gym()];
    final all = project(
      startingBalance: 0,
      items: items,
      start: DateTime(2026, 12, 1),
      horizonDays: 40,
    );
    final essentials = project(
      startingBalance: 0,
      items: [for (final item in items) if (item.essential || item.amount >= 0) item],
      start: DateTime(2026, 12, 1),
      horizonDays: 40,
    );

    expect(all.firstShortfall, isNotNull);
    expect(essentials.firstShortfall, isNull);
    expect(essentials.endingBalance, all.endingBalance + 1200);
  });

  test('a month with only essentials projects the same either way', () {
    final items = [salary(), rent()];
    final all = project(
      startingBalance: 0,
      items: items,
      start: DateTime(2026, 12, 1),
      horizonDays: 40,
    );
    final essentials = project(
      startingBalance: 0,
      items: [for (final item in items) if (item.essential || item.amount >= 0) item],
      start: DateTime(2026, 12, 1),
      horizonDays: 40,
    );
    expect(essentials.endingBalance, all.endingBalance);
  });
}
