import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/profile_repository.dart';
import '../../l10n/app_strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';

/// Lists blocked users with an option to unblock them.
class BlockedUsersScreen extends StatelessWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profileRepo = context.watch<ProfileRepository>();
    final blockedUsers = profileRepo.blockedUsers;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Blocked Users',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: blockedUsers.isEmpty
            ? const EmptyState(
                icon: Icons.block_outlined,
                title: 'No blocked users',
                subtitle:
                    'Users you block will be hidden from search results and cannot send you ride requests.',
              )
            : ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.horizontalPadding,
                  vertical: 16,
                ),
                itemCount: blockedUsers.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final user = blockedUsers[index];
                  return Container(
                    padding: const EdgeInsets.all(AppTheme.space16),
                    decoration: BoxDecoration(
                      color: AppColors.softSurface,
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                      border: Border.all(color: AppColors.accent),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.primary,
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
                                user.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${user.ratingAverage.toStringAsFixed(1)} rating',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppTheme.textMutedAccessible,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () async {
                            final confirmed = await ConfirmDialog.show(
                              context,
                              title: AppStrings.unblockUserTitle,
                              message: AppStrings.unblockUserMessage,
                              confirmLabel: 'Unblock',
                              isDestructive: false,
                            );
                            if (!confirmed || !context.mounted) return;
                            profileRepo.unblockUser(user.id);
                            AppSnackbar.showSuccess(
                              context,
                              '${user.name} unblocked.',
                              actionLabel: AppStrings.undo,
                              onAction: () => profileRepo.blockUser(user.id),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            minimumSize: const Size(88, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.borderRadius),
                            ),
                          ),
                          child: const Text('Unblock'),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
