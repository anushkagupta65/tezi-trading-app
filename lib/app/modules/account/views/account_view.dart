import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common_widgets/live_price.dart';
import '../../../core/helpers/money.dart';
import '../../../theme/app_colors.dart';
import '../controllers/account_controller.dart';

class AccountView extends GetView<AccountController> {
  const AccountView({super.key});

  @override
  Widget build(BuildContext context) {
    final portfolio = controller.portfolio;
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.navy,
                  child: Icon(Icons.person_outline, color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Tezi Investor',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Demo Account',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Available balance',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Obx(
                    () => Text(
                      Money.format(portfolio.walletPaise.value),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Virtual funds for simulated trading',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Obx(() {
                  final s = portfolio.summary();
                  return Column(
                    children: [
                      _Row('Invested amount', Money.format(s.investedPaise)),
                      _Row(
                        'Current portfolio value',
                        Money.format(s.currentValuePaise),
                      ),
                      _Row(
                        'Total P&L',
                        null,
                        child: ChangeText(
                          changePaise: s.pnlPaise,
                          percent: s.pnlPercent,
                          fontSize: 14,
                          textColor: AppColors.navy,
                        ),
                      ),
                      const Divider(),
                      _Row('Holdings', '${portfolio.holdings.length}'),
                      _Row('Total orders', '${portfolio.orders.length}'),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Prices are simulated. This is not live NSE/BSE market data.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String? value;
  final Widget? child;
  const _Row(this.label, this.value, {this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(width: 12),
          const Spacer(),
          child ??
              Text(
                value ?? '',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColors.navy,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
        ],
      ),
    );
  }
}
