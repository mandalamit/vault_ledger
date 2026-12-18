class CurrencySpec {
  final String code;
  final String symbol;
  final String name;
  final int decimals;
  final bool indianGrouping;

  const CurrencySpec(
    this.code,
    this.symbol,
    this.name, {
    this.decimals = 2,
    this.indianGrouping = false,
  });

  int get factor => decimals == 0 ? 1 : 100;

  static const supported = [
    CurrencySpec('INR', '₹', 'Indian Rupee', indianGrouping: true),
    CurrencySpec('USD', '\$', 'US Dollar'),
    CurrencySpec('EUR', '€', 'Euro'),
    CurrencySpec('GBP', '£', 'British Pound'),
    CurrencySpec('JPY', '¥', 'Japanese Yen', decimals: 0),
    CurrencySpec('SGD', 'S\$', 'Singapore Dollar'),
    CurrencySpec('AUD', 'A\$', 'Australian Dollar'),
    CurrencySpec('CAD', 'C\$', 'Canadian Dollar'),
    CurrencySpec('AED', 'AED ', 'UAE Dirham'),
  ];

  static CurrencySpec fromCode(String code) =>
      supported.firstWhere((c) => c.code == code, orElse: () => supported.first);
}

class MoneyFormatter {
  static const masked = '••••••';

  static String format(
    int minorUnits,
    CurrencySpec c, {
    bool hide = false,
    bool showSign = false,
  }) {
    if (hide) return masked;
    final neg = minorUnits < 0;
    final absVal = minorUnits.abs();
    final major = absVal ~/ c.factor;
    final minor = absVal % c.factor;

    final grouped = c.indianGrouping ? _groupIndian(major) : _groupWestern(major);
    final dec = (c.decimals > 0 && minor != 0)
        ? '.${minor.toString().padLeft(c.decimals, '0')}'
        : '';
    final sign = neg ? '-' : (showSign && minorUnits > 0 ? '+' : '');
    return '$sign${c.symbol}$grouped$dec';
  }

  /// Parses user input directly to exact integer minor units with zero floating-point drift.
  static int? parseToMinorUnits(String raw, CurrencySpec c) {
    final cleaned = raw.replaceAll(',', '').trim();
    if (cleaned.isEmpty) return 0;
    if (cleaned.startsWith('-')) return null;
    final parts = cleaned.split('.');
    if (parts.length > 2) return null;
    final major = int.tryParse(parts[0].isEmpty ? '0' : parts[0]);
    if (major == null) return null;
    if (c.decimals == 0) return major;
    var frac = parts.length == 2 ? parts[1] : '';
    if (frac.length > c.decimals) frac = frac.substring(0, c.decimals);
    frac = frac.padRight(c.decimals, '0');
    final minor = int.tryParse(frac);
    if (minor == null) return null;
    return major * c.factor + minor;
  }

  static String formatEdit(int minorUnits, CurrencySpec c) {
    if (minorUnits == 0) return '';
    final major = minorUnits ~/ c.factor;
    final minor = (minorUnits % c.factor).abs();
    if (c.decimals == 0 || minor == 0) return '$major';
    return '$major.${minor.toString().padLeft(c.decimals, '0')}';
  }

  static String formatPercent(int delta, int previous, {bool hide = false}) {
    if (hide) return '••••%';
    if (previous == 0) return '—';
    final tenths = ((delta * 1000) / previous.abs()).round();
    final sign = tenths > 0 ? '+' : (tenths < 0 ? '-' : '');
    final absT = tenths.abs();
    return '$sign${absT ~/ 10}.${absT % 10}%';
  }

  static String _groupIndian(int n) {
    final s = n.toString();
    if (s.length <= 3) return s;
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final chunks = <String>[];
    while (rest.length > 2) {
      chunks.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) chunks.insert(0, rest);
    return '${chunks.join(',')},$last3';
  }

  static String _groupWestern(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
