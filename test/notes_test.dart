import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sudoku_app/screens/game_screen.dart';
import 'package:sudoku_app/widgets/sudoku_grid.dart';

void main() {
  Future<(int, int)> selectFirstEmptyCell(WidgetTester tester) async {
    final dynamic state = tester.state(find.byType(GameScreen));
    final puzzle = state.puzzle as List<List<int>>;
    int row = -1, col = -1;
    outer:
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (puzzle[r][c] == 0) {
          row = r;
          col = c;
          break outer;
        }
      }
    }
    final gridRect = tester.getRect(find.byType(SudokuGrid));
    final cell = gridRect.width / 9;
    await tester.tapAt(
        gridRect.topLeft + Offset(cell * (col + 0.5), cell * (row + 0.5)));
    await tester.pump();
    return (row, col);
  }

  Future<void> tapPad(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(ElevatedButton, label));
    await tester.pump();
  }

  testWidgets('notes can be added, toggled off, erased, and never count '
      'as mistakes', (tester) async {
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
        const MaterialApp(home: GameScreen(difficulty: 'Easy')));
    final (row, col) = await selectFirstEmptyCell(tester);
    final dynamic state = tester.state(find.byType(GameScreen));

    // Turn notes mode on (icon-only button).
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pump();
    expect(state.notesMode, isTrue);

    // All nine digits fit in one cell as notes, with no mistakes counted.
    for (int n = 1; n <= 9; n++) {
      await tapPad(tester, '$n');
    }
    expect(state.notes[row][col], {1, 2, 3, 4, 5, 6, 7, 8, 9});
    expect(find.text('Mistakes: 0/5'), findsOneWidget);

    // Tapping a digit again removes just that note.
    await tapPad(tester, '5');
    expect(state.notes[row][col], {1, 2, 3, 4, 6, 7, 8, 9});

    // Erase clears all notes in the cell.
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pump();
    expect(state.notes[row][col], isEmpty);

    // With notes mode off, a real entry lands in the cell and wipes the
    // cell's remaining notes.
    await tapPad(tester, '1');
    await tapPad(tester, '2');
    await tester.tap(find.byIcon(Icons.edit)); // filled icon = notes on
    await tester.pump();
    expect(state.notesMode, isFalse);
    final int correct = state.solution[row][col] as int;
    await tapPad(tester, '$correct');
    expect(state.puzzle[row][col], correct);
    expect(state.notes[row][col], isEmpty);
    expect(find.text('Mistakes: 0/5'), findsOneWidget);

    // Unmount to cancel the game timer.
    await tester.pumpWidget(const SizedBox());
  });
}
