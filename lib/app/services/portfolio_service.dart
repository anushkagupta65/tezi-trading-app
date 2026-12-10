import 'package:get/get.dart';

import '../constant/app_config.dart';
import '../core/enums/order_side.dart';
import '../core/helpers/money.dart';
import '../data/models/holding.dart';
import '../data/models/order_record.dart';
import '../data/values/stock_master.dart';
import 'market_data_service.dart';
import 'storage_service.dart';

class OrderResult {
  final OrderRecord? order;
  final String? error;
  const OrderResult.success(this.order) : error = null;
  const OrderResult.failure(this.error) : order = null;
  bool get isSuccess => order != null;
}

class PortfolioSummary {
  final int investedPaise;
  final int currentValuePaise;
  const PortfolioSummary(this.investedPaise, this.currentValuePaise);
  int get pnlPaise => currentValuePaise - investedPaise;
  double get pnlPercent => Money.percent(pnlPaise, investedPaise);
}

/// The only component allowed to mutate wallet, holdings and orders.
class PortfolioService extends GetxService {
  final StorageService _storage;
  final MarketDataService _market;
  PortfolioService(this._storage, this._market);

  final RxInt walletPaise = AppConfig.initialWalletPaise.obs;
  final RxMap<String, Holding> holdings = <String, Holding>{}.obs;
  final RxList<OrderRecord> orders = <OrderRecord>[].obs;

  int _orderSeq = 0;

  @override
  void onInit() {
    super.onInit();
    final snap = _storage.readPortfolio();
    final wallet = snap?['walletPaise'];
    walletPaise.value = wallet is int && wallet >= 0
        ? wallet
        : AppConfig.initialWalletPaise;
    for (final json in _storage.readList(snap?['holdings'])) {
      try {
        final h = Holding.fromJson(json);
        if (h.quantity > 0 &&
            h.investedPaise > 0 &&
            StockMaster.find(h.symbol) != null) {
          holdings[h.symbol] = h;
        }
      } catch (_) {}
    }
    for (final json in _storage.readList(snap?['orders'])) {
      try {
        orders.add(OrderRecord.fromJson(json));
      } catch (_) {}
    }
  }

  /// Aggregate of all holdings at live prices. Reading this inside an Obx
  /// subscribes to the holdings map and each held stock's quote.
  PortfolioSummary summary() {
    var invested = 0;
    var current = 0;
    for (final h in holdings.values) {
      final ltp = _market.quoteRx(h.symbol)?.value.ltpPaise;
      invested += h.investedPaise;
      current += h.currentValuePaise(ltp ?? 0);
    }
    return PortfolioSummary(invested, current);
  }

  int heldQuantity(String symbol) => holdings[symbol]?.quantity ?? 0;

  /// Validates and executes atomically at the latest LTP.
  OrderResult execute({
    required String symbol,
    required OrderSide side,
    required int quantity,
  }) {
    final stock = StockMaster.find(symbol);
    final price = _market.ltp(symbol);
    if (stock == null || price == null) {
      return const OrderResult.failure('Unknown stock symbol.');
    }
    if (quantity <= 0) {
      return const OrderResult.failure('Quantity must be at least 1.');
    }
    final existing = holdings[symbol];

    // Bound the quantity before multiplying so price * quantity can never
    // overflow and slip past the balance check.
    if (side == OrderSide.buy && quantity > walletPaise.value ~/ price) {
      return const OrderResult.failure('Insufficient wallet balance.');
    }
    if (side == OrderSide.sell && quantity > (existing?.quantity ?? 0)) {
      return existing == null
          ? OrderResult.failure('You do not hold any $symbol shares.')
          : OrderResult.failure(
              'You can sell at most ${existing.quantity} shares.',
            );
    }
    final total = price * quantity;

    if (side == OrderSide.buy) {
      if (total > walletPaise.value) {
        return const OrderResult.failure('Insufficient wallet balance.');
      }
      walletPaise.value -= total;
      holdings[symbol] = Holding(
        symbol: symbol,
        quantity: (existing?.quantity ?? 0) + quantity,
        investedPaise: (existing?.investedPaise ?? 0) + total,
      );
    } else {
      if (existing == null || existing.quantity == 0) {
        return OrderResult.failure('You do not hold any $symbol shares.');
      }
      if (quantity > existing.quantity) {
        return OrderResult.failure(
          'You can sell at most ${existing.quantity} shares.',
        );
      }
      walletPaise.value += total;
      final remaining = existing.quantity - quantity;
      if (remaining == 0) {
        holdings.remove(symbol);
      } else {
        // Cost basis reduces at the average price; the average is unchanged.
        holdings[symbol] = Holding(
          symbol: symbol,
          quantity: remaining,
          investedPaise: Money.roundDiv(
            existing.investedPaise * remaining,
            existing.quantity,
          ),
        );
      }
    }

    final now = DateTime.now();
    final order = OrderRecord(
      orderId:
          'TZ${now.millisecondsSinceEpoch}${(_orderSeq++ % 100).toString().padLeft(2, '0')}',
      symbol: symbol,
      name: stock.name,
      side: side,
      quantity: quantity,
      pricePaise: price,
      totalPaise: total,
      executedAt: now,
      walletAfterPaise: walletPaise.value,
    );
    orders.insert(0, order);
    _persist();
    return OrderResult.success(order);
  }

  void _persist() {
    _storage.writePortfolio({
      'walletPaise': walletPaise.value,
      'holdings': holdings.values.map((h) => h.toJson()).toList(),
      'orders': orders.map((o) => o.toJson()).toList(),
    });
  }
}
