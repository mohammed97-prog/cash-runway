import 'recurring_item.dart';

/// One item falling due in the coming days.
class UpcomingItem {
  const UpcomingItem({required this.item, required this.date});

  final RecurringItem item;

  /// The day it falls due, inside the window.
  final DateTime date;

  double get amount => item.amount;
}

/// What falls due between [from] and that many days after it, soonest first.
///
/// One entry per item: the next time it falls due inside the window. A weekly
/// bill appears once, not once per week, because this answers what is coming
/// up next, which is the question the projection chart cannot answer at a
/// glance. An item that has already ended is left out, the same rule the
/// projection and the monthly totals follow.
class Upcoming {
  const Upcoming({required this.from, required this.to, required this.items});

  final DateTime from;
  final DateTime to;
  final List<UpcomingItem> items;

  int get count => items.length;

  /// Money coming in over the window.
  double get moneyIn => items
      .where((entry) => entry.amount > 0)
      .fold(0.0, (sum, entry) => sum + entry.amount);

  /// Money going out over the window, as a positive figure.
  double get moneyOut => items
      .where((entry) => entry.amount < 0)
      .fold(0.0, (sum, entry) => sum - entry.amount);

  /// What the window does to the balance: money in less money out.
  double get net => items.fold(0.0, (sum, entry) => sum + entry.amount);
}

/// The next time each item falls due from [from] up to [days] days after it.
///
/// Both ends of the window are included, so a bill due today and one due on the
/// last day of the window are both in it. The days are walked rather than
/// counted, so a monthly bill anchored to the 31st is found on the last day of
/// a short month, exactly as the projection charges it.
Upcoming upcomingDue(List<RecurringItem> items, DateTime from, int days) {
  if (days < 0) throw ArgumentError('Window cannot be negative');
  final start = DateTime(from.year, from.month, from.day);
  final to = DateTime(start.year, start.month, start.day + days);
  final found = <UpcomingItem>[];
  for (final item in items) {
    for (var i = 0; i <= days; i++) {
      final day = DateTime(start.year, start.month, start.day + i);
      if (day.isAfter(to)) break;
      if (hasEndedBy(item, day)) continue;
      if (!item.occursOn(day)) continue;
      found.add(UpcomingItem(item: item, date: day));
      break;
    }
  }
  found.sort((a, b) {
    final byDate = a.date.compareTo(b.date);
    return byDate != 0 ? byDate : a.item.name.compareTo(b.item.name);
  });
  return Upcoming(from: start, to: to, items: found);
}

/// The window as CSV: one line per item with its date, its name and its
/// amount, then the net for the window. A window that is read on the screen
/// and then needed in a message or a spreadsheet is the same list either way.
String upcomingCsv(Upcoming upcoming) {
  final buffer = StringBuffer('date,name,amount\n');
  for (final entry in upcoming.items) {
    buffer.writeln('${_csvDate(entry.date)},'
        '"${entry.item.name.replaceAll('"', '""')}",'
        '${entry.amount.toStringAsFixed(2)}');
  }
  buffer.writeln('total,,${upcoming.net.toStringAsFixed(2)}');
  return buffer.toString();
}

String _csvDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
