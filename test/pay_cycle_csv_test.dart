import 'package:cash_runway/src/pay_cycle.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PayCycle cycle(DateTime start, DateTime end, {bool complete = true}) =>
      PayCycle(
        start: start,
        end: end,
        complete: complete,
        openingBalance: 6000,
        totalIn: 14000,
        totalOut: 12200,
        lowestBalance: 6000,
        closingBalance: 7800,
      );

  test('the CSV has a header and one line per cycle', () {
    final csv = payCycleCsv([
      cycle(DateTime(2026, 12, 16), DateTime(2027, 1, 15)),
      cycle(DateTime(2027, 1, 16), DateTime(2027, 2, 15)),
    ]);
    final lines = csv.trim().split('\n');
    expect(lines.first,
        'start,end,days,complete,opening_balance,money_in,money_out,'
        'lowest_balance,closing_balance');
    expect(lines.length, 3);
    expect(lines[1], '2026-12-16,2027-01-15,31,yes,6000.00,14000.00,12200.00,6000.00,7800.00');
  });

  test('an unfinished cycle says so', () {
    final csv = payCycleCsv([
      cycle(DateTime(2027, 2, 16), DateTime(2027, 3, 15), complete: false),
    ]);
    expect(csv, contains(',no,'));
  });

  test('the days are counted with both ends in', () {
    final csv = payCycleCsv([cycle(DateTime(2026, 12, 16), DateTime(2026, 12, 16))]);
    expect(csv, contains(',1,yes,'));
  });

  test('no cycles is just the header', () {
    expect(payCycleCsv([]).trim().split('\n').length, 1);
  });
}
