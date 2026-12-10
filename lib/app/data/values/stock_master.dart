import '../models/stock.dart';

/// Single source of stock master data used across the entire app.
class StockMaster {
  StockMaster._();

  static const List<Stock> all = [
    Stock(
      symbol: 'RELIANCE',
      name: 'Reliance Industries',
      basePricePaise: 289550,
    ),
    Stock(
      symbol: 'TCS',
      name: 'Tata Consultancy Services',
      basePricePaise: 412075,
    ),
    Stock(symbol: 'INFY', name: 'Infosys', basePricePaise: 187640),
    Stock(symbol: 'HDFCBANK', name: 'HDFC Bank', basePricePaise: 168925),
    Stock(symbol: 'ICICIBANK', name: 'ICICI Bank', basePricePaise: 124310),
    Stock(symbol: 'SBIN', name: 'State Bank of India', basePricePaise: 81245),
    Stock(symbol: 'ITC', name: 'ITC Limited', basePricePaise: 46780),
    Stock(symbol: 'LT', name: 'Larsen & Toubro', basePricePaise: 361220),
    Stock(symbol: 'BHARTIARTL', name: 'Bharti Airtel', basePricePaise: 158465),
    Stock(symbol: 'AXISBANK', name: 'Axis Bank', basePricePaise: 116890),
  ];

  static final Map<String, Stock> bySymbol = {for (final s in all) s.symbol: s};

  static Stock? find(String? symbol) =>
      symbol == null ? null : bySymbol[symbol];
}
