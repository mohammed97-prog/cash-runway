import 'package:cash_runway/src/recurring_item.dart';
import 'package:flutter_test/flutter_test.dart';

RecurringItem item(String name) => RecurringItem(
      name: name,
      amount: -100,
      frequency: Frequency.monthly,
      firstDate: DateTime(2026, 12, 1),
    );

void main() {
  final items = [item('Rent'), item('School fees'), item('Groceries')];

  test('an empty search returns every item', () {
    expect(itemsMatching(items, '').length, 3);
    expect(itemsMatching(items, '  ').length, 3);
  });

  test('a name match ignores case', () {
    expect(itemsMatching(items, 'RENT').map((i) => i.name), ['Rent']);
  });

  test('a word inside a name matches', () {
    expect(itemsMatching(items, 'school').map((i) => i.name), ['School fees']);
  });

  test('nothing matching gives an empty list', () {
    expect(itemsMatching(items, 'car'), isEmpty);
  });

  test('the search does not change the list it was given', () {
    itemsMatching(items, 'rent');
    expect(items.length, 3);
  });
}
