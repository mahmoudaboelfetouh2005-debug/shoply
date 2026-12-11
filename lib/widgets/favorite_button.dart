import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/favorites_service.dart';
import '../state/favorites_scope.dart';
import '../theme/app_colors.dart';
import '../utils/app_feedback.dart';
import '../utils/app_strings.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.product, this.compact = false});

  final Product product;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final FavoritesService favorites = FavoritesScope.of(context);
    final bool isFavorite = favorites.contains(product.id);
    final double size = compact ? 34 : 46;

    return Semantics(
      button: true,
      label: isFavorite
          ? AppStrings.removeFromFavorites
          : AppStrings.addToFavorites,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          final bool added = favorites.toggle(product);
          AppFeedback.showSnackBar(
            context,
            added ? AppStrings.addedToFavorites : AppStrings.removedFromFavorites,
            icon: added ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: isFavorite ? AppColors.dangerSoft : AppColors.surface,
            shape: BoxShape.circle,
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Icon(
                isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                key: ValueKey<bool>(isFavorite),
                size: compact ? 18 : 24,
                color: isFavorite ? AppColors.danger : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
