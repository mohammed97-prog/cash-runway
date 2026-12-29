import 'package:cash_runway/src/report.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  MonthlySummary month(int year, int month, double opening, double income,
          double expenses, double closing, double lowest) =>
      MonthlySummary(
        year: year,
        month: month,
        openingBalance: opening,
        totalIncome: income,
        totalExpenses: expenses,
        closingBalance: closing,
        lowestBalance: lowest,
      );

  test('the CSV has a header and one line per month', () {
    final csv = monthlyReportCsv([
      month(2026, 12, 6000, 14000, 9000, 11000, 5400),
      month(2027, 1, 11000, 14000, 9000, 16000, 9800),
    ]);
    final lines = csv.trim().split('\n');
    expect(lines.first,
        'month,opening_balance,money_in,money_out,closing_balance,'
        'lowest_balance,change');
    expect(lines.length, 3);
    expect(lines[1], '2026-12,6000.00,14000.00,9000.00,11000.00,5400.00,');
    expect(lines[2], '2027-01,11000.00,14000.00,9000.00,16000.00,9800.00,5000.00');
  });

  test('a month number is padded so the rows sort as text', () {
    final csv = monthlyReportCsv([month(2027, 1, 0, 0, 0, 0, 0)]);
    expect(csv, contains('2027-01,'));
  });

  test('a negative lowest balance keeps its sign', () {
    final csv = monthlyReportCsv([month(2026, 12, 500, 0, 900, -400, -400)]);
    expect(csv, contains(',-400.00,-400.00'));
  });

  test('the change is the closing balance less the month before', () {
    final csv = monthlyReportCsv([
      month(2026, 11, 1000, 5000, 4000, 2000, 500),
      month(2026, 12, 2000, 6000, 4000, 4000, 900),
    ]);
    final lines = csv.trim().split('\n');
    expect(lines[1].endsWith(','), isTrue);
    expect(lines[2].endsWith(',2000.00'), isTrue);
  });

  test('no months is just the header', () {
    expect(monthlyReportCsv([]).trim().split('\n').length, 1);
  });
}
