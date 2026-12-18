import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../data/app_database.dart';
import '../providers/vault_providers.dart';
import '../utils/money_formatter.dart';

class SnapshotCheckInScreen extends ConsumerStatefulWidget {
  final VoidCallback onSaved;
  const SnapshotCheckInScreen({super.key, required this.onSaved});

  @override
  ConsumerState<SnapshotCheckInScreen> createState() => _SnapshotCheckInScreenState();
}

class _SnapshotCheckInScreenState extends ConsumerState<SnapshotCheckInScreen> {
  final Map<int, TextEditingController> _controllers = {};
  final TextEditingController _notesCtrl = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeAccounts = (ref.watch(accountsStreamProvider).valueOrNull ?? const [])
        .where((a) => !a.isArchived)
        .toList();
    final latestBalances = ref.watch(latestAccountBalancesProvider);
    final settings = ref.watch(settingsStreamProvider).valueOrNull;
    final currency = CurrencySpec.fromCode(settings?.baseCurrency ?? 'INR');

    for (final a in activeAccounts) {
      _controllers.putIfAbsent(
        a.id,
        () => TextEditingController(
          text: MoneyFormatter.formatEdit(latestBalances[a.id] ?? 0, currency),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Check-in')),
      body: activeAccounts.isEmpty
          ? const Center(child: Text('Add at least one account in the Accounts tab first.'))
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.calendar_month),
                        title: const Text('Snapshot Date'),
                        subtitle: Text(DateFormat('dd MMM yyyy').format(_date)),
                        trailing: TextButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _date,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) setState(() => _date = picked);
                          },
                          child: const Text('Change'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...activeAccounts.map((a) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: TextField(
                              controller: _controllers[a.id],
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                labelText: '${a.name} (${a.type})',
                                prefixText: currency.symbol,
                                border: const OutlineInputBorder(),
                              ),
                            ),
                          )),
                      TextField(
                        controller: _notesCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Notes (Optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: () async {
                        final entries = <({Account account, int balance, int? investedPrincipal})>[];
                        for (final a in activeAccounts) {
                          final parsed = MoneyFormatter.parseToMinorUnits(
                            _controllers[a.id]!.text,
                            currency,
                          );
                          if (parsed == null) return;
                          entries.add((account: a, balance: parsed, investedPrincipal: null));
                        }
                        await ref.read(databaseProvider).createSnapshot(
                              date: _date,
                              notes: _notesCtrl.text,
                              items: entries,
                            );
                        _notesCtrl.clear();
                        widget.onSaved();
                      },
                      child: const Text('Save Snapshot'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
