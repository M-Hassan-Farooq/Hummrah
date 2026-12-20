import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/formatters.dart';
import '../../data/profile_repository.dart';
import '../../data/ride_repository.dart';
import '../../models/ride.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/rating_stars.dart';
import '../../widgets/status_chip.dart';
import '../rating/rate_review_screen.dart';

/// Displays past rides split into As Driver and As Passenger tabs with rating actions.
class RideHistoryScreen extends StatelessWidget {
  const RideHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Ride History',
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
              Tab(text: 'As Driver'),
              Tab(text: 'As Passenger'),
            ],
          ),
        ),
        body: const SafeArea(
          child: TabBarView(
            children: [
              _HistoryList(asDriver: true),
              _HistoryList(asDriver: false),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({required this.asDriver});

  final bool asDriver;

  @override
  Widget build(BuildContext context) {
    final rideRepo = context.watch<RideRepository>();
    final profileRepo = context.watch<ProfileRepository>();
    final rides =
        asDriver ? rideRepo.myPastDriverRides : rideRepo.myPastPassengerRides;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => Future<void>.delayed(const Duration(milliseconds: 280)),
      child: rides.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                EmptyState(
                  icon: Icons.history_rounded,
                  title: asDriver
                      ? 'No past driver rides'
                      : 'No past passenger rides',
                  subtitle:
                      'Completed and cancelled rides will appear here so you can review them.',
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.horizontalPadding,
                vertical: AppTheme.space16,
              ),
      itemCount: rides.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final ride = rides[index];
        final isCompleted = ride.status == RideStatus.completed;
        final routeTitle = '${ride.from} to ${ride.to}';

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
                  isCompleted ? StatusChip.completed() : StatusChip.cancelled(),
                ],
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
                  Text(
                    Formatters.formatPrice(ride.pricePerSeat),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              if (isCompleted) ...[
                const SizedBox(height: 12),
                const Divider(color: AppColors.accent, height: 1),
                const SizedBox(height: 10),
                if (asDriver)
                  ..._buildPassengerRatings(
                    context,
                    rideRepo,
                    profileRepo,
                    ride,
                    routeTitle,
                  )
                else
                  _buildDriverRating(
                    context,
                    profileRepo,
                    ride,
                    routeTitle,
                  ),
              ],
            ],
          ),
        );
      },
    ),
    );
  }

  List<Widget> _buildPassengerRatings(
    BuildContext context,
    RideRepository rideRepo,
    ProfileRepository profileRepo,
    Ride ride,
    String routeTitle,
  ) {
    final accepted = rideRepo.acceptedRequestsForRide(ride.id);
    if (accepted.isEmpty) {
      return const [
        Text(
          'No passengers to rate.',
          style: TextStyle(fontSize: 12.5, color: AppColors.textHint),
        ),
      ];
    }

    return accepted.map((req) {
      final passenger =
          profileRepo.getUserById(req.passenger.id) ?? req.passenger;
      final given = profileRepo.myReviewFor(
        rideId: ride.id,
        targetUserId: passenger.id,
      );

      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Passenger: ${passenger.name}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (given != null)
              RatingStars(rating: given.rating.toDouble(), size: 16)
            else
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => RateReviewScreen(
                        rideId: ride.id,
                        targetUser: passenger,
                        routeTitle: routeTitle,
                      ),
                    ),
                  );
                },
                child: const Text('Rate'),
              ),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildDriverRating(
    BuildContext context,
    ProfileRepository profileRepo,
    Ride ride,
    String routeTitle,
  ) {
    final driver = profileRepo.getUserById(ride.driver.id) ?? ride.driver;
    final given = profileRepo.myReviewFor(
      rideId: ride.id,
      targetUserId: driver.id,
    );

    return Row(
      children: [
        Expanded(
          child: Text(
            'Driver: ${driver.name}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (given != null)
          RatingStars(rating: given.rating.toDouble(), size: 16)
        else
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => RateReviewScreen(
                    rideId: ride.id,
                    targetUser: driver,
                    routeTitle: routeTitle,
                  ),
                ),
              );
            },
            child: const Text('Rate'),
          ),
      ],
    );
  }
}
