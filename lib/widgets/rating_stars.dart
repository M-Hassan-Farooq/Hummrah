import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Displays a row of filled/empty stars or lets the user tap to pick 1–5.
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 18,
    this.onChanged,
  });

  final double rating;
  final double size;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final isInteractive = onChanged != null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starNumber = index + 1;
        IconData icon;
        if (rating >= starNumber) {
          icon = Icons.star_rounded;
        } else if (!isInteractive && rating >= starNumber - 0.5) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_border_rounded;
        }

        final color = rating >= starNumber - 0.5
            ? AppColors.primary
            : AppColors.accent;

        if (!isInteractive) {
          return Icon(icon, size: size, color: color);
        }

        return InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: () => onChanged!(starNumber),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Icon(
              starNumber <= rating
                  ? Icons.star_rounded
                  : Icons.star_border_rounded,
              size: size,
              color: starNumber <= rating
                  ? AppColors.primary
                  : AppColors.accent,
            ),
          ),
        );
      }),
    );
  }
}
