import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../security/auto_backup_service.dart';
import '../security/biometric_service.dart';
import '../security/passcode_service.dart';

final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError());
final biometricServiceProvider = Provider<BiometricService>((ref) => BiometricService());
final passcodeServiceProvider = Provider<PasscodeService>((ref) => PasscodeService());
final autoBackupServiceProvider = Provider<AutoBackupService>((ref) => AutoBackupService());

final settingsStreamProvider = StreamProvider<AppSetting>(
  (ref) => ref.watch(databaseProvider).watchSettings(),
);

final accountsStreamProvider = StreamProvider<List<Account>>(
  (ref) => ref.watch(databaseProvider).watchAccounts(),
);

final snapshotsStreamProvider = StreamProvider<List<Snapshot>>(
  (ref) => ref.watch(databaseProvider).watchSnapshotsDesc(),
);

final entriesStreamProvider = StreamProvider<List<SnapshotEntry>>(
  (ref) => ref.watch(databaseProvider).watchAllEntries(),
);

final expenseCategoriesStreamProvider = StreamProvider<List<ExpenseCategory>>(
  (ref) => ref.watch(databaseProvider).watchExpenseCategories(),
);

final expensesStreamProvider = StreamProvider<List<Expense>>(
  (ref) => ref.watch(databaseProvider).watchExpensesDesc(),
);

final netWorthPrivacyHiddenProvider = StateProvider<bool?>((ref) => null);
final expensePrivacyHiddenProvider = StateProvider<bool?>((ref) => null);
final isLockedProvider = StateProvider<bool>((ref) => true);

final latestAccountBalancesProvider = Provider<Map<int, int>>((ref) {
  final snaps = ref.watch(snapshotsStreamProvider).valueOrNull ?? const [];
  final entries = ref.watch(entriesStreamProvider).valueOrNull ?? const [];
  final bySnap = <int, List<SnapshotEntry>>{};
  for (final e in entries) {
    bySnap.putIfAbsent(e.snapshotId, () => []).add(e);
  }
  final result = <int, int>{};
  for (final s in snaps) {
    for (final e in bySnap[s.id] ?? const <SnapshotEntry>[]) {
      result.putIfAbsent(e.accountId, () => e.balance);
    }
  }
  return result;
});
