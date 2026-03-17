// Widget tests for ShakeLight app
//
// Tests for the main app UI and features

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shakelight/main.dart';

void main() {
  group('ShakeLight Widget Tests', () {
    testWidgets('App initializes and displays main UI', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Verify AppBar title
      expect(find.text('ShakeLight'), findsWidgets);

      // Verify main sections exist
      expect(find.text('Status'), findsOneWidget);
      expect(find.text('Features'), findsOneWidget);
      expect(find.text('Info'), findsOneWidget);
    });

    testWidgets('Status card displays correctly', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Verify status labels
      expect(find.text('Status'), findsOneWidget);
      expect(find.text('Shakes'), findsOneWidget);
      expect(find.text('Torch'), findsOneWidget);

      // Verify initial status text
      expect(find.text('Ready'), findsOneWidget);
      expect(find.text('OFF'), findsOneWidget);
    });

    testWidgets('Shake detection toggle switch exists', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Verify shake detection feature card
      expect(find.text('Shake Detection'), findsOneWidget);
      expect(find.text('Listening for shakes...'), findsOneWidget);

      // Verify switch exists
      expect(find.byType(Switch), findsWidgets);
    });

    testWidgets('Torch control toggle switch exists', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Verify torch control feature card
      expect(find.text('Torch Control'), findsOneWidget);
      expect(find.text('Torch is OFF'), findsOneWidget);
    });

    testWidgets('Shake detection toggle works', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Find and tap first switch (Shake Detection)
      final switches = find.byType(Switch);
      await tester.tap(switches.first);
      await tester.pumpAndSettle();

      // Verify status changed
      expect(find.text('Shake Detection OFF'), findsOneWidget);
    });

    testWidgets('App structure is sound', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Verify main scaffold exists
      expect(find.byType(Scaffold), findsOneWidget);

      // Verify AppBar exists
      expect(find.byType(AppBar), findsOneWidget);

      // Verify card layout
      expect(find.byType(Card), findsWidgets);

      // Verify scroll view for large content
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('All feature cards are displayed', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Verify icons
      expect(find.byIcon(Icons.vibration), findsOneWidget); // Shake icon
      expect(find.byIcon(Icons.flashlight_on), findsOneWidget); // Torch icon
    });
  });
}
