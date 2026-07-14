import 'package:shared_preferences/shared_preferences.dart';

/// Stores lifetime gameplay stats on the device, tracked separately for
/// each difficulty level.
///
/// Averages are derived from running totals, so nothing needs to be
/// recalculated over past games: completed count, total seconds, total
/// mistakes, plus the best (lowest) solve time.
class StatsService {
  static const List<String> difficulties = ['Easy', 'Medium', 'Hard'];

  static String _key(String difficulty, String field) =>
      'stats_${difficulty.toLowerCase()}_$field';

  /// Call once when a puzzle is solved. Returns true when [seconds] set a
  /// new best time for that difficulty.
  static Future<bool> recordCompletedGame({
    required String difficulty,
    required int seconds,
    required int mistakes,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    Future<void> bump(String field, int amount) => prefs.setInt(
        _key(difficulty, field),
        (prefs.getInt(_key(difficulty, field)) ?? 0) + amount);

    await bump('completed', 1);
    await bump('seconds', seconds);
    await bump('mistakes', mistakes);

    final bestKey = _key(difficulty, 'best');
    final currentBest = prefs.getInt(bestKey);
    final isNewBest = currentBest == null || seconds < currentBest;
    if (isNewBest) await prefs.setInt(bestKey, seconds);
    return isNewBest;
  }

  /// Stats for every difficulty, keyed by difficulty name.
  static Future<Map<String, DifficultyStats>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      for (final d in difficulties)
        d: DifficultyStats(
          completed: prefs.getInt(_key(d, 'completed')) ?? 0,
          totalSeconds: prefs.getInt(_key(d, 'seconds')) ?? 0,
          totalMistakes: prefs.getInt(_key(d, 'mistakes')) ?? 0,
          bestSeconds: prefs.getInt(_key(d, 'best')),
        ),
    };
  }

  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    for (final d in difficulties) {
      for (final field in ['completed', 'seconds', 'mistakes', 'best']) {
        await prefs.remove(_key(d, field));
      }
    }
  }

  static String formatSeconds(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class DifficultyStats {
  final int completed;
  final int totalSeconds;
  final int totalMistakes;
  final int? bestSeconds;

  const DifficultyStats({
    required this.completed,
    required this.totalSeconds,
    required this.totalMistakes,
    required this.bestSeconds,
  });

  double get averageSeconds => completed == 0 ? 0 : totalSeconds / completed;

  double get averageMistakes => completed == 0 ? 0 : totalMistakes / completed;

  String get formattedBestTime =>
      bestSeconds == null ? '--:--' : StatsService.formatSeconds(bestSeconds!);

  String get formattedAverageTime => completed == 0
      ? '--:--'
      : StatsService.formatSeconds(averageSeconds.round());

  String get formattedAverageMistakes =>
      completed == 0 ? '--' : averageMistakes.toStringAsFixed(1);
}
