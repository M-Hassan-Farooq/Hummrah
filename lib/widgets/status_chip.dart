import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Compact rounded chip used for ride and booking statuses.
/// Always pairs an icon with text so status is never conveyed by color alone.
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
        icon: Icons.schedule_rounded,
        backgroundColor: AppColors.softSurface,
        textColor: AppColors.primary,
      );

  factory StatusChip.completed() => StatusChip(
        label: 'Completed',
        icon: Icons.task_alt_rounded,
        backgroundColor: AppColors.accent.withValues(alpha: 0.45),
        textColor: AppColors.textPrimary,
      );

  factory StatusChip.full() => StatusChip(
        label: 'Full',
        icon: Icons.block_rounded,
        backgroundColor: AppColors.error.withValues(alpha: 0.14),
        textColor: AppColors.error,
      );

  factory StatusChip.pending() => StatusChip(
        label: 'Pending',
        icon: Icons.hourglass_top_rounded,
        backgroundColor: AppColors.accent.withValues(alpha: 0.45),
        textColor: AppColors.textPrimary,
      );

  factory StatusChip.accepted() => const StatusChip(
        label: 'Accepted',
        icon: Icons.check_circle_outline_rounded,
        backgroundColor: AppColors.primary,
        textColor: AppColors.onPrimary,
      );

  factory StatusChip.rejected() => StatusChip(
        label: 'Rejected',
        icon: Icons.cancel_outlined,
        backgroundColor: AppColors.error.withValues(alpha: 0.14),
        textColor: AppColors.error,
      );

  factory StatusChip.cancelled() => StatusChip(
        label: 'Cancelled',
        icon: Icons.remove_circle_outline_rounded,
        backgroundColor: AppColors.accent.withValues(alpha: 0.3),
        textColor: AppColors.textPrimary,
      );

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.softSurface;
    final fg = textColor ?? AppColors.primary;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Container(
        key: ValueKey('$label-$bg'),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 10,
          vertical: 4,
        ),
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
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
