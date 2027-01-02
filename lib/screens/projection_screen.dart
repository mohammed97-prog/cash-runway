import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../format.dart';
import '../src/recurring_item.dart';
import '../src/runway.dart';
import '../src/upcoming.dart';
import '../widgets/balance_chart.dart';

class ProjectionScreen extends StatelessWidget {
  const ProjectionScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final runway = state.runway;
        final shortfall = runway.firstShortfall;
        final essentials = state.essentialsRunway;
        final essentialsShortfall = essentials.firstShortfall;
        final cut = state.discretionary;
        final spend = runway.dailySpendLimit(state.buffer);
        return Scaffold(
          appBar: AppBar(title: const Text('Projection')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _SettingsCard(state: state),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _Stat(
                    label: 'First day below zero',
                    value: shortfall == null
                        ? 'Not in ${state.horizonDays} days'
                        : shortDate(shortfall),
                    tone: shortfall == null ? _Tone.good : _Tone.bad,
                  ),
                  _Stat(
                    label: 'Lowest balance',
                    value: money(runway.lowestBalance),
                    note: 'on ${shortDate(runway.lowestDay)}',
                    tone: runway.lowestBalance < 0 ? _Tone.bad : _Tone.plain,
                  ),
                  _Stat(
                    label: 'Ending balance',
                    value: money(runway.endingBalance),
                  ),
                  _Stat(
                    label: 'The month leaves',
                    value: money(monthlyNet(state.items, DateTime.now())),
                  ),
                  _Stat(
                    label: 'Safe to spend per day',
                    value: money(spend),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'If only the essential bills were paid',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cut.isEmpty
                            ? 'Every bill is marked essential, so there is '
                                'nothing to cut.'
                            : '${cut.length} discretionary '
                                '${cut.length == 1 ? 'bill' : 'bills'} left out: '
                                '${cut.map((i) => i.name).join(', ')}.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _Stat(
                            label: 'First day below zero',
                            value: essentialsShortfall == null
                                ? 'Not in ${state.horizonDays} days'
                                : shortDate(essentialsShortfall),
                            tone: essentialsShortfall == null
                                ? _Tone.good
                                : _Tone.bad,
                          ),
                          _Stat(
                            label: 'Ending balance',
                            value: money(essentials.endingBalance),
                          ),
                          _Stat(
                            label: 'Left out per month',
                            value: money(cut.fold(
                                0.0, (sum, item) => sum + item.amount.abs())),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _UpcomingCard(items: state.items),
              const SizedBox(height: 16),
              _EndingCard(items: state.items, horizon: state.horizonDays),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Balance day by day',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'The amber line is the buffer of ${money(state.buffer)}, '
                        'the red line is zero.'
                        '${runway.biggestFallDay == null ? '' : ' The biggest '
                            'fall is ${money(runway.biggestFall)} on '
                            '${shortDate(runway.biggestFallDay!.date)}.'}'
                        '${runway.firstBelowBuffer(state.buffer) == null ? '' : ' The '
                            'buffer is gone on '
                            '${shortDate(runway.firstBelowBuffer(state.buffer)!.date)} '
                            'and stays gone for '
                            '${runway.daysBelowBuffer(state.buffer)} days.'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 220,
                        child: BalanceChart(
                          days: runway.days,
                          buffer: state.buffer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _DayList(runway: runway, buffer: state.buffer),
            ],
          ),
        );
      },
    );
  }
}

class _SettingsCard extends StatefulWidget {
  const _SettingsCard({required this.state});

  final AppState state;

  @override
  State<_SettingsCard> createState() => _SettingsCardState();
}

class _SettingsCardState extends State<_SettingsCard> {
  late final TextEditingController balanceController;
  late final TextEditingController bufferController;

  @override
  void initState() {
    super.initState();
    balanceController = TextEditingController(
      text: widget.state.startingBalance.toStringAsFixed(2),
    );
    bufferController = TextEditingController(
      text: widget.state.buffer.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    balanceController.dispose();
    bufferController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: balanceController,
                    decoration: const InputDecoration(
                      labelText: 'Opening balance',
                      helperText: 'Balance on the first day shown',
                      prefixText: 'EGP ',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (value) {
                      final parsed =
                          double.tryParse(value.replaceAll(',', ''));
                      if (parsed != null) widget.state.setStartingBalance(parsed);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: bufferController,
                    decoration: const InputDecoration(
                      labelText: 'Keep at least',
                      prefixText: 'EGP ',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (value) {
                      final parsed =
                          double.tryParse(value.replaceAll(',', ''));
                      if (parsed != null) widget.state.setBuffer(parsed);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 30, label: Text('30 days')),
                    ButtonSegment(value: 60, label: Text('60 days')),
                    ButtonSegment(value: 90, label: Text('90 days')),
                    ButtonSegment(value: 180, label: Text('180 days')),
                  ],
                  selected: {widget.state.horizonDays},
                  onSelectionChanged: (value) =>
                      widget.state.setHorizon(value.first),
                ),
                OutlinedButton.icon(
                  onPressed: _pickStart,
                  icon: const Icon(Icons.event),
                  label: Text('From ${shortDate(widget.state.startDate)}'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.state.startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) widget.state.setStartDate(picked);
  }
}

enum _Tone { plain, good, bad }

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    this.note,
    this.tone = _Tone.plain,
  });

