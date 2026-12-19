import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Compact rounded chip used for ride and booking statuses.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
    this.icon,
  });

  final String label;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;

  factory StatusChip.upcoming() => const StatusChip(
        label: 'Upcoming',
        backgroundColor: AppColors.softSurface,
        textColor: AppColors.primary,
      );

  factory StatusChip.completed() => StatusChip(
        label: 'Completed',
        backgroundColor: AppColors.accent.withValues(alpha: 0.4),
        textColor: AppColors.textPrimary,
      );

  factory StatusChip.full() => StatusChip(
        label: 'Full',
        backgroundColor: AppColors.error.withValues(alpha: 0.14),
        textColor: AppColors.error,
      );

  factory StatusChip.pending() => StatusChip(
        label: 'Pending',
        backgroundColor: AppColors.accent.withValues(alpha: 0.4),
        textColor: AppColors.textPrimary,
      );

  factory StatusChip.accepted() => const StatusChip(
        label: 'Accepted',
        backgroundColor: AppColors.primary,
        textColor: AppColors.onPrimary,
      );

  factory StatusChip.rejected() => StatusChip(
        label: 'Rejected',
        backgroundColor: AppColors.error.withValues(alpha: 0.14),
        textColor: AppColors.error,
      );

  factory StatusChip.cancelled() => StatusChip(
        label: 'Cancelled',
        backgroundColor: AppColors.textHint.withValues(alpha: 0.15),
        textColor: AppColors.textHint,
      );

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.softSurface;
    final fg = textColor ?? AppColors.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
