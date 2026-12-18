import 'package:material_ui/material_ui.dart';

class VaultColors {
  static const emeraldLight = Color(0xFF059669);
  static const emeraldDark = Color(0xFF34D399);
  static const coralLight = Color(0xFFDC4C46);
  static const coralDark = Color(0xFFF87171);

  static Color border(bool dark) =>
      dark ? const Color(0xFF23332F) : const Color(0xFFDCE5E0);

  static Color emerald(bool dark) => dark ? emeraldDark : emeraldLight;
  static Color coral(bool dark) => dark ? coralDark : coralLight;

  static Color forCategory(String category, bool dark) => switch (category) {
        'CASH' => dark ? const Color(0xFF2DD4BF) : const Color(0xFF0D9488),
        'EQUITY' => dark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
        'FIXED_INCOME' => dark ? const Color(0xFFA5B4FC) : const Color(0xFF6366F1),
        'GOLD' => dark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
        'REAL_ESTATE' => dark ? emeraldDark : emeraldLight,
        _ => dark ? coralDark : coralLight,
      };
}

class VaultCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const VaultCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: VaultColors.border(dark)),
      ),
      padding: padding,
      child: child,
    );
  }
}

ThemeData buildVaultLightTheme() => ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF5F7F6),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0F766E),
        brightness: Brightness.light,
        surface: Colors.white,
        error: VaultColors.coralLight,
      ),
    );

ThemeData buildVaultDarkTheme() => ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0B1110),
      colorScheme: ColorScheme.fromSeed(
        seedColor: VaultColors.emeraldDark,
        brightness: Brightness.dark,
        surface: const Color(0xFF121B19),
        error: VaultColors.coralDark,
      ),
    );
