import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/profile_repository.dart';
import '../data/ride_repository.dart';
import '../data/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_decor.dart';

/// Splash screen showing the app logo, name, and tagline before navigation.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    // Auto-navigate to Home if signed in, otherwise start with signup.
    _navigationTimer = Timer(const Duration(milliseconds: 2500), () async {
      if (!mounted) return;
      if (SupabaseService.currentAuthUser != null) {
        final profileRepo = context.read<ProfileRepository>();
        await profileRepo.loadFromSupabase();
        await context.read<RideRepository>().loadFromSupabase(
              currentUser: profileRepo.currentUser,
              knownUsers: profileRepo.allUsers,
            );
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        Navigator.pushReplacementNamed(context, '/signup');
      }
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.secondary,
              AppColors.primary,
              AppColors.primaryDark,
            ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.horizontalPadding,
                  ),
                  child: Column(
                    children: [
                      const Spacer(flex: 3),
                      Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const HummrahLogoMark(size: 104),
                              const SizedBox(height: 28),
                              const HummrahWordmark(fontSize: 44),
                              const SizedBox(height: 14),
                              const Text(
                                'ہمراہ',
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontSize: 30,
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                AppTheme.appTagline,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  color:
                                      AppColors.onPrimary.withValues(alpha: 0.9),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'مل کر سفر کریں، ایندھن بچائیں',
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontSize: 14,
                                  color:
                                      AppColors.onPrimary.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                      ),
                      const Spacer(flex: 2),
                      const Text(
                          'CARPOOLING ACROSS PAKISTAN  ·  پاکستان بھر میں ہمسفر',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700,
                            color: AppColors.gold,
                          ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
            SkylineSilhouette(
                height: 170,
                color: AppColors.onPrimary.withValues(alpha: 0.1),
            ),
            const TruckArtBorder(height: 16),
          ],
        ),
      ),
    );
  }
}
