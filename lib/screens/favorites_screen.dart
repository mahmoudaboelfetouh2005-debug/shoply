import 'package:flutter/material.dart';

import '../services/favorites_service.dart';
import '../state/favorites_scope.dart';
import '../theme/app_colors.dart';
import '../utils/app_feedback.dart';
import '../utils/app_strings.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/product_list_tile.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  Future<void> _confirmClear(
    BuildContext context,
    FavoritesService favorites,
  ) async {
    final bool? shouldClear = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(AppStrings.favoritesClearTitle),
          content: const Text(AppStrings.favoritesClearMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(AppStrings.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(AppStrings.clear),
            ),
          ],
        );
      },
    );

    if (shouldClear == true) {
      favorites.clear();
      if (context.mounted) {
        AppFeedback.showSnackBar(
          context,
          AppStrings.favoritesCleared,
          icon: Icons.delete_sweep_rounded,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final FavoritesService favorites = FavoritesScope.of(context);

    if (favorites.isEmpty) {
      return const EmptyStateView(
        icon: Icons.favorite_border_rounded,
        title: AppStrings.favoritesEmptyTitle,
        message: AppStrings.favoritesEmptyMessage,
      );
    }

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${AppStrings.favoritesCountLabel}: ${favorites.count}',
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton.icon(
                onPressed: () => _confirmClear(context, favorites),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text(AppStrings.clear),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.danger,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
            itemCount: favorites.items.length,
            itemBuilder: (BuildContext context, int index) {
              return ProductListTile(product: favorites.items[index]);
            },
          ),
        ),
      ],
    );
  }
}
