# cash-runway

Shows how long your money lasts. Enter your balance plus recurring income and bills, and the app projects the balance day by day and tells you the first day it would go below zero.

## Status

The projection and reporting logic is finished: 115 unit tests cover it and pass
with the plain Dart SDK. The Flutter app on top of it is built and runs: the
three tabs below were built and opened in a browser from this source, and the
add and edit dialog was used to add an item.

The items and the settings are kept in the browser, so they are still there
when the app is opened again. Nothing leaves the device.

## What works now

- Weekly, biweekly and monthly recurring items, and one off items that land
  on a single day (a repair, an annual insurance bill) and are left out of the
  monthly average
- Each item shows what it comes to over a month at its own frequency, so a
  weekly bill can be judged on the same basis as a monthly one
- An item with a last payment date drops out of the monthly money in and money
  out once that date has passed, the same day the projection stops carrying it.
  A loan instalment that finished in August is not part of December's bills
- Monthly items on the 29th to 31st move to the last day of shorter months
- An essential flag on a bill, and a second projection that keeps the income
  and the essential bills and drops the rest, so the effect of cutting the
  discretionary ones is on the same screen as the real projection
- What the month leaves: the monthly income less the monthly bills, printed as
  its own figure on the projection tab, so the two totals either side of it do
  not have to be subtracted by hand
- A card listing the bills that stop inside the projection, with the day each
  one ends, which is why the bills fall away partway through the window
- The next seven days as CSV, one line per item with its date and amount and
  the net, with a copy button on the projection tab
- Each item on the list says when it next falls due, or that it has ended, so
  the list answers the question the first and last dates leave open
- A search on the items list by name, which says how many of the items match
  and leaves the totals what the whole set comes to
- The items export as CSV with each item's amount, frequency, first and last
  date, whether it is essential and its monthly equivalent
- The items screen shows the essential bills as their own monthly figure next
  to the full bills total, so what the essentials projection would keep is
  visible before the projection is opened
- A last payment date on an item, for anything that stops: a loan instalment
  that finishes in month twelve is carried until that date and left out of the
  projection afterwards, so the months after it show the money the loan was
  taking
- Day by day balance projection over a chosen horizon (90 days by default)
- First shortfall date and lowest balance
- Monthly summary report: opening balance, income, expenses and closing balance per month
- Safety buffer: first day the balance would fall below a minimum you set, not just below zero
- One line at the top of the day list naming the lowest balance and its day,
  where the projection ends, and the day it goes below zero when it does
- The first shortfall after a chosen date, so the dip already behind you is
  not confused with the one still ahead
- The day the buffer is gone: the first day the balance falls below that
  minimum and how many days it stays gone, said beside the biggest fall under
  the chart, so running out of money and running out of cushion are not
  confused
- Ending balance of the projection and the number of days below a threshold
- The monthly summary CSV carries each month's change from the month before,
  so a spreadsheet shows the movement without subtracting the closings
- CSV export of the day by day projection for a spreadsheet, with each day's
  balance and the change from the day before it
- Debit balance days: the negative balances added up over the projection, so
  the size of any shortfall is visible as one number
- Daily spend limit: how much can be spent each day and still stay above a
  buffer on every day of the projection
- What falls due in the next seven days, soonest first: each item's next day
  inside the window with its amount, and the money in, the money out and the
  net over the week. A weekly bill appears once, on its next day, because the
  question is what is coming, not what the month holds
- Pay cycle report: money in, money out, lowest balance and closing balance
  from one salary payment to the next, which matches the payroll cycle
- The items and the settings are kept in the browser, so a reload or a closed
  tab does not lose them

## The app

Three tabs:

- **Items** adds, edits and deletes the recurring income and bills, each with
  an optional last payment date, and shows
  the monthly money in and money out totals.
- **Projection** takes the opening balance, the buffer to keep and the horizon,
  then shows the first day below zero, the lowest balance and the day it falls
  on, the ending balance,
  the daily spend limit, what falls due in the next seven days with its net,
  a balance chart with the buffer and zero lines, the biggest fall of the
  projection and the day it lands on, and the next fourteen days with each
  day's change from the day before beside its balance.
- **Reports** shows the monthly summary with a CSV of the monthly figures
  including each month's lowest balance, the pay cycle table with a CSV of its
  own, and the day by day CSV with a copy button.

A link ending in `#projection` or `#reports` opens the app on that tab.

## Run the app

The app code lives in `lib/`; the repository keeps no generated platform
folders. Create a runner for your platform once, then run:

```
flutter pub get
flutter create --platforms=web .
flutter run -d chrome
```

## Run the tests

```
dart pub get
dart test
```

The logic in `lib/src` has no Flutter dependency, so the tests run with the plain Dart SDK. `example/main.dart` uses the same library from a plain Dart program.

## Planned

- Saving and reopening more than one scenario
