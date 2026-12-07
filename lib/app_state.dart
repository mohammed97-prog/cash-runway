import 'package:flutter/foundation.dart';

import 'src/pay_cycle.dart';
import 'src/recurring_item.dart';
import 'src/report.dart';
import 'src/runway.dart';

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// Holds the items and the projection settings the screens work with.
class AppState extends ChangeNotifier {
  AppState() {
    // A starting set of items so the projection has something to show. Every
    // date is worked out from today, so the first pay day and the first bills
    // always fall inside the projection window.
    final today = _today();
    _items.addAll([
      RecurringItem(
        name: 'Salary',
        amount: 14000,
        frequency: Frequency.monthly,
        firstDate: today,
      ),
      RecurringItem(
        name: 'Rent',
        amount: -4500,
        frequency: Frequency.monthly,
        firstDate: today.add(const Duration(days: 4)),
      ),
      RecurringItem(
        name: 'School fees',
        amount: -3200,
        frequency: Frequency.monthly,
        firstDate: today.add(const Duration(days: 9)),
      ),
      RecurringItem(
        name: 'Groceries',
        amount: -900,
        frequency: Frequency.weekly,
        firstDate: today,
      ),
    ]);
  }

  final List<RecurringItem> _items = [];

  List<RecurringItem> get items => List.unmodifiable(_items);

  double startingBalance = 6000;
  DateTime startDate = _today();
  int horizonDays = 90;
  double buffer = 2000;
  double overdraftRate = 18;

  Runway get runway => project(
        startingBalance: startingBalance,
        items: _items,
        start: startDate,
        horizonDays: horizonDays,
      );

  List<MonthlySummary> get monthly => monthlyReport(
        startingBalance: startingBalance,
        items: _items,
        start: startDate,
        horizonDays: horizonDays,
      );

  /// The item the pay cycles are measured from: the first income in the list.
  String? get incomeName {
    for (final item in _items) {
      if (item.amount > 0) return item.name;
    }
    return null;
  }

  List<PayCycle> get payCycles {
    final name = incomeName;
    if (name == null) return [];
    return payCycleReport(
      startingBalance: startingBalance,
      items: _items,
      start: startDate,
      incomeName: name,
      horizonDays: horizonDays,
    );
  }

  /// Average monthly income, counting weekly items as 52 payments a year and
  /// biweekly ones as 26.
  double get monthlyIncome => _items
      .where((item) => item.amount > 0)
      .fold(0.0, (sum, item) => sum + item.amount * _perMonth(item.frequency));

  double get monthlyExpenses => _items
      .where((item) => item.amount < 0)
      .fold(0.0, (sum, item) => sum - item.amount * _perMonth(item.frequency));

  static double _perMonth(Frequency frequency) {
    switch (frequency) {
      case Frequency.weekly:
        return 52 / 12;
      case Frequency.biweekly:
        return 26 / 12;
      case Frequency.monthly:
        return 1;
    }
  }

  void setStartingBalance(double value) {
    startingBalance = value;
    notifyListeners();
  }

  void setStartDate(DateTime value) {
    startDate = DateTime(value.year, value.month, value.day);
    notifyListeners();
  }

  void setHorizon(int days) {
    horizonDays = days;
    notifyListeners();
  }

  void setBuffer(double value) {
    buffer = value;
    notifyListeners();
  }

  void setOverdraftRate(double value) {
    overdraftRate = value;
    notifyListeners();
  }

  void addItem(RecurringItem item) {
    _items.add(item);
    notifyListeners();
  }

  void replaceItem(int index, RecurringItem item) {
    _items[index] = item;
    notifyListeners();
  }

  void removeItem(int index) {
    _items.removeAt(index);
    notifyListeners();
  }
}
