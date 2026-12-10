import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../services/market_data_service.dart';
import '../../../services/portfolio_service.dart';

enum HoldingSort {
  pnl('P&L'),
  symbol('Symbol'),
  value('Current value');

  final String label;
  const HoldingSort(this.label);
}

class HoldingsController extends GetxController {
  final PortfolioService portfolio = Get.find();
  final MarketDataService market = Get.find();

  final Rx<HoldingSort> sortBy = HoldingSort.pnl.obs;

  /// Ordered symbols; reassigned only when the order actually changes so
  /// the list does not rebuild on every tick.
  final RxList<String> sortedSymbols = <String>[].obs;

  final List<Worker> _workers = [];

  @override
  void onInit() {
    super.onInit();
    _resort();
    _workers
      ..add(ever(market.tickCount, (_) => _resort()))
      ..add(ever(portfolio.holdings, (_) => _resort()))
      ..add(ever(sortBy, (_) => _resort()));
  }

  void setSort(HoldingSort s) => sortBy.value = s;

  void _resort() {
    final list = portfolio.holdings.values.toList();
    int ltp(String s) => market.ltp(s) ?? 0;
    switch (sortBy.value) {
      case HoldingSort.pnl:
        // Symbol tiebreak keeps equal values in a fixed order (Dart's sort
        // is not stable), so rows do not swap back and forth on each tick.
        list.sort((a, b) {
          final c = b
              .pnlPaise(ltp(b.symbol))
              .compareTo(a.pnlPaise(ltp(a.symbol)));
          return c != 0 ? c : a.symbol.compareTo(b.symbol);
        });
      case HoldingSort.value:
        list.sort((a, b) {
          final c = b
              .currentValuePaise(ltp(b.symbol))
              .compareTo(a.currentValuePaise(ltp(a.symbol)));
          return c != 0 ? c : a.symbol.compareTo(b.symbol);
        });
      case HoldingSort.symbol:
        list.sort((a, b) => a.symbol.compareTo(b.symbol));
    }
    final next = list.map((h) => h.symbol).toList();
    if (!listEquals(next, sortedSymbols)) sortedSymbols.assignAll(next);
  }

  @override
  void onClose() {
    for (final w in _workers) {
      w.dispose();
    }
    super.onClose();
  }
}
