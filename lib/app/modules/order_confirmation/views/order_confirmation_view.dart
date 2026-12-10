import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../common_widgets/empty_state.dart';
import '../../../core/enums/order_side.dart';
import '../../../core/helpers/money.dart';
import '../../../data/models/order_record.dart';
import '../../../routes/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../home/controllers/home_controller.dart';

class OrderConfirmationView extends StatelessWidget {
  const OrderConfirmationView({super.key});

  void _goHoldings() {
    Get.until((r) => r.settings.name == Routes.home);
    Get.find<HomeController>().select(HomeTab.holdings);
  }

  @override
  Widget build(BuildContext context) {
    final order = Get.arguments;
    if (order is! OrderRecord) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.error_outline,
          title: 'No order',
          message: 'Order details are unavailable.',
        ),
      );
    }
    final buy = order.side == OrderSide.buy;
    final color = buy ? AppColors.gain : AppColors.loss;
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.gain.withValues(alpha: 0.12),
                child: const Icon(
                  Icons.check_rounded,
                  size: 48,
                  color: AppColors.gain,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                'Order executed',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                '${buy ? 'Bought' : 'Sold'} ${order.quantity} ${order.symbol} @ ${Money.format(order.pricePaise)}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _Line('Order ID', order.orderId),
                    _Line('Status', order.status, color: AppColors.gain),
                    _Line('Stock', '${order.name} (${order.symbol})'),
                    _Line('Side', order.side.label, color: color),
                    _Line('Quantity', '${order.quantity}'),
                    _Line('Execution price', Money.format(order.pricePaise)),
                    _Line('Order value', Money.format(order.totalPaise)),
                    _Line(
                      'Executed at',
                      DateFormat('d MMM yyyy, h:mm:ss a')
                          .format(order.executedAt),
                    ),
                    const Divider(),
                    _Line(
                      'Wallet balance',
                      Money.format(order.walletAfterPaise),
                      bold: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _goHoldings,
              child: const Text('View holdings'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () => Get.back(),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final bool bold;
  const _Line(this.label, this.value, {this.color, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: color ?? AppColors.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
