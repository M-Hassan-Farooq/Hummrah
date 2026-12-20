import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/profile_repository.dart';
import '../../data/ride_repository.dart';
import '../../theme/app_theme.dart';
import '../safety/blocked_users_screen.dart';

/// Privacy & Security controls including phone visibility, women-only filter,
/// blocked users list, and mock account deletion.
class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('Delete account?'),
        content: const Text(
          'This is a mock action. It will clear your in-memory data and return you to the login screen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(88, 40),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<ProfileRepository>().clearState();
      context.read<RideRepository>().resetState();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Account deleted (mock).')),
        );
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileRepo = context.watch<ProfileRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Privacy & Security',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.horizontalPadding,
            vertical: 16,
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.softSurface,
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                border: Border.all(color: AppColors.accent),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined, color: AppColors.primary),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your privacy matters. We only reveal your phone number to confirmed ride participants and never sell your personal information.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Container(
              decoration: BoxDecoration(
                color: AppColors.softSurface,
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                border: Border.all(color: AppColors.accent),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Hide phone until accepted'),
                    subtitle: const Text(
                      'Only share your phone number after a ride request is accepted.',
                    ),
                    value: profileRepo.showPhoneOnlyAfterAccept,
                    activeThumbColor: AppColors.primary,
                    onChanged: profileRepo.setShowPhoneOnlyAfterAccept,
                  ),
                  if (profileRepo.isFemale) ...[
                    const Divider(color: AppColors.accent, height: 1),
                    SwitchListTile(
                      title: const Text('Women-only rides filter'),
                      subtitle: const Text(
                        'Show only rides marked as women-only in search results.',
                      ),
                      value: profileRepo.womenOnlyFilter,
                      activeThumbColor: AppColors.primary,
                      onChanged: profileRepo.setWomenOnlyFilter,
                    ),
                  ],
                  const Divider(color: AppColors.accent, height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.block_rounded,
                      color: AppColors.primary,
                    ),
                    title: const Text('Blocked Users'),
                    subtitle: Text(
                      '${profileRepo.blockedUserIds.length} blocked',
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primary,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const BlockedUsersScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            OutlinedButton.icon(
              onPressed: () => _confirmDeleteAccount(context),
              icon: const Icon(Icons.delete_forever_outlined),
              label: const Text('Delete Account'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
