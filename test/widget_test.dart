import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vault_ledger/data/app_database.dart';
import 'package:vault_ledger/main.dart';
import 'package:vault_ledger/providers/vault_providers.dart';
import 'package:vault_ledger/screens/expenses_screen.dart';
import 'package:vault_ledger/security/backup_crypto.dart';
import 'package:vault_ledger/security/biometric_service.dart';
import 'package:vault_ledger/security/passcode_service.dart';

class _FakeBiometricService extends BiometricService {
  final bool supported;
  bool authResult;
  int authCalls = 0;
  final List<BiometricType> biometrics;

  _FakeBiometricService({
    required this.supported,
    required this.authResult,
    this.biometrics = const [],
  });

  @override
  Future<bool> isDeviceSupported() async => supported;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async => biometrics;

  @override
  Future<bool> authenticate({String reason = 'Authenticate to unlock VaultLedger'}) async {
    authCalls++;
    return authResult;
  }
}

class _InMemoryPasscodeService extends PasscodeService {
  String? _pin;

  _InMemoryPasscodeService([this._pin]);

  @override
  Future<bool> hasPasscode() async => _pin != null;

  @override
  Future<void> setPasscode(String passcode) async {
    _pin = passcode;
  }

  @override
  Future<bool> verifyPasscode(String passcode) async => _pin != null && _pin == passcode;

  @override
  Future<void> clearPasscode() async {
    _pin = null;
  }
}

AppSetting _testSettings({
  bool onboardingCompleted = true,
  bool biometricLockEnabled = true,
  bool hideNetWorthByDefault = true,
  bool hideExpensesByDefault = false,
}) =>
    AppSetting(
      id: 1,
      baseCurrency: 'INR',
      biometricLockEnabled: biometricLockEnabled,
      privacyMaskEnabled: false,
      hideNetWorthByDefault: hideNetWorthByDefault,
      hideExpensesByDefault: hideExpensesByDefault,
      autoBackupEnabled: true,
      lastAutoBackupAt: null,
      onboardingCompleted: onboardingCompleted,
    );

