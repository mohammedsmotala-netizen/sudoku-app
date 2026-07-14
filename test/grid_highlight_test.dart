import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sudoku_app/widgets/sudoku_grid.dart';

void main() {
  List<List<T>> grid<T>(T Function(int r, int c) build) =>
      List.generate(9, (r) => List.generate(9, (c) => build(r, c)));

  Widget wrap({required int? selRow, required int? selCol}) {
    // A puzzle where the value 5 appears in three places.
    final puzzle = grid<int>((r, c) {
      if ((r == 0 && c == 0) || (r == 0 && c == 5) || (r == 4 && c == 4)) {
        return 5;
      }
      if (r == 8 && c == 8) return 3;
      return 0;
    });
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 450,
          height: 450,
          child: SudokuGrid(
            puzzle: puzzle,
            isFixed: grid((r, c) => puzzle[r][c] != 0),
            isWrong: grid((_, _) => false),
            notes: grid((_, _) => <int>{}),
            selectedRow: selRow,
            selectedCol: selCol,
            onCellTap: (_, _) {},
          ),
        ),
      ),
    );
  }

  int countCellsWithColor(WidgetTester tester, Color color) {
    return tester
        .widgetList<Container>(find.byType(Container))
        .where((c) => (c.decoration as BoxDecoration?)?.color == color)
        .length;
  }

  testWidgets('selecting a number highlights all matching cells',
      (tester) async {
    await tester.pumpWidget(wrap(selRow: 0, selCol: 0));

    // The selected cell gets the strong highlight...
    expect(countCellsWithColor(tester, Colors.blue.shade200), 1);
    // ...and the other two 5s get the soft highlight.
    expect(countCellsWithColor(tester, Colors.blue.shade50), 2);
  });

  testWidgets('selecting an empty cell highlights nothing', (tester) async {
    // (1,1) is empty in the test puzzle.
    await tester.pumpWidget(wrap(selRow: 1, selCol: 1));

    expect(countCellsWithColor(tester, Colors.blue.shade200), 1); // selected
    expect(countCellsWithColor(tester, Colors.blue.shade50), 0); // no matches
  });

  testWidgets('a different number is not highlighted', (tester) async {
    // Select the lone 3; no other 3s exist, so no soft highlights.
    await tester.pumpWidget(wrap(selRow: 8, selCol: 8));

    expect(countCellsWithColor(tester, Colors.blue.shade200), 1);
    expect(countCellsWithColor(tester, Colors.blue.shade50), 0);
  });
}
