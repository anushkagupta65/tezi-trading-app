/// Centralized, tunable application configuration.
class AppConfig {
  AppConfig._();

  static const String appName = 'Tijori';
  static const String tagline = 'Your wealth. Your market.';

  /// Initial wallet balance in paise (₹1,00,000).
  static const int initialWalletPaise = 100000 * 100;

  /// Normal mode: one tick per second per stock (10 ticks/s overall).
  static const Duration normalTickInterval = Duration(seconds: 1);

  /// Stress mode: five ticks per second per stock (50 ticks/s overall).
  static const Duration stressTickInterval = Duration(milliseconds: 200);

  /// Maximum relative move per tick (0.25%).
  static const double maxTickMove = 0.0025;

  /// Exchange tick size in paise (₹0.05).
  static const int tickSizePaise = 5;

  /// Prices never fall below this floor (₹1.00).
  static const int minPricePaise = 100;
}
