import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../format.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final monthly = state.monthly;
        final cycles = state.payCycles;
        final runway = state.runway;
        return Scaffold(
          appBar: AppBar(title: const Text('Reports')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _Section(
                title: 'Monthly summary',
                subtitle: 'Opening balance, money in, money out and closing '
                    'balance for each month of the projection.',
                child: _MonthlyTable(monthly: monthly),
              ),
              const SizedBox(height: 16),
              _Section(
                title: 'Pay cycles',
                subtitle: state.incomeName == null
                    ? 'Add an income item to see the cycles.'
                    : 'From one ${state.incomeName} payment to the next, '
                        'which matches the payroll cycle.',
                child: _PayCycleTable(state: state, cycles: cycles),
              ),
              const SizedBox(height: 16),
              _Section(
                title: 'Overdraft cost',
                subtitle: 'What the days below zero would cost at the rate '
                    'the bank charges.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Days in debit: ${runway.days.where((d) => d.balance < 0).length}',
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Debit balance days: '
                            '${money(runway.debitBalanceDays)}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        SizedBox(
                          width: 240,
                          child: _RateField(state: state),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Text(
                            'Interest: '
                            '${money(runway.overdraftInterest(state.overdraftRate))}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _Section(
                title: 'Day by day CSV',
                subtitle: 'The whole projection as comma separated values, '
                    'ready for a spreadsheet.',
                child: _CsvBlock(csv: runway.toCsv()),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _MonthlyTable extends StatelessWidget {
  const _MonthlyTable({required this.monthly});

  final List<dynamic> monthly;

  @override
  Widget build(BuildContext context) {
    if (monthly.isEmpty) {
      return const Text('The projection is empty.');
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 24,
        columns: const [
          DataColumn(label: Text('Month')),
          DataColumn(label: Text('Opening'), numeric: true),
          DataColumn(label: Text('Money in'), numeric: true),
          DataColumn(label: Text('Money out'), numeric: true),
          DataColumn(label: Text('Closing'), numeric: true),
          DataColumn(label: Text('Lowest'), numeric: true),
        ],
        rows: [
          for (final summary in monthly)
            DataRow(
              cells: [
                DataCell(Text(monthLabel(summary.year, summary.month))),
                DataCell(Text(money(summary.openingBalance))),
                DataCell(Text(money(summary.totalIncome))),
                DataCell(Text(money(summary.totalExpenses))),
                DataCell(Text(money(summary.closingBalance))),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (summary.lowestBalance < 0)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(
                            Icons.error_outline,
                            size: 16,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      Text(money(summary.lowestBalance)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _PayCycleTable extends StatelessWidget {
  const _PayCycleTable({required this.state, required this.cycles});

  final AppState state;
  final List<dynamic> cycles;

  @override
  Widget build(BuildContext context) {
    if (cycles.isEmpty) {
      return const Text('No pay cycles in this projection.');
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 24,
        columns: const [
          DataColumn(label: Text('Cycle')),
          DataColumn(label: Text('Days'), numeric: true),
          DataColumn(label: Text('Opening'), numeric: true),
          DataColumn(label: Text('Money in'), numeric: true),
          DataColumn(label: Text('Money out'), numeric: true),
          DataColumn(label: Text('Lowest'), numeric: true),
          DataColumn(label: Text('Closing'), numeric: true),
          DataColumn(label: Text('State')),
        ],
        rows: [
          for (final cycle in cycles)
            DataRow(
              cells: [
                DataCell(Text(
                  '${shortDate(cycle.start)} to ${shortDate(cycle.end)}',
                )),
                DataCell(Text('${cycle.days}')),
                DataCell(Text(money(cycle.openingBalance))),
                DataCell(Text(money(cycle.totalIn))),
                DataCell(Text(money(cycle.totalOut))),
                DataCell(Text(money(cycle.lowestBalance))),
                DataCell(Text(money(cycle.closingBalance))),
                DataCell(Text(cycle.complete ? 'Closed' : 'Open')),
              ],
            ),
        ],
      ),
    );
  }
}

class _RateField extends StatefulWidget {
  const _RateField({required this.state});

  final AppState state;

  @override
  State<_RateField> createState() => _RateFieldState();
}

class _RateFieldState extends State<_RateField> {
  late final TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(
      text: widget.state.overdraftRate.toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: const InputDecoration(
        labelText: 'Overdraft rate',
        suffixText: '% a year',
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (value) {
        final parsed = double.tryParse(value.replaceAll(',', ''));
        if (parsed != null) widget.state.setOverdraftRate(parsed);
      },
    );
  }
}

class _CsvBlock extends StatelessWidget {
  const _CsvBlock({required this.csv});

  final String csv;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 200,
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(8),
          ),
          child: SingleChildScrollView(
            child: SelectableText(
              csv,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: csv));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('CSV copied to the clipboard')),
              );
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copy CSV'),
          ),
        ),
      ],
    );
  }
}
