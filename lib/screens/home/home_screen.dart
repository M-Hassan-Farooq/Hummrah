import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/connectivity_service.dart';
import '../../data/notification_repository.dart';
import '../../data/ride_repository.dart';
import '../../l10n/app_strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/brand_decor.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/ride_card.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/unread_badge.dart';
import '../driver/my_rides_screen.dart';
import '../driver/ride_requests_screen.dart';
import '../notifications/notifications_screen.dart';
import '../passenger/my_bookings_screen.dart';
import '../passenger/ride_details_screen.dart';

/// Main Home tab showing greeting, quick actions, and upcoming rides.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onSelectTab,
  });

  final ValueChanged<int> onSelectTab;

  Future<void> _onRefresh(BuildContext context) async {
    context.read<ConnectivityService>().clearSimulatedError();
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final repo = context.watch<RideRepository>();
    final notificationRepo = context.watch<NotificationRepository>();
    final connectivity = context.watch<ConnectivityService>();
    final upcomingRides = repo.myUpcomingRides;
    final userName = repo.currentUser.name.split(' ').first;
    final photoPath = repo.currentUser.photoPath;
    final ImageProvider<Object>? avatarImage = photoPath == null || photoPath.isEmpty
        ? null
        : photoPath.startsWith('http://') || photoPath.startsWith('https://')
            ? NetworkImage(photoPath)
            : File(photoPath).existsSync()
                ? FileImage(File(photoPath))
                : null;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => _onRefresh(context),
          child: ListView(
            key: const PageStorageKey<String>('home_scroll'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.horizontalPadding,
              vertical: AppTheme.space16,
            ),
            children: [
            // Greeting header card
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.secondary, AppColors.primaryDark],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 90,
                    right: 0,
                    bottom: 10,
                    child: SkylineSilhouette(
                      height: 70,
                      color: AppColors.onPrimary.withValues(alpha: 0.08),
                      towerColor: AppColors.maroon.withValues(alpha: 0.55),
                    ),
                  ),
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 12, 18),
                        child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'السلام علیکم',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.gold,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        userName,
                        style: textTheme.headlineMedium?.copyWith(
                          color: AppColors.onPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Where are we going today?',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.onPrimary.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                Semantics(
                  button: true,
                  label: notificationRepo.hasUnread
                      ? '${AppStrings.notificationsTitle}, unread notifications'
                      : AppStrings.notificationsTitle,
                  child: IconButton(
                    tooltip: AppStrings.notificationsTitle,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const NotificationsScreen(),
                        ),
                      );
                    },
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(
                          Icons.notifications_none_rounded,
                          color: AppColors.onPrimary,
                          size: 26,
                        ),
                        if (notificationRepo.hasUnread)
                          const PositionedDirectional(
                            end: -1,
                            top: -1,
                            child: UnreadDot(size: 10),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Semantics(
                  label: '${repo.currentUser.name} profile avatar',
                  child: Hero(
                    tag: 'my_avatar_${repo.currentUser.id}',
                    child: Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: const BoxDecoration(
                        color: AppColors.gold,
                        shape: BoxShape.circle,
                      ),
                      child: CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.softSurface,
                        backgroundImage: avatarImage,
                        child: avatarImage == null
                            ? Text(
                                userName.isNotEmpty
                                    ? userName[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
                      ),
                      const TruckArtBorder(height: 10),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Quick Action Cards
            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.search_rounded,
                    title: 'Find a Ride',
                    subtitle: 'Search routes',
                    isPrimary: true,
                    onTap: () => onSelectTab(1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.add_road_rounded,
                    title: 'Offer a Ride',
                    subtitle: 'Post your route',
                    isPrimary: false,
                    onTap: () => onSelectTab(2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Secondary shortcut buttons
            Row(
              children: [
                Expanded(
                  child: _ShortcutTile(
                    icon: Icons.confirmation_number_outlined,
                    label: 'My Bookings',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const MyBookingsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ShortcutTile(
                    icon: Icons.directions_car_outlined,
                    label: 'My Posted Rides',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const MyRidesScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Upcoming rides header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Upcoming rides',
                  style: textTheme.titleLarge?.copyWith(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Container(
                  constraints: const BoxConstraints(minWidth: 28),
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.goldSoft,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '${upcomingRides.length}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (connectivity.simulateError)
              EmptyState.error(
                onRetry: () => connectivity.clearSimulatedError(),
              )
            else if (upcomingRides.isEmpty)
              EmptyState(
                icon: Icons.directions_car_outlined,
                title: AppStrings.noUpcomingRides,
                subtitle: AppStrings.noUpcomingRidesSub,
                actionLabel: AppStrings.findRide,
                onAction: () => onSelectTab(1),
              )
            else
              ...upcomingRides.map((ride) {
                final isDriver = repo.isUserDriver(ride);
                final pendingCount =
                    isDriver ? repo.pendingRequestCount(ride.id) : 0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppTheme.space12),
                  child: RideCard(
                    ride: ride,
                    showDriver: !isDriver,
                    pendingCount: pendingCount,
                    trailingBadge: isDriver
                        ? const StatusChip(
                            label: 'Driver',
                            icon: Icons.directions_car_outlined,
                            backgroundColor: AppColors.background,
                            textColor: AppColors.primary,
                          )
                        : StatusChip.accepted(),
                    onTap: () {
                      if (isDriver) {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => RideRequestsScreen(rideId: ride.id),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => RideDetailsScreen(rideId: ride.id),
                          ),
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

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isPrimary,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isPrimary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = isPrimary ? AppColors.primary : AppColors.gold;
    final fgColor = isPrimary ? AppColors.onPrimary : AppColors.primaryDark;
    final subColor = isPrimary
        ? AppColors.onPrimary.withValues(alpha: 0.8)
        : AppColors.primaryDark.withValues(alpha: 0.75);

    return Material(
      color: bgColor,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            // Decorative ring in the corner
            Positioned(
              right: -26,
              bottom: -26,
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: (isPrimary ? AppColors.onPrimary : AppColors.primaryDark)
                        .withValues(alpha: 0.12),
                    width: 12,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isPrimary
                          ? AppColors.onPrimary.withValues(alpha: 0.14)
                          : AppColors.primaryDark.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: fgColor),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: fgColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: subColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.softSurface,
      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.borderRadius),
            border: Border.all(color: AppColors.accent),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.sand,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
