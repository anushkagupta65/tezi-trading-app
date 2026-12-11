import 'package:get/get.dart';

import '../modules/account/bindings/account_binding.dart';
import '../modules/account/views/account_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/order_confirmation/views/order_confirmation_view.dart';
import '../modules/order_ticket/bindings/order_ticket_binding.dart';
import '../modules/order_ticket/views/order_ticket_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = Routes.home;

  static final routes = [
    GetPage(
      name: Routes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Routes.orderTicket,
      page: () => const OrderTicketView(),
      binding: OrderTicketBinding(),
    ),
    GetPage(
      name: Routes.orderConfirmation,
      page: () => const OrderConfirmationView(),
    ),
    GetPage(
      name: Routes.account,
      page: () => const AccountView(),
      binding: AccountBinding(),
    ),
  ];

  static void openAccount() => Get.toNamed(Routes.account);

  /// Opens the Buy/Sell ticket for [symbol].
  static void openTicket(String symbol) =>
      Get.toNamed(Routes.orderTicket, arguments: symbol);
}
