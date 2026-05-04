import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/models/device_filter_model.dart';

Future<SortBy?> showSortSheet(BuildContext context, SortBy current) {
  return showModalBottomSheet<SortBy>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx);
      Widget tile(SortBy value, String label) {
        final selected = value == current;
        return ListTile(
          title: Text(label),
          trailing: selected
              ? Icon(Icons.check, color: Theme.of(ctx).colorScheme.primary)
              : null,
          onTap: () => Navigator.of(ctx).pop(value),
        );
      }

      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.searchSortLabel,
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),
            const Divider(height: 1),
            tile(SortBy.newest, l10n.searchSortNewest),
            tile(SortBy.priceAsc, l10n.searchSortPriceAsc),
            tile(SortBy.priceDesc, l10n.searchSortPriceDesc),
            tile(SortBy.relevance, l10n.searchSortRelevance),
          ],
        ),
      );
    },
  );
}
