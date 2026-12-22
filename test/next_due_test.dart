import 'package:cash_runway/src/recurring_item.dart';
import 'package:test/test.dart';

void main() {
  RecurringItem item(String name, Frequency frequency, DateTime first,
          {DateTime? endsOn}) =>
      RecurringItem(
        name: name,
        amount: -100,
        frequency: frequency,
        firstDate: first,
        endsOn: endsOn,
      );

  test('a monthly bill gives the next time it falls due', () {
    final due = nextDueOn(
        item('Rent', Frequency.monthly, DateTime(2026, 12, 5)),
        DateTime(2026, 12, 21));
    expect(due, DateTime(2027, 1, 5));
  });

  test('a bill due today is due today', () {
    final due = nextDueOn(
        item('Rent', Frequency.monthly, DateTime(2026, 12, 21)),
        DateTime(2026, 12, 21));
    expect(due, DateTime(2026, 12, 21));
  });

  test('a weekly bill gives the next week, not the first date', () {
    final due = nextDueOn(
        item('Groceries', Frequency.weekly, DateTime(2026, 12, 1)),
        DateTime(2026, 12, 21));
    expect(due, DateTime(2026, 12, 22));
  });

  test('an item that has ended has no next day', () {
    final due = nextDueOn(
        item('Loan', Frequency.monthly, DateTime(2026, 1, 10),
            endsOn: DateTime(2026, 11, 10)),
        DateTime(2026, 12, 21));
    expect(due, isNull);
  });

  test('a monthly bill on the 31st lands on the last day of a short month', () {
    final due = nextDueOn(
        item('Rent', Frequency.monthly, DateTime(2026, 1, 31)),
        DateTime(2027, 2, 1));
    expect(due, DateTime(2027, 2, 28));
  });

  test('a one off in the past has no next day', () {
    final due = nextDueOn(
        item('Repair', Frequency.once, DateTime(2026, 12, 1)),
        DateTime(2026, 12, 21));
    expect(due, isNull);
  });

  test('a one off still ahead gives its own day', () {
    final due = nextDueOn(
        item('Repair', Frequency.once, DateTime(2026, 12, 24)),
        DateTime(2026, 12, 21));
    expect(due, DateTime(2026, 12, 24));
  });
}
