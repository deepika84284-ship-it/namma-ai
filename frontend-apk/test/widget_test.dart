import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zenith_app/main.dart';

void main() {
  testWidgets('NammaAiApp renders full flow, live search, and Explore rail',
      (WidgetTester tester) async {
    await tester.pumpWidget(const NammaAiApp(showSplash: true));
    await tester.pump();
    expect(find.text('Namma AI'), findsOneWidget);

    // Splash -> Language
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to\nNamma AI'), findsOneWidget);

    // Language -> Login
    await tester.tap(find.text('தொடரவும் (Continue) →'));
    await tester.pumpAndSettle();
    expect(find.text('Google மூலம் உள்நுழையவும்'), findsOneWidget);

    // Login -> Home
    await tester.tap(find.text('Google மூலம் உள்நுழையவும்'));
    await tester.pumpAndSettle();
    expect(find.text('AI அரட்டை'), findsWidgets);

    // Test Real Working Search Bar filtering
    await tester.enterText(find.byType(TextField).first, 'Kisan');
    await tester.pumpAndSettle();
    expect(find.text('PM Kisan & அரசு திட்டங்கள்'), findsOneWidget);

    // Test Meesho-style Explore screen via Sidebar
    await tester.tap(find.text('பிரிவுகள்').first);
    await tester.pumpAndSettle();
    expect(find.text('அனைத்து பிரிவுகள் (Explore)'), findsOneWidget);
  });
}
