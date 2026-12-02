import 'package:material_ui/material_ui.dart';

import '../services/progress_store.dart';
import 'game_mode.dart';

enum AchievementId {
  firstCorrect,
  streakTen,
  fiftyCorrect,
  brutalFifteen,
  percentageFifteen,
  brutalSixty,
}

class GameAchievement {
  const GameAchievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
  });

  final AchievementId id;
  final String title;
  final String description;
  final IconData icon;

  bool isUnlocked(PlayerProgress progress) {
    final brutalBest = progress.bestCorrect[GameMode.brutal.key] ?? 0;
    final percentageBest =
        progress.bestCorrect[GameMode.percentage.key] ?? 0;
    return switch (id) {
      AchievementId.firstCorrect => progress.totalCorrect >= 1,
      AchievementId.streakTen => progress.bestStreak >= 10,
      AchievementId.fiftyCorrect => progress.totalCorrect >= 50,
      AchievementId.brutalFifteen => brutalBest >= 15,
      AchievementId.percentageFifteen => percentageBest >= 15,
      AchievementId.brutalSixty => brutalBest >= 60,
    };
  }
}

const gameAchievements = <GameAchievement>[
  GameAchievement(
    id: AchievementId.firstCorrect,
    title: 'Primeiro acerto',
    description: 'Acerte sua primeira questão.',
    icon: Icons.track_changes_rounded,
  ),
  GameAchievement(
    id: AchievementId.streakTen,
    title: 'Em ritmo',
    description: 'Alcance 10 acertos seguidos.',
    icon: Icons.local_fire_department_rounded,
  ),
  GameAchievement(
    id: AchievementId.fiftyCorrect,
    title: 'Mente afiada',
    description: 'Some 50 acertos em partidas.',
    icon: Icons.psychology_alt_rounded,
  ),
  GameAchievement(
    id: AchievementId.brutalFifteen,
    title: 'Sobrevivente',
    description: 'Acerte 15 questões no Brutal.',
    icon: Icons.shield_rounded,
  ),
  GameAchievement(
    id: AchievementId.percentageFifteen,
    title: 'Mestre dos %',
    description: 'Acerte 15 questões em Porcentagem.',
    icon: Icons.percent_rounded,
  ),
  GameAchievement(
    id: AchievementId.brutalSixty,
    title: 'Genius',
    description: 'Acerte 60 questões numa partida Brutal.',
    icon: Icons.workspace_premium_rounded,
  ),
];

List<GameAchievement> newlyUnlockedAchievements(
  PlayerProgress before,
  PlayerProgress after,
) => gameAchievements
    .where(
      (achievement) =>
          !achievement.isUnlocked(before) && achievement.isUnlocked(after),
    )
    .toList(growable: false);
