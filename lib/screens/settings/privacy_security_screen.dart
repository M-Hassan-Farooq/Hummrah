import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/profile_repository.dart';
import '../../data/ride_repository.dart';
import '../../l10n/app_strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../safety/blocked_users_screen.dart';

/// Privacy & Security controls including phone visibility, women-only filter,
/// blocked users list and account cleanup.
class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: AppStrings.deleteAccountTitle,
      message:
          'This will clear this account data from the app and return you to the login screen.',
      confirmLabel: AppStrings.delete,
    );

    if (confirmed && context.mounted) {
      context.read<ProfileRepository>().clearState();
      context.read<RideRepository>().resetState();
      AppSnackbar.showInfo(context, 'Account data cleared.');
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
              padding: const EdgeInsets.all(AppTheme.space16),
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
