import '../services/progress_store.dart';
import 'game_mode.dart';

class WeeklyGoal {
  const WeeklyGoal({required this.challengeCount, required this.totalScore});

  static const targetChallenges = 3;

  final int challengeCount;
  final int totalScore;

  factory WeeklyGoal.fromProgress(PlayerProgress progress, DateTime now) {
    final localNow = now.toLocal();
    final today = DateTime(localNow.year, localNow.month, localNow.day);
    final start = today.subtract(Duration(days: localNow.weekday - 1));
    final end = start.add(const Duration(days: 7));
    final records = progress.history.where((record) {
      final date = record.finishedAt.toLocal();
      return !date.isBefore(start) && date.isBefore(end);
    });
    return WeeklyGoal(
      challengeCount: records.length,
      totalScore: records.fold(0, (sum, record) => sum + record.score),
    );
  }

  int get remaining =>
      (targetChallenges - challengeCount).clamp(0, targetChallenges).toInt();
  double get progress => (challengeCount / targetChallenges).clamp(0.0, 1.0).toDouble();
  bool get isComplete => challengeCount >= targetChallenges;
}

class RankingEntry {
  const RankingEntry({
    required this.position,
    required this.record,
    required this.mode,
  });

  final int position;
  final GameRecord record;
  final GameMode mode;
}

List<RankingEntry> buildRanking(
  PlayerProgress progress, {
  GameMode? filter,
  int limit = 20,
}) {
  assert(limit > 0);
  final records = progress.history
      .where((record) => filter == null || record.modeKey == filter.key)
      .toList();
  records.sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    if (byScore != 0) return byScore;
    final byCorrect = b.correct.compareTo(a.correct);
    if (byCorrect != 0) return byCorrect;
    final byStreak = b.streak.compareTo(a.streak);
    if (byStreak != 0) return byStreak;
    return b.finishedAt.compareTo(a.finishedAt);
  });

  return records.take(limit).toList().asMap().entries.map((entry) {
    final record = entry.value;
    return RankingEntry(
      position: entry.key + 1,
      record: record,
      mode: GameMode.values.firstWhere(
        (mode) => mode.key == record.modeKey,
        orElse: () => GameMode.brutal,
      ),
    );
  }).toList(growable: false);
}
