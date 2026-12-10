import 'package:intl/intl.dart';

/// All monetary values are stored as integer paise to avoid floating-point
/// drift. Conversion to rupees happens only for display.
class Money {
  Money._();

  static final NumberFormat _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  /// Formats paise as ₹1,23,456.78.
  static String format(num paise) => _inr.format(paise / 100);

  /// Formats with an explicit sign, e.g. +₹12.50 / -₹3.05.
  static String formatSigned(num paise) {
    final sign = paise > 0 ? '+' : (paise < 0 ? '-' : '');
    return '$sign${_inr.format(paise.abs() / 100)}';
  }

  /// Safe percentage: returns 0 when the base is zero.
  static double percent(num part, num base) =>
      base == 0 ? 0 : (part / base) * 100;

  static String formatPercent(double pct) {
    final sign = pct > 0 ? '+' : '';
    return '$sign${pct.toStringAsFixed(2)}%';
  }

  /// Rounds half away from zero to integer paise.
  static int roundDiv(int numerator, int denominator) {
    if (denominator == 0) return 0;
    final q = numerator ~/ denominator;
    final r = numerator.remainder(denominator);
    return (r.abs() * 2 >= denominator.abs())
        ? q + ((numerator < 0) != (denominator < 0) ? -1 : 1)
        : q;
  }
}
