import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';

/// Persistent banner displayed when the app is in offline mode.
class NoInternetBanner extends StatelessWidget {
  const NoInternetBanner({
    super.key,
    required this.isOffline,
    this.onRetry,
  });

  final bool isOffline;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      child: isOffline
          ? Material(
              color: AppColors.error,
              child: SafeArea(
                bottom: false,
                child: Semantics(
                  liveRegion: true,
                  label: AppStrings.noInternetTitle,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.wifi_off_rounded,
                          color: AppColors.onPrimary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            AppStrings.noInternetTitle,
                            style: TextStyle(
                              color: AppColors.onPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (onRetry != null)
                          TextButton(
                            onPressed: onRetry,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.onPrimary,
                              minimumSize: const Size(48, 40),
                            ),
                            child: const Text(AppStrings.retry),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
