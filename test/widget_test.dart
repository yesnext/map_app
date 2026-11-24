import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:journal_map/views/welcome_view.dart';
import 'package:journal_map/views/login_view.dart';

void main() {
  testWidgets('WelcomeScreen has expected UI elements', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // Wrap in MaterialApp so it has necessary ancestors for Scaffold, Navigator etc.
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));

    // Verify main text
    expect(find.text('Travel, Live, Journal'), findsOneWidget);
    expect(find.text('Note your life'), findsOneWidget);
    
    // Verify Button
    expect(find.widgetWithText(ElevatedButton, 'Next'), findsOneWidget);

    // Verify Image
    expect(find.byType(Image), findsOneWidget);
  });
}
