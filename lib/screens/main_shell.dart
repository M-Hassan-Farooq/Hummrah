import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/chat_repository.dart';
import '../data/connectivity_service.dart';
import '../data/notification_repository.dart';
import '../data/profile_repository.dart';
import '../data/ride_repository.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/brand_decor.dart';
import '../widgets/no_internet_banner.dart';
import '../widgets/unread_badge.dart';
import 'driver/offer_ride_screen.dart';
import 'home/home_screen.dart';
import 'messages/chat_list_screen.dart';
import 'passenger/find_ride_screen.dart';
import 'profile/my_profile_screen.dart';

/// Main app shell with a 5-tab bottom navigation bar.
/// Uses [IndexedStack] so each tab keeps its scroll position and state.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;
  bool _isRefreshingOfferAccess = false;
  final Set<int> _visitedTabs = {0};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _visitedTabs.add(widget.initialIndex);
  }

  void _selectTab(int index) {
    setState(() {
      _currentIndex = index;
      _visitedTabs.add(index);
      _isRefreshingOfferAccess = index == 2;
    });
    if (index == 2) _refreshOfferAccess();
  }

  Future<void> _refreshOfferAccess() async {
    try {
      await context.read<ProfileRepository>().loadFromSupabase();
    } finally {
      if (mounted) setState(() => _isRefreshingOfferAccess = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rideRepo = context.watch<RideRepository>();
    final chatRepo = context.watch<ChatRepository>();
    final notificationRepo = context.watch<NotificationRepository>();
    final connectivity = context.watch<ConnectivityService>();

    final totalUnread = chatRepo.totalUnreadCountForRides(
      rideRepo.accessibleChatRides.map((r) => r.id),
    );

    final pendingRequests = rideRepo.myPostedRides.fold<int>(
      0,
      (sum, ride) => sum + rideRepo.pendingRequestCount(ride.id),
    );
    final homeBadgeCount = notificationRepo.unreadCount + pendingRequests;

    final screens = [
      HomeScreen(onSelectTab: _selectTab),
      const FindRideScreen(),
      OfferRideScreen(isCheckingAccess: _isRefreshingOfferAccess),
      const ChatListScreen(),
      const MyProfileScreen(),
    ];

    return Scaffold(
      body: Column(
        children: [
          NoInternetBanner(
            isOffline: connectivity.isOffline,
            onRetry: () {
              connectivity.setOffline(false);
              AppSnackbar.showSuccess(context, 'Back online');
            },
          ),
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                for (var index = 0; index < screens.length; index++)
                  if (_visitedTabs.contains(index))
                    screens[index]
                  else
                    const SizedBox.shrink(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.softSurface,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BuntingStrip(height: 6),
              SizedBox(
                height: 66,
                child: Row(
                  children: [
                    _NavItem(
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home_rounded,
                      label: AppStrings.navHome,
                      count: homeBadgeCount,
                      selected: _currentIndex == 0,
                      onTap: () => _selectTab(0),
                    ),
                    _NavItem(
                      icon: Icons.search_rounded,
                      activeIcon: Icons.saved_search_rounded,
                      label: AppStrings.navFindRide,
                      selected: _currentIndex == 1,
                      onTap: () => _selectTab(1),
                    ),
                    _CenterNavButton(
                      label: AppStrings.navOfferRide,
                      selected: _currentIndex == 2,
                      onTap: () => _selectTab(2),
                    ),
                    _NavItem(
                      icon: Icons.chat_bubble_outline_rounded,
                      activeIcon: Icons.chat_bubble_rounded,
                      label: AppStrings.navMessages,
                      count: totalUnread,
                      selected: _currentIndex == 3,
                      onTap: () => _selectTab(3),
                    ),
                    _NavItem(
                      icon: Icons.person_outline_rounded,
                      activeIcon: Icons.person_rounded,
                      label: AppStrings.navProfile,
                      selected: _currentIndex == 4,
                      onTap: () => _selectTab(4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count = 0,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int count;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textHint;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 36,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: selected ? AppColors.greenTint : Colors.transparent,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: _TabBadgeIcon(
                  icon: selected ? activeIcon : icon,
                  count: count,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterNavButton extends StatelessWidget {
  const _CenterNavButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: Center(
          child: Material(
            color: AppColors.gold,
            shape: CircleBorder(
              side: BorderSide(
                color: selected ? AppColors.primary : AppColors.softSurface,
                width: 3,
              ),
            ),
            elevation: 3,
            shadowColor: AppColors.gold.withValues(alpha: 0.5),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: const SizedBox(
                width: 54,
                height: 54,
                child: Icon(
                  Icons.add_road_rounded,
                  color: AppColors.primaryDark,
                  size: 26,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabBadgeIcon extends StatelessWidget {
  const _TabBadgeIcon({
    required this.icon,
    required this.count,
    this.color,
  });

  final IconData icon;
  final int count;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon, color: color, size: 24),
        if (count > 0)
          PositionedDirectional(
            end: -10,
            top: -5,
            child: UnreadBadge(count: count),
          ),
      ],
    );
  }
}
