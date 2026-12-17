import 'recurring_item.dart';
import 'runway.dart';

/// One pay cycle: the days from one income payment up to the day before the
/// next one. A salary to salary view is how most people plan a month, and it
/// lines up with the payroll cycle rather than the calendar month.
class PayCycle {
  PayCycle({
    required this.start,
    required this.end,
    required this.complete,
    required this.openingBalance,
    required this.totalIn,
    required this.totalOut,
    required this.lowestBalance,
    required this.closingBalance,
  });

  /// First day of the cycle. For the first cycle this is the projection start.
  final DateTime start;

  /// Last projected day of the cycle.
  final DateTime end;

  /// False when the horizon ended before the next payment arrived.
  final bool complete;

  /// Balance at the start of the cycle, before that day's items are applied.
  final double openingBalance;

  /// Income received during the cycle.
  final double totalIn;

  /// Money paid out during the cycle, as a positive total.
  final double totalOut;

  final double lowestBalance;

  /// Balance at the end of the last day of the cycle.
  final double closingBalance;

  int get days => _daysBetween(start, end) + 1;
}

int _daysBetween(DateTime a, DateTime b) {
  final utcA = DateTime.utc(a.year, a.month, a.day);
  final utcB = DateTime.utc(b.year, b.month, b.day);
  return utcB.difference(utcA).inDays;
}

/// Splits the projection into pay cycles, each starting on a payment of the
/// item called [incomeName]. The payment itself belongs to the cycle it
/// opens, so a salary on the 1st counts as income of the new cycle.
List<PayCycle> payCycleReport({
  required double startingBalance,
  required List<RecurringItem> items,
  required DateTime start,
  required String incomeName,
  int horizonDays = 90,
}) {
  RecurringItem? income;
  for (final item in items) {
    if (item.name == incomeName) income = item;
  }
  if (income == null) {
    throw ArgumentError('No item called $incomeName');
  }
  if (income.amount <= 0) {
    throw ArgumentError('$incomeName is not an income item');
  }
  if (horizonDays <= 0) return [];

  final cycles = <PayCycle>[];
  var balance = startingBalance;
  var opening = balance;
  var totalIn = 0.0;
  var totalOut = 0.0;
  var lowest = balance;
  var cycleStart = DateTime(start.year, start.month, start.day);
  var lastDay = cycleStart;
  var days = 0;

  void closeCycle(bool complete) {
    cycles.add(PayCycle(
      start: cycleStart,
      end: lastDay,
      complete: complete,
      openingBalance: opening,
      totalIn: totalIn,
      totalOut: totalOut,
      lowestBalance: lowest,
      closingBalance: balance,
    ));
  }

  for (var i = 0; i < horizonDays; i++) {
    final date = DateTime(start.year, start.month, start.day + i);
    if (days > 0 && income.occursOn(date)) {
      closeCycle(true);
      cycleStart = date;
      opening = balance;
      totalIn = 0;
      totalOut = 0;
      lowest = balance;
      days = 0;
    }
    for (final item in items) {
      if (!item.occursOn(date)) continue;
      balance += item.amount;
      if (item.amount >= 0) {
        totalIn += item.amount;
      } else {
        totalOut -= item.amount;
      }
    }
    if (balance < lowest) lowest = balance;
    lastDay = date;
    days++;
  }
  closeCycle(false);
  return cycles;
}

/// Renders the cycles as a fixed-width table. A cycle cut short by the end of
/// the projection is marked with an asterisk.
String formatPayCycleReport(List<PayCycle> cycles) {
  final buffer = StringBuffer()
    ..writeln('Cycle start  ${'Days'.padLeft(4)}  ${'Income'.padLeft(9)}  '
        '${'Expenses'.padLeft(9)}  ${'Lowest'.padLeft(9)}  '
        '${'Closing'.padLeft(9)}')
    ..writeln('-----------  ${'----'}  ${'---------'}  ${'---------'}  '
        '${'---------'}  ${'---------'}');
  for (final c in cycles) {
    final mark = c.complete ? ' ' : '*';
    buffer.writeln(
      '${isoDate(c.start)}  ${c.days.toString().padLeft(4)}  '
      '${_money(c.totalIn)}  ${_money(c.totalOut)}  '
      '${_money(c.lowestBalance)}  ${_money(c.closingBalance)}$mark',
    );
  }
  return buffer.toString();
}

String _money(double value) => value.toStringAsFixed(2).padLeft(9);

/// The pay cycles as CSV, one line per cycle, so the table on the reports
/// screen can go into a spreadsheet. A cycle the projection did not finish is
/// marked incomplete rather than being left looking like a whole one.
String payCycleCsv(List<PayCycle> cycles) {
  final buffer = StringBuffer(
      'start,end,days,complete,opening_balance,money_in,money_out,'
      'lowest_balance,closing_balance\n');
  for (final c in cycles) {
    final days = c.end.difference(c.start).inDays + 1;
    buffer.writeln('${_csvDate(c.start)},${_csvDate(c.end)},$days,'
        '${c.complete ? 'yes' : 'no'},'
        '${c.openingBalance.toStringAsFixed(2)},'
        '${c.totalIn.toStringAsFixed(2)},'
        '${c.totalOut.toStringAsFixed(2)},'
        '${c.lowestBalance.toStringAsFixed(2)},'
        '${c.closingBalance.toStringAsFixed(2)}');
  }
  return buffer.toString();
}

String _csvDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
