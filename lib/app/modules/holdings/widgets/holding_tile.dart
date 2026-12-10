import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common_widgets/live_price.dart';
import '../../../core/helpers/money.dart';
import '../../../data/values/stock_master.dart';
import '../../../services/portfolio_service.dart';
import '../../../theme/app_colors.dart';

class HoldingTile extends StatelessWidget {
  final String symbol;
  final VoidCallback onTap;
  const HoldingTile({super.key, required this.symbol, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final portfolio = Get.find<PortfolioService>();
    final name = StockMaster.find(symbol)?.name ?? symbol;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: QuoteBuilder(
            symbol: symbol,
            builder: (context, q) {
              final h = portfolio.holdings[symbol];
              if (h == null) return const SizedBox.shrink();
              final ltp = q.ltpPaise;
              final pnl = h.pnlPaise(ltp);
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              symbol,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppColors.navy,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            Money.formatSigned(pnl),
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 4),
                          ChangeText(
                            changePaise: pnl,
                            percent: h.pnlPercent(ltp),
                            showAmount: false,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _Cell('Qty', '${h.quantity}'),
                      _Cell('Avg price', Money.format(h.avgPricePaise)),
                      _Cell('LTP', Money.format(ltp)),
                      _Cell(
                        'Current',
                        Money.format(h.currentValuePaise(ltp)),
                        end: true,
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  final String label;
  final String value;
  final bool end;
  const _Cell(this.label, this.value, {this.end = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: end
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppColors.navy,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
