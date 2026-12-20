import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/profile_repository.dart';
import '../../data/ride_repository.dart';
import '../../theme/app_theme.dart';

/// App preferences: notification toggles, language placeholder, About, Terms, Logout.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('Log out?'),
        content: const Text(
          'You will be returned to the login screen and in-memory changes will be cleared.',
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
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<ProfileRepository>().clearState();
      context.read<RideRepository>().resetState();
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  void _showInfoDialog(BuildContext context, String title, String content) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileRepo = context.watch<ProfileRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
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
            const Text(
              'Notifications',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            _SettingCard(
              children: [
                SwitchListTile(
                  title: const Text('Ride requests'),
                  subtitle: const Text('Alerts for new, accepted, or rejected requests'),
                  value: profileRepo.notifyRideRequests,
                  activeThumbColor: AppColors.primary,
                  onChanged: profileRepo.setNotifyRideRequests,
                ),
                const Divider(color: AppColors.accent, height: 1),
                SwitchListTile(
                  title: const Text('Messages'),
                  subtitle: const Text('Alerts for new ride group chat messages'),
                  value: profileRepo.notifyMessages,
                  activeThumbColor: AppColors.primary,
                  onChanged: profileRepo.setNotifyMessages,
                ),
                const Divider(color: AppColors.accent, height: 1),
                SwitchListTile(
                  title: const Text('Ride reminders'),
                  subtitle: const Text('Reminders before upcoming departures'),
                  value: profileRepo.notifyReminders,
                  activeThumbColor: AppColors.primary,
                  onChanged: profileRepo.setNotifyReminders,
                ),
              ],
            ),
            const SizedBox(height: 20),

            const Text(
              'Preferences',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            _SettingCard(
              children: [
                ListTile(
                  leading: const Icon(Icons.language_rounded, color: AppColors.primary),
                  title: const Text('Language'),
                  subtitle: Text(profileRepo.language),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                  onTap: () {
                    showModalBottomSheet<void>(
                      context: context,
                      backgroundColor: AppColors.background,
                      builder: (sheetContext) => SafeArea(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: ['English', 'Urdu'].map((lang) {
                            return ListTile(
                              title: Text(lang),
                              trailing: profileRepo.language == lang
                                  ? const Icon(Icons.check_rounded, color: AppColors.primary)
                                  : null,
                              onTap: () {
                                profileRepo.setLanguage(lang);
                                Navigator.pop(sheetContext);
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text('Language set to $lang (placeholder).'),
                                    ),
                                  );
                              },
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),

            const Text(
              'App Info',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            _SettingCard(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded, color: AppColors.primary),
                  title: const Text('About'),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                  onTap: () => _showInfoDialog(
                    context,
                    'About ${AppTheme.appName}',
                    '${AppTheme.appName} v1.0.0\n${AppTheme.appTagline}\n\nThis is a front-end demo app using in-memory mock data.',
                  ),
                ),
                const Divider(color: AppColors.accent, height: 1),
                ListTile(
                  leading: const Icon(Icons.description_outlined, color: AppColors.primary),
                  title: const Text('Terms & Conditions'),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                  onTap: () => _showInfoDialog(
                    context,
                    'Terms & Conditions',
                    'By using RideShare, you agree to share rides respectfully, verify pickup PINs before departure, and follow local traffic laws.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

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
          ],
        ),
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  const _SettingCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.softSurface,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(color: AppColors.accent),
      ),
      child: Column(children: children),
    );
  }
}
