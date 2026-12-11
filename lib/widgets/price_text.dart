import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.amount,
    this.style,
    this.strikeThrough = false,
  });

  final double amount;
  final TextStyle? style;
  final bool strikeThrough;

  @override
  Widget build(BuildContext context) {
    final TextStyle baseStyle = style ??
        const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        );

    final TextStyle effectiveStyle = strikeThrough
        ? baseStyle.copyWith(
            decoration: TextDecoration.lineThrough,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          )
        : baseStyle;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text('\$${amount.toStringAsFixed(2)}', style: effectiveStyle),
    );
  }
}
