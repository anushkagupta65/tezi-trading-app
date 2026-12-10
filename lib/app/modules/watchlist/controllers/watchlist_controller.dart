import 'package:get/get.dart';

import '../../../data/models/watchlist.dart';
import '../../../data/repository/watchlist_repository.dart';

class WatchlistController extends GetxController {
  final WatchlistRepository repo = Get.find();

  final RxnString selectedId = RxnString();

  RxList<Watchlist> get watchlists => repo.watchlists;

  Watchlist? get selected {
    final id = selectedId.value;
    return watchlists.firstWhereOrNull((w) => w.id == id) ??
        watchlists.firstOrNull;
  }

  @override
  void onInit() {
    super.onInit();
    selectedId.value = watchlists.firstOrNull?.id;
  }

  void select(String id) => selectedId.value = id;

  /// Returns an error message, or null on success.
  String? validateName(String name, {String? excludeId}) {
    final n = name.trim();
    if (n.isEmpty) return 'Name cannot be empty';
    if (n.length > 30) return 'Keep it under 30 characters';
    final dup = watchlists.any(
      (w) => w.id != excludeId && w.name.toLowerCase() == n.toLowerCase(),
    );
    if (dup) return 'A watchlist with this name already exists';
    return null;
  }

  void create(String name) => selectedId.value = repo.create(name).id;

  void rename(String id, String name) => repo.rename(id, name);

  void delete(String id) {
    repo.delete(id);
    if (selectedId.value == id) selectedId.value = watchlists.firstOrNull?.id;
  }

  void toggleSymbol(String symbol) {
    final w = selected;
    if (w == null) return;
    if (w.symbols.contains(symbol)) {
      repo.removeSymbol(w.id, symbol);
    } else {
      repo.addSymbol(w.id, symbol);
    }
  }

  void removeSymbol(String symbol) {
    final w = selected;
    if (w != null) repo.removeSymbol(w.id, symbol);
  }

  void reorder(int oldIndex, int newIndex) {
    final w = selected;
    if (w != null) repo.reorder(w.id, oldIndex, newIndex);
  }
}
