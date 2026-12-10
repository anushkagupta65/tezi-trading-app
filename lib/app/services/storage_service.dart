import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Thin persistence layer over GetStorage. Must be initialised (via
/// [GetStorage.init]) before this service is registered.
class StorageService extends GetxService {
  static const _kWallet = 'wallet_paise';
  static const _kHoldings = 'holdings';
  static const _kOrders = 'orders';
  static const _kWatchlists = 'watchlists';
  static const _kPortfolio = 'portfolio_v2';

  final GetStorage _box = GetStorage();

  /// Wallet, holdings and orders are saved together as one snapshot so a
  /// single write can never leave them out of step with each other.
  Map<String, dynamic>? readPortfolio() {
    final raw = _box.read(_kPortfolio);
    if (raw is Map) return Map<String, dynamic>.from(raw);
    // Fall back to the earlier per-key layout.
    if (!_box.hasData(_kWallet)) return null;
    return {
      'walletPaise': readWallet(),
      'holdings': readHoldings(),
      'orders': readOrders(),
    };
  }

  Future<void> writePortfolio(Map<String, dynamic> snapshot) async {
    await _box.write(_kPortfolio, snapshot);
    for (final k in [_kWallet, _kHoldings, _kOrders]) {
      if (_box.hasData(k)) await _box.remove(k);
    }
  }

  List<Map<String, dynamic>> readList(dynamic raw) {
    if (raw is! List) return [];
    try {
      return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  int? readWallet() => _box.read<int>(_kWallet);

  List<Map<String, dynamic>> readHoldings() => _readList(_kHoldings);

  List<Map<String, dynamic>> readOrders() => _readList(_kOrders);

  /// Returns null when watchlists were never saved (first launch).
  List<Map<String, dynamic>>? readWatchlists() =>
      _box.hasData(_kWatchlists) ? _readList(_kWatchlists) : null;
  Future<void> writeWatchlists(List<Map<String, dynamic>> v) =>
      _box.write(_kWatchlists, v);

  List<Map<String, dynamic>> _readList(String key) => readList(_box.read(key));
}
