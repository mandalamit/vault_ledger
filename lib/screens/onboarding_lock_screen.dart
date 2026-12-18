import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';
import '../data/app_database.dart';
import '../providers/vault_providers.dart';
import '../utils/money_formatter.dart';
import '../widgets/passcode_pad.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  String _currency = 'INR';
  bool _biometric = true;
  bool _submitting = false;

  Future<void> _initializeVault() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      if (_biometric) {
        final passcodeService = ref.read(passcodeServiceProvider);
        final hasPasscode = await passcodeService.hasPasscode();
        if (!hasPasscode) {
          if (!mounted) return;
          final created = await showSetPasscodeSheet(context, passcodeService);
          if (!created) return;
        }
      }

      await ref.read(databaseProvider).updateSettings(
            AppSettingsCompanion(
              baseCurrency: Value(_currency),
              biometricLockEnabled: Value(_biometric),
              onboardingCompleted: const Value(true),
            ),
          );
      ref.read(isLockedProvider.notifier).state = false;
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                'VaultLedger',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text('100% Offline · SQLCipher AES-256 · Zero Network Access'),
              const SizedBox(height: 28),
              Text('Select Base Currency', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: CurrencySpec.supported.map((c) {
                  return ChoiceChip(
                    label: Text('${c.symbol.trim()} ${c.code}'),
                    selected: _currency == c.code,
                    onSelected: (_) => setState(() => _currency = c.code),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Biometric & Passcode Lock'),
                subtitle: const Text(
                  'Require a 4-digit passcode and Face ID / Touch ID / Fingerprint on launch & resume',
                ),
                value: _biometric,
                onChanged: (v) => setState(() => _biometric = v),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _submitting ? null : _initializeVault,
                  child: const Text('Initialize Encrypted Vault'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  bool _loading = true;
  bool _hasPasscode = false;
  bool _deviceSupported = false;
  List<BiometricType> _biometrics = const [];
  String _enteredPin = '';
  String? _pinError;
  bool _verifyingPin = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initAuthState());
  }

  Future<void> _initAuthState() async {
    final passcodeService = ref.read(passcodeServiceProvider);
    final bioService = ref.read(biometricServiceProvider);

    final results = await Future.wait([
      passcodeService.hasPasscode(),
      bioService.isDeviceSupported(),
      bioService.getAvailableBiometrics(),
    ]);

    if (!mounted) return;
    final hasPasscode = results[0] as bool;
    final deviceSupported = results[1] as bool;
    final biometrics = results[2] as List<BiometricType>;

    setState(() {
      _hasPasscode = hasPasscode;
      _deviceSupported = deviceSupported;
      _biometrics = biometrics;
      _loading = false;
    });

    if (deviceSupported) {
      await _unlockWithBiometrics();
    }
  }

  Future<void> _unlockWithBiometrics() async {
    final ok = await ref.read(biometricServiceProvider).authenticate();
    if (ok && mounted) {
      ref.read(isLockedProvider.notifier).state = false;
    }
  }

  Future<void> _onPinDigit(String digit) async {
    if (_verifyingPin || _enteredPin.length >= 4) return;
    setState(() {
      _pinError = null;
      _enteredPin += digit;
    });
    if (_enteredPin.length < 4) return;

    setState(() => _verifyingPin = true);
    final ok = await ref.read(passcodeServiceProvider).verifyPasscode(_enteredPin);
    if (!mounted) return;
    if (ok) {
      ref.read(isLockedProvider.notifier).state = false;
    } else {
      setState(() {
        _verifyingPin = false;
        _enteredPin = '';
        _pinError = 'Incorrect passcode. Try again.';
      });
    }
  }

  Future<void> _setupMissingPasscode() async {
    final passcodeService = ref.read(passcodeServiceProvider);
    final created = await showSetPasscodeSheet(context, passcodeService);
    if (created && mounted) {
      ref.read(isLockedProvider.notifier).state = false;
    }
  }

  IconData get _biometricIcon {
    if (_biometrics.contains(BiometricType.face)) {
      return Icons.face_unlock_outlined;
    }
    return Icons.fingerprint;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 56,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'VaultLedger Locked',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  _hasPasscode
                      ? (_deviceSupported
                          ? 'Enter your 4-digit passcode or use Face ID / Biometrics.'
                          : 'Enter your 4-digit passcode to unlock.')
                      : (_deviceSupported
                          ? 'Authenticate with Face ID, Touch ID, Fingerprint, or device PIN.'
                          : 'Set a 4-digit passcode to protect and unlock your vault.'),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                if (_hasPasscode) ...[
                  PasscodePad(
                    entered: _enteredPin,
                    errorText: _pinError,
                    onDigit: _onPinDigit,
                    onBackspace: () {
                      if (_enteredPin.isEmpty || _verifyingPin) return;
                      setState(() {
                        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
                      });
                    },
                    bottomLeftAction: _deviceSupported
                        ? IconButton(
                            onPressed: _unlockWithBiometrics,
                            icon: Icon(_biometricIcon, size: 28),
                            tooltip: 'Unlock with Biometrics',
                          )
                        : null,
                  ),
                  if (_deviceSupported) ...[
                    const SizedBox(height: 20),
                    TextButton.icon(
                      onPressed: _unlockWithBiometrics,
                      icon: Icon(_biometricIcon),
                      label: const Text('Use Face ID / Biometrics'),
                    ),
                  ],
                ] else if (_deviceSupported) ...[
                  FilledButton.icon(
                    onPressed: _unlockWithBiometrics,
                    icon: Icon(_biometricIcon),
                    label: const Text('Unlock Vault'),
                  ),
                ] else ...[
                  FilledButton.icon(
                    onPressed: _setupMissingPasscode,
                    icon: const Icon(Icons.pin_outlined),
                    label: const Text('Set Passcode to Unlock'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
