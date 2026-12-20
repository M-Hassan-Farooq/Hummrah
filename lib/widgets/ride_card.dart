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

  static const _placeStyle = TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.softSurface,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(color: AppColors.accent),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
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
                    // Route timeline: ring, dotted line, pin
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Column(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primary,
                                width: 2.5,
                              ),
                            ),
                          ),
                          ...List.generate(
                            4,
                            (_) => Container(
                              width: 2,
                              height: 3,
                              margin: const EdgeInsets.symmetric(vertical: 1.5),
                              color: AppColors.gold,
                            ),
                          ),
                          const Icon(
                            Icons.location_on_rounded,
                            size: 16,
                            color: AppColors.maroon,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ride.from,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _placeStyle,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            ride.to,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _placeStyle,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.goldSoft,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            Formatters.formatPrice(ride.pricePerSeat),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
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
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(color: AppColors.accent, height: 1),
                const SizedBox(height: 12),

                // Date/time + seats/status row
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 15,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        Formatters.formatDateTime(ride.dateTime),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (ride.isFull)
                      StatusChip.full()
                    else
                      StatusChip(
                        label:
                            '${ride.seatsLeft} seat${ride.seatsLeft == 1 ? '' : 's'} left',
                        icon: Icons.airline_seat_recline_normal_rounded,
                        backgroundColor: AppColors.greenTint,
                        textColor: AppColors.primary,
                      ),
                  ],
                ),

                if (showDriver ||
                    showStatusChip ||
                    pendingCount > 0 ||
                    trailingBadge != null ||
                    ride.womenOnly) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (showDriver)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Hero(
                              tag: 'ride_driver_${ride.id}',
                              child: CircleAvatar(
                                radius: 13,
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
                            const SizedBox(width: 8),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 140),
                              child: Text(
                                ride.driver.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.star_rounded,
                              size: 16,
                              color: AppColors.gold,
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
                          backgroundColor: AppColors.greenTint,
                          textColor: AppColors.primary,
                        ),
                      if (pendingCount > 0)
                        StatusChip(
                          label: '$pendingCount pending',
                          icon: Icons.pending_actions_rounded,
                          backgroundColor: AppColors.gold,
                          textColor: AppColors.primaryDark,
                        ),
                      if (trailingBadge != null) trailingBadge!,
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
