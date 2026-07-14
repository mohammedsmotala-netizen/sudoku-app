import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sudoku_app/logic/stats_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('fresh stats are all zero for every difficulty', () async {
    final stats = await StatsService.load();
    for (final d in StatsService.difficulties) {
      expect(stats[d]!.completed, 0);
      expect(stats[d]!.averageSeconds, 0);
      expect(stats[d]!.averageMistakes, 0);
      expect(stats[d]!.bestSeconds, isNull);
      expect(stats[d]!.formattedBestTime, '--:--');
      expect(stats[d]!.formattedAverageTime, '--:--');
    }
  });

  test('recording games accumulates per difficulty', () async {
    await StatsService.recordCompletedGame(
        difficulty: 'Easy', seconds: 120, mistakes: 2);
    await StatsService.recordCompletedGame(
        difficulty: 'Easy', seconds: 240, mistakes: 4);
    await StatsService.recordCompletedGame(
        difficulty: 'Hard', seconds: 600, mistakes: 1);

    final stats = await StatsService.load();
    expect(stats['Easy']!.completed, 2);
    expect(stats['Easy']!.averageSeconds, 180);
    expect(stats['Easy']!.averageMistakes, 3);
    expect(stats['Easy']!.formattedAverageTime, '03:00');
    expect(stats['Hard']!.completed, 1);
    expect(stats['Hard']!.averageSeconds, 600);
    expect(stats['Medium']!.completed, 0);
  });

  test('best time only improves and is per difficulty', () async {
    final first = await StatsService.recordCompletedGame(
        difficulty: 'Easy', seconds: 200, mistakes: 0);
    expect(first, isTrue); // first solve is always a best

    final slower = await StatsService.recordCompletedGame(
        difficulty: 'Easy', seconds: 300, mistakes: 0);
    expect(slower, isFalse);

    final faster = await StatsService.recordCompletedGame(
        difficulty: 'Easy', seconds: 150, mistakes: 0);
    expect(faster, isTrue);

    final stats = await StatsService.load();
    expect(stats['Easy']!.bestSeconds, 150);
    expect(stats['Easy']!.formattedBestTime, '02:30');
    expect(stats['Medium']!.bestSeconds, isNull);
  });

  test('reset clears every difficulty', () async {
    await StatsService.recordCompletedGame(
        difficulty: 'Easy', seconds: 60, mistakes: 1);
    await StatsService.recordCompletedGame(
        difficulty: 'Medium', seconds: 90, mistakes: 2);
    await StatsService.reset();

    final stats = await StatsService.load();
    for (final d in StatsService.difficulties) {
      expect(stats[d]!.completed, 0);
      expect(stats[d]!.bestSeconds, isNull);
    }
  });
}
