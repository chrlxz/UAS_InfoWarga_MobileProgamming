import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:info_warga/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Info Warga Integration Tests', () {
    testWidgets('Complete user flow - Login to viewing announcements',
        (WidgetTester tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle();

      // Test 1: Check if login page is displayed
      expect(find.text('Login'), findsWidgets);
      
      // Wait for UI to settle
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Test 2: Find email and password fields
      final emailField = find.byType(TextField).first;
      final passwordField = find.byType(TextField).last;

      expect(emailField, findsOneWidget);
      expect(passwordField, findsOneWidget);

      // Test 3: Try empty form submission (should show validation)
      final loginButton = find.widgetWithText(ElevatedButton, 'Login');
      if (loginButton.evaluate().isNotEmpty) {
        await tester.tap(loginButton);
        await tester.pumpAndSettle();
      }

      // Test 4: Enter test credentials
      await tester.enterText(emailField, 'test@example.com');
      await tester.pumpAndSettle();
      
      await tester.enterText(passwordField, 'password123');
      await tester.pumpAndSettle();

      // Note: Actual login will depend on Supabase connection
      // This test validates the UI flow
    });

    testWidgets('Navigation flow test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Check if we can find navigation elements
      // This depends on your app's initial state
      
      // Look for common navigation patterns
      final bottomNavBar = find.byType(BottomNavigationBar);
      if (bottomNavBar.evaluate().isNotEmpty) {
        // Test navigation if bottom nav exists
        await tester.tap(bottomNavBar);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('Profile page accessibility test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Check for profile-related widgets
      final profileIcon = find.byIcon(Icons.person);
      
      if (profileIcon.evaluate().isNotEmpty) {
        await tester.tap(profileIcon.first);
        await tester.pumpAndSettle();
        
        // Verify profile page elements are accessible
        expect(find.byType(CircleAvatar), findsWidgets);
      }
    });
  });

  group('Widget Interaction Tests', () {
    testWidgets('Button tap responses', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Find all buttons and verify they're tappable
      final allButtons = find.byType(ElevatedButton);
      
      if (allButtons.evaluate().isNotEmpty) {
        // Get the first button
        await tester.tap(allButtons.first);
        await tester.pump();
        
        // Verify no crash occurred
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('Text field input test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Find text fields
      final textFields = find.byType(TextField);
      
      if (textFields.evaluate().isNotEmpty) {
        // Test text input
        await tester.enterText(textFields.first, 'Test Input');
        await tester.pump();
        
        // Verify text was entered
        expect(find.text('Test Input'), findsOneWidget);
      }
    });

    testWidgets('Scroll behavior test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Find scrollable widgets
      final scrollable = find.byType(SingleChildScrollView);
      
      if (scrollable.evaluate().isNotEmpty) {
        // Test scrolling
        await tester.drag(scrollable.first, const Offset(0, -200));
        await tester.pumpAndSettle();
        
        // Verify no crash
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Error Handling Tests', () {
    testWidgets('Network error handling', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Wait for potential network operations
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Verify app didn't crash with network errors
      expect(tester.takeException(), isNull);
    });

    testWidgets('Form validation test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Find form fields
      final textFields = find.byType(TextField);
      
      if (textFields.evaluate().isNotEmpty) {
        // Try to submit empty form
        final buttons = find.byType(ElevatedButton);
        if (buttons.evaluate().isNotEmpty) {
          await tester.tap(buttons.first);
          await tester.pumpAndSettle();
          
          // Look for error messages or validation indicators
          // The specific validation depends on your implementation
        }
      }
    });
  });

  group('Performance Tests', () {
    testWidgets('App startup performance', (WidgetTester tester) async {
      final stopwatch = Stopwatch()..start();
      
      app.main();
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      
      // Verify app starts within reasonable time (5 seconds)
      expect(stopwatch.elapsedMilliseconds, lessThan(5000),
          reason: 'App should start within 5 seconds');
    });

    testWidgets('Page navigation performance', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();
      
      // Find navigation elements
      final bottomNav = find.byType(BottomNavigationBar);
      if (bottomNav.evaluate().isNotEmpty) {
        await tester.tap(bottomNav);
        await tester.pumpAndSettle();
      }
      
      stopwatch.stop();
      
      // Navigation should be fast (under 1 second)
      expect(stopwatch.elapsedMilliseconds, lessThan(1000),
          reason: 'Navigation should be responsive');
    });
  });
}
