import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/enums/order_side.dart';
import '../../../core/helpers/money.dart';
import '../../../data/models/stock.dart';
import '../../../data/values/stock_master.dart';
import '../../../routes/app_routes.dart';
import '../../../services/market_data_service.dart';
import '../../../services/portfolio_service.dart';

class OrderTicketController extends GetxController {
  final MarketDataService market = Get.find();
  final PortfolioService portfolio = Get.find();

  late final Stock? stock;
  final TextEditingController qtyInput = TextEditingController();

  final Rx<OrderSide> side = OrderSide.buy.obs;
  final RxString qtyText = ''.obs;
  final RxBool touched = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString submitError = RxnString();

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    stock = StockMaster.find(arg is String ? arg : null);
  }

  void setSide(OrderSide s) {
    side.value = s;
    submitError.value = null;
  }

  void onQtyChanged(String v) {
    qtyText.value = v;
    touched.value = true;
    submitError.value = null;
  }

  int get ltpPaise => market.quoteRx(stock!.symbol)!.value.ltpPaise;

  /// Parsed quantity, or null if not a positive whole number.
  int? get quantity {
    final t = qtyText.value.trim();
    if (!RegExp(r'^\d+$').hasMatch(t)) return null;
    final q = int.tryParse(t);
    return (q == null || q <= 0) ? null : q;
  }

  int get projectedValuePaise => (quantity ?? 0) * ltpPaise;

  /// Amount a valid Buy exceeds the wallet by, or 0.
  int get shortfallPaise {
    if (side.value != OrderSide.buy || quantity == null) return 0;
    final gap = projectedValuePaise - portfolio.walletPaise.value;
    return gap > 0 ? gap : 0;
  }

  int get heldQuantity => portfolio.heldQuantity(stock!.symbol);

  /// Live validation; reads reactive state so it updates inside Obx.
  String? get validationError {
    final t = qtyText.value.trim();
    if (t.isEmpty) return 'Enter a quantity';
    if (t.startsWith('-')) return 'Quantity cannot be negative';
    if (t.contains('.') || t.contains(',')) {
      return 'Quantity must be a whole number';
    }
    final q = quantity;
    if (q == null) {
      return RegExp(r'^0+$').hasMatch(t)
          ? 'Quantity must be at least 1'
          : 'Enter a valid whole number';
    }
    if (side.value == OrderSide.buy) {
      if (projectedValuePaise > portfolio.walletPaise.value) {
        return 'Insufficient balance: need ${Money.format(projectedValuePaise)}, short by ${Money.format(shortfallPaise)}';
      }
    } else {
      final held = heldQuantity;
      if (held == 0) return 'You do not hold ${stock!.symbol}';
      if (q > held) return 'You hold only $held shares';
    }
    return null;
  }

  Future<void> submit() async {
    if (isSubmitting.value || stock == null) return;
    touched.value = true;
    if (validationError != null) return;
    isSubmitting.value = true;
    try {
      // Executes at the LTP at this exact moment, not when the ticket opened.
      final result = portfolio.execute(
        symbol: stock!.symbol,
        side: side.value,
        quantity: quantity!,
      );
      if (result.isSuccess) {
        await Get.offNamed(Routes.orderConfirmation, arguments: result.order);
      } else {
        submitError.value = result.error;
      }
    } finally {
      if (!isClosed) isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    qtyInput.dispose();
    super.onClose();
  }
}
