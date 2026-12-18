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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (ref.read(biometricServiceProvider).isAuthenticating) return;
      final settings = ref.read(settingsStreamProvider).valueOrNull;
      if (settings != null &&
          settings.onboardingCompleted &&
          settings.biometricLockEnabled) {
        ref.read(isLockedProvider.notifier).state = true;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsStreamProvider);
    final isLocked = ref.watch(isLockedProvider);

    return MaterialApp(
      title: 'VaultLedger',
      debugShowCheckedModeBanner: false,
      theme: buildVaultLightTheme(),
      darkTheme: buildVaultDarkTheme(),
      themeMode: ThemeMode.system,
      home: settingsAsync.when(
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
        data: (settings) {
          if (!settings.onboardingCompleted) return const OnboardingScreen();
          if (settings.biometricLockEnabled && isLocked) return const LockScreen();
          return const HomeShell();
        },
      ),
    );
  }
}
