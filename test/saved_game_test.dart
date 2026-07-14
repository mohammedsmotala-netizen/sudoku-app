import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sudoku_app/logic/saved_game.dart';
import 'package:sudoku_app/screens/game_screen.dart';
import 'package:sudoku_app/screens/home_screen.dart';

SavedGame _sampleGame() {
  final puzzle = List.generate(9, (r) => List.generate(9, (c) => (r + c) % 10));
  final solution =
      List.generate(9, (r) => List.generate(9, (c) => (r * c) % 9 + 1));
  return SavedGame(
    difficulty: 'Medium',
    puzzle: puzzle,
    solution: solution,
    isFixed: List.generate(9, (r) => List.generate(9, (c) => c.isEven)),
    notes: List.generate(
        9, (r) => List.generate(9, (c) => c == 0 ? {1, 5, 9} : <int>{})),
    secondsElapsed: 245,
    hintsRemaining: 2,
    mistakeStrikes: 1,
    totalMistakes: 3,
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saved game survives a save/load round trip', () async {
    final original = _sampleGame();
    await original.save();
    final loaded = await SavedGame.load();

    expect(loaded, isNotNull);
    expect(loaded!.difficulty, 'Medium');
    expect(loaded.puzzle, original.puzzle);
    expect(loaded.solution, original.solution);
    expect(loaded.isFixed, original.isFixed);
    expect(loaded.notes, original.notes);
    expect(loaded.secondsElapsed, 245);
    expect(loaded.hintsRemaining, 2);
    expect(loaded.mistakeStrikes, 1);
    expect(loaded.totalMistakes, 3);
  });

  test('clear removes the saved game and corrupt saves load as null',
      () async {
    await _sampleGame().save();
    await SavedGame.clear();
    expect(await SavedGame.load(), isNull);

    SharedPreferences.setMockInitialValues({'saved_game': 'not json'});
    expect(await SavedGame.load(), isNull);
  });

  testWidgets('game screen resumes from a saved game with the clock intact',
      (tester) async {
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final saved = _sampleGame();
    await tester.pumpWidget(MaterialApp(
        home: GameScreen(difficulty: saved.difficulty, resume: saved)));
    await tester.pump();

    final dynamic state = tester.state(find.byType(GameScreen));
    expect(state.puzzle, saved.puzzle);
    expect(state.solution, saved.solution);
    expect(state.notes[0][0], {1, 5, 9});
    expect(state.hintsRemaining, 2);
    // 245 seconds = 04:05, shown immediately on resume.
    expect(find.text('Time: 04:05'), findsOneWidget);
    expect(find.text('Mistakes: 1/5'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('leaving the game persists progress', (tester) async {
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
        const MaterialApp(home: GameScreen(difficulty: 'Easy')));
    await tester.pump();

    // Unmounting the screen (like pressing back) triggers the save.
    await tester.pumpWidget(const SizedBox());
    await tester.pump();

    final saved = await SavedGame.load();
    expect(saved, isNotNull);
    expect(saved!.difficulty, 'Easy');
  });

  testWidgets('home screen offers to resume when a saved game exists',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'seen_ad_note': true,
      'saved_game': jsonEncode(_sampleGame().toJson()),
    });

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Resume Medium game'), findsOneWidget);
  });
}
