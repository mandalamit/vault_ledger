import 'dart:ffi';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/open.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import '../security/key_manager.dart';
import '../utils/money_formatter.dart';
part 'app_database.g.dart';

class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get type => text()(); // ASSET | LIABILITY
  TextColumn get category => text()(); // CASH | EQUITY | FIXED_INCOME | GOLD | REAL_ESTATE | DEBT
  BoolColumn get isLiquid => boolean().withDefault(const Constant(true))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Snapshots extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get snapshotDate => dateTime()();
  IntColumn get totalAssets => integer()();
  IntColumn get totalLiabilities => integer()();
  IntColumn get netWorth => integer()();
  IntColumn get liquidNetWorth => integer()();
  TextColumn get notes => text().nullable()();
}

class SnapshotEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get snapshotId =>
      integer().references(Snapshots, #id, onDelete: KeyAction.cascade)();
  IntColumn get accountId =>
      integer().references(Accounts, #id, onDelete: KeyAction.cascade)();
  IntColumn get balance => integer()();
  IntColumn get investedPrincipal => integer().nullable()();
}

class AppSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get baseCurrency => text().withDefault(const Constant('INR'))();
  BoolColumn get biometricLockEnabled => boolean().withDefault(const Constant(true))();
  BoolColumn get privacyMaskEnabled => boolean().withDefault(const Constant(false))();
  BoolColumn get hideNetWorthByDefault => boolean().withDefault(const Constant(true))();
  BoolColumn get hideExpensesByDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get autoBackupEnabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get lastAutoBackupAt => dateTime().nullable()();
  BoolColumn get onboardingCompleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class ExpenseCategories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  TextColumn get iconKey => text()();
  IntColumn get colorValue => integer()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
}

