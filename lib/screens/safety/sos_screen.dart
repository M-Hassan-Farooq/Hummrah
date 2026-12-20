import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/profile_repository.dart';
import '../../models/ride.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_snackbar.dart';

/// SOS confirmation screen showing emergency dial buttons.
class SosScreen extends StatelessWidget {
  const SosScreen({
    super.key,
    required this.ride,
  });

  final Ride ride;

  Future<void> _callEmergency(BuildContext context, String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    try {
      final launched = await launchUrl(uri);
      if (!launched && context.mounted) {
        AppSnackbar.showError(context, 'Could not open dialer for $number.');
      }
    } catch (_) {
      if (context.mounted) {
        AppSnackbar.showError(context, 'Could not open dialer for $number.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileRepo = context.watch<ProfileRepository>();
    final contacts = profileRepo.emergencyContacts;
    final vehicle = profileRepo.vehicleForUser(ride.driver.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Emergency Alert',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.error,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.horizontalPadding,
            vertical: 20,
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                border: Border.all(color: AppColors.error),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 52,
                    color: AppColors.error,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Alert sent',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.error,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Demo mode: No real SMS or live location was sent.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Current ride details',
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${ride.from} → ${ride.to}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Driver: ${ride.driver.name}',
                    style: const TextStyle(color: AppColors.textPrimary),
                  ),
                  if (vehicle != null)
                    Text(
                      'Car: ${vehicle.makeModel} (${vehicle.color}) · ${vehicle.plateNumber}',
                      style: const TextStyle(color: AppColors.textPrimary),
                    ),
                  Text(
                    'Time: ${Formatters.formatDateTime(ride.dateTime)}',
                    style: const TextStyle(color: AppColors.textHint),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Emergency contacts',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            if (contacts.isEmpty)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softSurface,
                  borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  border: Border.all(color: AppColors.accent),
                ),
                child: const Text(
                  'No emergency contacts added yet. You can add up to 3 in Profile → Emergency Contacts.',
                  style: TextStyle(color: AppColors.textHint),
                ),
              )
            else
              ...contacts.map(
                (contact) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.softSurface,
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                      border: Border.all(color: AppColors.accent),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                contact.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${contact.relationship} · ${contact.phone}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textHint,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 24),

            const Text(
              'Call emergency services',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () => _callEmergency(context, '15'),
              icon: const Icon(Icons.local_police_outlined),
              label: const Text('Call Police (15)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.onPrimary,
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () => _callEmergency(context, '1122'),
              icon: const Icon(Icons.emergency_outlined),
              label: const Text('Call Rescue (1122)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
