import 'package:flutter/services.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../logic/sudoku_generator.dart';
import '../widgets/sudoku_grid.dart';
import '../widgets/number_pad.dart';
import '../widgets/ad_banner.dart';

class GameScreen extends StatefulWidget {
  final String difficulty;

  const GameScreen({super.key, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late SudokuGenerator generator;
  late List<List<int>> puzzle;
  late List<List<int>> solution;
  late List<List<bool>> isFixed;

  int? selectedRow;
  int? selectedCol;

  Timer? _timer;
  int _secondsElapsed = 0;
  int hintsRemaining = 3;
  bool isSolved = false;

  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    generator = SudokuGenerator();
    solution = generator.solution;
    puzzle = generator.generatePuzzle(widget.difficulty);
    isFixed = List.generate(
      9,
      (r) => List.generate(9, (c) => puzzle[r][c] != 0),
    );
    _secondsElapsed = 0;
    hintsRemaining = 3;
    isSolved = false;
    _timer?.cancel();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!isSolved) {
        setState(() => _secondsElapsed++);
      }
    });
  }

  String get formattedTime {
    int minutes = _secondsElapsed ~/ 60;
    int seconds = _secondsElapsed % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _onCellTap(int row, int col) {
    if (isFixed[row][col]) return;
    _focusNode.requestFocus();
    setState(() {
      selectedRow = row;
      selectedCol = col;
    });
  }

  void _onNumberTap(int number) {
    if (selectedRow == null || selectedCol == null) return;
    if (isFixed[selectedRow!][selectedCol!]) return;

    setState(() {
      puzzle[selectedRow!][selectedCol!] = number;
    });

    _checkWin();
  }

  void _onEraseTap() {
    if (selectedRow == null || selectedCol == null) return;
    if (isFixed[selectedRow!][selectedCol!]) return;

    setState(() {
      puzzle[selectedRow!][selectedCol!] = 0;
    });
  }

  void _onHintTap() {
    if (hintsRemaining <= 0) return;
    if (selectedRow == null || selectedCol == null) return;
    if (isFixed[selectedRow!][selectedCol!]) return;

    setState(() {
      puzzle[selectedRow!][selectedCol!] = solution[selectedRow!][selectedCol!];
      hintsRemaining--;
    });

    _checkWin();
  }

  void _checkWin() {
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (puzzle[r][c] != solution[r][c]) return;
      }
    }
    setState(() => isSolved = true);
    _timer?.cancel();
    _showWinDialog();
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Solved!'),
        content: Text('You finished in $formattedTime'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _startNewGame());
            },
            child: const Text('New Puzzle'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent) {
          final key = event.logicalKey;

          if (key == LogicalKeyboardKey.digit1) _onNumberTap(1);
          if (key == LogicalKeyboardKey.digit2) _onNumberTap(2);
          if (key == LogicalKeyboardKey.digit3) _onNumberTap(3);
          if (key == LogicalKeyboardKey.digit4) _onNumberTap(4);
          if (key == LogicalKeyboardKey.digit5) _onNumberTap(5);
          if (key == LogicalKeyboardKey.digit6) _onNumberTap(6);
          if (key == LogicalKeyboardKey.digit7) _onNumberTap(7);
          if (key == LogicalKeyboardKey.digit8) _onNumberTap(8);
          if (key == LogicalKeyboardKey.digit9) _onNumberTap(9);
          if (key == LogicalKeyboardKey.backspace ||
              key == LogicalKeyboardKey.delete) {
            _onEraseTap();
          }

          if (selectedRow != null && selectedCol != null) {
            if (key == LogicalKeyboardKey.arrowUp && selectedRow! > 0) {
              _onCellTap(selectedRow! - 1, selectedCol!);
            }
            if (key == LogicalKeyboardKey.arrowDown && selectedRow! < 8) {
              _onCellTap(selectedRow! + 1, selectedCol!);
            }
            if (key == LogicalKeyboardKey.arrowLeft && selectedCol! > 0) {
              _onCellTap(selectedRow!, selectedCol! - 1);
            }
            if (key == LogicalKeyboardKey.arrowRight && selectedCol! < 8) {
              _onCellTap(selectedRow!, selectedCol! + 1);
            }
          }
        }
        return KeyEventResult.handled;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Sudoku - ${widget.difficulty}'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => setState(() => _startNewGame()),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Column(
              children: [
                const AdBanner(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Time: $formattedTime',
                      style: const TextStyle(fontSize: 16),
                    ),
                    Text(
                      'Hints left: $hintsRemaining',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, constraints) {
                    double gridSize = constraints.maxWidth;
                    return SizedBox(
                      width: gridSize,
                      height: gridSize,
                      child: SudokuGrid(
                        puzzle: puzzle,
                        isFixed: isFixed,
                        selectedRow: selectedRow,
                        selectedCol: selectedCol,
                        onCellTap: _onCellTap,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        NumberPad(
                          onNumberTap: _onNumberTap,
                          onEraseTap: _onEraseTap,
                        ),
                        const SizedBox(height: 4),
                        ElevatedButton.icon(
                          onPressed: _onHintTap,
                          icon: const Icon(Icons.lightbulb_outline, size: 18),
                          label: const Text('Hint'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
