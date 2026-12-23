import 'package:cash_runway/src/recurring_item.dart';
import 'package:cash_runway/src/upcoming.dart';
import 'package:test/test.dart';

void main() {
  RecurringItem item(String name, double amount, DateTime first) => RecurringItem(
        name: name,
        amount: amount,
        frequency: Frequency.once,
        firstDate: first,
      );

  test('one line per item, then the net', () {
    final week = upcomingDue([
      item('Salary', 14000, DateTime(2026, 12, 25)),
      item('Rent', -4500, DateTime(2026, 12, 26)),
    ], DateTime(2026, 12, 21), 7);
    final lines = upcomingCsv(week).trim().split('\n');
    expect(lines.first, 'date,name,amount');
    expect(lines.length, 4);
    expect(lines[1], '2026-12-25,"Salary",14000.00');
    expect(lines[2], '2026-12-26,"Rent",-4500.00');
    expect(lines[3], 'total,,9500.00');
  });

  test('a name with a comma stays one field', () {
    final week = upcomingDue(
        [item('Rent, flat 3', -4500, DateTime(2026, 12, 22))],
        DateTime(2026, 12, 21),
        7);
    expect(upcomingCsv(week).contains('"Rent, flat 3",-4500.00'), isTrue);
  });

  test('an empty window is the header and a zero net', () {
    final week = upcomingDue([], DateTime(2026, 12, 21), 7);
    expect(upcomingCsv(week).trim().split('\n').last, 'total,,0.00');
  });
}
