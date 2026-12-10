import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Thin persistence layer over GetStorage. Must be initialised (via
/// [GetStorage.init]) before this service is registered.
class StorageService extends GetxService {
  static const _kWallet = 'wallet_paise';
  static const _kHoldings = 'holdings';
  static const _kOrders = 'orders';
  static const _kWatchlists = 'watchlists';

  final GetStorage _box = GetStorage();

  int? readWallet() => _box.read<int>(_kWallet);
  Future<void> writeWallet(int paise) => _box.write(_kWallet, paise);

  List<Map<String, dynamic>> readHoldings() => _readList(_kHoldings);
  Future<void> writeHoldings(List<Map<String, dynamic>> v) =>
      _box.write(_kHoldings, v);

  List<Map<String, dynamic>> readOrders() => _readList(_kOrders);
  Future<void> writeOrders(List<Map<String, dynamic>> v) =>
      _box.write(_kOrders, v);

  /// Returns null when watchlists were never saved (first launch).
  List<Map<String, dynamic>>? readWatchlists() =>
      _box.hasData(_kWatchlists) ? _readList(_kWatchlists) : null;
  Future<void> writeWatchlists(List<Map<String, dynamic>> v) =>
      _box.write(_kWatchlists, v);

  List<Map<String, dynamic>> _readList(String key) {
    try {
      final raw = _box.read<List>(key);
      if (raw == null) return [];
      return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }
}