void main() {
  testWidgets('VaultLedgerApp shows onboarding and opens passcode setup', (WidgetTester tester) async {
    final initialSettings = _testSettings(onboardingCompleted: false);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsStreamProvider.overrideWith((ref) => Stream.value(initialSettings)),
          passcodeServiceProvider.overrideWithValue(_InMemoryPasscodeService()),
        ],
        child: const VaultLedgerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('VaultLedger'), findsOneWidget);
    await tester.tap(find.text('Initialize Encrypted Vault'));
    await tester.pumpAndSettle();

    expect(find.text('Set App Passcode'), findsOneWidget);
  });

  testWidgets('LockScreen unlocks with 4-digit passcode and opens Expenses by default',
      (WidgetTester tester) async {
    final lockedSettings = _testSettings();
    final container = ProviderContainer(
      overrides: [
        settingsStreamProvider.overrideWith((ref) => Stream.value(lockedSettings)),
        accountsStreamProvider.overrideWith((ref) => Stream.value(const [])),
        snapshotsStreamProvider.overrideWith((ref) => Stream.value(const [])),
        entriesStreamProvider.overrideWith((ref) => Stream.value(const [])),
        expenseCategoriesStreamProvider.overrideWith((ref) => Stream.value(const [])),
        expensesStreamProvider.overrideWith((ref) => Stream.value(const [])),
        biometricServiceProvider.overrideWithValue(
          _FakeBiometricService(supported: false, authResult: false),
        ),
        passcodeServiceProvider.overrideWithValue(_InMemoryPasscodeService('2468')),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const VaultLedgerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('VaultLedger Locked'), findsOneWidget);

    for (final d in ['1', '1', '1', '1']) {
      await tester.tap(find.text(d));
    }
    await tester.pumpAndSettle();
    expect(find.text('Incorrect passcode. Try again.'), findsOneWidget);
    expect(container.read(isLockedProvider), isTrue);

    for (final d in ['2', '4', '6', '8']) {
      await tester.tap(find.text(d));
    }
    await tester.pumpAndSettle();
    expect(container.read(isLockedProvider), isFalse);
    expect(find.text('Add Expense'), findsOneWidget);
  });

  testWidgets('Split privacy hides Net Worth by default and requires auth to reveal; 30s idle locks',
      (WidgetTester tester) async {
    final settings = _testSettings();
    final now = DateTime.now();
    final bio = _FakeBiometricService(
      supported: true,
      authResult: true,
      biometrics: [BiometricType.face],
    );

    final container = ProviderContainer(
      overrides: [
        settingsStreamProvider.overrideWith((ref) => Stream.value(settings)),
        accountsStreamProvider.overrideWith((ref) => Stream.value(const [])),
        snapshotsStreamProvider.overrideWith(
          (ref) => Stream.value([
            Snapshot(
              id: 1,
              snapshotDate: now,
              totalAssets: 500000,
              totalLiabilities: 0,
              netWorth: 500000,
              liquidNetWorth: 500000,
              notes: null,
            ),
          ]),
        ),
        entriesStreamProvider.overrideWith((ref) => Stream.value(const [])),
        expenseCategoriesStreamProvider.overrideWith(
          (ref) => Stream.value([
            const ExpenseCategory(
              id: 1,
              name: 'Food',
              iconKey: 'restaurant',
              colorValue: 0xFF0D9488,
              sortOrder: 0,
              isArchived: false,
            ),
          ]),
        ),
        expensesStreamProvider.overrideWith(
          (ref) => Stream.value([
            Expense(
              id: 1,
              categoryId: 1,
              title: 'Coffee',
              amount: 25000,
              expenseDate: now,
              notes: null,
              createdAt: now,
            ),
          ]),
        ),
        biometricServiceProvider.overrideWithValue(bio),
        passcodeServiceProvider.overrideWithValue(_InMemoryPasscodeService('2468')),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const VaultLedgerApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Auto-unlocked via Face ID -> lands on Expenses page with visible amount
    expect(container.read(isLockedProvider), isFalse);
    expect(find.text('Add Expense'), findsOneWidget);
    expect(find.text('₹250'), findsAtLeastNWidgets(1));

    // Switch to Dashboard: Net Worth is hidden while Expenses card stays visible
    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('••••••'), findsAtLeastNWidgets(1));
    expect(find.text('₹5,000'), findsNothing);
    expect(find.text('₹250'), findsOneWidget);

    // Tapping eye icon to reveal Net Worth requires authentication
    final callsBefore = bio.authCalls;
    await tester.tap(find.byTooltip('Reveal Net Worth'));
    await tester.pumpAndSettle();
    expect(bio.authCalls, callsBefore + 1);
    expect(find.text('₹5,000'), findsOneWidget);

    // Quick background (< 30s) should NOT lock
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 5));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(container.read(isLockedProvider), isFalse);

    // Idle for 30s locks the app and resets Net Worth privacy to hidden
    bio.authResult = false;
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(container.read(isLockedProvider), isTrue);
    expect(container.read(netWorthPrivacyHiddenProvider), isNull);
  });

  testWidgets('ExpensesScreen shows category totals and filters by category',
      (WidgetTester tester) async {
    final now = DateTime.now();
    final settings = _testSettings(biometricLockEnabled: false);
    final categories = [
      const ExpenseCategory(
        id: 1,
        name: 'Food',
        iconKey: 'restaurant',
        colorValue: 0xFF0D9488,
        sortOrder: 0,
        isArchived: false,
      ),
      const ExpenseCategory(
        id: 2,
        name: 'Rent',
        iconKey: 'home',
        colorValue: 0xFF2563EB,
        sortOrder: 1,
        isArchived: false,
      ),
    ];
    final expenses = [
      Expense(
        id: 1,
        categoryId: 2,
        title: 'Apartment Rent',
        amount: 2000000,
        expenseDate: now,
        notes: null,
        createdAt: now,
      ),
      Expense(
        id: 2,
        categoryId: 1,
        title: 'Team Lunch',
        amount: 50000,
        expenseDate: now,
        notes: null,
        createdAt: now,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsStreamProvider.overrideWith((ref) => Stream.value(settings)),
          expenseCategoriesStreamProvider.overrideWith((ref) => Stream.value(categories)),
          expensesStreamProvider.overrideWith((ref) => Stream.value(expenses)),
        ],
        child: const MaterialApp(home: ExpensesScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('₹20,500'), findsOneWidget);

    final mainScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Apartment Rent'), 200, scrollable: mainScroll);
    expect(find.text('Apartment Rent'), findsOneWidget);
    expect(find.text('Team Lunch'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.widgetWithText(FilterChip, 'Rent'),
      -200,
      scrollable: mainScroll,
    );
    await tester.tap(find.widgetWithText(FilterChip, 'Rent'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Apartment Rent'), 200, scrollable: mainScroll);
    expect(find.text('Apartment Rent'), findsOneWidget);
    expect(find.text('Team Lunch'), findsNothing);
  });

  test('AppDatabase seeds defaults, supports custom categories, and auto-backup crypto roundtrips',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await db.ensureDefaultSettings();
    await db.ensureDefaultExpenseCategories();

    final cats = await db.watchExpenseCategories().first;
    expect(cats.map((c) => c.name), containsAll(['Food', 'Rent', 'Shopping', 'Entertainment', 'Travel']));

    final customCatId = await db.saveExpenseCategory(
      const ExpenseCategoriesCompanion(
        name: Value('Subscriptions'),
        iconKey: Value('subscriptions'),
        colorValue: Value(0xFF4F46E5),
        sortOrder: Value(8),
      ),
    );

    await db.saveExpense(
      ExpensesCompanion.insert(
        categoryId: customCatId,
        title: 'Cloud Storage',
        amount: 19900,
        expenseDate: DateTime(2026, 12, 18),
      ),
    );

    await db.removeOrArchiveExpenseCategory(customCatId);
    final updatedCats = await db.watchExpenseCategories().first;
    expect(updatedCats.firstWhere((c) => c.id == customCatId).isArchived, isTrue);

    final backup = await db.exportRawMap();
    expect(backup['schema_version'], 3);
    expect((backup['expenses'] as List).length, 1);

    const hexKey = '00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff';
    final encrypted = await BackupCrypto.encryptAutoBackup(backup, hexKey);
    expect(BackupCrypto.isAutoBackupEnvelope(encrypted), isTrue);
    final decrypted = await BackupCrypto.decryptAutoBackup(encrypted, hexKey);
    expect((decrypted['expenses'] as List).length, 1);
  });
}
