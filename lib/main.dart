import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/chat_repository.dart';
import 'data/notification_repository.dart';
import 'data/ride_repository.dart';
import 'models/app_notification.dart';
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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NotificationRepository()),
        ChangeNotifierProvider(create: (_) => ChatRepository()),
        ChangeNotifierProxyProvider2<NotificationRepository, ChatRepository,
            RideRepository>(
          create: (_) => RideRepository(),
          update: (_, notificationRepo, chatRepo, rideRepo) {
            final repo = rideRepo ?? RideRepository();

            chatRepo.onIncomingMessage = ({
              required String rideId,
              required String senderName,
              required String messageText,
            }) {
              notificationRepo.addNotification(
                type: NotificationType.newMessage,
                title: 'New message from $senderName',
                body: messageText,
                rideId: rideId,
              );
            };

            repo.onRidePosted = (ride) {
              chatRepo.ensureChatForRide(ride.id, driverId: ride.driver.id);
              chatRepo.addSystemMessage(
                rideId: ride.id,
                text: 'Ride posted',
              );
            };

            repo.onRequestCreated = (ride, request) {
              notificationRepo.addNotification(
                type: NotificationType.requestReceived,
                title: 'New ride request',
                body:
                    '${request.passenger.name} requested a seat on ${ride.from} to ${ride.to}.',
                rideId: ride.id,
              );
            };

            repo.onRequestAccepted = (ride, request) {
              notificationRepo.addNotification(
                type: NotificationType.requestAccepted,
                title: 'Request accepted',
                body:
                    '${request.passenger.name}\'s request for ${ride.from} to ${ride.to} was accepted.',
                rideId: ride.id,
              );
              chatRepo.addParticipantToChat(
                rideId: ride.id,
                driverId: ride.driver.id,
                participantId: request.passenger.id,
                systemText: "${request.passenger.name}'s request was accepted",
              );
            };

            repo.onRequestRejected = (ride, request) {
              notificationRepo.addNotification(
                type: NotificationType.requestRejected,
                title: 'Request rejected',
                body:
                    '${request.passenger.name}\'s request for ${ride.from} to ${ride.to} was rejected.',
                rideId: ride.id,
              );
            };

            return repo;
          },
        ),
      ],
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
