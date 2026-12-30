/// Deterministic Indian Rupee (INR) formatter and parser using integer paise.
/// Never uses IEEE-754 floating-point arithmetic for monetary storage or totals.
class InrFormatter {
  const InrFormatter._();

  /// Formats integer paise into Indian numbering system (e.g., ₹1,23,456.78).
  static String format(int paise, {bool showDecimals = true, bool showSign = false}) {
    final bool isNegative = paise < 0;
    final int absPaise = paise.abs();
    final int rupees = absPaise ~/ 100;
    final int remPaise = absPaise % 100;

    final String groupedRupees = _formatIndianGrouping(rupees);
    final String decimalPart =
        showDecimals ? '.${remPaise.toString().padLeft(2, '0')}' : '';

    final String sign = isNegative ? '-' : (showSign && paise > 0 ? '+' : '');
    return '$sign₹$groupedRupees$decimalPart';
  }

  /// Compact Indian formatting for charts/KPIs (e.g., ₹1.25L, ₹2.40Cr, ₹12.5K).
  static String formatCompact(int paise) {
    final bool isNegative = paise < 0;
    final double rupees = paise.abs() / 100.0;
    final String sign = isNegative ? '-' : '';
    if (rupees >= 10000000) {
      return '$sign₹${(rupees / 10000000).toStringAsFixed(2)}Cr';
    } else if (rupees >= 100000) {
      return '$sign₹${(rupees / 100000).toStringAsFixed(2)}L';
    } else if (rupees >= 1000) {
      return '$sign₹${(rupees / 1000).toStringAsFixed(1)}K';
    }
    return format(paise, showDecimals: false);
  }

  /// Parses a user-entered or CSV currency string into integer paise without
  /// floating-point precision loss. Returns null if invalid.
  static int? parseToPaise(String input) {
    final cleaned = input
        .trim()
        .replaceAll('₹', '')
        .replaceAll('INR', '')
        .replaceAll(',', '')
        .replaceAll(' ', '');
    if (cleaned.isEmpty) return null;

    final match = RegExp(r'^([+-])?(\d+)(?:\.(\d+))?$').firstMatch(cleaned);
    if (match == null) return null;

    final sign = match.group(1) == '-' ? -1 : 1;
    final wholeStr = match.group(2)!;
    final fracStr = match.group(3) ?? '';

    final whole = int.tryParse(wholeStr);
    if (whole == null) return null;

    int fracPaise = 0;
    if (fracStr.isNotEmpty) {
      if (fracStr.length == 1) {
        fracPaise = int.parse(fracStr) * 10;
      } else {
        fracPaise = int.parse(fracStr.substring(0, 2));
        if (fracStr.length > 2 && int.parse(fracStr[2]) >= 5) {
          fracPaise += 1;
        }
      }
    }

    return sign * (whole * 100 + fracPaise);
  }

  static String _formatIndianGrouping(int n) {
    final str = n.toString();
    if (str.length <= 3) return str;
    final lastThree = str.substring(str.length - 3);
    final rest = str.substring(0, str.length - 3);
    final buffer = StringBuffer();
    for (int i = 0; i < rest.length; i++) {
      final posFromEnd = rest.length - i;
      buffer.write(rest[i]);
      if (posFromEnd > 1 && posFromEnd % 2 == 1) {
        buffer.write(',');
      }
    }
    return '${buffer.toString()},$lastThree';
  }
}
