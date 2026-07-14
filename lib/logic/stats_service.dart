import 'package:shared_preferences/shared_preferences.dart';

/// Stores lifetime gameplay stats on the device.
///
/// Averages are derived from three running totals, so nothing needs to be
/// recalculated over past games: completed count, total seconds, total
/// mistakes.
class StatsService {
  static const _keyCompleted = 'stats_completed';
  static const _keyTotalSeconds = 'stats_total_seconds';
  static const _keyTotalMistakes = 'stats_total_mistakes';

  /// Call once when a puzzle is solved.
  static Future<void> recordCompletedGame({
    required int seconds,
    required int mistakes,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyCompleted, (prefs.getInt(_keyCompleted) ?? 0) + 1);
    await prefs.setInt(
        _keyTotalSeconds, (prefs.getInt(_keyTotalSeconds) ?? 0) + seconds);
    await prefs.setInt(
        _keyTotalMistakes, (prefs.getInt(_keyTotalMistakes) ?? 0) + mistakes);
  }

  static Future<GameStats> load() async {
    final prefs = await SharedPreferences.getInstance();
    return GameStats(
      completed: prefs.getInt(_keyCompleted) ?? 0,
      totalSeconds: prefs.getInt(_keyTotalSeconds) ?? 0,
      totalMistakes: prefs.getInt(_keyTotalMistakes) ?? 0,
    );
  }

  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCompleted);
    await prefs.remove(_keyTotalSeconds);
    await prefs.remove(_keyTotalMistakes);
  }
}

class GameStats {
  final int completed;
  final int totalSeconds;
  final int totalMistakes;

  const GameStats({
    required this.completed,
    required this.totalSeconds,
    required this.totalMistakes,
  });

  double get averageSeconds => completed == 0 ? 0 : totalSeconds / completed;

  double get averageMistakes => completed == 0 ? 0 : totalMistakes / completed;

  String get formattedAverageTime {
    if (completed == 0) return '--:--';
    final avg = averageSeconds.round();
    final minutes = avg ~/ 60;
    final seconds = avg % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
