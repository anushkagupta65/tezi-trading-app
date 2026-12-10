import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common_widgets/empty_state.dart';
import '../../../common_widgets/stock_tile.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../controllers/watchlist_controller.dart';
import '../widgets/watchlist_dialogs.dart';

class WatchlistView extends GetView<WatchlistController> {
  const WatchlistView({super.key});

  Future<void> _create() async {
    final name = await showNameDialog(
      title: 'New watchlist',
      validate: controller.validateName,
    );
    if (name != null) controller.create(name);
  }

  Future<void> _onMenu(String action) async {
    final w = controller.selected;
    if (w == null) return;
    if (action == 'rename') {
      final name = await showNameDialog(
        title: 'Rename watchlist',
        initial: w.name,
        validate: (n) => controller.validateName(n, excludeId: w.id),
      );
      if (name != null) controller.rename(w.id, name);
    } else if (action == 'delete' && await confirmDelete(w.name)) {
      controller.delete(w.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Watchlists'),
        actions: [
          IconButton(
            tooltip: 'New watchlist',
            onPressed: _create,
            icon: const Icon(Icons.playlist_add),
          ),
          Obx(
            () => controller.selected == null
                ? const SizedBox.shrink()
                : PopupMenuButton<String>(
                    onSelected: _onMenu,
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'rename', child: Text('Rename')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: Obx(
        () => controller.selected == null
            ? const SizedBox.shrink()
            : FloatingActionButton.extended(
                backgroundColor: AppColors.navy,
                foregroundColor: Colors.white,
                onPressed: () => showStockPicker(controller),
                icon: const Icon(Icons.add),
                label: const Text('Add stocks'),
              ),
      ),
      body: Obx(() {
        final lists = controller.watchlists;
        final current = controller.selected;
        if (current == null) {
          return EmptyState(
            icon: Icons.bookmark_add_outlined,
            title: 'No watchlists yet',
            message: 'Create a watchlist to track the stocks you care about.',
            action: FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(200, 48)),
              onPressed: _create,
              icon: const Icon(Icons.add),
              label: const Text('Create watchlist'),
            ),
          );
        }
        return Column(
          children: [
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: lists.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final w = lists[i];
                  final isSel = w.id == current.id;
                  return ChoiceChip(
                    key: ValueKey(w.id),
                    label: Text('${w.name} (${w.symbols.length})'),
                    selected: isSel,
                    onSelected: (_) => controller.select(w.id),
                    selectedColor: AppColors.navy,
                    labelStyle: TextStyle(
                      color: isSel ? Colors.white : AppColors.navy,
                    ),
                    showCheckmark: false,
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: current.symbols.isEmpty
                  ? EmptyState(
                      icon: Icons.playlist_add,
                      title: 'This watchlist is empty',
                      message: 'Add stocks to see their live prices here.',
                      action: OutlinedButton.icon(
                        onPressed: () => showStockPicker(controller),
                        icon: const Icon(Icons.add),
                        label: const Text('Add stocks'),
                      ),
                    )
                  : _buildList(current.id, current.symbols),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildList(String watchlistId, List<String> symbols) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: symbols.length,
      onReorderItem: controller.reorder,
      buildDefaultDragHandles: false,
      itemBuilder: (context, i) {
        final symbol = symbols[i];
        return Dismissible(
          // Stable identity: watchlist + symbol, never the index.
          key: ValueKey('$watchlistId-$symbol'),
          direction: DismissDirection.endToStart,
          background: Container(
            color: AppColors.loss,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          onDismissed: (_) {
            controller.removeSymbol(symbol);
            Get.showSnackbar(
              GetSnackBar(
                message: '$symbol removed',
                duration: const Duration(seconds: 2),
              ),
            );
          },
          child: Material(
            color: AppColors.surface,
            child: Column(
              children: [
                StockTile(
                  symbol: symbol,
                  onTap: () => AppPages.openTicket(symbol),
                  leading: ReorderableDragStartListener(
                    index: i,
                    child: const Icon(
                      Icons.drag_indicator,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const Divider(),
              ],
            ),
          ),
        );
      },
    );
  }
}
