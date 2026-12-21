import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/connectivity_service.dart';
import '../../data/profile_repository.dart';
import '../../data/ride_repository.dart';
import '../../l10n/app_strings.dart';
import '../../models/ride.dart';
import '../../models/ride_request.dart';
import '../../models/vehicle.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/dismiss_keyboard.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/map_placeholder.dart';
import '../../models/ride_route.dart';
import '../../widgets/ride_route_map.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/verified_badge.dart';
import '../profile/public_profile_screen.dart';
import '../rating/rate_review_screen.dart';
import '../safety/sos_screen.dart';

/// Displays full details of a ride, vehicle info, Ride PIN, active ride
/// controls (Start/End Ride, Share Trip, SOS), and request-to-join action.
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
  bool _isSubmitting = false;

  @override
  void dispose() {
    _pickupNoteController.dispose();
    super.dispose();
  }

  Future<void> _confirmSos(BuildContext context, Ride ride) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text(
          'Trigger Emergency SOS?',
          style: TextStyle(color: AppColors.error),
        ),
        content: const Text(
          'This will open your emergency options with your ride details.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(110, 40),
            ),
            child: const Text('Send Alert'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => SosScreen(ride: ride),
        ),
      );
    }
  }

  Future<void> _shareTrip(Ride ride, Vehicle? vehicle) async {
    final carText = vehicle != null
        ? '${vehicle.makeModel} (${vehicle.color}) · Plate: ${vehicle.plateNumber}'
        : 'Vehicle details pending';
    final text = 'I am on a Hummrah trip!\n'
        'Driver: ${ride.driver.name}\n'
        'Car: $carText\n'
        'Route: ${ride.from} → ${ride.to}\n'
        'Time: ${Formatters.formatDateTime(ride.dateTime)}';
    await Share.share(text);
  }

  Future<void> _showEnterPinDialog(
    BuildContext context,
    RideRequest request,
  ) async {
    final pinCtrl = TextEditingController();
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.background,
          title: Text('Confirm Pickup: ${request.passenger.name}'),
          content: TextField(
            controller: pinCtrl,
            keyboardType: TextInputType.number,
            maxLength: 4,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: '4-digit Ride PIN',
              hintText: 'Ask passenger for PIN',
              errorText: errorText,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final err = context.read<RideRepository>().verifyPickupPin(
                      request.id,
                      pinCtrl.text,
                    );
                if (err != null) {
                  setDialogState(() => errorText = err);
                  return;
                }
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(this.context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text('${request.passenger.name} marked as picked up!'),
                    ),
                  );
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(88, 40)),
              child: const Text('Verify'),
            ),
          ],
        ),
      ),
    );
    pinCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final repo = context.watch<RideRepository>();
    final profileRepo = context.watch<ProfileRepository>();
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

    final driver = profileRepo.getUserById(ride.driver.id) ?? ride.driver;
    final vehicle = profileRepo.vehicleForUser(driver.id);
    final isDriver = repo.isUserDriver(ride);
    final existingRequest = repo.myRequestForRide(ride.id);
    final acceptedRequests = repo.acceptedRequestsForRide(ride.id);
    final isAcceptedPassenger =
        existingRequest?.status == RequestStatus.accepted;
    final isFull = ride.isFull;
    final isActive = ride.status == RideStatus.active;
    final isCompleted = ride.status == RideStatus.completed;
    final canRequest = !isDriver &&
        existingRequest == null &&
        !isFull &&
        ride.status == RideStatus.upcoming;

    String? disabledReason;
    if (isDriver) {
      disabledReason = isCompleted
          ? 'This ride has been completed.'
          : 'This is your own posted ride.';
    } else if (existingRequest != null) {
      switch (existingRequest.status) {
        case RequestStatus.pending:
          disabledReason = 'Your request is pending driver approval.';
        case RequestStatus.accepted:
          disabledReason = isCompleted
              ? 'Ride completed. You can rate your driver below!'
              : 'Your seat on this ride is confirmed!';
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
      body: DismissKeyboard(
        child: SafeArea(
          child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.horizontalPadding,
            vertical: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Show the driver's saved road route when the ride has one.
              if (ride.routePolyline.isEmpty)
                MapPlaceholder(from: ride.from, to: ride.to, height: 185)
              else
                RideRouteMap(
                  route: RideRoute(
                    encodedPolyline: ride.routePolyline,
                    distanceMeters: 0,
                  ),
                  height: 185,
                ),
              const SizedBox(height: 16),

              // Active ride banner with Share Trip & SOS
              if (isActive && (isDriver || isAcceptedPassenger)) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.navigation_rounded,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Ride is currently active',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _shareTrip(ride, vehicle),
                              icon: const Icon(Icons.share_outlined, size: 18),
                              label: const Text('Share Trip'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(color: AppColors.primary),
                                minimumSize: const Size(0, 42),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.borderRadius,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _confirmSos(context, ride),
                              icon: const Icon(Icons.sos_rounded, size: 18),
                              label: const Text('SOS'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.error,
                                foregroundColor: AppColors.onPrimary,
                                minimumSize: const Size(0, 42),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Driver info card (tap for Public Profile)
              Material(
                color: AppColors.softSurface,
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => PublicProfileScreen(
                          userId: driver.id,
                          fallbackUser: driver,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                      border: Border.all(color: AppColors.accent),
                    ),
                    child: Row(
                      children: [
                        Hero(
                          tag: 'ride_driver_${ride.id}',
                          child: CircleAvatar(
                            radius: 26,
                            backgroundColor: AppColors.primary,
                            child: Text(
                              driver.name.isNotEmpty
                                  ? driver.name[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                color: AppColors.onPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    driver.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  if (driver.verified) const VerifiedBadge(),
                                ],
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
                                    '${driver.ratingAverage.toStringAsFixed(1)} rating · ${driver.completedRides} rides',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppTheme.textMutedAccessible,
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
                          )
                        else
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.primary,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Vehicle info card (visible to passengers and driver)
              if (vehicle != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.softSurface,
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    border: Border.all(color: AppColors.accent),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.directions_car_rounded,
                        color: AppColors.primary,
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vehicle.makeModel,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${vehicle.color} · Plate: ${vehicle.plateNumber} · ${vehicle.seats} seats',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textHint,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Passenger Ride PIN card when booking is accepted
              if (isAcceptedPassenger && existingRequest?.pickupPin != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.pin_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Your Pickup PIN',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textHint,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              existingRequest!.pickupPin!,
                              style: const TextStyle(
                                fontSize: 22,
                                letterSpacing: 4,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (existingRequest.isPickedUp)
                        StatusChip.accepted()
                      else
                        const Text(
                          'Share at pickup',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textHint,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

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

              // Driver PIN verification list during active ride
              if (isDriver && isActive && acceptedRequests.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Text(
                  'Confirm Passenger Pickups (PIN)',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                ...acceptedRequests.map(
                  (req) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.softSurface,
                        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                        border: Border.all(color: AppColors.accent),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              req.passenger.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (req.isPickedUp)
                            const StatusChip(
                              label: 'Picked up',
                              backgroundColor: AppColors.primary,
                              textColor: AppColors.onPrimary,
                            )
                          else
                            TextButton(
                              onPressed: () => _showEnterPinDialog(context, req),
                              child: const Text('Enter PIN'),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],

              if (canRequest) ...[
                const SizedBox(height: AppTheme.space16),
                TextField(
                  controller: _pickupNoteController,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Pickup Note (Optional)',
                    hintText: 'e.g. Waiting near Zero Point bridge',
                    alignLabelWithHint: true,
                  ),
                ),
              ],

              if (disabledReason != null) ...[
                const SizedBox(height: AppTheme.space12),
                Text(
                  disabledReason,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isFull && existingRequest == null
                        ? AppColors.error
                        : AppTheme.textMutedAccessible,
                  ),
                ),
              ],
              const SizedBox(height: AppTheme.space16),
            ],
          ),
        ),
      ),
      ),
      bottomNavigationBar: _buildBottomActionBar(
        context,
        repo: repo,
        profileRepo: profileRepo,
        ride: ride,
        driver: driver,
        isDriver: isDriver,
        isCompleted: isCompleted,
        isAcceptedPassenger: isAcceptedPassenger,
        isFull: isFull,
        existingRequest: existingRequest,
        canRequest: canRequest,
      ),
    );
  }

  Widget? _buildBottomActionBar(
    BuildContext context, {
    required RideRepository repo,
    required ProfileRepository profileRepo,
    required Ride ride,
    required dynamic driver,
    required bool isDriver,
    required bool isCompleted,
    required bool isAcceptedPassenger,
    required bool isFull,
    required RideRequest? existingRequest,
    required bool canRequest,
  }) {
    final showPassengerRequest = !isDriver && !isCompleted;
    final showDriverControls = isDriver && !isCompleted;
    final showRateDriver = isAcceptedPassenger &&
        isCompleted &&
        !profileRepo.hasRated(rideId: ride.id, targetUserId: driver.id);

    if (!showPassengerRequest && !showDriverControls && !showRateDriver) {
      return null;
    }

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.horizontalPadding,
          AppTheme.space12,
          AppTheme.horizontalPadding,
          AppTheme.space16,
        ),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(
            top: BorderSide(color: AppColors.accent, width: 0.8),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showDriverControls) ...[
              if (ride.status == RideStatus.upcoming) ...[
                PrimaryButton(
                  text: AppStrings.startRide,
                  isLoading: _isSubmitting,
                  onPressed: () async {
                    setState(() => _isSubmitting = true);
                    await Future<void>.delayed(
                      const Duration(milliseconds: 220),
                    );
                    if (!mounted) return;
                    final error = repo.startRide(ride.id);
                    setState(() => _isSubmitting = false);
                    if (error != null) {
                      AppSnackbar.showError(context, error);
                    } else {
                      AppSnackbar.showSuccess(
                        context,
                        'Ride started! SOS and Share Trip are active.',
                      );
                    }
                  },
                ),
                const SizedBox(height: AppTheme.space8),
              ],
              OutlinedButton(
                onPressed: _isSubmitting
                    ? null
                    : () async {
                        final confirmed = await ConfirmDialog.show(
                          context,
                          title: AppStrings.endRideTitle,
                          message: AppStrings.endRideMessage,
                          confirmLabel: AppStrings.endRide,
                        );
                        if (!confirmed || !mounted) return;
                        final error = repo.endRide(ride.id);
                        if (error != null) {
                          AppSnackbar.showError(context, error);
                        } else {
                          AppSnackbar.showSuccess(
                            context,
                            'Ride ended! Participants can now rate.',
                          );
                        }
                      },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  ),
                ),
                child: const Text(
                  AppStrings.endRide,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ] else if (showRateDriver)
              PrimaryButton(
                text: AppStrings.rateDriver,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => RateReviewScreen(
                        rideId: ride.id,
                        targetUser: driver,
                        routeTitle: '${ride.from} to ${ride.to}',
                      ),
                    ),
                  );
                },
              )
            else if (showPassengerRequest)
              PrimaryButton(
                text: isFull && existingRequest == null
                    ? AppStrings.rideFull
                    : AppStrings.requestToJoin,
                isLoading: _isSubmitting,
                onPressed: canRequest
                    ? () async {
                        FocusScope.of(context).unfocus();
                        if (context.read<ConnectivityService>().isOffline) {
                          AppSnackbar.showError(
                            context,
                            AppStrings.offlineActionBlocked,
                          );
                          return;
                        }
                        setState(() => _isSubmitting = true);
                        await Future<void>.delayed(
                          const Duration(milliseconds: 260),
                        );
                        if (!mounted) return;
                        final error = repo.requestToJoin(
                          ride.id,
                          pickupNote: _pickupNoteController.text.trim(),
                        );
                        _pickupNoteController.clear();
                        setState(() => _isSubmitting = false);
                        if (error != null) {
                          AppSnackbar.showError(context, error);
                        } else {
                          AppSnackbar.showSuccess(
                            context,
                            AppStrings.requestSent,
                          );
                        }
                      }
                    : null,
              ),
          ],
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
