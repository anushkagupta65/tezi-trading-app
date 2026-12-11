import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../common_widgets/stock_tile.dart';
import '../../../constant/app_config.dart';
import '../../../core/enums/order_side.dart';
import '../../../core/helpers/money.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../holdings/widgets/portfolio_summary_card.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/dashboard_controller.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.lock_outline,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TEZI',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                        fontSize: 18,
                        color: AppColors.navy,
                      ),
                    ),
                    Text(
                      AppConfig.tagline,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Account',
                  onPressed: AppPages.openAccount,
                  icon: const Icon(
                    Icons.account_circle_outlined,
                    color: AppColors.navy,
                    size: 28,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const PortfolioSummaryCard(showWallet: true),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    icon: Icons.bookmark_outline,
                    title: 'Watchlists',
                    subtitle: Obx(
                      () => Text(
                        '${controller.watchlists.watchlists.length} lists',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    onTap: () => controller.goTo(HomeTab.watchlist),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'Holdings',
                    subtitle: Obx(
                      () => Text(
                        '${controller.portfolio.holdings.length} stocks',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    onTap: () => controller.goTo(HomeTab.holdings),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _SectionHeader(
              'Market highlights',
              action: 'View all',
              onAction: () => controller.goTo(HomeTab.market),
            ),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Obx(
                () => Column(
                  children: [
                    for (final (i, s) in controller.movers.indexed) ...[
                      if (i > 0) const Divider(),
                      StockTile(
                        key: ValueKey('mover-$s'),
                        symbol: s,
                        onTap: () => AppPages.openTicket(s),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const _SectionHeader('Recent orders'),
            Obx(() {
              final orders = controller.recentOrders;
              if (orders.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'No orders yet. Tap any stock to trade.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                );
              }
              return Card(
                child: Column(
                  children: [
                    for (final (i, o) in orders.indexed) ...[
                      if (i > 0) const Divider(),
                      ListTile(
                        key: ValueKey(o.orderId),
                        leading: CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.background,
                          child: Text(
                            o.side == OrderSide.buy ? 'B' : 'S',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        title: Text(
                          '${o.side.label} ${o.quantity} ${o.symbol}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          DateFormat('d MMM, h:mm a').format(o.executedAt),
                        ),
                        trailing: Text(
                          Money.format(o.totalPaise),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const _SectionHeader(this.title, {this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const Spacer(),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget subtitle;
  final VoidCallback onTap;
  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon, color: AppColors.navy),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    subtitle,
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
