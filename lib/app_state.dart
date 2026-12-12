import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'storage.dart';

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
    // Anything saved in the browser comes back first, so the app opens on the
    // numbers that were left there.
    final saved = readSavedState();
    if (saved != null && _restore(saved)) return;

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
    _save();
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

  /// The same projection with the discretionary bills dropped: income and the
  /// bills marked essential stay, everything else is left out, which is what
  /// the month would look like if the rest were cut.
  Runway get essentialsRunway => project(
        startingBalance: startingBalance,
        items: [
          for (final item in _items)
            if (item.essential || item.amount >= 0) item
        ],
        start: startDate,
        horizonDays: horizonDays,
      );

  /// The bills that are not marked essential, which are the ones the
  /// essentials projection leaves out.
  List<RecurringItem> get discretionary =>
      [for (final item in _items) if (!item.essential && item.amount < 0) item];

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
      case Frequency.once:
        // A one off is not part of a monthly average, it happens once.
        return 0;
    }
  }

  @override
  void notifyListeners() {
    _save();
    super.notifyListeners();
  }

  void _save() {
    final map = {
      'items': [
        for (final item in _items)
          {
            'name': item.name,
            'amount': item.amount,
            'frequency': item.frequency.index,
            'firstDate': item.firstDate.toIso8601String(),
            'endsOn': item.endsOn?.toIso8601String(),
            'essential': item.essential,
          }
      ],
      'startingBalance': startingBalance,
      'startDate': startDate.toIso8601String(),
      'horizonDays': horizonDays,
      'buffer': buffer,
      'overdraftRate': overdraftRate,
    };
    writeState(jsonEncode(map));
  }

  bool _restore(String raw) {
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final items = (map['items'] as List).cast<Map<String, dynamic>>();
      _items
        ..clear()
        ..addAll([
          for (final item in items)
            RecurringItem(
              name: item['name'] as String,
              amount: (item['amount'] as num).toDouble(),
              frequency: Frequency.values[item['frequency'] as int],
              firstDate: DateTime.parse(item['firstDate'] as String),
              endsOn: item['endsOn'] == null
                  ? null
                  : DateTime.parse(item['endsOn'] as String),
              essential: item['essential'] == true,
            ),
        ]);
      startingBalance = (map['startingBalance'] as num).toDouble();
      startDate = DateTime.parse(map['startDate'] as String);
      horizonDays = map['horizonDays'] as int;
      buffer = (map['buffer'] as num).toDouble();
      overdraftRate = (map['overdraftRate'] as num).toDouble();
      return true;
    } catch (_) {
      _items.clear();
      return false;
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
