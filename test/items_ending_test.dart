import 'package:cash_runway/src/recurring_item.dart';
import 'package:test/test.dart';

void main() {
  final from = DateTime(2026, 12, 24);

  RecurringItem item(String name, DateTime first, {DateTime? endsOn}) =>
      RecurringItem(
        name: name,
        amount: -100,
        frequency: Frequency.monthly,
        firstDate: first,
        endsOn: endsOn,
      );

  test('an item that stops inside the window is listed with its last day', () {
    final ending = itemsEndingWithin(
        [item('Loan', DateTime(2026, 1, 10), endsOn: DateTime(2027, 2, 10))],
        from,
        90);
    expect(ending.length, 1);
    expect(ending.single.item.name, 'Loan');
    expect(ending.single.lastDay, DateTime(2027, 2, 10));
  });

  test('an item that stops after the window is left out', () {
    final ending = itemsEndingWithin(
        [item('Loan', DateTime(2026, 1, 10), endsOn: DateTime(2027, 9, 10))],
        from,
        90);
    expect(ending, isEmpty);
  });

  test('an item that already stopped is left out', () {
    final ending = itemsEndingWithin(
        [item('Loan', DateTime(2026, 1, 10), endsOn: DateTime(2026, 11, 10))],
        from,
        90);
    expect(ending, isEmpty);
  });

  test('an item with no last date never stops', () {
    final ending =
        itemsEndingWithin([item('Rent', DateTime(2026, 1, 1))], from, 90);
    expect(ending, isEmpty);
  });

  test('the soonest to stop comes first', () {
    final ending = itemsEndingWithin([
      item('School', DateTime(2026, 1, 1), endsOn: DateTime(2027, 3, 1)),
      item('Loan', DateTime(2026, 1, 1), endsOn: DateTime(2027, 1, 15)),
    ], from, 90);
    expect(ending.map((e) => e.item.name).toList(), ['Loan', 'School']);
  });
}
