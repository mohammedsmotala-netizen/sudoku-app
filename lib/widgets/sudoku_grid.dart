import 'package:flutter/material.dart';

class SudokuGrid extends StatelessWidget {
  final List<List<int>> puzzle;
  final List<List<bool>> isFixed;
  final List<List<bool>> isWrong;
  final List<List<Set<int>>> notes;
  final int? selectedRow;
  final int? selectedCol;
  final Function(int row, int col) onCellTap;

  const SudokuGrid({
    super.key,
    required this.puzzle,
    required this.isFixed,
    required this.isWrong,
    required this.notes,
    required this.selectedRow,
    required this.selectedCol,
    required this.onCellTap,
  });

  // One fixed, distinct color per note digit so players can recognize a
  // number by color and position at a glance.
  static final Map<int, Color> noteColors = {
    1: Colors.red.shade700,
    2: Colors.orange.shade800,
    3: Colors.amber.shade900,
    4: Colors.green.shade700,
    5: Colors.teal.shade700,
    6: Colors.blue.shade700,
    7: Colors.indigo.shade700,
    8: Colors.purple.shade700,
    9: Colors.pink.shade700,
  };

  Color _textColor(int row, int col) {
    if (isFixed[row][col]) return Colors.black;
    if (isWrong[row][col]) return Colors.red;
    return Colors.blue;
  }

  /// The value in the selected cell, if it holds a number. Every other cell
  /// with this value gets highlighted.
  int? get _highlightValue {
    if (selectedRow == null || selectedCol == null) return null;
    final value = puzzle[selectedRow!][selectedCol!];
    return value == 0 ? null : value;
  }

  /// Renders the cell's notes in a 3x3 mini-grid; digit n always sits at
  /// the same spot: 1 top-left, 2 top-center, ... 9 bottom-right.
  Widget _buildNotes(Set<int> cellNotes) {
    return Padding(
      padding: const EdgeInsets.all(1.5),
      child: Column(
        children: List.generate(3, (nr) {
          return Expanded(
            child: Row(
              children: List.generate(3, (nc) {
                final n = nr * 3 + nc + 1;
                return Expanded(
                  child: cellNotes.contains(n)
                      ? FittedBox(
                          fit: BoxFit.contain,
                          child: Text(
                            '$n',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: noteColors[n],
                            ),
                          ),
                        )
                      : const SizedBox.expand(),
                );
              }),
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final highlightValue = _highlightValue;
    return AspectRatio(
      aspectRatio: 1,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 9,
        ),
        itemCount: 81,
        itemBuilder: (context, index) {
          int row = index ~/ 9;
          int col = index % 9;
          int value = puzzle[row][col];
          bool selected = row == selectedRow && col == selectedCol;
          bool sameNumber =
              !selected && value != 0 && value == highlightValue;

          Widget content;
          if (value != 0) {
            // FittedBox scales the digit with the cell, so numbers stay
            // proportional on any screen size.
            content = Center(
              child: FractionallySizedBox(
                widthFactor: 0.6,
                heightFactor: 0.6,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: Text(
                    value.toString(),
                    style: TextStyle(
                      fontWeight: isFixed[row][col]
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: _textColor(row, col),
                    ),
                  ),
                ),
              ),
            );
          } else if (notes[row][col].isNotEmpty) {
            content = _buildNotes(notes[row][col]);
          } else {
            content = const SizedBox.expand();
          }

          return GestureDetector(
            onTap: () => onCellTap(row, col),
            child: Container(
              decoration: BoxDecoration(
                color: selected
                    ? Colors.blue.shade200
                    : sameNumber
                        ? Colors.blue.shade50
                        : Colors.white,
                border: Border(
                  top: BorderSide(width: row % 3 == 0 ? 2 : 0.5),
                  left: BorderSide(width: col % 3 == 0 ? 2 : 0.5),
                  right: BorderSide(width: col == 8 ? 2 : 0.5),
                  bottom: BorderSide(width: row == 8 ? 2 : 0.5),
                ),
              ),
              child: content,
            ),
          );
        },
      ),
    );
  }
}
