import 'package:material_ui/material_ui.dart';

import '../models/game_mode.dart';
import '../services/progress_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_background.dart';
import '../widgets/app_controls.dart';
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Seu progresso',
                              style: Theme.of(context).textTheme.headlineLarge,
                            ),
                            const SizedBox(height: 9),
                            Text(
                              'Cada resposta conta. Veja até onde você já chegou.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: context.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppReveal(
                        delay: 40,
                        child: _JourneyCard(
                          totalCorrect: progress.totalCorrect,
                          unlocked: unlockedCount,
                          totalAchievements: achievements.length,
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
                      const AppSectionHeader(
                        title: 'Recordes por arena',
                        subtitle: 'Seu melhor desempenho em cada modalidade.',
                      ),
                      const SizedBox(height: 15),
                      GridView.builder(
                        itemCount: GameMode.values.length,
                        shrinkWrap: true,
                        primary: false,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: constraints.maxWidth >= 680 ? 2 : 1,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 82,
                        ),
                        itemBuilder: (context, index) {
                          final mode = GameMode.values[index];
                          return _RecordCard(
                            mode: mode,
                            correct: progress.bestCorrect[mode.key] ?? 0,
                            score: progress.bestScore[mode.key] ?? 0,
                          );
                        },
                      ),
                      const SizedBox(height: 34),
                      AppSectionHeader(
                        title: 'Conquistas',
                        subtitle:
                            '$unlockedCount de ${achievements.length} desbloqueadas. Continue evoluindo.',
                      ),
                      const SizedBox(height: 15),
                      ...achievements.map(
                        (achievement) => _AchievementCard(data: achievement),
                      ),
                      const SizedBox(height: 24),
                      const AppSectionHeader(
                        title: 'Partidas recentes',
                        subtitle: 'As últimas sessões salvas neste aparelho.',
                      ),
                      const SizedBox(height: 15),
                      if (progress.history.isEmpty)
                        const _EmptyHistory()
                      else
                        ...progress.history.take(10).map(
                          (record) => _HistoryCard(record: record),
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
  const _JourneyCard({
    required this.totalCorrect,
    required this.unlocked,
    required this.totalAchievements,
  });

  final int totalCorrect;
  final int unlocked;
  final int totalAchievements;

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
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  const AppPill(
                    label: 'SUA JORNADA',
                    icon: Icons.auto_awesome_rounded,
                    onDark: true,
                  ),
                  AppPill(
                    label: '$unlocked/$totalAchievements conquistas',
                    icon: Icons.emoji_events_rounded,
                    onDark: true,
                  ),
                ],
              ),
              const SizedBox(height: 24),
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
                'acertos em partidas valendo recorde',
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

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.mode,
    required this.correct,
    required this.score,
  });

  final GameMode mode;
  final int correct;
  final int score;

  @override
  Widget build(BuildContext context) => GlassContainer(
    blur: 0,
    opacity: context.isDarkTheme ? 0.68 : 0.78,
    borderRadius: 20,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    shadows: const [],
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: mode.accent.withAlpha(24),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(mode.icon, color: mode.accent, size: 21),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                mode.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                score > 0 ? '${formatNumber(score)} pontos' : 'Ainda sem recorde',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: context.textSecondary, fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$correct',
              style: TextStyle(
                color: correct > 0 ? mode.accent : context.textSecondary,
                fontSize: 22,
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

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.data});

  final _AchievementData data;

  @override
  Widget build(BuildContext context) {
    final tint = data.unlocked ? AppTheme.primary : context.textSecondary;
    return GlassContainer(
      blur: 0,
      opacity: data.unlocked ? 0.78 : 0.48,
      margin: const EdgeInsets.only(bottom: 10),
      borderRadius: 20,
      borderColor: data.unlocked
          ? AppTheme.primary.withAlpha(30)
          : context.hairline,
      padding: const EdgeInsets.all(14),
      shadows: const [],
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: data.unlocked
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF39A0FF), AppTheme.primary],
                    )
                  : null,
              color: data.unlocked ? null : context.textSecondary.withAlpha(16),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              data.unlocked ? data.icon : Icons.lock_outline_rounded,
              color: data.unlocked ? Colors.white : tint,
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: TextStyle(
                    color: data.unlocked
                        ? context.textPrimary
                        : context.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data.description,
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (data.unlocked) ...[
            const SizedBox(width: 8),
            const Icon(
              Icons.check_circle_rounded,
              color: AppTheme.green,
              size: 21,
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) => GlassContainer(
    blur: 0,
    opacity: context.isDarkTheme ? 0.58 : 0.68,
    borderRadius: 22,
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
    shadows: const [],
    child: Column(
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: AppTheme.primary.withAlpha(20),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(
            Icons.history_rounded,
            color: AppTheme.primary,
            size: 27,
          ),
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

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.record});

  final GameRecord record;

  @override
  Widget build(BuildContext context) {
    final mode = GameMode.values.firstWhere(
      (item) => item.key == record.modeKey,
      orElse: () => GameMode.brutal,
    );
    return GlassContainer(
      blur: 0,
      opacity: context.isDarkTheme ? 0.64 : 0.74,
      margin: const EdgeInsets.only(bottom: 10),
      borderRadius: 20,
      padding: const EdgeInsets.all(14),
      shadows: const [],
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: mode.accent.withAlpha(22),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(mode.icon, color: mode.accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mode.title,
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${record.correct} acertos · nível ${record.level}\n${formatShortDate(record.finishedAt)}',
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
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
        ],
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.textSecondary.withAlpha(12),
      borderRadius: BorderRadius.circular(18),
    ),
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
            'Privacidade por padrão: seus dados ficam somente neste aparelho. A aparência clara ou escura acompanha a configuração do sistema.',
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
