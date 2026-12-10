import '../../core/helpers/money.dart';

/// Immutable snapshot of a stock's live price.
class Quote {
  final String symbol;
  final int ltpPaise;
  final int previousLtpPaise;
  final int openPaise;
  final int seq;

  const Quote({
    required this.symbol,
    required this.ltpPaise,
    required this.previousLtpPaise,
    required this.openPaise,
    this.seq = 0,
  });

  /// Absolute change versus session open.
  int get changePaise => ltpPaise - openPaise;
  double get changePercent => Money.percent(changePaise, openPaise);

  /// Direction of the most recent tick: 1 up, -1 down, 0 flat.
  int get tickDirection => ltpPaise.compareTo(previousLtpPaise);

  Quote next(int newLtp) => Quote(
    symbol: symbol,
    ltpPaise: newLtp,
    previousLtpPaise: ltpPaise,
    openPaise: openPaise,
    seq: seq + 1,
  );
}
