import 'package:get/get.dart';

enum HomeTab { dashboard, watchlist, market, holdings }

class HomeController extends GetxController {
  final Rx<HomeTab> tab = HomeTab.dashboard.obs;

  void select(HomeTab t) => tab.value = t;
}
