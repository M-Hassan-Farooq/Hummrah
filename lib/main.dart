import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'data/chat_repository.dart';
import 'data/connectivity_service.dart';
import 'data/notification_repository.dart';
import 'data/profile_repository.dart';
import 'data/ride_repository.dart';
import 'models/app_notification.dart';
import 'models/signup_data.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/signup/signup_account_screen.dart';
import 'screens/signup/signup_phone_otp_screen.dart';
import 'screens/signup/signup_role_screen.dart';
import 'screens/signup/signup_gender_screen.dart';
import 'screens/signup/signup_success_screen.dart';
import 'screens/profile/vehicle_details_screen.dart';
import 'screens/profile/driver_license_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );
  runApp(const HummrahApp());
}

class HummrahApp extends StatelessWidget {
  const HummrahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ConnectivityService()),
        ChangeNotifierProvider(create: (_) => ProfileRepository()),
        ChangeNotifierProvider(create: (_) => NotificationRepository()),
        ChangeNotifierProvider(create: (_) => ChatRepository()),
        ChangeNotifierProxyProvider3<ProfileRepository, NotificationRepository,
            ChatRepository, RideRepository>(
          create: (_) => RideRepository(),
          update: (_, profileRepo, notificationRepo, chatRepo, rideRepo) {
            final repo = rideRepo ?? RideRepository();

            repo.isUserBlocked = (userId) => profileRepo.isBlocked(userId);
            if (repo.currentUser.id != profileRepo.currentUser.id ||
                repo.currentUser.name != profileRepo.currentUser.name ||
                    repo.currentUser.phone != profileRepo.currentUser.phone ||
                    repo.currentUser.photoPath !=
                        profileRepo.currentUser.photoPath ||
                    repo.currentUser.verified !=
                        profileRepo.currentUser.verified ||
                    repo.currentUser.ratingAverage !=
                        profileRepo.currentUser.ratingAverage ||
                    repo.currentUser.role != profileRepo.currentUser.role ||
                    repo.currentUser.driverStatus !=
                        profileRepo.currentUser.driverStatus) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                repo.updateCurrentUser(profileRepo.currentUser);
              });
            }

            chatRepo.onIncomingMessage = ({
              required String rideId,
              required String senderName,
              required String messageText,
            }) {
              if (!profileRepo.notifyMessages) return;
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
              if (!profileRepo.notifyRideRequests) return;
              notificationRepo.addNotification(
                type: NotificationType.requestReceived,
                title: 'New ride request',
                body:
                    '${request.passenger.name} requested a seat on ${ride.from} to ${ride.to}.',
                rideId: ride.id,
              );
            };

            repo.onRequestAccepted = (ride, request) {
              if (profileRepo.notifyRideRequests) {
                notificationRepo.addNotification(
                  type: NotificationType.requestAccepted,
                  title: 'Request accepted',
                  body:
                      '${request.passenger.name}\'s request for ${ride.from} to ${ride.to} was accepted.',
                  rideId: ride.id,
                );
              }
              chatRepo.addParticipantToChat(
                rideId: ride.id,
                driverId: ride.driver.id,
                participantId: request.passenger.id,
                systemText: "${request.passenger.name}'s request was accepted",
              );
            };

            repo.onRequestRejected = (ride, request) {
              if (!profileRepo.notifyRideRequests) return;
              notificationRepo.addNotification(
                type: NotificationType.requestRejected,
                title: 'Request rejected',
                body:
                    '${request.passenger.name}\'s request for ${ride.from} to ${ride.to} was rejected.',
                rideId: ride.id,
              );
            };

            repo.onRideEnded = (ride) {
              chatRepo.addSystemMessage(
                rideId: ride.id,
                text: 'This ride has ended',
              );
              notificationRepo.addNotification(
                type: NotificationType.rateRide,
                title: 'Rate your ride',
                body:
                    'Your ride from ${ride.from} to ${ride.to} is complete. Tap to rate your trip.',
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
            case '/signup/role':
              return MaterialPageRoute<void>(
                builder: (_) => SignupRoleScreen(signupData: signupData),
                settings: settings,
              );
            case '/signup/gender':
              return MaterialPageRoute<void>(
                builder: (_) => SignupGenderScreen(signupData: signupData),
                settings: settings,
              );
            case '/signup/vehicle':
              return MaterialPageRoute<void>(
                builder: (screenContext) => VehicleDetailsScreen(
                  initialVehicle: signupData.vehicle,
                  progressStep: 5,
                  onSave: (vehicle) {
                    signupData.vehicle = vehicle;
                    Navigator.pushNamed(
                      screenContext,
                      '/signup/license',
                      arguments: signupData,
                    );
                  },
                ),
                settings: settings,
              );
            case '/signup/license':
              return MaterialPageRoute<void>(
                builder: (screenContext) => DriverLicenseScreen(
                  accountName: signupData.fullName,
                  initialSubmission: signupData.driverLicense,
                  progressStep: 6,
                  onSubmit: (submission) {
                    signupData.driverLicense = submission;
                    Navigator.pushNamed(
                      screenContext,
                      '/signup/success',
                      arguments: signupData,
                    );
                  },
                ),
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
