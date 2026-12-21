import 'package:cash_runway/src/recurring_item.dart';
import 'package:cash_runway/src/upcoming.dart';
import 'package:test/test.dart';

void main() {
  final from = DateTime(2026, 12, 21);

  RecurringItem item(String name, double amount, Frequency frequency,
          DateTime first, {DateTime? endsOn}) =>
      RecurringItem(
        name: name,
        amount: amount,
        frequency: frequency,
        firstDate: first,
        endsOn: endsOn,
      );

  test('a bill inside the week is listed on its day', () {
    final week = upcomingDue(
        [item('Rent', -4500, Frequency.monthly, DateTime(2026, 12, 24))],
        from,
        7);
    expect(week.count, 1);
    expect(week.items.single.date, DateTime(2026, 12, 24));
    expect(week.items.single.amount, -4500);
    expect(week.to, DateTime(2026, 12, 28));
  });

  test('a bill outside the week is left out', () {
    final week = upcomingDue(
        [item('Rent', -4500, Frequency.monthly, DateTime(2026, 12, 5))], from, 7);
    expect(week.count, 0);
  });

  test('a weekly bill appears once, on its next day', () {
    final week = upcomingDue(
        [item('Groceries', -900, Frequency.weekly, DateTime(2026, 12, 21))],
        from,
        7);
    expect(week.count, 1);
    expect(week.items.single.date, DateTime(2026, 12, 21));
  });

  test('an item that has ended is left out', () {
    final week = upcomingDue([
      item('Loan', -800, Frequency.monthly, DateTime(2026, 12, 22),
          endsOn: DateTime(2026, 12, 20)),
    ], from, 7);
    expect(week.count, 0);
  });

  test('money in, money out and the net over the week', () {
    final week = upcomingDue([
      item('Salary', 14000, Frequency.monthly, DateTime(2026, 12, 25)),
      item('Rent', -4500, Frequency.monthly, DateTime(2026, 12, 26)),
      item('Groceries', -900, Frequency.weekly, DateTime(2026, 12, 22)),
    ], from, 7);
    expect(week.count, 3);
    expect(week.moneyIn, 14000);
    expect(week.moneyOut, 5400);
    expect(week.net, 8600);
  });

  test('the days are in order, and the name breaks a tie', () {
    final week = upcomingDue([
      item('Zeta', -100, Frequency.once, DateTime(2026, 12, 23)),
      item('Alpha', -200, Frequency.once, DateTime(2026, 12, 23)),
      item('Rent', -4500, Frequency.monthly, DateTime(2026, 12, 22)),
    ], from, 7);
    expect(week.items.map((entry) => entry.item.name).toList(),
        ['Rent', 'Alpha', 'Zeta']);
  });

  test('a one off lands on its own day', () {
    final week = upcomingDue(
        [item('Car repair', -1200, Frequency.once, DateTime(2026, 12, 24))],
        from,
        7);
    expect(week.count, 1);
    expect(week.items.single.date, DateTime(2026, 12, 24));
  });

  test('a monthly bill on the 31st is found on the last day of a short month',
      () {
    final week = upcomingDue(
        [item('Rent', -4500, Frequency.monthly, DateTime(2026, 1, 31))],
        DateTime(2027, 2, 1),
        27);
    expect(week.count, 1);
    expect(week.items.single.date, DateTime(2027, 2, 28));
  });

  test('a window of no days is the day itself', () {
    final week = upcomingDue([
      item('Groceries', -900, Frequency.weekly, DateTime(2026, 12, 21)),
      item('Rent', -4500, Frequency.monthly, DateTime(2026, 12, 22)),
    ], from, 0);
    expect(week.count, 1);
    expect(week.items.single.item.name, 'Groceries');
    expect(week.to, from);
  });

  test('a negative window is refused', () {
    expect(() => upcomingDue([], from, -1), throwsArgumentError);
  });
}
