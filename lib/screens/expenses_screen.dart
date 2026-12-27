import 'package:drift/drift.dart' show Value;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../data/app_database.dart';
import '../providers/vault_providers.dart';
import '../theme/app_theme.dart';
import '../utils/money_formatter.dart';
import '../widgets/passcode_pad.dart';

class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  late DateTime _selectedMonth;
  int? _selectedCategoryId;
  bool _showMonthlyTrend = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + delta);
    });
  }

  bool _isSameMonth(DateTime d, DateTime month) =>
      d.year == month.year && d.month == month.month;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsStreamProvider).valueOrNull;
    final categories = ref.watch(expenseCategoriesStreamProvider).valueOrNull ?? const [];
    final allExpenses = ref.watch(expensesStreamProvider).valueOrNull ?? const [];
    final hide = ref.watch(expensePrivacyHiddenProvider) ?? settings?.hideExpensesByDefault ?? false;
    final currency = CurrencySpec.fromCode(settings?.baseCurrency ?? 'INR');
    final dark = Theme.of(context).brightness == Brightness.dark;
    final coral = VaultColors.coral(dark);
    final emerald = VaultColors.emerald(dark);

    final categoryById = {for (final c in categories) c.id: c};
    final activeCategories = categories.where((c) => !c.isArchived).toList();

    final monthExpenses = allExpenses
        .where((e) => _isSameMonth(e.expenseDate, _selectedMonth))
        .toList();
    final prevMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    final prevMonthTotal = allExpenses
        .where((e) => _isSameMonth(e.expenseDate, prevMonth))
        .fold<int>(0, (sum, e) => sum + e.amount);
    final monthTotal = monthExpenses.fold<int>(0, (sum, e) => sum + e.amount);
    final monthDelta = monthTotal - prevMonthTotal;

    final catTotals = <int, int>{};
    for (final e in monthExpenses) {
      catTotals[e.categoryId] = (catTotals[e.categoryId] ?? 0) + e.amount;
    }
    final sortedCatTotals = catTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final filteredExpenses = _selectedCategoryId == null
        ? monthExpenses
        : monthExpenses.where((e) => e.categoryId == _selectedCategoryId).toList();

    final groupedDays = _groupByDay(filteredExpenses);
    final sixMonthTotals = [
      for (var i = 5; i >= 0; i--)
        () {
          final m = DateTime(_selectedMonth.year, _selectedMonth.month - i);
          final total = allExpenses
              .where((e) => _isSameMonth(e.expenseDate, m))
              .fold<int>(0, (s, e) => s + e.amount);
          return (month: m, total: total);
        }(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          IconButton(
            tooltip: 'Manage Categories',
            icon: const Icon(Icons.tune),
            onPressed: () => _openCategoryManager(context),
          ),
          IconButton(
            tooltip: hide ? 'Reveal Expenses' : 'Hide Expenses',
            icon: Icon(hide ? Icons.visibility_off : Icons.visibility),
            onPressed: () async {
              if (!hide) {
                ref.read(expensePrivacyHiddenProvider.notifier).state = true;
                return;
              }
              final ok = await authenticateToReveal(
                context,
                bioService: ref.read(biometricServiceProvider),
                passcodeService: ref.read(passcodeServiceProvider),
                reason: 'Authenticate to reveal expenses',
              );
              if (ok && mounted) {
                ref.read(expensePrivacyHiddenProvider.notifier).state = false;
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openExpenseEditor(context, categories: activeCategories),
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          _MonthStepper(
            month: _selectedMonth,
            onPrev: () => _shiftMonth(-1),
            onNext: () => _shiftMonth(1),
          ),
          const SizedBox(height: 12),
          VaultCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Spent in ${DateFormat('MMMM yyyy').format(_selectedMonth)}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            MoneyFormatter.format(monthTotal, currency, hide: hide),
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    if (prevMonthTotal > 0)
                      Text(
                        '${MoneyFormatter.formatPercent(monthDelta, prevMonthTotal, hide: hide)} vs prior',
                        style: TextStyle(
                          color: monthDelta > 0 ? coral : emerald,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('By Category')),
                      ButtonSegment(value: true, label: Text('Monthly Trend')),
                    ],
                    selected: {_showMonthlyTrend},
                    onSelectionChanged: (s) => setState(() => _showMonthlyTrend = s.first),
                  ),
                ),
                const SizedBox(height: 16),
                if (_showMonthlyTrend)
                  _MonthlyTrendChart(
                    points: sixMonthTotals,
                    currency: currency,
                    accent: Theme.of(context).colorScheme.primary,
                  )
                else
                  _CategoryBreakdown(
                    sortedTotals: sortedCatTotals,
                    monthTotal: monthTotal,
                    categoryById: categoryById,
                    currency: currency,
                    hide: hide,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _selectedCategoryId == null,
                    onSelected: (_) => setState(() => _selectedCategoryId = null),
                  ),
                ),
                ...activeCategories.map((cat) {
                  final color = Color(cat.colorValue);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      avatar: Icon(
                        ExpenseCategoryIcons.resolve(cat.iconKey),
                        size: 16,
                        color: color,
                      ),
                      label: Text(cat.name),
                      selected: _selectedCategoryId == cat.id,
                      onSelected: (selected) => setState(
                        () => _selectedCategoryId = selected ? cat.id : null,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (groupedDays.isEmpty)
            VaultCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'No expenses recorded for ${DateFormat('MMMM yyyy').format(_selectedMonth)}.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            )
          else
            ...groupedDays.map((group) {
              final dayTotal = group.items.fold<int>(0, (s, e) => s + e.amount);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDayHeader(group.day),
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          MoneyFormatter.format(dayTotal, currency, hide: hide),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                  ...group.items.map((exp) {
                    final cat = categoryById[exp.categoryId];
                    final catColor = Color(cat?.colorValue ?? 0xFF64748B);
                    final catIcon = ExpenseCategoryIcons.resolve(cat?.iconKey ?? 'category');
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: VaultCard(
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          onTap: () => _openExpenseEditor(
                            context,
                            categories: activeCategories,
                            existing: exp,
                            allCategoriesById: categoryById,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: catColor.withAlpha(35),
                            child: Icon(catIcon, color: catColor, size: 20),
                          ),
                          title: Text(exp.title),
                          subtitle: Text(
                            exp.notes == null || exp.notes!.isEmpty
                                ? (cat?.name ?? 'Other')
                                : '${cat?.name ?? 'Other'} · ${exp.notes}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(
                            MoneyFormatter.format(exp.amount, currency, hide: hide),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              );
            }),
        ],
      ),
    );
  }

  List<({DateTime day, List<Expense> items})> _groupByDay(List<Expense> items) {
    final map = <DateTime, List<Expense>>{};
    for (final e in items) {
      final day = DateTime(e.expenseDate.year, e.expenseDate.month, e.expenseDate.day);
      map.putIfAbsent(day, () => []).add(e);
    }
    final days = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return [for (final d in days) (day: d, items: map[d]!)];
  }

  String _formatDayHeader(DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    if (day == today) return 'Today · ${DateFormat('dd MMM').format(day)}';
    if (day == yesterday) return 'Yesterday · ${DateFormat('dd MMM').format(day)}';
    return DateFormat('EEE, dd MMM').format(day);
  }

  Future<void> _openExpenseEditor(
    BuildContext context, {
    required List<ExpenseCategory> categories,
    Expense? existing,
    Map<int, ExpenseCategory>? allCategoriesById,
  }) async {
    final db = ref.read(databaseProvider);
    if (categories.isEmpty) {
      await db.ensureDefaultExpenseCategories();
    }
    if (!context.mounted) return;
    final settings = ref.read(settingsStreamProvider).valueOrNull;
    final currency = CurrencySpec.fromCode(settings?.baseCurrency ?? 'INR');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _ExpenseEditorSheet(
        currency: currency,
        existing: existing,
        initialCategories: categories,
        archivedFallback: (existing != null && allCategoriesById != null)
            ? allCategoriesById[existing.categoryId]
            : null,
        onAddCustomCategory: () => _openCategoryDialog(ctx),
        onSave: (companion) => db.saveExpense(companion),
        onDelete: existing == null ? null : () => db.deleteExpense(existing.id),
      ),
    );
  }

  Future<void> _openCategoryManager(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final cats = (ref.watch(expenseCategoriesStreamProvider).valueOrNull ?? const [])
              .where((c) => !c.isArchived)
              .toList();
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Expense Categories',
                        style: Theme.of(ctx).textTheme.titleLarge,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _openCategoryDialog(ctx),
                      icon: const Icon(Icons.add),
                      label: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(ctx).height * 0.55,
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: cats.length,
                    itemBuilder: (_, idx) {
                      final cat = cats[idx];
                      final color = Color(cat.colorValue);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: color.withAlpha(35),
                          child: Icon(
                            ExpenseCategoryIcons.resolve(cat.iconKey),
                            color: color,
                            size: 20,
                          ),
                        ),
                        title: Text(cat.name),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _openCategoryDialog(ctx, existing: cat),
                            ),
                            if (cats.length > 1)
                              IconButton(
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: Theme.of(ctx).colorScheme.error,
                                ),
                                onPressed: () => ref
                                    .read(databaseProvider)
                                    .removeOrArchiveExpenseCategory(cat.id),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<int?> _openCategoryDialog(
    BuildContext context, {
    ExpenseCategory? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    var selectedIcon = existing?.iconKey ?? 'shopping_bag';
    var selectedColor = existing?.colorValue ?? ExpenseCategoryIcons.colorPalette.first;

    final savedId = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'New Category' : 'Edit Category'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Category Name',
                    hintText: 'e.g., Rent, Subscriptions, Fuel',
                  ),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 16),
                Text('Color', style: Theme.of(ctx).textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ExpenseCategoryIcons.colorPalette.map((colorVal) {
                    final selected = selectedColor == colorVal;
                    return InkWell(
                      onTap: () => setDialogState(() => selectedColor = colorVal),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Color(colorVal),
                          shape: BoxShape.circle,
                          border: selected
                              ? Border.all(
                                  color: Theme.of(ctx).colorScheme.onSurface,
                                  width: 2.5,
                                )
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text('Icon', style: Theme.of(ctx).textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ExpenseCategoryIcons.choices.entries.map((entry) {
                    final selected = selectedIcon == entry.key;
                    return InkWell(
                      onTap: () => setDialogState(() => selectedIcon = entry.key),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: selected
                              ? Color(selectedColor).withAlpha(45)
                              : Theme.of(ctx).colorScheme.surfaceContainerHighest,
                          border: selected
                              ? Border.all(color: Color(selectedColor), width: 1.5)
                              : null,
                        ),
                        child: Icon(
                          entry.value.icon,
                          size: 20,
                          color: selected ? Color(selectedColor) : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                final trimmed = nameCtrl.text.trim();
                if (trimmed.isEmpty) return;
                final id = await ref.read(databaseProvider).saveExpenseCategory(
                      ExpenseCategoriesCompanion(
                        id: existing == null ? const Value.absent() : Value(existing.id),
                        name: Value(trimmed),
                        iconKey: Value(selectedIcon),
                        colorValue: Value(selectedColor),
                        sortOrder: Value(existing?.sortOrder ?? 99),
                        isArchived: const Value(false),
                      ),
                    );
                if (ctx.mounted) Navigator.pop(ctx, id);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    return savedId;
  }
}

class _MonthStepper extends StatelessWidget {
  final DateTime month;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const _MonthStepper({
    required this.month,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCurrentOrFuture =
        month.year > now.year || (month.year == now.year && month.month >= now.month);
    return VaultCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: 'Previous Month',
            icon: const Icon(Icons.chevron_left),
            onPressed: onPrev,
          ),
          Text(
            DateFormat('MMMM yyyy').format(month),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          IconButton(
            tooltip: 'Next Month',
            icon: const Icon(Icons.chevron_right),
            onPressed: isCurrentOrFuture ? null : onNext,
          ),
        ],
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  final List<MapEntry<int, int>> sortedTotals;
  final int monthTotal;
  final Map<int, ExpenseCategory> categoryById;
  final CurrencySpec currency;
  final bool hide;

  const _CategoryBreakdown({
    required this.sortedTotals,
    required this.monthTotal,
    required this.categoryById,
    required this.currency,
    required this.hide,
  });

  @override
  Widget build(BuildContext context) {
    if (sortedTotals.isEmpty || monthTotal <= 0) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: Text('Add expenses to see your category breakdown.')),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 165,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 44,
              sectionsSpace: 3,
              sections: sortedTotals.map((entry) {
                final cat = categoryById[entry.key];
                return PieChartSectionData(
                  value: entry.value.toDouble(),
                  color: Color(cat?.colorValue ?? 0xFF64748B),
                  title: '',
                  radius: 24,
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...sortedTotals.map((entry) {
          final cat = categoryById[entry.key];
          final color = Color(cat?.colorValue ?? 0xFF64748B);
          final ratio = entry.value / monthTotal;
          final pct = (ratio * 100).round();
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      ExpenseCategoryIcons.resolve(cat?.iconKey ?? 'category'),
                      size: 16,
                      color: color,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(cat?.name ?? 'Category #${entry.key}')),
                    Text(
                      hide
                          ? MoneyFormatter.masked
                          : '${MoneyFormatter.format(entry.value, currency)} ($pct%)',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: ratio.clamp(0.0, 1.0),
                    minHeight: 5,
                    color: color,
                    backgroundColor: color.withAlpha(35),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _MonthlyTrendChart extends StatelessWidget {
  final List<({DateTime month, int total})> points;
  final CurrencySpec currency;
  final Color accent;

  const _MonthlyTrendChart({
    required this.points,
    required this.currency,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final hasAny = points.any((p) => p.total > 0);
    if (!hasAny) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: Text('Monthly trend will appear once expenses are added.')),
      );
    }
    final maxY = points
        .map((p) => p.total / currency.factor)
        .fold<double>(0, (a, b) => a > b ? a : b);

    return SizedBox(
      height: 185,
      child: BarChart(
        BarChartData(
          maxY: maxY <= 0 ? 1 : maxY * 1.15,
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, _) {
                  final i = val.toInt();
                  if (i < 0 || i >= points.length) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      DateFormat('MMM').format(points[i].month),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < points.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: points[i].total / currency.factor,
                    color: i == points.length - 1 ? accent : accent.withAlpha(140),
                    width: 18,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ExpenseEditorSheet extends ConsumerStatefulWidget {
  final CurrencySpec currency;
  final Expense? existing;
  final List<ExpenseCategory> initialCategories;
  final ExpenseCategory? archivedFallback;
  final Future<int?> Function() onAddCustomCategory;
  final Future<int> Function(ExpensesCompanion entry) onSave;
  final Future<void> Function()? onDelete;

  const _ExpenseEditorSheet({
    required this.currency,
    required this.existing,
    required this.initialCategories,
    required this.archivedFallback,
    required this.onAddCustomCategory,
    required this.onSave,
    required this.onDelete,
  });

  @override
  ConsumerState<_ExpenseEditorSheet> createState() => _ExpenseEditorSheetState();
}

class _ExpenseEditorSheetState extends ConsumerState<_ExpenseEditorSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _notesCtrl;
  late int _categoryId;
  late DateTime _date;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _titleCtrl = TextEditingController(text: ex?.title ?? '');
    _amountCtrl = TextEditingController(
      text: ex == null ? '' : MoneyFormatter.formatEdit(ex.amount, widget.currency),
    );
    _notesCtrl = TextEditingController(text: ex?.notes ?? '');
    _categoryId = ex?.categoryId ??
        (widget.initialCategories.isNotEmpty ? widget.initialCategories.first.id : 1);
    _date = ex?.expenseDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _date = picked);
    }
  }

  Future<void> _submit() async {
    if (_saving) return;
    final title = _titleCtrl.text.trim();
    final minor = MoneyFormatter.parseToMinorUnits(_amountCtrl.text, widget.currency);
    if (title.isEmpty) {
      setState(() => _error = 'Please enter what you spent on.');
      return;
    }
    if (minor == null || minor <= 0) {
      setState(() => _error = 'Please enter a valid positive amount.');
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    final notes = _notesCtrl.text.trim();
    await widget.onSave(
      ExpensesCompanion(
        id: widget.existing == null ? const Value.absent() : Value(widget.existing!.id),
        categoryId: Value(_categoryId),
        title: Value(title),
        amount: Value(minor),
        expenseDate: Value(_date),
        notes: Value(notes.isEmpty ? null : notes),
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final liveCategories = (ref.watch(expenseCategoriesStreamProvider).valueOrNull ??
            widget.initialCategories)
        .where((c) => !c.isArchived || c.id == _categoryId)
        .toList();
    if (liveCategories.isEmpty && widget.archivedFallback != null) {
      liveCategories.add(widget.archivedFallback!);
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final selectedDay = DateTime(_date.year, _date.month, _date.day);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.existing == null ? 'Add Expense' : 'Edit Expense',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Amount (${widget.currency.code})',
                prefixText: widget.currency.symbol,
              ),
              autofocus: widget.existing == null,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Item / Description',
                hintText: 'e.g., Lunch, Rent, Shoes, Movie',
              ),
            ),
            const SizedBox(height: 14),
            Text('Category', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...liveCategories.map((cat) {
                  final color = Color(cat.colorValue);
                  return ChoiceChip(
                    avatar: Icon(
                      ExpenseCategoryIcons.resolve(cat.iconKey),
                      size: 16,
                      color: color,
                    ),
                    label: Text(cat.name),
                    selected: _categoryId == cat.id,
                    onSelected: (_) => setState(() => _categoryId = cat.id),
                  );
                }),
                ActionChip(
                  avatar: const Icon(Icons.add, size: 16),
                  label: const Text('Custom'),
                  onPressed: () async {
                    final newId = await widget.onAddCustomCategory();
                    if (newId != null && mounted) {
                      setState(() => _categoryId = newId);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('Date', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Today'),
                  selected: selectedDay == today,
                  onSelected: (_) => setState(() => _date = DateTime.now()),
                ),
                ChoiceChip(
                  label: const Text('Yesterday'),
                  selected: selectedDay == yesterday,
                  onSelected: (_) => setState(() => _date = yesterday),
                ),
                ActionChip(
                  avatar: const Icon(Icons.calendar_today, size: 16),
                  label: Text(DateFormat('dd MMM yyyy').format(_date)),
                  onPressed: _pickDate,
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                if (widget.onDelete != null)
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () async {
                            await widget.onDelete!();
                            if (context.mounted) Navigator.of(context).pop();
                          },
                    child: Text(
                      'Delete',
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
