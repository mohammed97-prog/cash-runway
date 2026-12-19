import 'package:cash_runway/src/runway.dart';
import 'package:flutter_test/flutter_test.dart';

DayBalance day(int d, double balance) => DayBalance(DateTime(2026, 12, d), balance);

void main() {
  test('the lowest day is the day the balance bottoms out', () {
    final runway = Runway([
      day(1, 6000),
      day(2, 4000),
      day(3, 1500),
      day(4, 2600),
    ]);
    expect(runway.lowestBalance, 1500);
    expect(runway.lowestDay, DateTime(2026, 12, 3));
  });

  test('the first of two equal days is the one given', () {
    final runway = Runway([
      day(1, 6000),
      day(2, 2000),
      day(3, 5000),
      day(4, 2000),
    ]);
    expect(runway.lowestDay, DateTime(2026, 12, 2));
  });

  test('a single day is its own lowest day', () {
    final runway = Runway([day(9, 100)]);
    expect(runway.lowestDay, DateTime(2026, 12, 9));
  });

  test('a negative low is still found', () {
    final runway = Runway([
      day(1, 500),
      day(2, -400),
      day(3, 300),
    ]);
    expect(runway.lowestBalance, -400);
    expect(runway.lowestDay, DateTime(2026, 12, 2));
  });

  test('a rising projection reports its first day', () {
    final runway = Runway([day(1, 100), day(2, 200), day(3, 300)]);
    expect(runway.lowestDay, DateTime(2026, 12, 1));
  });
}
