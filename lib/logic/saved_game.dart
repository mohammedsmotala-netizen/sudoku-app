import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A snapshot of an in-progress game, persisted on the device so the player
/// can leave the game (or close the app) and pick up where they left off.
class SavedGame {
  final String difficulty;
  final List<List<int>> puzzle;
  final List<List<int>> solution;
  final List<List<bool>> isFixed;
  final List<List<Set<int>>> notes;
  final int secondsElapsed;
  final int hintsRemaining;
  final int mistakeStrikes;
  final int totalMistakes;

  const SavedGame({
    required this.difficulty,
    required this.puzzle,
    required this.solution,
    required this.isFixed,
    required this.notes,
    required this.secondsElapsed,
    required this.hintsRemaining,
    required this.mistakeStrikes,
    required this.totalMistakes,
  });

  static const _key = 'saved_game';

  static String _gridToString(List<List<int>> g) =>
      g.expand((row) => row).join();

  static List<List<int>> _gridFromString(String s) => List.generate(
      9, (r) => List.generate(9, (c) => int.parse(s[r * 9 + c])));

  Map<String, dynamic> toJson() => {
        'difficulty': difficulty,
        'puzzle': _gridToString(puzzle),
        'solution': _gridToString(solution),
        'fixed': isFixed.expand((row) => row).map((b) => b ? '1' : '0').join(),
        'notes': [
          for (var r = 0; r < 9; r++)
            for (var c = 0; c < 9; c++) notes[r][c].join()
        ],
        'seconds': secondsElapsed,
        'hints': hintsRemaining,
        'strikes': mistakeStrikes,
        'totalMistakes': totalMistakes,
      };

  factory SavedGame.fromJson(Map<String, dynamic> json) {
    final fixed = json['fixed'] as String;
    final noteStrings = (json['notes'] as List).cast<String>();
    return SavedGame(
      difficulty: json['difficulty'] as String,
      puzzle: _gridFromString(json['puzzle'] as String),
      solution: _gridFromString(json['solution'] as String),
      isFixed: List.generate(
          9, (r) => List.generate(9, (c) => fixed[r * 9 + c] == '1')),
      notes: List.generate(
          9,
          (r) => List.generate(
              9,
              (c) => noteStrings[r * 9 + c]
                  .split('')
                  .map(int.parse)
                  .toSet())),
      secondsElapsed: json['seconds'] as int,
      hintsRemaining: json['hints'] as int,
      mistakeStrikes: json['strikes'] as int,
      totalMistakes: json['totalMistakes'] as int,
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(toJson()));
  }

  static Future<SavedGame?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      return SavedGame.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // A corrupt or outdated save should never break the app.
      await prefs.remove(_key);
      return null;
    }
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
