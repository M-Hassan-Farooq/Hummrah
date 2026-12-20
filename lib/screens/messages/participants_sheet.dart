import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';
import '../profile/public_profile_screen.dart';

/// Bottom sheet displaying everyone in a ride's group chat.
class ParticipantsSheet extends StatelessWidget {
  const ParticipantsSheet({
    super.key,
    required this.routeTitle,
    required this.driverId,
    required this.currentUserId,
    required this.participants,
  });

  final String routeTitle;
  final String driverId;
  final String currentUserId;
  final List<User> participants;

  static Future<void> show(
    BuildContext context, {
    required String routeTitle,
    required String driverId,
    required String currentUserId,
    required List<User> participants,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ParticipantsSheet(
        routeTitle: routeTitle,
        driverId: driverId,
        currentUserId: currentUserId,
        participants: participants,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Participants (${participants.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              routeTitle,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textHint,
              ),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: participants.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final user = participants[index];
                  final isDriver = user.id == driverId;
                  final isMe = user.id == currentUserId;

                  return Material(
                    color: AppColors.softSurface,
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => PublicProfileScreen(
                              userId: user.id,
                              fallbackUser: user,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(AppTheme.borderRadius),
                          border: Border.all(color: AppColors.accent),
                        ),
                        child: Row(
                          children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor:
                              isDriver ? AppColors.primary : AppColors.secondary,
                          child: Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: AppColors.onPrimary,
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
                                isMe ? '${user.name} (You)' : user.name,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 15,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    '${user.rating.toStringAsFixed(1)} · ${user.completedRides} rides',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textHint,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (isDriver)
                          const StatusChip(
                            label: 'Driver',
                            backgroundColor: AppColors.primary,
                            textColor: AppColors.onPrimary,
                          ),
                      ],
                    ),
                  ),
                ),
              );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
