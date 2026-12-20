import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/profile_repository.dart';
import '../../models/user.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/profile_header.dart';
import '../../widgets/review_tile.dart';
import '../safety/report_user_screen.dart';

/// Public profile screen shown when tapping a driver or passenger name.
class PublicProfileScreen extends StatelessWidget {
  const PublicProfileScreen({
    super.key,
    required this.userId,
    this.fallbackUser,
  });

  final String userId;
  final User? fallbackUser;

  Future<void> _confirmBlock(BuildContext context, User user) async {
    final profileRepo = context.read<ProfileRepository>();
    final alreadyBlocked = profileRepo.isBlocked(user.id);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text(alreadyBlocked ? 'Unblock ${user.name}?' : 'Block ${user.name}?'),
        content: Text(
          alreadyBlocked
              ? '${user.name} will appear in search results again.'
              : 'Blocked users are hidden from search results and cannot send you ride requests.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  alreadyBlocked ? AppColors.primary : AppColors.error,
              minimumSize: const Size(88, 40),
            ),
            child: Text(alreadyBlocked ? 'Unblock' : 'Block'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      if (alreadyBlocked) {
        profileRepo.unblockUser(user.id);
      } else {
        profileRepo.blockUser(user.id);
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              alreadyBlocked
                  ? '${user.name} unblocked.'
                  : '${user.name} blocked and hidden from search.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileRepo = context.watch<ProfileRepository>();
    final user = profileRepo.getUserById(userId) ?? fallbackUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'User not found',
          subtitle: 'This profile is unavailable.',
        ),
      );
    }

    final isMe = user.id == profileRepo.currentUser.id;
    final isBlocked = profileRepo.isBlocked(user.id);
    final vehicle = profileRepo.vehicleForUser(user.id);
    final reviews = profileRepo.reviewsForUser(user.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          if (!isMe)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded, color: AppColors.primary),
              onSelected: (value) {
                if (value == 'report') {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => ReportUserScreen(reportedUser: user),
                    ),
                  );
                } else if (value == 'block') {
                  _confirmBlock(context, user);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'report',
                  child: Row(
                    children: [
                      Icon(Icons.flag_outlined, color: AppColors.error, size: 20),
                      SizedBox(width: 8),
                      Text('Report user'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'block',
                  child: Row(
                    children: [
                      Icon(
                        isBlocked
                            ? Icons.check_circle_outline
                            : Icons.block_rounded,
                        color: isBlocked ? AppColors.primary : AppColors.error,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(isBlocked ? 'Unblock user' : 'Block user'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.horizontalPadding,
            vertical: 16,
          ),
          children: [
            ProfileHeader(
              user: user,
              subtitle: 'Member since ${user.memberSince}',
            ),
            if (isBlocked) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  border: Border.all(color: AppColors.error),
                ),
                child: const Text(
                  'You have blocked this user.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
            if (user.bio.isNotEmpty) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softSurface,
                  borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  border: Border.all(color: AppColors.accent),
                ),
                child: Text(
                  user.bio,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
            if (vehicle != null) ...[
              const SizedBox(height: 20),
              const Text(
                'Vehicle',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softSurface,
                  borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  border: Border.all(color: AppColors.accent),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.directions_car_rounded,
                        color: AppColors.onPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vehicle.makeModel,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '${vehicle.color} · ${vehicle.plateNumber} · ${vehicle.seats} seats',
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
            ],
            const SizedBox(height: 20),
            Text(
              'Reviews (${reviews.length})',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            if (reviews.isEmpty)
              const EmptyState(
                icon: Icons.rate_review_outlined,
                title: 'No reviews yet',
                subtitle: 'Reviews from completed rides will appear here.',
              )
            else
              ...reviews.map(
                (review) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ReviewTile(review: review),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
