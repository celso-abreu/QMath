import 'package:flutter_test/flutter_test.dart';
import 'package:qmath/models/achievement.dart';
import 'package:qmath/models/game_mode.dart';
import 'package:qmath/services/progress_store.dart';

void main() {
  test('anuncia apenas conquistas novas', () {
    const before = PlayerProgress();
    final after = PlayerProgress(
      totalCorrect: 15,
      bestStreak: 15,
      bestCorrect: {GameMode.brutal.key: 15},
    );

    final unlocked = newlyUnlockedAchievements(before, after);
    expect(
      unlocked.map((achievement) => achievement.id),
      containsAll([
        AchievementId.firstCorrect,
        AchievementId.streakTen,
        AchievementId.brutalFifteen,
      ]),
    );
    expect(newlyUnlockedAchievements(after, after), isEmpty);
    expect(
      newlyUnlockedAchievements(before, after)
          .where((achievement) => achievement.id == AchievementId.fiftyCorrect),
      isEmpty,
    );
  });
}
