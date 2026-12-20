import 'package:flutter/material.dart';
import '../utils/formatters.dart';
import '../models/ride.dart';
import '../theme/app_theme.dart';
import 'status_chip.dart';

/// Reusable card displaying a ride summary.
class RideCard extends StatelessWidget {
  const RideCard({
    super.key,
    required this.ride,
    required this.onTap,
    this.showDriver = true,
    this.showStatusChip = false,
    this.pendingCount = 0,
    this.trailingBadge,
  });

  final Ride ride;
  final VoidCallback onTap;
  final bool showDriver;
  final bool showStatusChip;
  final int pendingCount;
  final Widget? trailingBadge;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: AppColors.softSurface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        side: const BorderSide(color: AppColors.accent),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Route + price row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.radio_button_checked_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                ride.from,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 16,
                              color: AppColors.secondary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                ride.to,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          Formatters.formatPrice(ride.pricePerSeat),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          'per seat',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.textMutedAccessible,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(color: AppColors.accent, height: 1),
              const SizedBox(height: 12),

              // Date/time + seats/status row
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        Formatters.formatDateTime(ride.dateTime),
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  if (ride.isFull)
                    StatusChip.full()
                  else
                    StatusChip(
                      label:
                          '${ride.seatsLeft} seat${ride.seatsLeft == 1 ? '' : 's'} left',
                      icon: Icons.event_seat_outlined,
                      backgroundColor: AppColors.background,
                      textColor: AppColors.primary,
                    ),
                ],
              ),

              if (showDriver || showStatusChip || pendingCount > 0 || trailingBadge != null) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (showDriver) ...[
                      Hero(
                        tag: 'ride_driver_${ride.id}',
                        child: CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            ride.driver.name.isNotEmpty
                                ? ride.driver.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: AppColors.onPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        ride.driver.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            ride.driver.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (showStatusChip) ...[
                      if (ride.status == RideStatus.upcoming)
                        StatusChip.upcoming()
                      else if (ride.status == RideStatus.active)
                        const StatusChip(
                          label: 'Active',
                          icon: Icons.directions_car_rounded,
                          backgroundColor: AppColors.primary,
                          textColor: AppColors.onPrimary,
                        )
                      else if (ride.status == RideStatus.completed)
                        StatusChip.completed()
                      else
                        StatusChip.cancelled(),
                    ],
                    if (ride.womenOnly)
                      const StatusChip(
                        label: 'Women-only',
                        icon: Icons.female_rounded,
                        backgroundColor: AppColors.background,
                        textColor: AppColors.primary,
                      ),
                    if (pendingCount > 0)
                      StatusChip(
                        label: '$pendingCount pending',
                        icon: Icons.pending_actions_rounded,
                        backgroundColor: AppColors.primary,
                        textColor: AppColors.onPrimary,
                      ),
                    if (trailingBadge != null) trailingBadge!,
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
