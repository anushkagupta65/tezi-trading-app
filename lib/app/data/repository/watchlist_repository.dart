import 'package:get/get.dart';

import '../../services/storage_service.dart';
import '../models/watchlist.dart';
import '../values/stock_master.dart';

/// Owns watchlist data and its persistence. Shared by the watchlist
/// feature and the dashboard.
class WatchlistRepository extends GetxService {
  final StorageService _storage;
  WatchlistRepository(this._storage);

  final RxList<Watchlist> watchlists = <Watchlist>[].obs;

  @override
  void onInit() {
    super.onInit();
    final saved = _storage.readWatchlists();
    if (saved == null) {
      watchlists.add(
        Watchlist(
          id: _newId(),
          name: 'My Watchlist',
          symbols: const ['RELIANCE', 'TCS', 'HDFCBANK', 'INFY'],
        ),
      );
      _persist();
    } else {
      for (final json in saved) {
        try {
          final w = Watchlist.fromJson(json);
          // Drop unknown symbols and duplicates defensively.
          final clean = <String>[];
          for (final s in w.symbols) {
            if (StockMaster.find(s) != null && !clean.contains(s)) clean.add(s);
          }
          watchlists.add(w.copyWith(symbols: clean));
        } catch (_) {}
      }
    }
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  Watchlist create(String name) {
    final w = Watchlist(id: _newId(), name: name.trim(), symbols: const []);
    watchlists.add(w);
    _persist();
    return w;
  }

  void rename(String id, String name) =>
      _update(id, (w) => w.copyWith(name: name.trim()));

  void delete(String id) {
    watchlists.removeWhere((w) => w.id == id);
    _persist();
  }

  /// Returns false if the stock already exists in this watchlist.
  bool addSymbol(String id, String symbol) {
    final w = watchlists.firstWhereOrNull((w) => w.id == id);
    if (w == null ||
        w.symbols.contains(symbol) ||
        StockMaster.find(symbol) == null) {
      return false;
    }
    _update(id, (w) => w.copyWith(symbols: [...w.symbols, symbol]));
    return true;
  }

  void removeSymbol(String id, String symbol) => _update(
    id,
    (w) => w.copyWith(symbols: w.symbols.where((s) => s != symbol).toList()),
  );

  void reorder(String id, int oldIndex, int newIndex) => _update(id, (w) {
    final list = [...w.symbols];
    if (oldIndex < 0 || oldIndex >= list.length) return w;
    list.insert(newIndex.clamp(0, list.length - 1), list.removeAt(oldIndex));
    return w.copyWith(symbols: list);
  });

  void _update(String id, Watchlist Function(Watchlist) fn) {
    final i = watchlists.indexWhere((w) => w.id == id);
    if (i < 0) return;
    watchlists[i] = fn(watchlists[i]);
    _persist();
  }

  void _persist() =>
      _storage.writeWatchlists(watchlists.map((w) => w.toJson()).toList());
}
