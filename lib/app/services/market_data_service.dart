import 'dart:async';
import 'dart:math';

import 'package:get/get.dart';

import '../constant/app_config.dart';
import '../data/models/quote.dart';
import '../data/values/stock_master.dart';

/// Single source of truth for live prices. Each stock has its own
/// observable so UI cells can subscribe to exactly one quote.
class MarketDataService extends GetxService {
  final Map<String, Rx<Quote>> _quotes = {};
  final Random _rng = Random();
  Timer? _timer;

  /// Increments once per tick batch; useful for aggregate views.
  final RxInt tickCount = 0.obs;
  final RxBool stressMode = false.obs;

  @override
  void onInit() {
    super.onInit();
    for (final s in StockMaster.all) {
      _quotes[s.symbol] = Quote(
        symbol: s.symbol,
        ltpPaise: s.basePricePaise,
        previousLtpPaise: s.basePricePaise,
        openPaise: s.basePricePaise,
      ).obs;
    }
  }

  bool hasSymbol(String symbol) => _quotes.containsKey(symbol);

  /// Reactive quote for a symbol, or null if the symbol is unknown.
  Rx<Quote>? quoteRx(String symbol) => _quotes[symbol];

  /// Latest LTP in paise, or null for an unknown symbol.
  int? ltp(String symbol) => _quotes[symbol]?.value.ltpPaise;

  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(
      stressMode.value
          ? AppConfig.stressTickInterval
          : AppConfig.normalTickInterval,
      (_) => _tick(),
    );
  }

  void setStressMode(bool enabled) {
    if (stressMode.value == enabled) return;
    stressMode.value = enabled;
    start();
  }

  void _tick() {
    for (final rx in _quotes.values) {
      final q = rx.value;
      final move = (_rng.nextDouble() * 2 - 1) * AppConfig.maxTickMove;
      var steps = (q.ltpPaise * move / AppConfig.tickSizePaise).round();
      var next = q.ltpPaise + steps * AppConfig.tickSizePaise;
      if (next < AppConfig.minPricePaise) next = AppConfig.minPricePaise;
      rx.value = q.next(next);
    }
    tickCount.value++;
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