  final String label;
  final String value;

  /// A line under the figure, such as the day the lowest balance falls on.
  final String? note;
  final _Tone tone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (tone) {
      _Tone.good => Colors.green.shade800,
      _Tone.bad => scheme.error,
      _Tone.plain => scheme.onSurface,
    };
    return SizedBox(
      width: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: color, fontWeight: FontWeight.w600),
              ),
              if (note != null) ...[
                const SizedBox(height: 4),
                Text(note!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DayList extends StatelessWidget {
  const _DayList({required this.runway, required this.buffer});

  final Runway runway;
  final double buffer;

  @override
  Widget build(BuildContext context) {
    const shown = 14;
    final days = runway.days.take(shown).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              runway.summaryText(),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              'The next ${days.length} days',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < days.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    SizedBox(width: 130, child: Text(shortDate(days[i].date))),
                    SizedBox(
                      width: 78,
                      child: Text(
                        _changeText(runway.changeAt(i)),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        money(days[i].balance),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: days[i].balance < 0
                              ? Theme.of(context).colorScheme.error
                              : days[i].balance < buffer
                                  ? Colors.amber.shade900
                                  : null,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      days[i].balance < 0
                          ? Icons.error_outline
                          : days[i].balance < buffer
                              ? Icons.warning_amber_outlined
                              : Icons.check_circle_outline,
                      size: 16,
                      color: days[i].balance < 0
                          ? Theme.of(context).colorScheme.error
                          : days[i].balance < buffer
                              ? Colors.amber.shade900
                              : Colors.green.shade700,
                    ),
                  ],
                ),
              ),
            if (runway.days.length > shown)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${runway.days.length - shown} more days are in the CSV on '
                  'the reports tab.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// What falls due in the next seven days: the dates the projection chart shows
/// but cannot name.
class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.items});

  final List<RecurringItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final week = upcomingDue(items, DateTime.now(), 7);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Coming up in the next 7 days',
                      style: theme.textTheme.titleMedium),
                ),
                if (week.count > 0)
                  TextButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(
                          ClipboardData(text: upcomingCsv(week)));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Week CSV copied')),
                      );
                    },
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('Copy CSV'),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              week.count == 0
                  ? 'Nothing falls due before ${shortDate(week.to)}.'
                  : '${week.count} ${week.count == 1 ? 'item' : 'items'} by '
                      '${shortDate(week.to)}: ${money(week.moneyIn)} in, '
                      '${money(week.moneyOut)} out, net ${money(week.net)}.',
              style: theme.textTheme.bodySmall,
            ),
            if (week.count > 0) ...[
              const SizedBox(height: 12),
              for (final entry in week.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 110,
                        child: Text(shortDate(entry.date),
                            style: theme.textTheme.bodySmall),
                      ),
                      Expanded(
                        child: Text(entry.item.name,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall),
                      ),
                      Text(
                        money(entry.amount),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: entry.amount >= 0
                              ? Colors.green.shade700
                              : theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The bills that stop inside the projection, which is why the bills fall away
/// partway through the window.
class _EndingCard extends StatelessWidget {
  const _EndingCard({required this.items, required this.horizon});

  final List<RecurringItem> items;
  final int horizon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ending = itemsEndingWithin(items, DateTime.now(), horizon);
    if (ending.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bills that stop inside the projection',
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              '${ending.length} ${ending.length == 1 ? 'item ends' : 'items end'} '
              'within $horizon days, so the projection stops carrying them and '
              'the bills fall away:',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            for (final entry in ending)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 110,
                      child: Text(shortDate(entry.lastDay),
                          style: theme.textTheme.bodySmall),
                    ),
                    Expanded(
                      child: Text(entry.item.name,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall),
                    ),
                    Text(money(entry.item.amount),
                        style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The change from the day before, with its sign, or an empty string on the
/// first day of the window.
String _changeText(double? change) {
  if (change == null) return '';
  if (change == 0) return '0.00';
  final sign = change > 0 ? '+' : '';
  return '$sign${change.toStringAsFixed(2)}';
}
