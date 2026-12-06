# cash-runway

Shows how long your money lasts. Enter your balance plus recurring income and bills, and the app projects the balance day by day and tells you the first day it would go below zero.

## Status

The projection and reporting logic is finished: 26 unit tests cover it and pass
with the plain Dart SDK. The Flutter screens are not built yet, so there is no
app to open today; the library is used from Dart, as in `example/main.dart`.

## What works now

- Weekly, biweekly and monthly recurring items
- Monthly items on the 29th to 31st move to the last day of shorter months
- Day by day balance projection over a chosen horizon (90 days by default)
- First shortfall date and lowest balance
- Monthly summary report: opening balance, income, expenses and closing balance per month, rendered as a text table
- Safety buffer: first day the balance would fall below a minimum you set, not just below zero
- Ending balance of the projection and the number of days below a threshold
- CSV export of the day by day projection for a spreadsheet
- Overdraft cost: the negative balances added up over the projection and the
  interest that would be charged on them at an annual rate
- Daily spend limit: how much can be spent each day and still stay above a
  buffer on every day of the projection
- Pay cycle report: money in, money out, lowest balance and closing balance
  from one salary payment to the next, which matches the payroll cycle

## Run it

```
dart run example/main.dart
```

## Run the tests

```
dart pub get
dart test
```

The logic in `lib/src` has no Flutter dependency, so the tests run with the plain Dart SDK.

## Planned

- Flutter UI to add and edit items and show the report
- Balance chart
- Local storage
