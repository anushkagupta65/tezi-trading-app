import 'package:get/get.dart';

import 'data/repository/watchlist_repository.dart';
import 'services/market_data_service.dart';
import 'services/portfolio_service.dart';
import 'services/storage_service.dart';

/// Registers application-wide services once, in dependency order.
/// GetStorage must already be initialised.
class AppBinding extends Bindings {
  @override
  void dependencies() {
    final storage = Get.put(StorageService(), permanent: true);
    final market = Get.put(MarketDataService(), permanent: true);
    Get.put(PortfolioService(storage, market), permanent: true);
    Get.put(WatchlistRepository(storage), permanent: true);
    market.start();
  }
}
