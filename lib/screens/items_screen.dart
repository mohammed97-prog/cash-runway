import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../format.dart';
import '../src/recurring_item.dart';

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key, required this.state});

  final AppState state;

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  AppState get state => widget.state;

  /// What is typed into the search box above the list.
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final items = state.items;
        return Scaffold(
          appBar: AppBar(title: const Text('Income and bills')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openForm(context),
            icon: const Icon(Icons.add),
            label: const Text('Add item'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _TotalCard(
                      label: 'Money in per month',
                      value: state.monthlyIncome,
                      color: Colors.green.shade700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TotalCard(
                      label: 'Money out per month',
                      value: state.monthlyExpenses,
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TotalCard(
                      label: 'Essential bills per month',
                      value: state.monthlyEssentialBills,
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (items.isNotEmpty)
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Items CSV',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'One line per item with its amount, frequency, '
                          'first and last date, whether it is essential and '
                          'what it comes to over a month, for a spreadsheet.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: Theme.of(context)
                                    .colorScheme
                                    .outlineVariant),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SelectableText(
                              itemsCsv(items),
                              style: const TextStyle(
                                  fontFamily: 'monospace', fontSize: 12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                  ClipboardData(text: itemsCsv(items)));
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Items CSV copied')),
                              );
                            },
                            icon: const Icon(Icons.copy, size: 18),
                            label: const Text('Copy'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Text(
                    'No items yet. Add the salary and the regular bills to '
                    'start the projection.',
                    textAlign: TextAlign.center,
                  ),
                ),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Find an item by name',
                  isDense: true,
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
              if (_query.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '${itemsMatching(items, _query).length} of '
                    '${items.length} items match',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              for (final item in itemsMatching(items, _query))
                _ItemTile(
                  item: item,
                  onEdit: () =>
                      _openForm(context, index: items.indexOf(item)),
                  onDelete: () =>
                      _confirmDelete(context, items.indexOf(item)),
                ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, int index) {
    final item = state.items[index];
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete item'),
        content: Text('Remove ${item.name} from the projection?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              state.removeItem(index);
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _openForm(BuildContext context, {int? index}) async {
    final existing = index == null ? null : state.items[index];
    final result = await showDialog<RecurringItem>(
      context: context,
      builder: (dialogContext) => ItemFormDialog(
        item: existing,
        firstDate: state.startDate,
      ),
    );
    if (result == null) return;
    if (index == null) {
      state.addItem(result);
    } else {
      state.replaceItem(index, result);
    }
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(
              money(value),
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final RecurringItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final incoming = item.amount >= 0;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: incoming
              ? Colors.green.shade50
              : Theme.of(context).colorScheme.errorContainer,
          child: Icon(
            incoming ? Icons.south_west : Icons.north_east,
            size: 20,
            color: incoming
                ? Colors.green.shade800
                : Theme.of(context).colorScheme.error,
          ),
        ),
        title: Text(item.name),
        subtitle: Text(
          '${frequencyLabel(item.frequency)} from '
          '${shortDate(item.firstDate)}'
          '${item.endsOn == null ? '' : ' until ${shortDate(item.endsOn!)}'}'
          '${item.essential ? ' · essential' : ''}'
          '${nextDueOn(item, DateTime.now()) == null ? ' · ended' : ' · next ${shortDate(nextDueOn(item, DateTime.now())!)}'}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  money(item.amount),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: incoming
                            ? Colors.green.shade800
                            : Theme.of(context).colorScheme.error,
                      ),
                ),
                if (item.frequency != Frequency.once)
                  Text(
                    '${money(item.monthlyEquivalent)} a month',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String frequencyLabel(Frequency frequency) {
  switch (frequency) {
    case Frequency.weekly:
      return 'Every week';
    case Frequency.biweekly:
      return 'Every two weeks';
    case Frequency.once:
      return 'One off';
    case Frequency.monthly:
      return 'Every month';
  }
}

/// Add or edit one recurring item.
class ItemFormDialog extends StatefulWidget {
  const ItemFormDialog({super.key, this.item, required this.firstDate});

  final RecurringItem? item;
  final DateTime firstDate;

  @override
  State<ItemFormDialog> createState() => _ItemFormDialogState();
}

class _ItemFormDialogState extends State<ItemFormDialog> {
  late final TextEditingController nameController;
  late final TextEditingController amountController;
  late Frequency frequency;
  late DateTime firstDate;
  DateTime? endsOn;
  bool essential = false;
  late bool incoming;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    nameController = TextEditingController(text: item?.name ?? '');
    amountController = TextEditingController(
      text: item == null ? '' : item.amount.abs().toStringAsFixed(2),
    );
    frequency = item?.frequency ?? Frequency.monthly;
    firstDate = item?.firstDate ?? widget.firstDate;
    endsOn = item?.endsOn;
    essential = item?.essential ?? false;
    incoming = item == null ? false : item.amount >= 0;
  }

  @override
  void dispose() {
    nameController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.item == null ? 'New item' : 'Edit item'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Money in')),
                ButtonSegment(value: false, label: Text('Money out')),
              ],
              selected: {incoming},
              onSelectionChanged: (value) =>
                  setState(() => incoming = value.first),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: 'EGP ',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Frequency>(
              initialValue: frequency,
              decoration: const InputDecoration(labelText: 'Repeats'),
              items: Frequency.values
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(frequencyLabel(value)),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => frequency = value);
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text('First date: ${shortDate(firstDate)}')),
                TextButton(onPressed: _pickDate, child: const Text('Change')),
              ],
            ),
            if (!incoming)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Essential bill'),
                subtitle:
                    const Text('Kept when the discretionary bills are cut'),
                value: essential,
                onChanged: (value) => setState(() => essential = value),
              ),
            Row(
              children: [
                Expanded(
                  child: Text(endsOn == null
                      ? 'Last payment: none'
                      : 'Last payment: ${shortDate(endsOn!)}'),
                ),
                if (endsOn != null)
                  TextButton(
                    onPressed: () => setState(() => endsOn = null),
                    child: const Text('Clear'),
                  ),
                TextButton(onPressed: _pickEnd, child: const Text('Change')),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: firstDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => firstDate = picked);
  }

  Future<void> _pickEnd() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: endsOn ?? firstDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Last payment',
    );
    if (picked != null) setState(() => endsOn = picked);
  }

  void _save() {
    final name = nameController.text.trim();
    final amount =
        double.tryParse(amountController.text.trim().replaceAll(',', ''));
    if (name.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a name and an amount above zero')),
      );
      return;
    }
    if (endsOn != null && endsOn!.isBefore(firstDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('The last payment cannot be before the first')),
      );
      return;
    }
    Navigator.pop(
      context,
      RecurringItem(
        name: name,
        amount: incoming ? amount : -amount,
        frequency: frequency,
        firstDate: firstDate,
        endsOn: endsOn,
        essential: incoming ? false : essential,
      ),
    );
  }
}
