import 'package:flutter/services.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../logic/sudoku_generator.dart';
import '../logic/stats_service.dart';
import '../logic/saved_game.dart';
import '../widgets/sudoku_grid.dart';
import '../widgets/number_pad.dart';
import '../widgets/ad_banner.dart';

class GameScreen extends StatefulWidget {
  final String difficulty;

  /// When set, the game resumes from this snapshot instead of dealing a
  /// new puzzle.
  final SavedGame? resume;

  const GameScreen({super.key, required this.difficulty, this.resume});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with WidgetsBindingObserver {
  static const int maxMistakes = 5;

  late SudokuGenerator generator;
  late List<List<int>> puzzle;
  late List<List<int>> solution;
  late List<List<bool>> isFixed;
  late List<List<Set<int>>> notes;
  bool notesMode = false;

  int? selectedRow;
  int? selectedCol;

  Timer? _timer;
  int _secondsElapsed = 0;
  int hintsRemaining = 3;
  bool isSolved = false;

  // Strikes count toward the 5-mistake prompt and reset if the player
  // chooses Continue; total mistakes keep accumulating for the stats page.
  int _mistakeStrikes = 0;
  int _totalMistakes = 0;

  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.resume != null) {
      _restoreGame(widget.resume!);
    } else {
      _startNewGame();
    }
  }

  /// Pause the clock (and save) when the app goes to the background;
  /// restart it when the player comes back.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _timer?.cancel();
      _saveGame();
    } else if (state == AppLifecycleState.resumed && !isSolved) {
      if (_timer == null || !_timer!.isActive) _startTimer();
    }
  }

  void _restoreGame(SavedGame saved) {
    puzzle = [for (final row in saved.puzzle) [...row]];
    solution = [for (final row in saved.solution) [...row]];
    isFixed = [for (final row in saved.isFixed) [...row]];
    notes = [
      for (final row in saved.notes) [for (final cell in row) {...cell}]
    ];
    _secondsElapsed = saved.secondsElapsed;
    hintsRemaining = saved.hintsRemaining;
    _mistakeStrikes = saved.mistakeStrikes;
    _totalMistakes = saved.totalMistakes;
    notesMode = false;
    isSolved = false;
    _startTimer();
  }

  /// Persist the current board so the game can be resumed later. Called
  /// after every move and whenever the player leaves.
  void _saveGame() {
    if (isSolved) return;
    SavedGame(
      difficulty: widget.difficulty,
      puzzle: puzzle,
      solution: solution,
      isFixed: isFixed,
      notes: notes,
      secondsElapsed: _secondsElapsed,
      hintsRemaining: hintsRemaining,
      mistakeStrikes: _mistakeStrikes,
      totalMistakes: _totalMistakes,
    ).save();
  }

  void _startNewGame() {
    generator = SudokuGenerator();
    solution = generator.solution;
    puzzle = generator.generatePuzzle(widget.difficulty);
    isFixed = List.generate(
      9,
      (r) => List.generate(9, (c) => puzzle[r][c] != 0),
    );
    notes = List.generate(
      9,
      (r) => List.generate(9, (c) => <int>{}),
    );
    notesMode = false;
    _secondsElapsed = 0;
    hintsRemaining = 3;
    isSolved = false;
    _mistakeStrikes = 0;
    _totalMistakes = 0;
    selectedRow = null;
    selectedCol = null;
    _timer?.cancel();
    _startTimer();
    _saveGame();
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

  /// True for every non-fixed cell whose entered value doesn't match the
  /// solution — these render red in the grid.
  List<List<bool>> get isWrong => List.generate(
        9,
        (r) => List.generate(
          9,
          (c) =>
              !isFixed[r][c] &&
              puzzle[r][c] != 0 &&
              puzzle[r][c] != solution[r][c],
        ),
      );

  void _onCellTap(int row, int col) {
    if (isFixed[row][col]) return;
    _focusNode.requestFocus();
    setState(() {
      selectedRow = row;
      selectedCol = col;
    });
  }

  void _onNumberTap(int number) {
    if (isSolved) return;
    // Input is paused while the 5-mistake dialog is waiting for an answer.
    if (_mistakeStrikes >= maxMistakes) return;
    if (selectedRow == null || selectedCol == null) return;
    if (isFixed[selectedRow!][selectedCol!]) return;

    // In notes mode, digits toggle pencil marks in empty cells and never
    // count as guesses.
    if (notesMode) {
      if (puzzle[selectedRow!][selectedCol!] != 0) return;
      setState(() {
        final cellNotes = notes[selectedRow!][selectedCol!];
        cellNotes.contains(number)
            ? cellNotes.remove(number)
            : cellNotes.add(number);
      });
      _saveGame();
      return;
    }

    // Re-entering the value already in the cell is not a new attempt.
    if (puzzle[selectedRow!][selectedCol!] == number) return;

    final bool isMistake = number != solution[selectedRow!][selectedCol!];

    setState(() {
      puzzle[selectedRow!][selectedCol!] = number;
      notes[selectedRow!][selectedCol!].clear();
      if (isMistake) {
        _mistakeStrikes++;
        _totalMistakes++;
      } else {
        _clearPeerNotes(selectedRow!, selectedCol!, number);
      }
    });

    _saveGame();

    if (isMistake && _mistakeStrikes >= maxMistakes) {
      _showMistakeLimitDialog();
      return;
    }

    _checkWin();
  }

  void _onEraseTap() {
    if (selectedRow == null || selectedCol == null) return;
    if (isFixed[selectedRow!][selectedCol!]) return;

    setState(() {
      if (puzzle[selectedRow!][selectedCol!] != 0) {
        puzzle[selectedRow!][selectedCol!] = 0;
      } else {
        notes[selectedRow!][selectedCol!].clear();
      }
    });
    _saveGame();
  }

  /// After a correct entry, drop that digit from the notes of every cell
  /// sharing the row, column, or 3x3 box.
  void _clearPeerNotes(int row, int col, int number) {
    for (int i = 0; i < 9; i++) {
      notes[row][i].remove(number);
      notes[i][col].remove(number);
    }
    final boxRow = (row ~/ 3) * 3;
    final boxCol = (col ~/ 3) * 3;
    for (int r = boxRow; r < boxRow + 3; r++) {
      for (int c = boxCol; c < boxCol + 3; c++) {
        notes[r][c].remove(number);
      }
    }
  }

  void _onHintTap() {
    if (hintsRemaining <= 0) return;
    if (selectedRow == null || selectedCol == null) return;
    if (isFixed[selectedRow!][selectedCol!]) return;

    setState(() {
      puzzle[selectedRow!][selectedCol!] = solution[selectedRow!][selectedCol!];
      notes[selectedRow!][selectedCol!].clear();
      _clearPeerNotes(
          selectedRow!, selectedCol!, puzzle[selectedRow!][selectedCol!]);
      hintsRemaining--;
    });

    _saveGame();
    _checkWin();
  }

  void _showMistakeLimitDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('5 mistakes!'),
        content: const Text(
          'You\'ve made 5 incorrect attempts. '
          'Keep going, or restart with a fresh puzzle?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _mistakeStrikes = 0);
              _saveGame();
            },
            child: const Text('Continue'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _startNewGame());
            },
            child: const Text('Restart'),
          ),
        ],
      ),
    );
  }

  void _checkWin() {
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (puzzle[r][c] != solution[r][c]) return;
      }
    }
    setState(() => isSolved = true);
    _timer?.cancel();
    SavedGame.clear();
    _recordWinAndCelebrate();
  }

  Future<void> _recordWinAndCelebrate() async {
    final isNewBest = await StatsService.recordCompletedGame(
      difficulty: widget.difficulty,
      seconds: _secondsElapsed,
      mistakes: _totalMistakes,
    );
    if (!mounted) return;
    _showWinDialog(isNewBest);
  }

  void _showWinDialog(bool isNewBest) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isNewBest ? 'New best time!' : 'Solved!'),
        content: Text(
          'You finished in $formattedTime '
          'with $_totalMistakes incorrect ${_totalMistakes == 1 ? 'attempt' : 'attempts'}.'
          '${isNewBest ? '\n\nThat\'s your fastest ${widget.difficulty} solve yet!' : ''}',
        ),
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
    // Save on the way out so the clock stops where the player left it.
    _saveGame();
    WidgetsBinding.instance.removeObserver(this);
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
          if (key == LogicalKeyboardKey.keyN) {
            setState(() => notesMode = !notesMode);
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
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Time: $formattedTime',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Mistakes: $_mistakeStrikes/$maxMistakes',
                          style: TextStyle(
                            fontSize: 16,
                            color: _mistakeStrikes > 0 ? Colors.red : null,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Hints left: $hintsRemaining',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // The grid takes whatever space remains and stays square,
                // shrinking on short screens so nothing ever scrolls.
                Expanded(
                  child: Center(
                    child: SudokuGrid(
                      puzzle: puzzle,
                      isFixed: isFixed,
                      isWrong: isWrong,
                      notes: notes,
                      selectedRow: selectedRow,
                      selectedCol: selectedCol,
                      onCellTap: _onCellTap,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                NumberPad(onNumberTap: _onNumberTap),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Tooltip(
                          message: 'Erase',
                          child: ElevatedButton(
                            onPressed: _onEraseTap,
                            child: const Icon(Icons.backspace_outlined),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Tooltip(
                          message: notesMode ? 'Notes: on' : 'Notes: off',
                          child: ElevatedButton(
                            onPressed: () =>
                                setState(() => notesMode = !notesMode),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  notesMode ? Colors.blue.shade100 : null,
                            ),
                            child: Icon(
                                notesMode ? Icons.edit : Icons.edit_outlined),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Tooltip(
                          message: 'Hint',
                          child: ElevatedButton(
                            onPressed: _onHintTap,
                            child: const Icon(Icons.lightbulb_outline),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
