import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/values/stock_master.dart';
import '../../../theme/app_colors.dart';
import '../controllers/watchlist_controller.dart';

/// Prompts for a watchlist name, returning it or null if cancelled.
Future<String?> showNameDialog({
  required String title,
  required String? Function(String) validate,
  String initial = '',
}) {
  final text = TextEditingController(text: initial);
  final error = RxnString();
  void submit() {
    final e = validate(text.text);
    if (e != null) {
      error.value = e;
    } else {
      Get.back(result: text.text.trim());
    }
  }

  return Get.dialog<String>(
    AlertDialog(
      title: Text(title),
      content: Obx(
        () => TextField(
          controller: text,
          autofocus: true,
          maxLength: 30,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: 'e.g. Banking picks',
            errorText: error.value,
          ),
          onChanged: (_) => error.value = null,
          onSubmitted: (_) => submit(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: submit,
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

Future<bool> confirmDelete(String name) async {
  final ok = await Get.dialog<bool>(
    AlertDialog(
      title: const Text('Delete watchlist?'),
      content: Text('"$name" and its stocks will be removed.'),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Get.back(result: true),
          style: TextButton.styleFrom(foregroundColor: AppColors.loss),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Stock picker listing all 10 stocks; already-added stocks are ticked.
void showStockPicker(WatchlistController c) {
  Get.bottomSheet(
    SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Obx(
                () => Text(
                  'Add to ${c.selected?.name ?? ''}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ),
            Flexible(
              child: Obx(() {
                final added = c.selected?.symbols ?? const <String>[];
                return ListView(
                  shrinkWrap: true,
                  children: [
                    for (final s in StockMaster.all)
                      CheckboxListTile(
                        key: ValueKey(s.symbol),
                        value: added.contains(s.symbol),
                        onChanged: (_) => c.toggleSymbol(s.symbol),
                        title: Text(
                          s.symbol,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(s.name),
                        activeColor: AppColors.navy,
                      ),
                  ],
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: () => Get.back(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    ),
    isScrollControlled: true,
  );
}
