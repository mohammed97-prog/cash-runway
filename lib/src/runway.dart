import 'recurring_item.dart';

class DayBalance {
  DayBalance(this.date, this.balance);

  final DateTime date;
  final double balance;
}

class Runway {
  Runway(this.days);

  final List<DayBalance> days;

  /// First day the balance drops below zero, or null if it never does.
  DateTime? get firstShortfall {
    for (final d in days) {
      if (d.balance < 0) return d.date;
    }
    return null;
  }

  double get lowestBalance =>
      days.map((d) => d.balance).reduce((a, b) => a < b ? a : b);

  /// Balance at the end of the last projected day.
  double get endingBalance => days.last.balance;

  /// First day the balance falls below [threshold], or null if it never does.
  /// Pass 0 to find the overdraft date, or a positive amount to keep a
  /// minimum buffer in the account.
  DateTime? firstDayBelow(double threshold) {
    for (final d in days) {
      if (d.balance < threshold) return d.date;
    }
    return null;
  }

  /// Number of projected days that end below [threshold].
  int daysBelow(double threshold) =>
      days.where((d) => d.balance < threshold).length;

  /// Sum of the negative balances over the projection: each day the account
  /// is overdrawn adds the amount owed for one day. Banks charge overdraft
  /// interest on this figure.
  double get debitBalanceDays => days.fold(
      0.0, (sum, d) => d.balance < 0 ? sum - d.balance : sum);

  /// Interest on the days the balance is below zero, at [annualRatePercent],
  /// over a 365 day year.
  double overdraftInterest(double annualRatePercent) {
    if (annualRatePercent < 0) {
      throw ArgumentError('Rate cannot be negative');
    }
    return debitBalanceDays * annualRatePercent / 100 / 365;
  }

  /// Amount that can be spent every day from the first day of the projection
  /// and still leave the balance at or above [buffer] on every later day.
  ///
  /// Spending counts from the first projected day, so a day that ends close
  /// to the buffer early in the projection limits the daily amount more than
  /// a later day with the same balance.
  double dailySpendLimit(double buffer) {
    if (days.isEmpty) {
      throw StateError('The projection has no days');
    }
    var limit = days.first.balance - buffer;
    for (var i = 0; i < days.length; i++) {
      final room = (days[i].balance - buffer) / (i + 1);
      if (room < limit) limit = room;
    }
    return limit < 0 ? 0 : limit;
  }

  /// The projection as CSV: one line per day, `date,balance`.
  String toCsv() {
    final buffer = StringBuffer('date,balance\n');
    for (final d in days) {
      buffer.writeln('${isoDate(d.date)},${d.balance.toStringAsFixed(2)}');
    }
    return buffer.toString();
  }
}

/// Formats a date as YYYY-MM-DD.
String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Projects the balance for [horizonDays] days starting on [start].
/// Items that occur on [start] are included in the first day.
Runway project({
  required double startingBalance,
  required List<RecurringItem> items,
  required DateTime start,
  int horizonDays = 90,
}) {
  final days = <DayBalance>[];
  var balance = startingBalance;
  for (var i = 0; i < horizonDays; i++) {
    final date = DateTime(start.year, start.month, start.day + i);
    for (final item in items) {
      if (item.occursOn(date)) balance += item.amount;
    }
    days.add(DayBalance(date, balance));
  }
  return Runway(days);
}
