import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common_widgets/live_price.dart';
import '../../../core/helpers/money.dart';
import '../../../services/portfolio_service.dart';
import '../../../theme/app_colors.dart';

/// Navy summary card; shared by Holdings and Dashboard.
class PortfolioSummaryCard extends StatelessWidget {
  final bool showWallet;
  const PortfolioSummaryCard({super.key, this.showWallet = false});

  @override
  Widget build(BuildContext context) {
    final portfolio = Get.find<PortfolioService>();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Obx(() {
        final s = portfolio.summary();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Current value',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              Money.format(s.currentValuePaise),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _Metric('Invested', Money.format(s.investedPaise)),
                _Metric(
                  'Total P&L',
                  null,
                  child: _PnlText(s.pnlPaise, s.pnlPercent),
                ),
              ],
            ),
            if (showWallet) ...[
              const SizedBox(height: 12),
              const Divider(color: Colors.white24),
              const SizedBox(height: 12),
              Row(
                children: [
                  _Metric(
                    'Available balance',
                    Money.format(portfolio.walletPaise.value),
                  ),
                  _Metric('Holdings', '${portfolio.holdings.length}'),
                ],
              ),
            ],
          ],
        );
      }),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String? value;
  final Widget? child;
  const _Metric(this.label, this.value, {this.child});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 2),
          child ??
              Text(
                value ?? '',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
        ],
      ),
    );
  }
}

/// P&L on the navy card: white figures with a softly tinted arrow only.
class _PnlText extends StatelessWidget {
  final int pnlPaise;
  final double pnlPercent;
  const _PnlText(this.pnlPaise, this.pnlPercent);

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: ChangeText(
        changePaise: pnlPaise,
        percent: pnlPercent,
        fontSize: 14,
        textColor: Colors.white,
      ),
    );
  }
}
