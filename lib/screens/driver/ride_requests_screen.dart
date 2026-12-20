import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/formatters.dart';
import '../../data/ride_repository.dart';
import '../../l10n/app_strings.dart';
import '../../models/ride_request.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_chip.dart';
import '../profile/public_profile_screen.dart';

/// Driver screen to review and accept/reject passenger requests for a ride.
class RideRequestsScreen extends StatelessWidget {
  const RideRequestsScreen({
    super.key,
    required this.rideId,
  });

  final String rideId;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<RideRepository>();
    final ride = repo.getRideById(rideId);

    if (ride == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ride Requests')),
        body: const EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Ride not found',
          subtitle: 'This ride may have been removed.',
        ),
      );
    }

    final requests = repo.requestsForRide(rideId);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ride Requests',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => Future<void>.delayed(const Duration(milliseconds: 280)),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.horizontalPadding,
              vertical: AppTheme.space16,
            ),
            children: [
            // Ride summary card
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
                    '${ride.from} → ${ride.to}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        Formatters.formatDateTime(ride.dateTime),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textHint,
                        ),
                      ),
                      ride.isFull
                          ? StatusChip.full()
                          : StatusChip(
                              label:
                                  '${ride.seatsLeft} seat${ride.seatsLeft == 1 ? '' : 's'} left',
                              backgroundColor: AppColors.background,
                              textColor: AppColors.primary,
                            ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Passenger Requests',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            if (requests.isEmpty)
              const EmptyState(
                icon: Icons.people_outline_rounded,
                title: 'No requests yet',
                subtitle:
                    'When passengers request to join this ride, they will appear here.',
              )
            else
              ...requests.map((request) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _RequestCard(
                    request: request,
                    rideIsFull: ride.isFull,
                    onAccept: () {
                      final error = repo.acceptRequest(request.id);
                      if (error != null) {
                        AppSnackbar.showError(context, error);
                      } else {
                        AppSnackbar.showSuccess(
                          context,
                          'Accepted ${request.passenger.name}\'s request.',
                        );
                      }
                    },
                    onReject: () async {
                      final confirmed = await ConfirmDialog.show(
                        context,
                        title: AppStrings.rejectRequestTitle,
                        message: AppStrings.rejectRequestMessage,
                        confirmLabel: 'Reject',
                      );
                      if (!confirmed || !context.mounted) return;
                      final error = repo.rejectRequest(request.id);
                      if (error != null) {
                        AppSnackbar.showError(context, error);
                      } else {
                        AppSnackbar.showInfo(
                          context,
                          'Rejected ${request.passenger.name}\'s request.',
                        );
                      }
                    },
                  ),
                );
              }),
          ],
        ),
      ),
    ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.rideIsFull,
    required this.onAccept,
    required this.onReject,
  });

  final RideRequest request;
  final bool rideIsFull;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  Widget _buildStatusChip() {
    switch (request.status) {
      case RequestStatus.pending:
        return StatusChip.pending();
      case RequestStatus.accepted:
        return StatusChip.accepted();
      case RequestStatus.rejected:
        return StatusChip.rejected();
      case RequestStatus.cancelled:
        return StatusChip.cancelled();
    }
  }

  @override
  Widget build(BuildContext context) {
    final passenger = request.passenger;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.softSurface,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(color: AppColors.accent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => PublicProfileScreen(
                    userId: passenger.id,
                    fallbackUser: passenger,
                  ),
                ),
              );
            },
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    passenger.name.isNotEmpty
                        ? passenger.name[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: AppColors.onPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        passenger.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${passenger.rating.toStringAsFixed(1)} · ${passenger.completedRides} rides',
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
                _buildStatusChip(),
              ],
            ),
          ),
          if (request.pickupNote.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '"${request.pickupNote}"',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
          if (request.status == RequestStatus.pending) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppTheme.borderRadius,
                        ),
                      ),
                    ),
                    child: const Text(
                      'Reject',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: rideIsFull ? null : onAccept,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    child: const Text('Accept'),
                  ),
                ),
              ],
            ),
            if (rideIsFull)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'No seats left to accept more requests.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.error,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
