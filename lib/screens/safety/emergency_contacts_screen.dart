import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/profile_repository.dart';
import '../../l10n/app_strings.dart';
import '../../models/emergency_contact.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';

/// Manage up to 3 trusted emergency contacts (add, edit, delete).
class EmergencyContactsScreen extends StatelessWidget {
  const EmergencyContactsScreen({super.key});

  Future<void> _showContactDialog(
    BuildContext context, {
    EmergencyContact? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final relationCtrl =
        TextEditingController(text: existing?.relationship ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text(
          existing == null ? 'Add Emergency Contact' : 'Edit Contact',
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Enter a name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    hintText: '+92 300 1234567',
                  ),
                  validator: (v) {
                    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                    return digits.length < 10 ? 'Enter a valid phone' : null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: relationCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Relationship',
                    hintText: 'e.g. Father, Sister, Friend',
                  ),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Enter relationship' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            style: TextButton.styleFrom(minimumSize: const Size(88, 48)),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(dialogContext, true);
              }
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(88, 48)),
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );

    if (saved == true && context.mounted) {
      final repo = context.read<ProfileRepository>();
      if (existing == null) {
        final error = repo.addEmergencyContact(
          name: nameCtrl.text,
          phone: phoneCtrl.text,
          relationship: relationCtrl.text,
        );
        if (error != null) {
          AppSnackbar.showError(context, error);
        } else {
          AppSnackbar.showSuccess(context, 'Emergency contact added.');
        }
      } else {
        repo.updateEmergencyContact(
          id: existing.id,
          name: nameCtrl.text,
          phone: phoneCtrl.text,
          relationship: relationCtrl.text,
        );
      }
    }

    nameCtrl.dispose();
    phoneCtrl.dispose();
    relationCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ProfileRepository>();
    final contacts = repo.emergencyContacts;
    final canAddMore = contacts.length < 3;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Emergency Contacts',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.horizontalPadding,
            vertical: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: contacts.isEmpty
                    ? const EmptyState(
                        icon: Icons.contact_phone_outlined,
                        title: 'No emergency contacts yet',
                        subtitle:
                            'Add up to 3 trusted people who will be notified immediately if you trigger SOS during an active ride.',
                      )
                    : ListView.separated(
                        itemCount: contacts.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final contact = contacts[index];
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.softSurface,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.borderRadius),
                              border: Border.all(color: AppColors.accent),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: AppColors.primary,
                                  child: Text(
                                    contact.name.isNotEmpty
                                        ? contact.name[0].toUpperCase()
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        contact.name,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${contact.relationship} · ${contact.phone}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.textHint,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Edit contact',
                                  onPressed: () => _showContactDialog(
                                    context,
                                    existing: contact,
                                  ),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: AppColors.primary,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Delete contact',
                                  onPressed: () async {
                                    final confirmed = await ConfirmDialog.show(
                                      context,
                                      title: AppStrings.deleteContactTitle,
                                      message: AppStrings.deleteContactMessage,
                                      confirmLabel: AppStrings.delete,
                                    );
                                    if (!confirmed || !context.mounted) return;
                                    repo.deleteEmergencyContact(contact.id);
                                    AppSnackbar.showSuccess(
                                      context,
                                      'Contact removed.',
                                      actionLabel: AppStrings.undo,
                                      onAction: () => repo.addEmergencyContact(
                                        name: contact.name,
                                        phone: contact.phone,
                                        relationship: contact.relationship,
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppColors.error,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                text: canAddMore
                    ? 'Add Contact (${contacts.length}/3)'
                    : 'Maximum 3 Contacts Reached',
                onPressed: canAddMore
                    ? () => _showContactDialog(context)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
