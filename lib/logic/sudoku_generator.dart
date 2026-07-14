import 'dart:math';

class SudokuGenerator {
  static const int size = 9;
  late List<List<int>> solution;
  late List<List<int>> puzzle;

  SudokuGenerator() {
    solution = List.generate(size, (_) => List.filled(size, 0));
    _fillGrid(solution);
  }

  bool _isValid(List<List<int>> grid, int row, int col, int num) {
    for (int i = 0; i < size; i++) {
      if (grid[row][i] == num || grid[i][col] == num) return false;
    }
    int boxRow = row - row % 3;
    int boxCol = col - col % 3;
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (grid[boxRow + i][boxCol + j] == num) return false;
      }
    }
    return true;
  }

  bool _fillGrid(List<List<int>> grid) {
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        if (grid[row][col] == 0) {
          List<int> nums = List.generate(9, (i) => i + 1)..shuffle(Random());
          for (int num in nums) {
            if (_isValid(grid, row, col, num)) {
              grid[row][col] = num;
              if (_fillGrid(grid)) return true;
              grid[row][col] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  int _countSolutions(List<List<int>> grid, {int limit = 2}) {
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        if (grid[row][col] == 0) {
          int count = 0;
          for (int num = 1; num <= 9; num++) {
            if (_isValid(grid, row, col, num)) {
              grid[row][col] = num;
              count += _countSolutions(grid, limit: limit);
              grid[row][col] = 0;
              if (count >= limit) return count;
            }
          }
          return count;
        }
      }
    }
    return 1;
  }

  List<List<int>> generatePuzzle(String difficulty) {
    puzzle = solution.map((row) => List<int>.from(row)).toList();

    int cellsToRemove;
    switch (difficulty) {
      case 'Easy':
        cellsToRemove = 35;
        break;
      case 'Medium':
        cellsToRemove = 45;
        break;
      case 'Hard':
        cellsToRemove = 55;
        break;
      default:
        cellsToRemove = 40;
    }

    List<List<int>> positions = [];
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        positions.add([r, c]);
      }
    }
    positions.shuffle(Random());

    int removed = 0;
    for (var pos in positions) {
      if (removed >= cellsToRemove) break;
      int row = pos[0], col = pos[1];
      int backup = puzzle[row][col];
      puzzle[row][col] = 0;

      List<List<int>> copy = puzzle.map((r) => List<int>.from(r)).toList();
      if (_countSolutions(copy) != 1) {
        puzzle[row][col] = backup;
      } else {
        removed++;
      }
    }
    return puzzle;
  }
}
