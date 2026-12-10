import 'package:get/get.dart';

import '../../../services/market_data_service.dart';

class MarketOverviewController extends GetxController {
  final MarketDataService market = Get.find();

  RxBool get stressMode => market.stressMode;

  void toggleStress(bool v) => market.setStressMode(v);
}
