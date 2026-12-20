import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/connectivity_service.dart';
import '../../data/ride_repository.dart';
import '../../l10n/app_strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/ride_card.dart';
import 'ride_requests_screen.dart';

/// Shows rides posted by the current user with status chips and pending badges.
class MyRidesScreen extends StatelessWidget {
  const MyRidesScreen({super.key});

  Future<void> _onRefresh(BuildContext context) async {
    context.read<ConnectivityService>().clearSimulatedError();
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<RideRepository>();
    final connectivity = context.watch<ConnectivityService>();
    final postedRides = repo.myPostedRides;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          AppStrings.myPostedRides,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: connectivity.simulateError
            ? EmptyState.error(
                onRetry: () => connectivity.clearSimulatedError(),
              )
            : RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => _onRefresh(context),
                child: postedRides.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          EmptyState(
                            icon: Icons.directions_car_outlined,
                            title: 'No rides posted yet',
                            subtitle:
                                'Use the Offer a Ride tab to post your route and accept passengers.',
                          ),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.horizontalPadding,
                          vertical: AppTheme.space16,
                        ),
                        itemCount: postedRides.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: AppTheme.space12),
                        itemBuilder: (context, index) {
                          final ride = postedRides[index];
                          final pendingCount = repo.pendingRequestCount(ride.id);

                          return RideCard(
                            ride: ride,
                            showDriver: false,
                            showStatusChip: true,
                            pendingCount: pendingCount,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      RideRequestsScreen(rideId: ride.id),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
      ),
    );
  }
}
