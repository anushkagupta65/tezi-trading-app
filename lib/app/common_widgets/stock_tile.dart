import 'package:flutter/material.dart';

import '../data/values/stock_master.dart';
import '../theme/app_colors.dart';
import 'live_price.dart';

/// Standard row: name + symbol on the left, live price on the right.
class StockTile extends StatelessWidget {
  final String symbol;
  final VoidCallback? onTap;
  final Widget? leading;

  const StockTile({super.key, required this.symbol, this.onTap, this.leading});

  @override
  Widget build(BuildContext context) {
    final stock = StockMaster.find(symbol);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 8)],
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
                      stock?.name ?? 'Unknown stock',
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
              const SizedBox(width: 12),
              LivePrice(symbol: symbol),
            ],
          ),
        ),
      ),
    );
  }
}
