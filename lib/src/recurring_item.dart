enum Frequency { weekly, biweekly, monthly, once }

/// A repeating income (positive amount) or bill (negative amount).
class RecurringItem {
  RecurringItem({
    required this.name,
    required this.amount,
    required this.frequency,
    required this.firstDate,
    this.endsOn,
    this.essential = false,
  });

  final String name;
  final double amount;
  final Frequency frequency;
  final DateTime firstDate;

  /// True for a bill that has to be paid whatever happens, such as rent or a
  /// loan instalment. It is what is left when the discretionary bills are
  /// dropped to see whether the month still works.
  final bool essential;

  /// Last day the item is charged or paid, or null when it never ends. A loan
  /// instalment that finishes in month twelve is entered with that last date,
  /// so the projection stops carrying it afterwards.
  final DateTime? endsOn;

  /// What the item comes to over a month at its frequency: a weekly bill is
  /// counted 52/12 times, a biweekly one 26/12, a one off not at all. It is the
  /// figure the monthly totals are built from, shown per item so a bill can be
  /// judged on the same basis as the rest.
  double get monthlyEquivalent {
    switch (frequency) {
      case Frequency.weekly:
        return amount * 52 / 12;
      case Frequency.biweekly:
        return amount * 26 / 12;
      case Frequency.monthly:
        return amount;
      case Frequency.once:
        return 0;
    }
  }

  /// True if the item is charged or paid on [day].
  bool occursOn(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    final start = DateTime(firstDate.year, firstDate.month, firstDate.day);
    if (d.isBefore(start)) return false;
    if (endsOn != null) {
      final end = DateTime(endsOn!.year, endsOn!.month, endsOn!.day);
      if (d.isAfter(end)) return false;
    }
    switch (frequency) {
      case Frequency.weekly:
        return _daysBetween(start, d) % 7 == 0;
      case Frequency.biweekly:
        return _daysBetween(start, d) % 14 == 0;
      case Frequency.monthly:
        return d.day == _clampedDay(start.day, d.year, d.month);
      case Frequency.once:
        // A one off lands on its own day and nowhere else.
        return _daysBetween(start, d) == 0;
    }
  }
}

/// True when the item has already ended by [day]: its last payment falls
/// before that day, so it is no longer paid or received.
bool hasEndedBy(RecurringItem item, DateTime day) {
  final ends = item.endsOn;
  if (ends == null) return false;
  final end = DateTime(ends.year, ends.month, ends.day);
  final from = DateTime(day.year, day.month, day.day);
  return end.isBefore(from);
}

/// The monthly figure for money in ([income] true) or money out (false) of the
/// items still running on [asOf].
///
/// [essentialsOnly] narrows the bills to the ones marked essential, which is
/// the figure the essentials projection works from, so the cut can be seen
/// next to the real one. It leaves the income figure alone: that projection
/// keeps the income and drops only the discretionary bills.
///
/// An item that has already ended contributes nothing. The projection stops
/// carrying it once its last payment has gone, so the monthly totals have to
/// stop with it: otherwise a loan instalment that finished months ago keeps
/// inflating the bills for ever, and the figure on the items screen disagrees
/// with what the projection does.
double monthlyTotal(
  List<RecurringItem> items, {
  required bool income,
  required DateTime asOf,
  bool essentialsOnly = false,
}) {
  var total = 0.0;
  for (final item in items) {
    if (hasEndedBy(item, asOf)) continue;
    if (income && item.amount <= 0) continue;
    if (!income && item.amount >= 0) continue;
    // The essentials projection keeps the income and drops the discretionary
    // bills, so the flag narrows the bills and leaves the income alone.
    if (essentialsOnly && !income && !item.essential) continue;
    total += income ? item.monthlyEquivalent : -item.monthlyEquivalent;
  }
  return total;
}

int _daysBetween(DateTime a, DateTime b) {
  final utcA = DateTime.utc(a.year, a.month, a.day);
  final utcB = DateTime.utc(b.year, b.month, b.day);
  return utcB.difference(utcA).inDays;
}

