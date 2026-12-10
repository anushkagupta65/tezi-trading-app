import '../../core/enums/order_side.dart';

class OrderRecord {
  final String orderId;
  final String symbol;
  final String name;
  final OrderSide side;
  final int quantity;
  final int pricePaise;
  final int totalPaise;
  final DateTime executedAt;
  final int walletAfterPaise;
  final String status;

  const OrderRecord({
    required this.orderId,
    required this.symbol,
    required this.name,
    required this.side,
    required this.quantity,
    required this.pricePaise,
    required this.totalPaise,
    required this.executedAt,
    required this.walletAfterPaise,
    this.status = 'EXECUTED',
  });

  Map<String, dynamic> toJson() => {
    'orderId': orderId,
    'symbol': symbol,
    'name': name,
    'side': side.name,
    'quantity': quantity,
    'pricePaise': pricePaise,
    'totalPaise': totalPaise,
    'executedAt': executedAt.toIso8601String(),
    'walletAfterPaise': walletAfterPaise,
    'status': status,
  };

  factory OrderRecord.fromJson(Map<String, dynamic> json) => OrderRecord(
    orderId: json['orderId'] as String,
    symbol: json['symbol'] as String,
    name: json['name'] as String,
    side: OrderSide.values.byName(json['side'] as String),
    quantity: json['quantity'] as int,
    pricePaise: json['pricePaise'] as int,
    totalPaise: json['totalPaise'] as int,
    executedAt: DateTime.parse(json['executedAt'] as String),
    walletAfterPaise: json['walletAfterPaise'] as int,
    status: json['status'] as String? ?? 'EXECUTED',
  );
}
