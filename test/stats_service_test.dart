import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sudoku_app/logic/stats_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('fresh stats are all zero', () async {
    final stats = await StatsService.load();
    expect(stats.completed, 0);
    expect(stats.averageSeconds, 0);
    expect(stats.averageMistakes, 0);
    expect(stats.formattedAverageTime, '--:--');
  });

  test('recording games accumulates and averages correctly', () async {
    await StatsService.recordCompletedGame(seconds: 120, mistakes: 2);
    await StatsService.recordCompletedGame(seconds: 240, mistakes: 4);

    final stats = await StatsService.load();
    expect(stats.completed, 2);
    expect(stats.averageSeconds, 180);
    expect(stats.averageMistakes, 3);
    expect(stats.formattedAverageTime, '03:00');
  });

  test('reset clears everything', () async {
    await StatsService.recordCompletedGame(seconds: 60, mistakes: 1);
    await StatsService.reset();

    final stats = await StatsService.load();
    expect(stats.completed, 0);
    expect(stats.totalSeconds, 0);
    expect(stats.totalMistakes, 0);
  });
}
