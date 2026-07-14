import 'package:flutter_test/flutter_test.dart';

import 'package:sudoku_app/main.dart';

void main() {
  testWidgets('Home screen shows difficulty options and stats button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SudokuApp());

    expect(find.text('Choose Difficulty'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    expect(find.text('My Stats'), findsOneWidget);
  });
}
