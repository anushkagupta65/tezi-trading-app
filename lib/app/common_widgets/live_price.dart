import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/helpers/money.dart';
import '../data/models/quote.dart';
import '../services/market_data_service.dart';
import '../theme/app_colors.dart';

/// Subscribes to exactly one symbol's quote. Only this widget rebuilds
/// when that symbol ticks.
class QuoteBuilder extends StatelessWidget {
  final String symbol;
  final Widget Function(BuildContext context, Quote quote) builder;

  const QuoteBuilder({super.key, required this.symbol, required this.builder});

  @override
  Widget build(BuildContext context) {
    final rx = Get.find<MarketDataService>().quoteRx(symbol);
    if (rx == null) {
      return const Text('—', style: TextStyle(color: AppColors.textSecondary));
    }
    return Obx(() => builder(context, rx.value));
  }
}

/// LTP with signed change. Rebuilds in place on every tick with no
/// background flash or animation; only this widget subscribes to the quote.
class LivePrice extends StatelessWidget {
  final String symbol;
  final bool showChange;

  const LivePrice({super.key, required this.symbol, this.showChange = true});

  @override
  Widget build(BuildContext context) {
    return QuoteBuilder(
      symbol: symbol,
      builder: (context, q) => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            Money.format(q.ltpPaise),
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppColors.navy,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          if (showChange) ...[
            const SizedBox(height: 4),
            ChangeText(changePaise: q.changePaise, percent: q.changePercent),
          ],
        ],
      ),
    );
  }
}

/// Minimal movement indicator, e.g. `↑ +₹110.35 (+3.81%)`.
/// Direction colour is applied to the arrow only; figures stay muted.
class ChangeText extends StatelessWidget {
  final int changePaise;
  final double percent;
  final double fontSize;

  /// When false, only the percentage is shown (e.g. `↑ +3.81%`).
  final bool showAmount;
  final Color textColor;

  const ChangeText({
    super.key,
    required this.changePaise,
    required this.percent,
    this.fontSize = 12,
    this.showAmount = true,
    this.textColor = AppColors.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final arrow = changePaise > 0 ? '↑' : (changePaise < 0 ? '↓' : '•');
    final pct = Money.formatPercent(percent);
    final figures = showAmount
        ? '${Money.formatSigned(changePaise)} ($pct)'
        : pct;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$arrow ',
            style: TextStyle(
              color: AppColors.forChange(changePaise),
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: figures),
        ],
      ),
      maxLines: 1,
      style: TextStyle(
        color: textColor,
        fontSize: fontSize,
        fontWeight: FontWeight.w500,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
