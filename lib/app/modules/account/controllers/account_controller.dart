import 'package:get/get.dart';

import '../../../services/portfolio_service.dart';

/// Read-only view over [PortfolioService]; holds no wallet state of its own.
class AccountController extends GetxController {
  final PortfolioService portfolio = Get.find();
}
