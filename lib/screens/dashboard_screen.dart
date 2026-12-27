import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../data/app_database.dart';
import '../providers/vault_providers.dart';
import '../theme/app_theme.dart';
import '../utils/money_formatter.dart';
import '../widgets/passcode_pad.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  final VoidCallback onOpenCheckIn;
  final VoidCallback? onOpenExpenses;
  const DashboardScreen({
    super.key,
    required this.onOpenCheckIn,
    this.onOpenExpenses,
  });

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _showLiquid = false;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsStreamProvider).valueOrNull;
    final snapsDesc = ref.watch(snapshotsStreamProvider).valueOrNull ?? const [];
    final accounts = ref.watch(accountsStreamProvider).valueOrNull ?? const [];
    final allEntries = ref.watch(entriesStreamProvider).valueOrNull ?? const [];
    final allExpenses = ref.watch(expensesStreamProvider).valueOrNull ?? const [];
    final expenseCategories = ref.watch(expenseCategoriesStreamProvider).valueOrNull ?? const [];
    final hideNetWorth =
        ref.watch(netWorthPrivacyHiddenProvider) ?? settings?.hideNetWorthByDefault ?? true;
    final hideExpenses =
        ref.watch(expensePrivacyHiddenProvider) ?? settings?.hideExpensesByDefault ?? false;

    final now = DateTime.now();
    final monthExpenses = allExpenses
        .where((e) => e.expenseDate.year == now.year && e.expenseDate.month == now.month)
        .toList();
    final monthSpend = monthExpenses.fold<int>(0, (sum, e) => sum + e.amount);
    final expCatById = {for (final c in expenseCategories) c.id: c};
    final expCatTotals = <int, int>{};
    for (final e in monthExpenses) {
      expCatTotals[e.categoryId] = (expCatTotals[e.categoryId] ?? 0) + e.amount;
    }
    int? topExpCatId;
    var topExpAmount = 0;
    for (final entry in expCatTotals.entries) {
      if (entry.value > topExpAmount) {
        topExpAmount = entry.value;
        topExpCatId = entry.key;
      }
    }
    final topExpCatName = topExpCatId == null ? null : expCatById[topExpCatId]?.name;

    final currency = CurrencySpec.fromCode(settings?.baseCurrency ?? 'INR');
    final dark = Theme.of(context).brightness == Brightness.dark;
    final emerald = VaultColors.emerald(dark);
    final coral = VaultColors.coral(dark);

    final latest = snapsDesc.isNotEmpty ? snapsDesc.first : null;
    final previous = snapsDesc.length > 1 ? snapsDesc[1] : null;
    final snapsAsc = snapsDesc.reversed.toList();

    final activeValue = latest == null ? 0 : (_showLiquid ? latest.liquidNetWorth : latest.netWorth);
    final prevValue = previous == null ? null : (_showLiquid ? previous.liquidNetWorth : previous.netWorth);
    final delta = prevValue == null ? null : activeValue - prevValue;

    final accountById = {for (final a in accounts) a.id: a};
    final catTotals = <String, int>{};
    if (latest != null) {
      for (final e in allEntries.where((e) => e.snapshotId == latest.id)) {
        final acct = accountById[e.accountId];
        if (acct != null && acct.type == 'ASSET' && e.balance > 0) {
          catTotals[acct.category] = (catTotals[acct.category] ?? 0) + e.balance;
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('VaultLedger'),
        actions: [
          IconButton(
            tooltip: hideNetWorth ? 'Reveal Net Worth' : 'Hide Net Worth',
            icon: Icon(hideNetWorth ? Icons.visibility_off : Icons.visibility),
            onPressed: () async {
              if (!hideNetWorth) {
                ref.read(netWorthPrivacyHiddenProvider.notifier).state = true;
                return;
              }
              final ok = await authenticateToReveal(
                context,
                bioService: ref.read(biometricServiceProvider),
                passcodeService: ref.read(passcodeServiceProvider),
                reason: 'Authenticate to reveal Net Worth',
              );
              if (ok && context.mounted) {
                ref.read(netWorthPrivacyHiddenProvider.notifier).state = false;
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          VaultCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Total Net Worth')),
                    ButtonSegment(value: true, label: Text('Liquid')),
                  ],
                  selected: {_showLiquid},
                  onSelectionChanged: (s) => setState(() => _showLiquid = s.first),
                ),
                const SizedBox(height: 16),
                Text(
                  MoneyFormatter.format(activeValue, currency, hide: hideNetWorth),
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (delta != null && prevValue != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${MoneyFormatter.format(delta, currency, hide: hideNetWorth, showSign: true)} (${MoneyFormatter.formatPercent(delta, prevValue, hide: hideNetWorth)}) vs prior',
                    style: TextStyle(color: delta >= 0 ? emerald : coral, fontWeight: FontWeight.w600),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Assets: ${MoneyFormatter.format(latest?.totalAssets ?? 0, currency, hide: hideNetWorth)}',
                        style: TextStyle(color: emerald, fontWeight: FontWeight.w600)),
                    Text('Liabilities: ${MoneyFormatter.format(latest?.totalLiabilities ?? 0, currency, hide: hideNetWorth)}',
                        style: TextStyle(color: coral, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: widget.onOpenCheckIn,
                    icon: const Icon(Icons.add),
                    label: const Text('Record Monthly Snapshot'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          VaultCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${DateFormat('MMMM').format(now)} Expenses',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        MoneyFormatter.format(monthSpend, currency, hide: hideExpenses),
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (topExpCatName != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Top: $topExpCatName (${MoneyFormatter.format(topExpAmount, currency, hide: hideExpenses)})',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                if (widget.onOpenExpenses != null)
                  OutlinedButton.icon(
                    onPressed: widget.onOpenExpenses,
                    icon: const Icon(Icons.receipt_long_outlined, size: 18),
                    label: const Text('Track'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          VaultCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Net Worth Over Time', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                if (snapsAsc.length < 2)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: Text('Record at least 2 snapshots to view trend chart.')),
                  )
                else
                  SizedBox(
                    height: 190,
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: true, drawVerticalLine: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            isCurved: true,
                            color: emerald,
                            barWidth: 3,
                            belowBarData: BarAreaData(show: true, color: emerald.withAlpha(40)),
                            spots: [
                              for (var i = 0; i < snapsAsc.length; i++)
                                FlSpot(
                                  i.toDouble(),
                                  (_showLiquid ? snapsAsc[i].liquidNetWorth : snapsAsc[i].netWorth) / currency.factor,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          VaultCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Asset Allocation', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                if (catTotals.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: Text('Asset allocation appears after your first snapshot.')),
                  )
                else ...[
                  SizedBox(
                    height: 180,
                    child: PieChart(
                      PieChartData(
                        centerSpaceRadius: 48,
                        sectionsSpace: 3,
                        sections: catTotals.entries.map((entry) {
                          return PieChartSectionData(
                            value: entry.value.toDouble(),
                            color: VaultColors.forCategory(entry.key, dark),
                            title: '',
                            radius: 26,
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...catTotals.entries.map((e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            CircleAvatar(radius: 5, backgroundColor: VaultColors.forCategory(e.key, dark)),
                            const SizedBox(width: 8),
                            Expanded(child: Text(e.key.replaceAll('_', ' '))),
                            Text(MoneyFormatter.format(e.value, currency, hide: hideNetWorth)),
                          ],
                        ),
                      )),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Recent Snapshots', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...snapsDesc.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: VaultCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    onTap: () => _showSnapshotDetails(context, s, allEntries, accountById, currency, hideNetWorth),
                    title: Text(DateFormat('dd MMM yyyy').format(s.snapshotDate)),
                    subtitle: Text(s.notes ?? 'Liquid: ${MoneyFormatter.format(s.liquidNetWorth, currency, hide: hideNetWorth)}'),
                    trailing: Text(
                      MoneyFormatter.format(s.netWorth, currency, hide: hideNetWorth),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              )),
        ],
      ),
    );
  }

  void _showSnapshotDetails(
    BuildContext context,
    Snapshot snap,
    List<SnapshotEntry> allEntries,
    Map<int, Account> accountById,
    CurrencySpec currency,
    bool hide,
  ) {
    final snapEntries = allEntries.where((e) => e.snapshotId == snap.id).toList();
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(DateFormat('dd MMM yyyy').format(snap.snapshotDate),
                    style: Theme.of(ctx).textTheme.titleLarge),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: Theme.of(ctx).colorScheme.error),
                  onPressed: () async {
                    await ref.read(databaseProvider).deleteSnapshot(snap.id);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ],
            ),
            const Divider(),
            ...snapEntries.map((e) {
              final acct = accountById[e.accountId];
              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(acct?.name ?? 'Account #${e.accountId}'),
                subtitle: Text(acct?.category.replaceAll('_', ' ') ?? ''),
                trailing: Text(MoneyFormatter.format(e.balance, currency, hide: hide)),
              );
            }),
          ],
        ),
      ),
    );
  }
}
