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
import 'ride_details_screen.dart';

/// Passenger screen showing their bookings split into Pending, Accepted, Rejected tabs.
class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'My Bookings',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textHint,
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            labelStyle: TextStyle(fontWeight: FontWeight.w600),
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'Accepted'),
              Tab(text: 'Rejected'),
            ],
          ),
        ),
        body: const SafeArea(
          child: TabBarView(
            children: [
              _BookingsTabList(status: RequestStatus.pending),
              _BookingsTabList(status: RequestStatus.accepted),
              _BookingsTabList(status: RequestStatus.rejected),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingsTabList extends StatelessWidget {
  const _BookingsTabList({required this.status});

  final RequestStatus status;

  String get _emptyTitle {
    switch (status) {
      case RequestStatus.pending:
        return 'No pending requests';
      case RequestStatus.accepted:
        return 'No accepted bookings';
      case RequestStatus.rejected:
        return 'No rejected requests';
      case RequestStatus.cancelled:
        return 'No cancelled requests';
    }
  }

  String get _emptySubtitle {
    switch (status) {
      case RequestStatus.pending:
        return 'Requests waiting for driver approval will show up here.';
      case RequestStatus.accepted:
        return 'Confirmed rides will appear here and on your Home screen.';
      case RequestStatus.rejected:
        return 'Any declined ride requests will appear here.';
      case RequestStatus.cancelled:
        return 'Cancelled requests appear here.';
    }
  }

  Widget _statusChip() {
    switch (status) {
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

  Future<void> _onRefresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 280));
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<RideRepository>();
    final requests = repo.myRequestsByStatus(status);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _onRefresh,
      child: requests.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                EmptyState(
                  icon: Icons.confirmation_number_outlined,
                  title: _emptyTitle,
                  subtitle: _emptySubtitle,
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.horizontalPadding,
                vertical: AppTheme.space16,
              ),
      itemCount: requests.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final request = requests[index];
        final ride = repo.getRideById(request.rideId);
        if (ride == null) return const SizedBox.shrink();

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
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => RideDetailsScreen(rideId: ride.id),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          '${ride.from} → ${ride.to}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _statusChip(),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    Formatters.formatDateTime(ride.dateTime),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textHint,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Driver: ${ride.driver.name} · ${Formatters.formatPrice(ride.pricePerSeat)}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (request.pickupNote.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Pickup note: "${request.pickupNote}"',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textHint,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  if (status == RequestStatus.accepted &&
                      request.pickupPin != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.accent),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.pin_outlined,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Pickup PIN: ${request.pickupPin}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (status == RequestStatus.pending) ...[
                    const SizedBox(height: AppTheme.space12),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: OutlinedButton(
                        onPressed: () async {
                          final confirmed = await ConfirmDialog.show(
                            context,
                            title: AppStrings.cancelRequestTitle,
                            message: AppStrings.cancelRequestMessage,
                            confirmLabel: AppStrings.confirm,
                          );
                          if (!confirmed || !context.mounted) return;
                          final error = repo.cancelRequest(request.id);
                          if (error != null) {
                            AppSnackbar.showError(context, error);
                          } else {
                            AppSnackbar.showSuccess(
                              context,
                              'Request cancelled.',
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                          minimumSize: const Size(120, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppTheme.borderRadius,
                            ),
                          ),
                        ),
                        child: const Text(
                          'Cancel Request',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    ),
    );
  }
}
