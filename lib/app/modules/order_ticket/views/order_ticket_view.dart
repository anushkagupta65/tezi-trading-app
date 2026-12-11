import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../common_widgets/empty_state.dart';
import '../../../common_widgets/live_price.dart';
import '../../../core/enums/order_side.dart';
import '../../../core/helpers/money.dart';
import '../../../theme/app_colors.dart';
import '../controllers/order_ticket_controller.dart';

class OrderTicketView extends GetView<OrderTicketController> {
  const OrderTicketView({super.key});

  @override
  Widget build(BuildContext context) {
    final stock = controller.stock;
    if (stock == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.error_outline,
          title: 'Stock not found',
          message: 'The selected stock is not available for trading.',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Place order')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stock.symbol,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                            ),
                          ),
                          Text(
                            stock.name,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    LivePrice(symbol: stock.symbol),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => SegmentedButton<OrderSide>(
                segments: const [
                  ButtonSegment(value: OrderSide.buy, label: Text('BUY')),
                  ButtonSegment(value: OrderSide.sell, label: Text('SELL')),
                ],
                selected: {controller.side.value},
                showSelectedIcon: false,
                onSelectionChanged: (s) => controller.setSide(s.first),
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (st) => st.contains(WidgetState.selected)
                        ? (controller.side.value == OrderSide.buy
                              ? AppColors.gain
                              : AppColors.loss)
                        : null,
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (st) => st.contains(WidgetState.selected)
                        ? Colors.white
                        : AppColors.navy,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => TextField(
                controller: controller.qtyInput,
                onChanged: controller.onQtyChanged,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,-]')),
                  LengthLimitingTextInputFormatter(7),
                ],
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  helperText: controller.side.value == OrderSide.sell
                      ? 'Held: ${controller.heldQuantity} shares'
                      : null,
                  errorText: controller.touched.value
                      ? controller.validationError
                      : null,
                ),
                onSubmitted: (_) => controller.submit(),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Obx(
                  () => Column(
                    children: [
                      _Row(
                        'Available balance',
                        Money.format(controller.portfolio.walletPaise.value),
                        bold: true,
                      ),
                      const SizedBox(height: 10),
                      _Row(
                        'Market price (LTP)',
                        Money.format(controller.ltpPaise),
                      ),
                      const SizedBox(height: 10),
                      const Divider(),
                      const SizedBox(height: 10),
                      _Row(
                        'Estimated order value',
                        Money.format(controller.projectedValuePaise),
                        bold: true,
                      ),
                      if (controller.shortfallPaise > 0) ...[
                        const SizedBox(height: 10),
                        _Row(
                          'Shortfall',
                          Money.format(controller.shortfallPaise),
                          color: AppColors.loss,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Obx(
              () => controller.submitError.value == null
                  ? const SizedBox(height: 24)
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        controller.submitError.value!,
                        style: const TextStyle(color: AppColors.loss),
                      ),
                    ),
            ),
            Obx(() {
              final buy = controller.side.value == OrderSide.buy;
              final busy = controller.isSubmitting.value;
              return FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: buy ? AppColors.gain : AppColors.loss,
                ),
                onPressed: busy ? null : controller.submit,
                child: busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text('${buy ? 'Buy' : 'Sell'} ${stock.symbol}'),
              );
            }),
            const SizedBox(height: 8),
            const Text(
              'Orders execute instantly at the live market price at submission.',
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
  final String value;
  final bool bold;
  final Color color;
  const _Row(
    this.label,
    this.value, {
    this.bold = false,
    this.color = AppColors.navy,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            fontSize: bold ? 17 : 14,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
