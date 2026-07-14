import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sudoku_app/screens/stats_screen.dart';
import 'package:sudoku_app/widgets/number_pad.dart';

void main() {
  testWidgets('stats screen shows a section per difficulty with best time',
      (tester) async {
    tester.view.physicalSize = const Size(500, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({
      'stats_easy_completed': 3,
      'stats_easy_seconds': 540, // avg 03:00
      'stats_easy_mistakes': 6, // avg 2.0
      'stats_easy_best': 150, // 02:30
    });

    await tester.pumpWidget(const MaterialApp(home: StatsScreen()));
    await tester.pumpAndSettle();

    // One card per difficulty.
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    expect(find.text('Best time'), findsNWidgets(3));

    // Easy has data; the others are blank.
    expect(find.text('02:30'), findsOneWidget); // Easy best
    expect(find.text('03:00'), findsOneWidget); // Easy average
    expect(find.text('2.0'), findsOneWidget); // Easy avg incorrect
    expect(find.text('3'), findsOneWidget); // Easy completed
    expect(find.text('--:--'), findsNWidgets(4)); // Medium/Hard times
  });

  testWidgets('number pad buttons are square and span two rows',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: NumberPad(onNumberTap: (_) {}, onEraseTap: () {}),
            ),
          ),
        ),
      ),
    );

    final buttonSizes = <Size>[];
    final buttonTops = <double>{};
    for (int n = 1; n <= 9; n++) {
      final finder = find.widgetWithText(ElevatedButton, '$n');
      expect(finder, findsOneWidget);
      buttonSizes.add(tester.getSize(finder));
      buttonTops.add(tester.getTopLeft(finder).dy);
    }

    for (final size in buttonSizes) {
      expect(size.width, size.height, reason: 'buttons must be square');
      expect(size.width, greaterThan(40), reason: 'buttons should be large');
    }
    expect(buttonTops.length, 2, reason: 'digits should span exactly 2 rows');
  });
}
