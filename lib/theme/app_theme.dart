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

class ExpenseCategoryIcons {
  static const Map<String, ({IconData icon, String label})> choices = {
    'restaurant': (icon: Icons.restaurant, label: 'Food'),
    'home': (icon: Icons.home_outlined, label: 'Rent / Home'),
    'shopping_bag': (icon: Icons.shopping_bag_outlined, label: 'Shopping'),
    'movie': (icon: Icons.movie_outlined, label: 'Entertainment'),
    'flight': (icon: Icons.flight_takeoff, label: 'Travel'),
    'receipt_long': (icon: Icons.receipt_long_outlined, label: 'Bills'),
    'medical_services': (icon: Icons.medical_services_outlined, label: 'Health'),
    'local_grocery_store': (icon: Icons.local_grocery_store_outlined, label: 'Groceries'),
    'directions_car': (icon: Icons.directions_car_outlined, label: 'Transport'),
    'local_cafe': (icon: Icons.local_cafe_outlined, label: 'Cafe'),
    'fitness_center': (icon: Icons.fitness_center, label: 'Fitness'),
    'school': (icon: Icons.school_outlined, label: 'Education'),
    'pets': (icon: Icons.pets_outlined, label: 'Pets'),
    'card_giftcard': (icon: Icons.card_giftcard_outlined, label: 'Gifts'),
    'subscriptions': (icon: Icons.subscriptions_outlined, label: 'Subscriptions'),
    'category': (icon: Icons.category_outlined, label: 'Other'),
  };

  static const List<int> colorPalette = [
    0xFF0D9488,
    0xFF2563EB,
    0xFF7C3AED,
    0xFFDB2777,
    0xFFD97706,
    0xFF0284C7,
    0xFF059669,
    0xFFDC4C46,
    0xFF4F46E5,
    0xFF64748B,
  ];

  static IconData resolve(String iconKey) =>
      choices[iconKey]?.icon ?? Icons.category_outlined;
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
    return Material(
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: VaultColors.border(dark)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: padding,
        child: child,
      ),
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
