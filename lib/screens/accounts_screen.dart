import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../providers/vault_providers.dart';
import '../theme/app_theme.dart';
import '../utils/money_formatter.dart';
import '../widgets/passcode_pad.dart';

class AccountsScreen extends ConsumerStatefulWidget {
  const AccountsScreen({super.key});

  @override
  ConsumerState<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends ConsumerState<AccountsScreen> {
  String _selectedType = 'ASSET';

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsStreamProvider).valueOrNull ?? const [];
    final balances = ref.watch(latestAccountBalancesProvider);
    final settings = ref.watch(settingsStreamProvider).valueOrNull;
    final hide = ref.watch(netWorthPrivacyHiddenProvider) ?? settings?.hideNetWorthByDefault ?? true;
    final currency = CurrencySpec.fromCode(settings?.baseCurrency ?? 'INR');

    final filtered = accounts.where((a) => a.type == _selectedType && !a.isArchived).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accounts'),
        actions: [
          IconButton(
            tooltip: hide ? 'Reveal Account Balances' : 'Hide Account Balances',
            icon: Icon(hide ? Icons.visibility_off : Icons.visibility),
            onPressed: () async {
              if (!hide) {
                ref.read(netWorthPrivacyHiddenProvider.notifier).state = true;
                return;
              }
              final ok = await authenticateToReveal(
                context,
                bioService: ref.read(biometricServiceProvider),
                passcodeService: ref.read(passcodeServiceProvider),
                reason: 'Authenticate to reveal account balances',
              );
              if (ok && mounted) {
                ref.read(netWorthPrivacyHiddenProvider.notifier).state = false;
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Account'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'ASSET', label: Text('Assets')),
                  ButtonSegment(value: 'LIABILITY', label: Text('Liabilities')),
                ],
                selected: {_selectedType},
                onSelectionChanged: (s) => setState(() => _selectedType = s.first),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filtered.length,
              itemBuilder: (ctx, idx) {
                final a = filtered[idx];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: VaultCard(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      onTap: () => _openEditor(context, existing: a),
                      title: Text(a.name),
                      subtitle: Text('${a.category.replaceAll('_', ' ')}${a.isLiquid && a.type == 'ASSET' ? ' · LIQUID' : ''}'),
                      trailing: Text(
                        MoneyFormatter.format(balances[a.id] ?? 0, currency, hide: hide),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openEditor(BuildContext context, {Account? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    var type = existing?.type ?? _selectedType;
    var category = existing?.category ?? (type == 'LIABILITY' ? 'DEBT' : 'CASH');
    var isLiquid = existing?.isLiquid ?? (type == 'ASSET');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(existing == null ? 'Add Account' : 'Edit Account',
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Account Name')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: (type == 'ASSET'
                        ? const ['CASH', 'EQUITY', 'FIXED_INCOME', 'GOLD', 'REAL_ESTATE']
                        : const ['DEBT'])
                    .map((c) => DropdownMenuItem(value: c, child: Text(c.replaceAll('_', ' '))))
                    .toList(),
                onChanged: (v) => setModalState(() => category = v ?? category),
              ),
              if (type == 'ASSET')
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Liquid Asset'),
                  value: isLiquid,
                  onChanged: (v) => setModalState(() => isLiquid = v),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (existing != null)
                    TextButton(
                      onPressed: () async {
                        await ref.read(databaseProvider).setArchived(existing.id, true);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('Archive'),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () async {
                      if (nameCtrl.text.trim().isEmpty) return;
                      await ref.read(databaseProvider).saveAccount(
                            AccountsCompanion(
                              id: existing == null ? const Value.absent() : Value(existing.id),
                              name: Value(nameCtrl.text.trim()),
                              type: Value(type),
                              category: Value(category),
                              isLiquid: Value(type == 'ASSET' ? isLiquid : false),
                            ),
                          );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