class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer().references(ExpenseCategories, #id)();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  IntColumn get amount => integer()();
  DateTimeColumn get expenseDate => dateTime()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(
  tables: [Accounts, Snapshots, SnapshotEntries, AppSettings, ExpenseCategories, Expenses],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase._(super.e);

  /// Constructor for unit tests using an in-memory Drift executor.
  AppDatabase.forTesting(super.e);

  static const List<({String name, String iconKey, int colorValue})> defaultExpenseCategories = [
    (name: 'Food', iconKey: 'restaurant', colorValue: 0xFF0D9488),
    (name: 'Rent', iconKey: 'home', colorValue: 0xFF2563EB),
    (name: 'Shopping', iconKey: 'shopping_bag', colorValue: 0xFF7C3AED),
    (name: 'Entertainment', iconKey: 'movie', colorValue: 0xFFDB2777),
    (name: 'Travel', iconKey: 'flight', colorValue: 0xFFD97706),
    (name: 'Bills & Utilities', iconKey: 'receipt_long', colorValue: 0xFF0284C7),
    (name: 'Health', iconKey: 'medical_services', colorValue: 0xFF059669),
    (name: 'Other', iconKey: 'category', colorValue: 0xFF64748B),
  ];

  static void _configureNativeSqlite() {
    if (Platform.isAndroid) {
      open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
    } else if (Platform.isIOS) {
      open.overrideFor(OperatingSystem.iOS, () {
        try {
          return DynamicLibrary.open('SQLCipher.framework/SQLCipher');
        } catch (_) {
          return DynamicLibrary.process();
        }
      });
    } else if (Platform.isMacOS) {
      open.overrideFor(OperatingSystem.macOS, () {
        for (final candidate in const [
          'SQLCipher.framework/SQLCipher',
          '/opt/homebrew/opt/sqlcipher/lib/libsqlcipher.dylib',
          '/usr/local/opt/sqlcipher/lib/libsqlcipher.dylib',
        ]) {
          try {
            return DynamicLibrary.open(candidate);
          } catch (_) {}
        }
        return DynamicLibrary.process();
      });
    }
    // No-op fallback for other platforms.
  }

  static void _migratePlaintextIfNeeded(File file, String hexKey) {
    if (!file.existsSync()) return;
    final length = file.lengthSync();
    if (length == 0) {
      file.deleteSync();
      return;
    }
    if (length < 16) return;

    final raf = file.openSync(mode: FileMode.read);
    late final List<int> header;
    try {
      header = raf.readSync(16);
    } finally {
      raf.closeSync();
    }
    const sqliteHeader = 'SQLite format 3\x00';
    final isPlaintext =
        header.length == 16 && String.fromCharCodes(header) == sqliteHeader;
    if (!isPlaintext) return;

    final probeDb = sqlite3.openInMemory();
    final hasCipher = probeDb.select('PRAGMA cipher_version;').isNotEmpty;
    probeDb.dispose();
    if (!hasCipher) return;

    final tmpFile = File('${file.path}.migrating');
    if (tmpFile.existsSync()) tmpFile.deleteSync();

    final plainDb = sqlite3.open(file.path);
    var userVersion = 0;
    try {
      try {
        plainDb.execute('PRAGMA wal_checkpoint(TRUNCATE);');
      } catch (_) {}
      final verRows = plainDb.select('PRAGMA user_version;');
      if (verRows.isNotEmpty) {
        userVersion = (verRows.first.columnAt(0) as int?) ?? 0;
      }
      final escapedPath = tmpFile.path.replaceAll("'", "''");
      plainDb.execute(
        "ATTACH DATABASE '$escapedPath' AS encrypted KEY \"x'$hexKey'\";",
      );
      plainDb.execute("SELECT sqlcipher_export('encrypted');");
      plainDb.execute('DETACH DATABASE encrypted;');
    } finally {
      plainDb.dispose();
    }

    final encDb = sqlite3.open(tmpFile.path);
    try {
      encDb.execute("PRAGMA key = \"x'$hexKey'\";");
      encDb.execute('PRAGMA user_version = $userVersion;');
    } finally {
      encDb.dispose();
    }

    for (final suffix in const ['-wal', '-shm', '-journal']) {
      final sidecar = File('${file.path}$suffix');
      if (sidecar.existsSync()) sidecar.deleteSync();
    }
    tmpFile.renameSync(file.path);
  }

  static Future<AppDatabase> openEncrypted() async {
    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();
    }
    _configureNativeSqlite();

    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'vaultledger_encrypted.db'));
    final hexKey = await KeyManager.getOrCreateDatabaseKey();
    _migratePlaintextIfNeeded(file, hexKey);

    final executor = NativeDatabase.createInBackground(
      file,
      isolateSetup: _configureNativeSqlite,
      setup: (rawDb) {
        final hasCipher = rawDb.select('PRAGMA cipher_version;').isNotEmpty;
        if (hasCipher) {
          rawDb.execute("PRAGMA key = \"x'$hexKey'\";");
        }
        rawDb.execute('PRAGMA foreign_keys = ON;');
      },
    );

    final db = AppDatabase._(executor);
    await db.ensureDefaultSettings();
    await db.ensureDefaultExpenseCategories();
    return db;
  }

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await ensureDefaultExpenseCategories();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(expenseCategories);
            await m.createTable(expenses);
            await ensureDefaultExpenseCategories();
          }
          if (from < 3) {
            await m.addColumn(appSettings, appSettings.hideNetWorthByDefault);
            await m.addColumn(appSettings, appSettings.hideExpensesByDefault);
            await m.addColumn(appSettings, appSettings.autoBackupEnabled);
            await m.addColumn(appSettings, appSettings.lastAutoBackupAt);
          }
        },
      );

  Future<void> ensureDefaultSettings() async {
    final row = await (select(appSettings)..where((t) => t.id.equals(1))).getSingleOrNull();
    if (row == null) {
      await into(appSettings).insert(const AppSettingsCompanion(id: Value(1)));
    }
  }

  Future<void> ensureDefaultExpenseCategories() async {
    final existing = await (select(expenseCategories)..limit(1)).get();
    if (existing.isNotEmpty) return;
    await batch((b) {
      b.insertAll(
        expenseCategories,
        [
          for (var i = 0; i < defaultExpenseCategories.length; i++)
            ExpenseCategoriesCompanion.insert(
              name: defaultExpenseCategories[i].name,
              iconKey: defaultExpenseCategories[i].iconKey,
              colorValue: defaultExpenseCategories[i].colorValue,
              sortOrder: Value(i),
            ),
        ],
      );
    });
  }

  Stream<AppSetting> watchSettings() =>
      (select(appSettings)..where((t) => t.id.equals(1))).watchSingle();

  Future<void> updateSettings(AppSettingsCompanion companion) =>
      into(appSettings).insertOnConflictUpdate(companion.copyWith(id: const Value(1)));

  Stream<List<Account>> watchAccounts() => (select(accounts)
        ..orderBy([
          (t) => OrderingTerm.asc(t.isArchived),
          (t) => OrderingTerm.asc(t.createdAt),
        ]))
      .watch();

  Future<int> saveAccount(AccountsCompanion entry) =>
      into(accounts).insertOnConflictUpdate(entry);

  Future<void> setArchived(int accountId, bool archived) =>
      (update(accounts)..where((t) => t.id.equals(accountId)))
          .write(AccountsCompanion(isArchived: Value(archived)));

  Stream<List<Snapshot>> watchSnapshotsDesc() => (select(snapshots)
        ..orderBy([
          (t) => OrderingTerm.desc(t.snapshotDate),
          (t) => OrderingTerm.desc(t.id),
        ]))
      .watch();

  Stream<List<SnapshotEntry>> watchAllEntries() => select(snapshotEntries).watch();

  Future<int> createSnapshot({
    required DateTime date,
    required String? notes,
    required List<({Account account, int balance, int? investedPrincipal})> items,
  }) {
    return transaction(() async {
      var totalAssets = 0;
      var totalLiabilities = 0;
      var liquidAssets = 0;

      for (final item in items) {
        if (item.account.type == 'ASSET') {
          totalAssets += item.balance;
          if (item.account.isLiquid) liquidAssets += item.balance;
        } else {
          totalLiabilities += item.balance;
        }
      }

      final snapshotId = await into(snapshots).insert(
        SnapshotsCompanion.insert(
          snapshotDate: date,
          totalAssets: totalAssets,
          totalLiabilities: totalLiabilities,
          netWorth: totalAssets - totalLiabilities,
          liquidNetWorth: liquidAssets - totalLiabilities,
          notes: Value(notes?.trim().isEmpty == true ? null : notes?.trim()),
        ),
      );

      await batch((b) {
        b.insertAll(
          snapshotEntries,
          items.map(
            (i) => SnapshotEntriesCompanion.insert(
              snapshotId: snapshotId,
              accountId: i.account.id,
              balance: i.balance,
              investedPrincipal: Value(i.investedPrincipal),
            ),
          ),
        );
      });
      return snapshotId;
    });
  }

  Future<void> deleteSnapshot(int snapshotId) =>
      (delete(snapshots)..where((t) => t.id.equals(snapshotId))).go();

  Stream<List<ExpenseCategory>> watchExpenseCategories() => (select(expenseCategories)
        ..orderBy([
          (t) => OrderingTerm.asc(t.isArchived),
          (t) => OrderingTerm.asc(t.sortOrder),
          (t) => OrderingTerm.asc(t.id),
        ]))
      .watch();

  Future<int> saveExpenseCategory(ExpenseCategoriesCompanion entry) =>
      into(expenseCategories).insertOnConflictUpdate(entry);

  Future<void> removeOrArchiveExpenseCategory(int categoryId) async {
    final used = await (select(expenses)
          ..where((t) => t.categoryId.equals(categoryId))
          ..limit(1))
        .get();
    if (used.isNotEmpty) {
      await (update(expenseCategories)..where((t) => t.id.equals(categoryId)))
          .write(const ExpenseCategoriesCompanion(isArchived: Value(true)));
    } else {
      await (delete(expenseCategories)..where((t) => t.id.equals(categoryId))).go();
    }
  }

  Stream<List<Expense>> watchExpensesDesc() => (select(expenses)
        ..orderBy([
          (t) => OrderingTerm.desc(t.expenseDate),
          (t) => OrderingTerm.desc(t.id),
        ]))
      .watch();

  Future<int> saveExpense(ExpensesCompanion entry) =>
      into(expenses).insertOnConflictUpdate(entry);

  Future<void> deleteExpense(int expenseId) =>
      (delete(expenses)..where((t) => t.id.equals(expenseId))).go();

  Future<Map<String, dynamic>> exportRawMap() async {
    final s = await (select(appSettings)..where((t) => t.id.equals(1))).getSingle();
    final accts = await select(accounts).get();
    final snaps = await select(snapshots).get();
    final ents = await select(snapshotEntries).get();
    final expCats = await select(expenseCategories).get();
    final exps = await select(expenses).get();

    return {
      'schema_version': 3,
      'exported_at': DateTime.now().millisecondsSinceEpoch,
      'app_settings': {
        'base_currency': s.baseCurrency,
        'biometric_lock_enabled': s.biometricLockEnabled,
        'privacy_mask_enabled': s.privacyMaskEnabled,
        'hide_net_worth_by_default': s.hideNetWorthByDefault,
        'hide_expenses_by_default': s.hideExpensesByDefault,
        'auto_backup_enabled': s.autoBackupEnabled,
        'last_auto_backup_at': s.lastAutoBackupAt?.millisecondsSinceEpoch,
      },
      'accounts': accts
          .map((a) => {
                'id': a.id,
                'name': a.name,
                'type': a.type,
                'category': a.category,
                'is_liquid': a.isLiquid,
                'is_archived': a.isArchived,
                'created_at': a.createdAt.millisecondsSinceEpoch,
              })
          .toList(),
      'snapshots': snaps
          .map((sn) => {
                'id': sn.id,
                'snapshot_date': sn.snapshotDate.millisecondsSinceEpoch,
                'total_assets': sn.totalAssets,
                'total_liabilities': sn.totalLiabilities,
                'net_worth': sn.netWorth,
                'liquid_net_worth': sn.liquidNetWorth,
                'notes': sn.notes,
              })
          .toList(),
      'snapshot_entries': ents
          .map((e) => {
                'id': e.id,
                'snapshot_id': e.snapshotId,
                'account_id': e.accountId,
                'balance': e.balance,
                'invested_principal': e.investedPrincipal,
              })
          .toList(),
      'expense_categories': expCats
          .map((c) => {
                'id': c.id,
                'name': c.name,
                'icon_key': c.iconKey,
                'color_value': c.colorValue,
                'sort_order': c.sortOrder,
                'is_archived': c.isArchived,
              })
          .toList(),
      'expenses': exps
          .map((ex) => {
                'id': ex.id,
                'category_id': ex.categoryId,
                'title': ex.title,
                'amount': ex.amount,
                'expense_date': ex.expenseDate.millisecondsSinceEpoch,
                'notes': ex.notes,
                'created_at': ex.createdAt.millisecondsSinceEpoch,
              })
          .toList(),
    };
  }

  String _escapeCsv(String v) {
    var safe = v;
    if (safe.isNotEmpty && '=+-@\t\r'.contains(safe[0])) safe = "'$safe";
    return (safe.contains(',') || safe.contains('"') || safe.contains('\n'))
        ? '"${safe.replaceAll('"', '""')}"'
        : safe;
  }

  Future<String> exportPlainCsv() async {
    final s = await (select(appSettings)..where((t) => t.id.equals(1))).getSingle();
    final currency = CurrencySpec.fromCode(s.baseCurrency);
    final accts = {for (final a in await select(accounts).get()) a.id: a};
    final snaps = await (select(snapshots)..orderBy([(t) => OrderingTerm.asc(t.snapshotDate)])).get();
    final ents = await select(snapshotEntries).get();
    final bySnap = <int, List<SnapshotEntry>>{};
    for (final e in ents) {
      bySnap.putIfAbsent(e.snapshotId, () => []).add(e);
    }

    final fmt = DateFormat('yyyy-MM-dd');
    final buf = StringBuffer()
      ..writeln('snapshot_date,currency,account_name,type,category,is_liquid,balance_minor,balance_formatted,net_worth_minor,liquid_net_worth_minor,notes');

    for (final snap in snaps) {
      final dateStr = fmt.format(snap.snapshotDate);
      for (final e in bySnap[snap.id] ?? const <SnapshotEntry>[]) {
        final a = accts[e.accountId];
        buf.writeln([
          dateStr,
          currency.code,
          _escapeCsv(a?.name ?? 'Account #${e.accountId}'),
          a?.type ?? '',
          a?.category ?? '',
          '${a?.isLiquid ?? false}',
          '${e.balance}',
          _escapeCsv(MoneyFormatter.format(e.balance, currency)),
          '${snap.netWorth}',
          '${snap.liquidNetWorth}',
          _escapeCsv(snap.notes ?? ''),
        ].join(','));
      }
    }
    return buf.toString();
  }

  Future<String> exportExpensesCsv() async {
    final s = await (select(appSettings)..where((t) => t.id.equals(1))).getSingle();
    final currency = CurrencySpec.fromCode(s.baseCurrency);
    final cats = {for (final c in await select(expenseCategories).get()) c.id: c};
    final exps = await (select(expenses)
          ..orderBy([
            (t) => OrderingTerm.asc(t.expenseDate),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();

    final fmt = DateFormat('yyyy-MM-dd');
    final buf = StringBuffer()
      ..writeln('expense_date,currency,category,title,amount_minor,amount_formatted,notes');

    for (final ex in exps) {
      final cat = cats[ex.categoryId];
      buf.writeln([
        fmt.format(ex.expenseDate),
        currency.code,
        _escapeCsv(cat?.name ?? 'Category #${ex.categoryId}'),
        _escapeCsv(ex.title),
        '${ex.amount}',
        _escapeCsv(MoneyFormatter.format(ex.amount, currency)),
        _escapeCsv(ex.notes ?? ''),
      ].join(','));
    }
    return buf.toString();
  }

  Future<void> restoreFromRawMap(Map<String, dynamic> data) async {
    await transaction(() async {
      await delete(expenses).go();
      await delete(expenseCategories).go();
      await delete(snapshotEntries).go();
      await delete(snapshots).go();
      await delete(accounts).go();

      final acctRows = (data['accounts'] as List).cast<Map<String, dynamic>>();
      final snapRows = (data['snapshots'] as List).cast<Map<String, dynamic>>();
      final entryRows = (data['snapshot_entries'] as List).cast<Map<String, dynamic>>();
      final expCatRows = ((data['expense_categories'] as List?) ?? const [])
          .cast<Map<String, dynamic>>();
      final expRows = ((data['expenses'] as List?) ?? const [])
          .cast<Map<String, dynamic>>();

      await batch((b) {
        b.insertAll(
          accounts,
          acctRows.map((a) => AccountsCompanion(
                id: Value(a['id'] as int),
                name: Value(a['name'] as String),
                type: Value(a['type'] as String),
                category: Value(a['category'] as String),
                isLiquid: Value(a['is_liquid'] as bool),
                isArchived: Value(a['is_archived'] as bool),
                createdAt: Value(DateTime.fromMillisecondsSinceEpoch(a['created_at'] as int)),
              )),
        );
        b.insertAll(
          snapshots,
          snapRows.map((s) => SnapshotsCompanion(
                id: Value(s['id'] as int),
                snapshotDate: Value(DateTime.fromMillisecondsSinceEpoch(s['snapshot_date'] as int)),
                totalAssets: Value(s['total_assets'] as int),
                totalLiabilities: Value(s['total_liabilities'] as int),
                netWorth: Value(s['net_worth'] as int),
                liquidNetWorth: Value(s['liquid_net_worth'] as int),
                notes: Value(s['notes'] as String?),
              )),
        );
        b.insertAll(
          snapshotEntries,
          entryRows.map((e) => SnapshotEntriesCompanion(
                id: Value(e['id'] as int),
                snapshotId: Value(e['snapshot_id'] as int),
                accountId: Value(e['account_id'] as int),
                balance: Value(e['balance'] as int),
                investedPrincipal: Value(e['invested_principal'] as int?),
              )),
        );
        if (expCatRows.isNotEmpty) {
          b.insertAll(
            expenseCategories,
            expCatRows.map((c) => ExpenseCategoriesCompanion(
                  id: Value(c['id'] as int),
                  name: Value(c['name'] as String),
                  iconKey: Value(c['icon_key'] as String),
                  colorValue: Value(c['color_value'] as int),
                  sortOrder: Value((c['sort_order'] as int?) ?? 0),
                  isArchived: Value((c['is_archived'] as bool?) ?? false),
                )),
          );
        }
        if (expRows.isNotEmpty) {
          b.insertAll(
            expenses,
            expRows.map((ex) => ExpensesCompanion(
                  id: Value(ex['id'] as int),
                  categoryId: Value(ex['category_id'] as int),
                  title: Value(ex['title'] as String),
                  amount: Value(ex['amount'] as int),
                  expenseDate: Value(DateTime.fromMillisecondsSinceEpoch(ex['expense_date'] as int)),
                  notes: Value(ex['notes'] as String?),
                  createdAt: Value(DateTime.fromMillisecondsSinceEpoch(ex['created_at'] as int)),
                )),
          );
        }
      });

      if (expCatRows.isEmpty) {
        await ensureDefaultExpenseCategories();
      }

      final s = (data['app_settings'] as Map<String, dynamic>? ?? {});
      final lastBackupMs = s['last_auto_backup_at'] as int?;
      await updateSettings(AppSettingsCompanion(
        baseCurrency: Value((s['base_currency'] as String?) ?? 'INR'),
        biometricLockEnabled: Value((s['biometric_lock_enabled'] as bool?) ?? true),
        privacyMaskEnabled: Value((s['privacy_mask_enabled'] as bool?) ?? false),
        hideNetWorthByDefault: Value((s['hide_net_worth_by_default'] as bool?) ?? true),
        hideExpensesByDefault: Value((s['hide_expenses_by_default'] as bool?) ?? false),
        autoBackupEnabled: Value((s['auto_backup_enabled'] as bool?) ?? true),
        lastAutoBackupAt: Value(
          lastBackupMs == null ? null : DateTime.fromMillisecondsSinceEpoch(lastBackupMs),
        ),
        onboardingCompleted: const Value(true),
      ));
    });
  }

  Future<void> wipeAllData() async {
    await transaction(() async {
      await delete(expenses).go();
      await delete(expenseCategories).go();
      await delete(snapshotEntries).go();
      await delete(snapshots).go();
      await delete(accounts).go();
      await delete(appSettings).go();
      await into(appSettings).insert(const AppSettingsCompanion(id: Value(1)));
    });
    await ensureDefaultExpenseCategories();
  }
}
