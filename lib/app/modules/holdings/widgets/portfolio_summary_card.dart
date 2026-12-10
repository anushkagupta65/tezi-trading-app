import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
        final pnlColor = s.pnlPaise > 0
            ? const Color(0xFF4ADE80)
            : (s.pnlPaise < 0 ? const Color(0xFFFF8A80) : Colors.white70);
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
                  '${Money.formatSigned(s.pnlPaise)} (${Money.formatPercent(s.pnlPercent)})',
                  color: pnlColor,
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
                    'Wallet balance',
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
  final String value;
  final Color color;
  const _Metric(this.label, this.value, {this.color = Colors.white});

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
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 14,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
