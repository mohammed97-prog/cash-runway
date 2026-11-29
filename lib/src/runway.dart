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
}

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
