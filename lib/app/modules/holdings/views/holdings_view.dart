import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common_widgets/empty_state.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/holdings_controller.dart';
import '../widgets/holding_tile.dart';
import '../widgets/portfolio_summary_card.dart';

class HoldingsView extends GetView<HoldingsController> {
  const HoldingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Holdings'),
        actions: [
          Obx(
            () => PopupMenuButton<HoldingSort>(
              tooltip: 'Sort',
              initialValue: controller.sortBy.value,
              onSelected: controller.setSort,
              icon: const Icon(Icons.sort),
              itemBuilder: (_) => [
                for (final s in HoldingSort.values)
                  PopupMenuItem(value: s, child: Text('Sort by ${s.label}')),
              ],
            ),
          ),
        ],
      ),
      body: Obx(() {
        final symbols = controller.sortedSymbols;
        if (symbols.isEmpty) {
          return EmptyState(
            icon: Icons.pie_chart_outline,
            title: 'No holdings yet',
            message: 'Buy stocks from the market to build your portfolio.',
            action: FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(200, 48)),
              onPressed: () =>
                  Get.find<HomeController>().select(HomeTab.market),
              child: const Text('Explore market'),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            const PortfolioSummaryCard(),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  '${symbols.length} holdings',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const Spacer(),
                Text(
                  'Sorted by ${controller.sortBy.value.label}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final s in symbols)
              Padding(
                key: ValueKey(s),
                padding: const EdgeInsets.only(bottom: 10),
                child: HoldingTile(
                  symbol: s,
                  onTap: () => AppPages.openTicket(s),
                ),
              ),
          ],
        );
      }),
    );
  }
}
