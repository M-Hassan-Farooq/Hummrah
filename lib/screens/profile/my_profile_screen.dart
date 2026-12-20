import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/profile_repository.dart';
import '../../data/ride_repository.dart';
import '../../l10n/app_strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/brand_decor.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/profile_header.dart';
import '../safety/emergency_contacts_screen.dart';
import '../settings/privacy_security_screen.dart';
import '../settings/settings_screen.dart';
import 'edit_profile_screen.dart';
import 'ride_history_screen.dart';
import 'vehicle_details_screen.dart';

/// Main Profile tab replacing the Profile placeholder.
class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: AppStrings.logoutTitle,
      message:
          'You will return to the login screen and in-memory changes will be cleared.',
      confirmLabel: AppStrings.logout,
    );

    if (confirmed && context.mounted) {
      context.read<ProfileRepository>().clearState();
      context.read<RideRepository>().resetState();
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileRepo = context.watch<ProfileRepository>();
    final rideRepo = context.watch<RideRepository>();
    final user = profileRepo.currentUser;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 64,
        title: const BilingualTitle(title: 'Profile', urdu: 'پروفائل'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => Future<void>.delayed(const Duration(milliseconds: 280)),
          child: ListView(
            key: const PageStorageKey<String>('profile_scroll'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.horizontalPadding,
              vertical: AppTheme.space16,
            ),
            children: [
            ProfileHeader(
              user: user,
              showCameraBadge: true,
              onAvatarTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const EditProfileScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // Stats row
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Offered',
                    value: '${rideRepo.ridesOfferedCount}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'Taken',
                    value: '${rideRepo.ridesTakenCount}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'Rating',
                    value: user.ratingAverage.toStringAsFixed(1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Menu list tiles
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.softSurface,
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                border: Border.all(color: AppColors.accent),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _ProfileMenuTile(
                    icon: Icons.edit_outlined,
                    title: 'Edit Profile',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const EditProfileScreen(),
                      ),
                    ),
                  ),
                  const Divider(color: AppColors.accent, height: 1),
                  _ProfileMenuTile(
                    icon: Icons.directions_car_outlined,
                    title: profileRepo.myVehicle == null
                        ? 'Add Vehicle Details'
                        : 'Vehicle Details',
                    subtitle: profileRepo.myVehicle?.makeModel ??
                        'Add your vehicle information',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const VehicleDetailsScreen(),
                      ),
                    ),
                  ),
                  const Divider(color: AppColors.accent, height: 1),
                  _ProfileMenuTile(
                    icon: Icons.history_rounded,
                    title: 'Ride History',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const RideHistoryScreen(),
                      ),
                    ),
                  ),
                  const Divider(color: AppColors.accent, height: 1),
                  _ProfileMenuTile(
                    icon: Icons.contact_phone_outlined,
                    title: 'Emergency Contacts',
                    subtitle:
                        '${profileRepo.emergencyContacts.length}/3 saved',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const EmergencyContactsScreen(),
                      ),
                    ),
                  ),
                  const Divider(color: AppColors.accent, height: 1),
                  _ProfileMenuTile(
                    icon: Icons.shield_outlined,
                    title: 'Privacy & Security',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const PrivacySecurityScreen(),
                      ),
                    ),
                  ),
                  const Divider(color: AppColors.accent, height: 1),
                  _ProfileMenuTile(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const SettingsScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            OutlinedButton.icon(
              onPressed: () => _confirmLogout(context),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Log Out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(color: AppColors.accent),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textHint,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textHint,
              ),
            )
          : null,
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textPrimary,
      ),
      onTap: onTap,
    );
  }
}
