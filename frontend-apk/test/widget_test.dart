import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zenith_app/main.dart';

void main() {
  testWidgets('NammaAiApp full UI flow: Splash -> Language -> Login -> Home -> Explore -> History -> Profile',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const NammaAiApp(showSplash: true));
    await tester.pump();
    expect(find.text('Namma AI'), findsOneWidget);
    expect(find.text('Next  →'), findsOneWidget);

    // Splash -> Language via Next button
    await tester.tap(find.text('Next  →'));
    await tester.pumpAndSettle();
    expect(find.text('நம்ம AI-க்கு வரவேற்கிறோம்!'), findsOneWidget);
    expect(find.text('தமிழ்'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);

    // Language -> Onboarding / Login
    await tester.tap(find.text('தொடரவும் (Continue)'));
    await tester.pumpAndSettle();
    expect(find.text('Google மூலம் தொடரவும்'), findsOneWidget);

    // Login -> Home
    await tester.tap(find.text('Google மூலம் தொடரவும்'));
    await tester.pumpAndSettle();
    expect(find.text('விவசாயம்'), findsWidgets);
    expect(find.text('அரசு திட்டங்கள்'), findsWidgets);

    // Switch language via top Tamil / EN toggle
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Agriculture'), findsOneWidget);

    // Navigate via bottom navigation: Explore -> History -> Profile
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Services'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('Chat History'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsWidgets);
  });
}
