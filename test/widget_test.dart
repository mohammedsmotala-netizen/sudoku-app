import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sudoku_app/main.dart';

void main() {
  testWidgets('Home screen shows difficulty options and stats button',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'seen_ad_note': true});
    await tester.pumpWidget(const SudokuApp());
    await tester.pumpAndSettle();

    expect(find.text('Choose Difficulty'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    expect(find.text('My Stats'), findsOneWidget);
    expect(find.text('Welcome!'), findsNothing);
  });

  testWidgets('First launch shows the ad note once', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SudokuApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome!'), findsOneWidget);
    expect(find.textContaining('no popup ads'), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome!'), findsNothing);

    // The flag persists, so the note won't show again.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('seen_ad_note'), isTrue);
  });
}
