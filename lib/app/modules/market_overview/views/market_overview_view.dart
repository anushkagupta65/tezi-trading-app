import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common_widgets/stock_tile.dart';
import '../../../data/values/stock_master.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../controllers/market_overview_controller.dart';

class MarketOverviewView extends GetView<MarketOverviewController> {
  const MarketOverviewView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Market'),
        actions: [
          const Text(
            'Stress',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          Obx(
            () => Switch(
              value: controller.stressMode.value,
              onChanged: controller.toggleStress,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Obx(
            () => Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  const Icon(Icons.circle, size: 8, color: AppColors.gain),
                  const SizedBox(width: 6),
                  Text(
                    controller.stressMode.value
                        ? 'Live · stress mode (50 ticks/s)'
                        : 'Live · 10 ticks/s',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: StockMaster.all.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (_, i) {
                final symbol = StockMaster.all[i].symbol;
                return Material(
                  key: ValueKey(symbol),
                  color: AppColors.surface,
                  child: StockTile(
                    symbol: symbol,
                    onTap: () => AppPages.openTicket(symbol),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
