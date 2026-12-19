import 'package:flutter_test/flutter_test.dart';
import 'package:lyfter/main.dart';
import 'package:lyfter/theme/app_theme.dart';

void main() {
  testWidgets('Splash navigates to Login after 2.5 seconds', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RideShareApp());

    // Splash screen content is visible
    expect(find.text(AppTheme.appName), findsOneWidget);
    expect(find.text(AppTheme.appTagline), findsOneWidget);

    // Advance past the 2.5s auto-navigation timer
    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pumpAndSettle();

    // Login screen is now shown
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
