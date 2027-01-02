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

  /// The day the balance is lowest, the first one when two days tie. It says
  /// when the money bottoms out, which a single figure cannot.
  DateTime get lowestDay {
    var low = days.first;
    for (final d in days) {
      if (d.balance < low.balance) low = d;
    }
    return low.date;
  }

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
  /// is overdrawn adds the amount owed for one day, which is how much the
  /// account was short over the window.
  double get debitBalanceDays => days.fold(
      0.0, (sum, d) => d.balance < 0 ? sum - d.balance : sum);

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

  /// The projection as CSV: one line per day, `date,balance,change`.
  ///
  /// The change is that day's movement, the balance less the day before it.
  /// The first day has no day before it in the file, so its change is left
  /// empty rather than guessed from a starting balance the file does not hold.
  /// The change in the balance from the day before the day at [index], or null
  /// for the first day, which has nothing before it. The same figure the CSV
  /// carries, so the screen and the file agree.
  double? changeAt(int index) {
    if (index <= 0 || index >= days.length) return null;
    return days[index].balance - days[index - 1].balance;
  }

  /// The first day the balance falls below [buffer], which is the day the
  /// cushion is gone even though the account is still in credit.
  DayBalance? firstBelowBuffer(double buffer) {
    for (final d in days) {
      if (d.balance < buffer) return d;
    }
    return null;
  }

  /// The projection in one line, for a heading or a message: the lowest balance
  /// and its day, where it ends, and the first day below zero when there is one.
  String summaryText() {
    if (days.isEmpty) return 'No days projected';
    final short = firstShortfall;
    final parts = [
      'Lowest ${lowestBalance.toStringAsFixed(2)} on ${isoDate(lowestDay)}',
      'ends at ${endingBalance.toStringAsFixed(2)}',
      if (short != null) 'below zero from ${isoDate(short)}',
    ];
    return parts.join(', ');
  }

  /// The first day the balance falls below zero after [from], which is the
  /// shortfall that still lies ahead rather than the one already behind you.
  DateTime? firstShortfallAfter(DateTime from) {
    for (final d in days) {
      if (d.date.isBefore(from)) continue;
      if (d.balance < 0) return d.date;
    }
    return null;
  }

  /// How many days of the projection end below [buffer], which says how long
  /// the cushion is gone rather than only when it goes.
  int daysBelowBuffer(double buffer) =>
      days.where((d) => d.balance < buffer).length;

  /// The largest drop from one day to the next, as a positive amount, or 0
  /// when the balance never falls. The month's bills show up here as one
  /// figure, which is what a reader asks for when a month is heavier than usual.
  double get biggestFall {
    var fall = 0.0;
    for (var i = 1; i < days.length; i++) {
      final drop = days[i - 1].balance - days[i].balance;
      if (drop > fall) fall = drop;
    }
    return fall;
  }

  /// The day the biggest fall lands on, or null when the balance never falls.
  DayBalance? get biggestFallDay {
    DayBalance? worst;
    var fall = 0.0;
    for (var i = 1; i < days.length; i++) {
      final drop = days[i - 1].balance - days[i].balance;
      if (drop > fall) {
        fall = drop;
        worst = days[i];
      }
    }
    return worst;
  }

  String toCsv() {
    final buffer = StringBuffer('date,balance,change\n');
    double? previous;
    for (final d in days) {
      final change =
          previous == null ? '' : (d.balance - previous).toStringAsFixed(2);
      buffer.writeln(
          '${isoDate(d.date)},${d.balance.toStringAsFixed(2)},$change');
      previous = d.balance;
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
