import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/mock_data.dart';
import '../../data/ride_repository.dart';
import '../../models/ride_request.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/map_placeholder.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/status_chip.dart';

/// Displays full details of a ride and lets a passenger request to join.
class RideDetailsScreen extends StatefulWidget {
  const RideDetailsScreen({
    super.key,
    required this.rideId,
  });

  final String rideId;

  @override
  State<RideDetailsScreen> createState() => _RideDetailsScreenState();
}

class _RideDetailsScreenState extends State<RideDetailsScreen> {
  final _pickupNoteController = TextEditingController();

  @override
  void dispose() {
    _pickupNoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final repo = context.watch<RideRepository>();
    final ride = repo.getRideById(widget.rideId);

    if (ride == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ride Details')),
        body: const EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Ride not found',
          subtitle: 'This ride may have been removed.',
        ),
      );
    }

    final isDriver = repo.isUserDriver(ride);
    final existingRequest = repo.myRequestForRide(ride.id);
    final isFull = ride.isFull;
    final canRequest = !isDriver && existingRequest == null && !isFull;

    String? disabledReason;
    if (isDriver) {
      disabledReason = 'This is your own posted ride.';
    } else if (existingRequest != null) {
      switch (existingRequest.status) {
        case RequestStatus.pending:
          disabledReason = 'Your request is pending driver approval.';
        case RequestStatus.accepted:
          disabledReason = 'Your seat on this ride is confirmed!';
        case RequestStatus.rejected:
          disabledReason = 'Your previous request was rejected by the driver.';
        case RequestStatus.cancelled:
          break;
      }
    } else if (isFull) {
      disabledReason = 'This ride is full. No seats left.';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ride Details',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.horizontalPadding,
            vertical: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Route placeholder map
              MapPlaceholder(from: ride.from, to: ride.to, height: 185),
              const SizedBox(height: 20),

              // Driver info card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.softSurface,
                  borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  border: Border.all(color: AppColors.accent),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        ride.driver.name.isNotEmpty
                            ? ride.driver.name[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: AppColors.onPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ride.driver.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 17,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${ride.driver.rating.toStringAsFixed(1)} rating · ${ride.driver.completedRides} rides',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textHint,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isDriver)
                      const StatusChip(
                        label: 'You',
                        backgroundColor: AppColors.background,
                        textColor: AppColors.primary,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Ride info card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.softSurface,
                  borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  border: Border.all(color: AppColors.accent),
                ),
                child: Column(
                  children: [
                    _InfoRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Date',
                      value: Formatters.formatDate(ride.dateTime),
                    ),
                    const Divider(color: AppColors.accent, height: 22),
                    _InfoRow(
                      icon: Icons.schedule_rounded,
                      label: 'Departure',
                      value: Formatters.formatTime(ride.dateTime),
                    ),
                    const Divider(color: AppColors.accent, height: 22),
                    _InfoRow(
                      icon: Icons.event_seat_outlined,
                      label: 'Seats left',
                      value: isFull
                          ? 'Full'
                          : '${ride.seatsLeft} of ${ride.totalSeats}',
                      valueColor: isFull ? AppColors.error : AppColors.primary,
                    ),
                    const Divider(color: AppColors.accent, height: 22),
                    _InfoRow(
                      icon: Icons.payments_outlined,
                      label: 'Price per seat',
                      value: Formatters.formatPrice(ride.pricePerSeat),
                      valueColor: AppColors.primary,
                    ),
                  ],
                ),
              ),

              if (ride.notes.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.softSurface,
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    border: Border.all(color: AppColors.accent),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Driver Notes',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        ride.notes,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (canRequest) ...[
                const SizedBox(height: 20),
                TextField(
                  controller: _pickupNoteController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Pickup Note (Optional)',
                    hintText: 'e.g. Waiting near Zero Point bridge',
                    alignLabelWithHint: true,
                  ),
                ),
              ],

              const SizedBox(height: 24),
              PrimaryButton(
                text: isFull && !isDriver && existingRequest == null
                    ? 'Ride Full'
                    : 'Request to Join',
                onPressed: canRequest
                    ? () {
                        FocusScope.of(context).unfocus();
                        final error = repo.requestToJoin(
                          ride.id,
                          pickupNote: _pickupNoteController.text.trim(),
                        );
                        _pickupNoteController.clear();
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                error ??
                                    'Request sent! Check My Bookings for updates.',
                              ),
                            ),
                          );
                      }
                    : null,
              ),
              if (disabledReason != null) ...[
                const SizedBox(height: 10),
                Text(
                  disabledReason,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isFull && existingRequest == null
                        ? AppColors.error
                        : AppColors.textHint,
                  ),
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: AppColors.primary),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textHint,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
