import '../../core/helpers/money.dart';

/// A position. The total invested cost is stored exactly in paise; the
/// weighted average purchase price is derived from it.
class Holding {
  final String symbol;
  final int quantity;
  final int investedPaise;

  const Holding({
    required this.symbol,
    required this.quantity,
    required this.investedPaise,
  });

  /// Weighted average price in paise (fractional for display only).
  double get avgPricePaise => quantity == 0 ? 0 : investedPaise / quantity;

  int currentValuePaise(int ltpPaise) => quantity * ltpPaise;
  int pnlPaise(int ltpPaise) => currentValuePaise(ltpPaise) - investedPaise;
  double pnlPercent(int ltpPaise) =>
      Money.percent(pnlPaise(ltpPaise), investedPaise);

  Map<String, dynamic> toJson() => {
    'symbol': symbol,
    'quantity': quantity,
    'investedPaise': investedPaise,
  };

  factory Holding.fromJson(Map<String, dynamic> json) => Holding(
    symbol: json['symbol'] as String,
    quantity: json['quantity'] as int,
    investedPaise: json['investedPaise'] as int,
  );
}