// A bill due on the 31st falls on the last day of shorter months.
int _clampedDay(int day, int year, int month) {
  final lastDay = DateTime(year, month + 1, 0).day;
  return day > lastDay ? lastDay : day;
}

/// The items whose name contains [query], ignoring case. An empty query
/// returns every item, so the search narrows the list without touching the
/// totals, which stay what the whole set of items comes to.
List<RecurringItem> itemsMatching(List<RecurringItem> items, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return List.of(items);
  return [
    for (final item in items)
      if (item.name.toLowerCase().contains(needle)) item,
  ];
}

/// The items as CSV, one line per item, in the order the items screen shows
/// them: name, amount, frequency, first date, last date, whether it is
/// essential, and the monthly equivalent the screen prints under the amount.
String itemsCsv(List<RecurringItem> items) {
  final buffer = StringBuffer(
      'name,amount,frequency,first_date,last_date,essential,monthly_equivalent\n');
  for (final item in items) {
    buffer.writeln('"${item.name.replaceAll('"', '""')}",'
        '${item.amount.toStringAsFixed(2)},'
        '${item.frequency.name},'
        '${_csvDate(item.firstDate)},'
        '${item.endsOn == null ? '' : _csvDate(item.endsOn!)},'
        '${item.essential ? 'yes' : 'no'},'
        '${item.monthlyEquivalent.toStringAsFixed(2)}');
  }
  return buffer.toString();
}

String _csvDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// The first day on or after [from] that the item is charged or paid, or null
/// when it has already ended or never falls again.
///
/// The items list carries the first date and the last date, which say where an
/// item started and where it stops, not when the next one comes out. The days
/// are walked rather than worked out from the frequency, so a monthly item
/// anchored to the 31st is found on the last day of a short month, exactly as
/// the projection charges it.
DateTime? nextDueOn(RecurringItem item, DateTime from) {
  final start = DateTime(from.year, from.month, from.day);
  for (var i = 0; i < 400; i++) {
    final day = DateTime(start.year, start.month, start.day + i);
    if (hasEndedBy(item, day)) return null;
    if (item.occursOn(day)) return day;
  }
  return null;
}

/// One item that stops inside the window, with the day it stops.
class EndingItem {
  const EndingItem({required this.item, required this.lastDay});

  final RecurringItem item;
  final DateTime lastDay;
}

/// The items whose last payment falls between [from] and [days] days after it,
/// soonest first.
///
/// The projection stops carrying an item once it has ended, so the bills drop
/// partway through the window and the chart shows the fall without saying why.
/// This is the list that explains it, and it is also what a reader wants
/// before deciding the horizon: which bills are about to leave.
List<EndingItem> itemsEndingWithin(
    List<RecurringItem> items, DateTime from, int days) {
  final start = DateTime(from.year, from.month, from.day);
  final end = DateTime(start.year, start.month, start.day + days);
  final out = <EndingItem>[];
  for (final item in items) {
    final ends = item.endsOn;
    if (ends == null) continue;
    final last = DateTime(ends.year, ends.month, ends.day);
    if (last.isBefore(start) || last.isAfter(end)) continue;
    out.add(EndingItem(item: item, lastDay: last));
  }
  out.sort((a, b) {
    final byDate = a.lastDay.compareTo(b.lastDay);
    return byDate != 0 ? byDate : a.item.name.compareTo(b.item.name);
  });
  return out;
}

/// What the month leaves once every item still running has been paid: the
/// income less the bills, both at their monthly equivalent.
///
/// The two totals are printed separately on the items screen; this is the
/// figure between them, which says whether the month adds to the balance or
/// takes from it before any one off spending is counted.
double monthlyNet(List<RecurringItem> items, DateTime asOf) =>
    monthlyTotal(items, income: true, asOf: asOf) -
    monthlyTotal(items, income: false, asOf: asOf);
