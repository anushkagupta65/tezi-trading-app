import 'package:get/get.dart';

import '../../../data/models/order_record.dart';
import '../../../data/repository/watchlist_repository.dart';
import '../../../data/values/stock_master.dart';
import '../../../services/market_data_service.dart';
import '../../../services/portfolio_service.dart';
import '../../home/controllers/home_controller.dart';

class DashboardController extends GetxController {
  final PortfolioService portfolio = Get.find();
  final MarketDataService market = Get.find();
  final WatchlistRepository watchlists = Get.find();

  /// Top gainer and loser, refreshed at most once per second.
  final RxList<String> movers = <String>[].obs;
  Worker? _worker;

  @override
  void onInit() {
    super.onInit();
    _computeMovers();
    _worker = interval(
      market.tickCount,
      (_) => _computeMovers(),
      time: const Duration(seconds: 1),
    );
  }

  void _computeMovers() {
    final syms = StockMaster.all.map((s) => s.symbol).toList()
      ..sort(
        (a, b) => (market.quoteRx(b)!.value.changePercent).compareTo(
          market.quoteRx(a)!.value.changePercent,
        ),
      );
    movers.assignAll([...syms.take(2), ...syms.reversed.take(2)]);
  }

  List<OrderRecord> get recentOrders => portfolio.orders.take(5).toList();

  void goTo(HomeTab tab) => Get.find<HomeController>().select(tab);

  @override
  void onClose() {
    _worker?.dispose();
    super.onClose();
  }
}
