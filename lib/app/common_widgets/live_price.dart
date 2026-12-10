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

/// LTP with change and a brief green/red flash on every tick.
class LivePrice extends StatelessWidget {
  final String symbol;
  final bool showChange;

  const LivePrice({super.key, required this.symbol, this.showChange = true});

  @override
  Widget build(BuildContext context) {
    return QuoteBuilder(
      symbol: symbol,
      builder: (context, q) => FlashOnTick(
        seq: q.seq,
        direction: q.tickDirection,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              Money.format(q.ltpPaise),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: AppColors.navy,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            if (showChange) ...[
              const SizedBox(height: 2),
              ChangeText(changePaise: q.changePaise, percent: q.changePercent),
            ],
          ],
        ),
      ),
    );
  }
}

class ChangeText extends StatelessWidget {
  final int changePaise;
  final double percent;
  final double fontSize;

  const ChangeText({
    super.key,
    required this.changePaise,
    required this.percent,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.forChange(changePaise);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          changePaise > 0
              ? Icons.arrow_drop_up
              : (changePaise < 0 ? Icons.arrow_drop_down : Icons.remove),
          size: fontSize + 6,
          color: color,
        ),
        Text(
          '${Money.formatSigned(changePaise)} (${Money.formatPercent(percent)})',
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// Briefly tints its background green/red whenever [seq] changes.
class FlashOnTick extends StatefulWidget {
  final int seq;
  final int direction;
  final Widget child;

  const FlashOnTick({
    super.key,
    required this.seq,
    required this.direction,
    required this.child,
  });

  @override
  State<FlashOnTick> createState() => _FlashOnTickState();
}

class _FlashOnTickState extends State<FlashOnTick>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
    value: 1,
  );

  @override
  void didUpdateWidget(covariant FlashOnTick old) {
    super.didUpdateWidget(old);
    if (old.seq != widget.seq && widget.direction != 0) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.direction >= 0 ? AppColors.gain : AppColors.loss;
    return AnimatedBuilder(
      animation: _ctrl,
      child: widget.child,
      builder: (context, child) => DecoratedBox(
        decoration: BoxDecoration(
          color: base.withValues(alpha: 0.18 * (1 - _ctrl.value)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: child,
        ),
      ),
    );
  }
}
