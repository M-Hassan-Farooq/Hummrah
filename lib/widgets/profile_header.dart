import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../theme/app_theme.dart';
import 'verified_badge.dart';

/// Shared header widget displaying avatar, name, verified badge, rating, and trips.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.user,
    this.showCameraBadge = false,
    this.onAvatarTap,
    this.subtitle,
  });

  final User user;
  final bool showCameraBadge;
  final VoidCallback? onAvatarTap;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = user.photoPath != null &&
        user.photoPath!.isNotEmpty &&
        File(user.photoPath!).existsSync();

    return Column(
      children: [
        GestureDetector(
          onTap: onAvatarTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: AppColors.gold,
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  radius: 46,
                  backgroundColor: AppColors.primary,
                  backgroundImage:
                      hasPhoto ? FileImage(File(user.photoPath!)) : null,
                  child: hasPhoto
                      ? null
                      : Text(
                          user.name.isNotEmpty
                              ? user.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            color: AppColors.onPrimary,
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
              ),
              if (showCameraBadge)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.background, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      size: 14,
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              user.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            if (user.verified) const VerifiedBadge(),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.star_rounded,
              size: 18,
              color: AppColors.gold,
            ),
            const SizedBox(width: 4),
            Text(
              '${user.ratingAverage.toStringAsFixed(1)} (${user.ratingCount} review${user.ratingCount == 1 ? '' : 's'})',
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const Text(
              ' · ',
              style: TextStyle(color: AppColors.textHint),
            ),
            Text(
              '${user.completedRides} trips',
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textHint,
              ),
            ),
          ],
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textHint,
            ),
          ),
        ],
      ],
    );
  }
}
