import 'package:flutter/material.dart';

class SudokuGrid extends StatelessWidget {
  final List<List<int>> puzzle;
  final List<List<bool>> isFixed;
  final List<List<bool>> isWrong;
  final int? selectedRow;
  final int? selectedCol;
  final Function(int row, int col) onCellTap;

  const SudokuGrid({
    super.key,
    required this.puzzle,
    required this.isFixed,
    required this.isWrong,
    required this.selectedRow,
    required this.selectedCol,
    required this.onCellTap,
  });

  Color _textColor(int row, int col) {
    if (isFixed[row][col]) return Colors.black;
    if (isWrong[row][col]) return Colors.red;
    return Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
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

          return GestureDetector(
            onTap: () => onCellTap(row, col),
            child: Container(
              decoration: BoxDecoration(
                color: selected ? Colors.blue.shade100 : Colors.white,
                border: Border(
                  top: BorderSide(width: row % 3 == 0 ? 2 : 0.5),
                  left: BorderSide(width: col % 3 == 0 ? 2 : 0.5),
                  right: BorderSide(width: col == 8 ? 2 : 0.5),
                  bottom: BorderSide(width: row == 8 ? 2 : 0.5),
                ),
              ),
              child: Center(
                child: Text(
                  value == 0 ? '' : value.toString(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: isFixed[row][col] ? FontWeight.bold : FontWeight.normal,
                    color: _textColor(row, col),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
