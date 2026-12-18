import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:vault_ledger/data/app_database.dart';
import 'package:vault_ledger/main.dart';
import 'package:vault_ledger/providers/vault_providers.dart';
import 'package:vault_ledger/security/biometric_service.dart';
import 'package:vault_ledger/security/passcode_service.dart';

class _FakeBiometricService extends BiometricService {
  final bool supported;
  final bool authResult;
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
  Future<bool> authenticate({String reason = 'Authenticate to unlock VaultLedger'}) async =>
      authResult;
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

void main() {
  testWidgets('VaultLedgerApp shows onboarding and opens passcode setup', (WidgetTester tester) async {
    const initialSettings = AppSetting(
      id: 1,
      baseCurrency: 'INR',
      biometricLockEnabled: true,
      privacyMaskEnabled: false,
      onboardingCompleted: false,
    );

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

  testWidgets('LockScreen unlocks with 4-digit passcode when biometrics unavailable',
      (WidgetTester tester) async {
    const lockedSettings = AppSetting(
      id: 1,
      baseCurrency: 'INR',
      biometricLockEnabled: true,
      privacyMaskEnabled: false,
      onboardingCompleted: true,
    );

    final container = ProviderContainer(
      overrides: [
        settingsStreamProvider.overrideWith((ref) => Stream.value(lockedSettings)),
        accountsStreamProvider.overrideWith((ref) => Stream.value(const [])),
        snapshotsStreamProvider.overrideWith((ref) => Stream.value(const [])),
        entriesStreamProvider.overrideWith((ref) => Stream.value(const [])),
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
  });

  testWidgets('LockScreen auto-unlocks with Face ID / biometrics when supported',
      (WidgetTester tester) async {
    const lockedSettings = AppSetting(
      id: 1,
      baseCurrency: 'INR',
      biometricLockEnabled: true,
      privacyMaskEnabled: false,
      onboardingCompleted: true,
    );

    final container = ProviderContainer(
      overrides: [
        settingsStreamProvider.overrideWith((ref) => Stream.value(lockedSettings)),
        accountsStreamProvider.overrideWith((ref) => Stream.value(const [])),
        snapshotsStreamProvider.overrideWith((ref) => Stream.value(const [])),
        entriesStreamProvider.overrideWith((ref) => Stream.value(const [])),
        biometricServiceProvider.overrideWithValue(
          _FakeBiometricService(
            supported: true,
            authResult: true,
            biometrics: [BiometricType.face],
          ),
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

    expect(container.read(isLockedProvider), isFalse);
  });
}
