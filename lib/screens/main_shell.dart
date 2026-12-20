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
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _selectTab,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.background,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textHint,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        elevation: 8,
        items: [
          BottomNavigationBarItem(
            icon: _TabBadgeIcon(
              icon: Icons.home_outlined,
              count: homeBadgeCount,
            ),
            activeIcon: _TabBadgeIcon(
              icon: Icons.home_rounded,
              count: homeBadgeCount,
            ),
            label: AppStrings.navHome,
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.search_rounded),
            activeIcon: Icon(Icons.saved_search_rounded),
            label: AppStrings.navFindRide,
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline_rounded),
            activeIcon: Icon(Icons.add_circle_rounded),
            label: AppStrings.navOfferRide,
          ),
          BottomNavigationBarItem(
            icon: _TabBadgeIcon(
              icon: Icons.chat_bubble_outline_rounded,
              count: totalUnread,
            ),
            activeIcon: _TabBadgeIcon(
              icon: Icons.chat_bubble_rounded,
              count: totalUnread,
            ),
            label: AppStrings.navMessages,
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: AppStrings.navProfile,
          ),
        ],
      ),
    );
  }
}

class _TabBadgeIcon extends StatelessWidget {
  const _TabBadgeIcon({
    required this.icon,
    required this.count,
  });

  final IconData icon;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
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
