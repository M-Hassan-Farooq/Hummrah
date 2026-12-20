import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/chat_repository.dart';
import '../data/ride_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/unread_badge.dart';
import 'driver/offer_ride_screen.dart';
import 'home/home_screen.dart';
import 'messages/chat_list_screen.dart';
import 'passenger/find_ride_screen.dart';
import 'placeholders/coming_soon_screen.dart';

/// Main app shell with a 5-tab bottom navigation bar.
/// Uses [IndexedStack] so each tab keeps its state when switching.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _selectTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final rideRepo = context.watch<RideRepository>();
    final chatRepo = context.watch<ChatRepository>();
    final totalUnread = chatRepo.totalUnreadCountForRides(
      rideRepo.accessibleChatRides.map((r) => r.id),
    );

    final screens = [
      HomeScreen(onSelectTab: _selectTab),
      const FindRideScreen(),
      const OfferRideScreen(),
      const ChatListScreen(),
      const ComingSoonScreen(
        title: 'Profile',
        icon: Icons.person_outline_rounded,
        subtitle:
            'Account settings, ratings, and vehicle details are coming soon.',
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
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
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.search_rounded),
            activeIcon: Icon(Icons.saved_search_rounded),
            label: 'Find a Ride',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline_rounded),
            activeIcon: Icon(Icons.add_circle_rounded),
            label: 'Offer a Ride',
          ),
          BottomNavigationBarItem(
            icon: _MessagesTabIcon(
              icon: Icons.chat_bubble_outline_rounded,
              unreadCount: totalUnread,
            ),
            activeIcon: _MessagesTabIcon(
              icon: Icons.chat_bubble_rounded,
              unreadCount: totalUnread,
            ),
            label: 'Messages',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _MessagesTabIcon extends StatelessWidget {
  const _MessagesTabIcon({
    required this.icon,
    required this.unreadCount,
  });

  final IconData icon;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        if (unreadCount > 0)
          Positioned(
            right: -10,
            top: -5,
            child: UnreadBadge(count: unreadCount),
          ),
      ],
    );
  }
}
