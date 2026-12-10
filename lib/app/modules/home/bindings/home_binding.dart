import 'package:get/get.dart';

import '../../dashboard/controllers/dashboard_controller.dart';
import '../../holdings/controllers/holdings_controller.dart';
import '../../market_overview/controllers/market_overview_controller.dart';
import '../../watchlist/controllers/watchlist_controller.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HomeController());
    Get.lazyPut(() => DashboardController());
    Get.lazyPut(() => WatchlistController());
    Get.lazyPut(() => MarketOverviewController());
    Get.lazyPut(() => HoldingsController());
  }
}
