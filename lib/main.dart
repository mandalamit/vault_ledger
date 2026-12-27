import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'data/app_database.dart';
import 'providers/vault_providers.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_lock_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _VaultLedgerBootstrap());
}

class _VaultLedgerBootstrap extends StatefulWidget {
  const _VaultLedgerBootstrap();

  @override
  State<_VaultLedgerBootstrap> createState() => _VaultLedgerBootstrapState();
}

class _VaultLedgerBootstrapState extends State<_VaultLedgerBootstrap> {
  late final Future<AppDatabase> _dbFuture = AppDatabase.openEncrypted();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppDatabase>(
      future: _dbFuture,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return ProviderScope(
            overrides: [databaseProvider.overrideWithValue(snapshot.data!)],
            child: const VaultLedgerApp(),
          );
        }
        if (snapshot.hasError) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildVaultLightTheme(),
            darkTheme: buildVaultDarkTheme(),
            themeMode: ThemeMode.system,
            home: Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Failed to initialize encrypted vault:\n${snapshot.error}'),
                ),
              ),
            ),
          );
        }
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildVaultLightTheme(),
          darkTheme: buildVaultDarkTheme(),
          themeMode: ThemeMode.system,
          home: const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        );
      },
    );
  }
}

class VaultLedgerApp extends ConsumerStatefulWidget {
  const VaultLedgerApp({super.key});

  @override
  ConsumerState<VaultLedgerApp> createState() => _VaultLedgerAppState();
}

class _VaultLedgerAppState extends ConsumerState<VaultLedgerApp>
    with WidgetsBindingObserver {
  static const idleLockTimeout = Duration(seconds: 30);

  Timer? _idleTimer;
  DateTime? _pausedAt;
  bool _autoBackupAttempted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _lockApp() {
    _idleTimer?.cancel();
    _idleTimer = null;
    ref.read(isLockedProvider.notifier).state = true;
    ref.read(netWorthPrivacyHiddenProvider.notifier).state = null;
    ref.read(expensePrivacyHiddenProvider.notifier).state = null;
  }

  void _resetIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = null;
    final settings = ref.read(settingsStreamProvider).valueOrNull;
    final isLocked = ref.read(isLockedProvider);
    if (settings != null &&
        settings.onboardingCompleted &&
        settings.biometricLockEnabled &&
        !isLocked) {
      _idleTimer = Timer(idleLockTimeout, () {
        if (!mounted) return;
        if (ref.read(biometricServiceProvider).isAuthenticating) {
          _resetIdleTimer();
          return;
        }
        _lockApp();
      });
    }
  }

  Future<void> _maybeRunWeeklyBackup(AppSetting settings) async {
    try {
      final db = ref.read(databaseProvider);
      await ref.read(autoBackupServiceProvider).runIfDue(db, settings);
    } catch (_) {
      // Ignore if DB provider is mocked/unavailable (e.g. widget tests) or storage busy.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final settings = ref.read(settingsStreamProvider).valueOrNull;
    if (state == AppLifecycleState.paused) {
      if (ref.read(biometricServiceProvider).isAuthenticating) return;
      _pausedAt = DateTime.now();
      _idleTimer?.cancel();
      _idleTimer = null;
    } else if (state == AppLifecycleState.resumed) {
      final pausedAt = _pausedAt;
      _pausedAt = null;
      if (pausedAt != null &&
          DateTime.now().difference(pausedAt) >= idleLockTimeout &&
          settings != null &&
          settings.onboardingCompleted &&
          settings.biometricLockEnabled) {
        _lockApp();
      } else {
        _resetIdleTimer();
      }
      if (settings != null) {
        unawaited(_maybeRunWeeklyBackup(settings));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsStreamProvider);
    final isLocked = ref.watch(isLockedProvider);

    ref.listen<bool>(isLockedProvider, (prev, next) {
      if (prev == true && !next) {
        _resetIdleTimer();
      } else if (next) {
        _idleTimer?.cancel();
        _idleTimer = null;
      }
    });

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _resetIdleTimer(),
      onPointerMove: (_) => _resetIdleTimer(),
      child: MaterialApp(
        title: 'VaultLedger',
        debugShowCheckedModeBanner: false,
        theme: buildVaultLightTheme(),
        darkTheme: buildVaultDarkTheme(),
        themeMode: ThemeMode.system,
        home: settingsAsync.when(
          loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
          data: (settings) {
            if (!_autoBackupAttempted && settings.onboardingCompleted) {
              _autoBackupAttempted = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) unawaited(_maybeRunWeeklyBackup(settings));
              });
            }
            if (!settings.onboardingCompleted) return const OnboardingScreen();
            if (settings.biometricLockEnabled && isLocked) return const LockScreen();
            return const HomeShell();
          },
        ),
      ),
    );
  }
}
