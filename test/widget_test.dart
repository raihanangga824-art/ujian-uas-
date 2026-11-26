import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ujian_uts_azis/main.dart';

void main() {
  testWidgets('App renders splash screen and navigates to login', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const DragonBallDeckApp());

    expect(find.text('DRAGON BALL DECK'), findsOneWidget);

    // Selesaikan timer 2 detik pada SplashScreen agar tidak ada pending timer.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
