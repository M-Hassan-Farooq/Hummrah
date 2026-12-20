import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import 'app_snackbar.dart';

/// Handles camera/gallery permission denials with a helpful dialog and
/// a button to open device/app settings.
class PermissionHelper {
  PermissionHelper._();

  static bool isPermissionError(PlatformException e) {
    final code = e.code.toLowerCase();
    final msg = (e.message ?? '').toLowerCase();
    return code.contains('denied') ||
        code.contains('permission') ||
        code.contains('restricted') ||
        msg.contains('permission') ||
        msg.contains('denied');
  }

  static Future<void> handlePickerException(
    BuildContext context,
    PlatformException e,
    ImageSource source,
  ) async {
    if (!context.mounted) return;
    if (!isPermissionError(e)) {
      AppSnackbar.showError(
        context,
        e.message ?? AppStrings.errorGeneric,
      );
      return;
    }

    final message = source == ImageSource.camera
        ? AppStrings.cameraPermissionMessage
        : AppStrings.galleryPermissionMessage;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        ),
        title: const Text(
          AppStrings.permissionDeniedTitle,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(minimumSize: const Size(88, 48)),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await openAppSettings(context);
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(120, 48)),
            child: const Text(AppStrings.openSettings),
          ),
        ],
      ),
    );
  }

  static Future<void> openAppSettings(BuildContext context) async {
    final uri = Uri.parse('app-settings:');
    try {
      final launched = await launchUrl(uri);
      if (!launched && context.mounted) {
        AppSnackbar.showInfo(context, AppStrings.settingsOpenFailed);
      }
    } catch (_) {
      if (context.mounted) {
        AppSnackbar.showInfo(context, AppStrings.settingsOpenFailed);
      }
    }
  }
}
