import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/ride_repository.dart';
import 'models/signup_data.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/signup/signup_account_screen.dart';
import 'screens/signup/signup_cnic_screen.dart';
import 'screens/signup/signup_license_screen.dart';
import 'screens/signup/signup_phone_otp_screen.dart';
import 'screens/signup/signup_success_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const RideShareApp());
}

class RideShareApp extends StatelessWidget {
  const RideShareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RideRepository(),
      child: MaterialApp(
        title: AppTheme.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/home': (context) => const MainShell(),
        },
        onGenerateRoute: (settings) {
          final signupData = settings.arguments is SignupData
              ? settings.arguments! as SignupData
              : SignupData();

          switch (settings.name) {
            case '/signup':
            case '/signup/account':
              return MaterialPageRoute<void>(
                builder: (_) => SignupAccountScreen(signupData: signupData),
                settings: settings,
              );
            case '/signup/phone':
              return MaterialPageRoute<void>(
                builder: (_) => SignupPhoneOtpScreen(signupData: signupData),
                settings: settings,
              );
            case '/signup/cnic':
              return MaterialPageRoute<void>(
                builder: (_) => SignupCnicScreen(signupData: signupData),
                settings: settings,
              );
            case '/signup/license':
              return MaterialPageRoute<void>(
                builder: (_) => SignupLicenseScreen(signupData: signupData),
                settings: settings,
              );
            case '/signup/success':
              return MaterialPageRoute<void>(
                builder: (_) => SignupSuccessScreen(signupData: signupData),
                settings: settings,
              );
            default:
              return null;
          }
        },
      ),
    );
  }
}
