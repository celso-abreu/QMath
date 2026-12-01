import 'package:material_ui/material_ui.dart';

import '../models/game_mode.dart';
import '../services/progress_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_background.dart';
import '../widgets/app_controls.dart';
import '../widgets/app_grouped_list.dart';
import '../widgets/glass_container.dart';
import '../widgets/stat_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.progress});

  final PlayerProgress progress;

  @override
  Widget build(BuildContext context) {
    final brutalBest = progress.bestCorrect[GameMode.brutal.key] ?? 0;
    final percentageBest = progress.bestCorrect[GameMode.percentage.key] ?? 0;
    final achievements = <_AchievementData>[
      _AchievementData(
        'Primeiro acerto',
        'Acerte sua primeira questão.',
        Icons.track_changes_rounded,
        progress.totalCorrect >= 1,
      ),
      _AchievementData(
        'Em ritmo',
        'Alcance 10 acertos seguidos.',
        Icons.local_fire_department_rounded,
        progress.bestStreak >= 10,
      ),
      _AchievementData(
        'Mente afiada',
        'Some 50 acertos em partidas.',
        Icons.psychology_alt_rounded,
        progress.totalCorrect >= 50,
      ),
      _AchievementData(
        'Sobrevivente',
        'Acerte 15 questões no Brutal.',
        Icons.shield_rounded,
        brutalBest >= 15,
      ),
      _AchievementData(
        'Mestre dos %',
        'Acerte 15 questões em Porcentagem.',
        Icons.percent_rounded,
        percentageBest >= 15,
      ),
      _AchievementData(
        'Genius',
        'Acerte 60 questões numa partida Brutal.',
        Icons.workspace_premium_rounded,
        brutalBest >= 60,
      ),
    ];
    final unlockedCount = achievements
        .where((achievement) => achievement.unlocked)
        .length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  key: const PageStorageKey('profile-scroll'),
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    constraints.maxWidth >= 700 ? 28 : 20,
                    18,
                    constraints.maxWidth >= 700 ? 28 : 20,
                    126,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppReveal(
                        child: Text(
                          'Seu progresso',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppReveal(
                        delay: 40,
                        child: _JourneyCard(
                          totalCorrect: progress.totalCorrect,
                        ),
                      ),
                      const SizedBox(height: 14),
                      AppReveal(
                        delay: 80,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: StatCard(
                                value: formatNumber(progress.sessions),
                                label: 'Partidas',
                                icon: Icons.sports_esports_rounded,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: StatCard(
                                value: formatNumber(progress.bestStreak),
                                label: 'Sequência',
                                icon: Icons.local_fire_department_rounded,
                                color: AppTheme.orange,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: StatCard(
                                value: '$unlockedCount/${achievements.length}',
                                label: 'Conquistas',
                                icon: Icons.emoji_events_rounded,
                                color: AppTheme.purple,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 34),
                      const AppSectionHeader(title: 'Recordes por arena'),
                      const SizedBox(height: 15),
                      AppGroupedList(
                        children: GameMode.values.map((mode) {
                          return _RecordRow(
                            mode: mode,
                            correct: progress.bestCorrect[mode.key] ?? 0,
                            score: progress.bestScore[mode.key] ?? 0,
                          );
                        }).toList(growable: false),
                      ),
                      const SizedBox(height: 34),
                      const AppSectionHeader(title: 'Conquistas'),
                      const SizedBox(height: 15),
                      AppGroupedList(
                        children: achievements
                            .map(
                              (achievement) =>
                                  _AchievementRow(data: achievement),
                            )
                            .toList(growable: false),
                      ),
                      const SizedBox(height: 24),
                      const AppSectionHeader(title: 'Partidas recentes'),
                      const SizedBox(height: 15),
                      if (progress.history.isEmpty)
                        const _EmptyHistory()
                      else
                        AppGroupedList(
                          children: progress.history
                              .take(10)
                              .map((record) => _HistoryRow(record: record))
                              .toList(growable: false),
                        ),
                      const SizedBox(height: 22),
                      const _PrivacyNote(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _JourneyCard extends StatelessWidget {
  const _JourneyCard({required this.totalCorrect});

  final int totalCorrect;

  @override
  Widget build(BuildContext context) {
    final nextMilestone = ((totalCorrect ~/ 50) + 1) * 50;
    final previousMilestone = nextMilestone - 50;
    final milestoneProgress =
        ((totalCorrect - previousMilestone) / 50).clamp(0.0, 1.0).toDouble();
    final remaining = nextMilestone - totalCorrect;

    return GlassContainer(
      blur: 16,
      borderRadius: 30,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF142C4B), Color(0xFF075FAF), Color(0xFF58428C)],
      ),
      borderColor: Colors.white.withAlpha(34),
      padding: const EdgeInsets.all(23),
      shadows: const [
        BoxShadow(
          color: Color(0x2E075FAF),
          blurRadius: 28,
          offset: Offset(0, 12),
        ),
      ],
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -50,
            child: Icon(
              Icons.insights_rounded,
              size: 180,
              color: Colors.white.withAlpha(15),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatNumber(totalCorrect),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'acertos valendo recorde',
                style: TextStyle(
                  color: Colors.white.withAlpha(200),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: milestoneProgress,
                  minHeight: 7,
                  color: Colors.white,
                  backgroundColor: Colors.white.withAlpha(38),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Faltam $remaining ${remaining == 1 ? 'acerto' : 'acertos'} para o marco de $nextMilestone.',
                style: TextStyle(
                  color: Colors.white.withAlpha(200),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({
    required this.mode,
    required this.correct,
    required this.score,
  });

  final GameMode mode;
  final int correct;
  final int score;

  @override
  Widget build(BuildContext context) => AppListRow(
    icon: mode.icon,
    iconColor: mode.accent,
    title: mode.title,
    subtitle: score > 0 ? '${formatNumber(score)} pontos' : 'Ainda sem recorde',
    trailing: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '$correct',
          style: TextStyle(
            color: correct > 0 ? mode.accent : context.textSecondary,
            fontSize: 20,
            height: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'acertos',
          style: TextStyle(color: context.textSecondary, fontSize: 10),
        ),
      ],
    ),
  );
}

class _AchievementData {
  const _AchievementData(
    this.title,
    this.description,
    this.icon,
    this.unlocked,
  );

  final String title;
  final String description;
  final IconData icon;
  final bool unlocked;
}

class _AchievementRow extends StatelessWidget {
  const _AchievementRow({required this.data});

  final _AchievementData data;

  @override
  Widget build(BuildContext context) => AppListRow(
    icon: data.unlocked ? data.icon : Icons.lock_outline_rounded,
    title: data.title,
    subtitle: data.description,
    muted: !data.unlocked,
    trailing: data.unlocked
        ? const Icon(
            Icons.check_circle_rounded,
            color: AppTheme.green,
            size: 21,
          )
        : null,
  );
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
    child: Column(
      children: [
        const Icon(
          Icons.history_rounded,
          color: AppTheme.primary,
          size: 30,
        ),
        const SizedBox(height: 14),
        Text(
          'Sua história começa aqui',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          'Conclua uma partida cronometrada para registrar seu primeiro resultado.',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.textSecondary),
        ),
      ],
    ),
  );
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.record});

  final GameRecord record;

  @override
  Widget build(BuildContext context) {
    final mode = GameMode.values.firstWhere(
      (item) => item.key == record.modeKey,
      orElse: () => GameMode.brutal,
    );
    return AppListRow(
      icon: mode.icon,
      iconColor: mode.accent,
      title: mode.title,
      subtitle:
          '${record.correct} acertos · nível ${record.level}\n${formatShortDate(record.finishedAt)}',
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            formatNumber(record.score),
            style: const TextStyle(
              color: AppTheme.primary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            'pontos',
            style: TextStyle(color: context.textSecondary, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.lock_outline_rounded,
          color: context.textSecondary,
          size: 20,
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            'Dados salvos somente neste aparelho.',
            style: TextStyle(
              color: context.textSecondary,
              fontSize: 11,
              height: 1.45,
            ),
          ),
        ),
      ],
    ),
  );
}
