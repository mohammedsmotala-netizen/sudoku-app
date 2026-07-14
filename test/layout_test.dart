import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sudoku_app/screens/game_screen.dart';
import 'package:sudoku_app/screens/home_screen.dart';

void main() {
  // Widget tests fail automatically on RenderFlex overflow, so pumping the
  // game screen at each size proves everything fits without scrolling.
  const screens = {
    'small phone (iPhone SE)': Size(320, 568),
    'typical phone': Size(390, 844),
    'tablet portrait': Size(768, 1024),
    'short landscape': Size(700, 500),
  };

  for (final entry in screens.entries) {
    testWidgets('game screen fits without overflow on ${entry.key}',
        (tester) async {
      tester.view.physicalSize = entry.value;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
          const MaterialApp(home: GameScreen(difficulty: 'Easy')));
      await tester.pump();

      // Core controls all present and on screen.
      expect(find.byIcon(Icons.backspace_outlined), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      expect(find.byIcon(Icons.lightbulb_outline), findsOneWidget);
      for (int n = 1; n <= 9; n++) {
        expect(find.widgetWithText(ElevatedButton, '$n'), findsOneWidget);
      }

      // Unmount to cancel the game timer.
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('home screen fits without overflow on ${entry.key}',
        (tester) async {
      tester.view.physicalSize = entry.value;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'seen_ad_note': true});

      await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Choose Difficulty'), findsOneWidget);
    });
  }
}
