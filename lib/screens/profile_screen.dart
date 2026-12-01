import 'package:material_ui/material_ui.dart';

import '../models/achievement.dart';
import '../models/game_mode.dart';
import '../services/auth_service.dart';
import '../services/progress_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_background.dart';
import '../widgets/app_controls.dart';
import '../widgets/app_dialog.dart';
import '../widgets/app_grouped_list.dart';
import '../widgets/glass_container.dart';
import '../widgets/stat_card.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.progress,
    this.authService,
  });

  final PlayerProgress progress;
  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    final unlockedCount = gameAchievements
        .where((achievement) => achievement.isUnlocked(progress))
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
                  padding: EdgeInsets.fromLTRB(
                    constraints.maxWidth >= 700 ? 28 : 20,
                    18,
                    constraints.maxWidth >= 700 ? 28 : 20,
                    126,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Seu progresso',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Sua evolução, recordes e conquistas em um só lugar.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.textSecondary,
                        ),
                      ),
                      if (authService != null) ...[
                        const SizedBox(height: 24),
                        _AccountSection(auth: authService!),
                      ],
                      const SizedBox(height: 24),
                      _JourneyCard(totalCorrect: progress.totalCorrect),
                      const SizedBox(height: 14),
                      StatCardGroup(
                        children: [
                          StatCard(
                            value: formatNumber(progress.sessions),
                            label: 'Partidas',
                            icon: Icons.sports_esports_rounded,
                          ),
                          StatCard(
                            value: formatNumber(progress.bestStreak),
                            label: 'Sequência',
                            icon: Icons.local_fire_department_rounded,
                            color: AppTheme.orange,
                          ),
                          StatCard(
                            value: '$unlockedCount/${gameAchievements.length}',
                            label: 'Conquistas',
                            icon: Icons.emoji_events_rounded,
                            color: AppTheme.purple,
                          ),
                        ],
                      ),
                      const SizedBox(height: 34),
                      const AppSectionHeader(
                        title: 'Recordes por arena',
                        subtitle: 'Seus melhores desafios cronometrados.',
                      ),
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
                      AppSectionHeader(
                        title: 'Conquistas',
                        trailing: AppPill(
                          label: '$unlockedCount/${gameAchievements.length}',
                          icon: Icons.emoji_events_rounded,
                          color: AppTheme.orange,
                        ),
                      ),
                      const SizedBox(height: 15),
                      AppGroupedList(
                        children: gameAchievements
                            .map(
                              (achievement) => _AchievementRow(
                                data: achievement,
                                unlocked: achievement.isUnlocked(progress),
                              ),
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

class _AccountSection extends StatefulWidget {
  const _AccountSection({required this.auth});

  final AuthService auth;

  @override
  State<_AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends State<_AccountSection> {
  bool _signingOut = false;

  Future<void> _openAuth() async {
    await Navigator.of(context).push<bool>(
      AppPageRoute<bool>(page: AuthScreen(auth: widget.auth)),
    );
  }

  Future<void> _signOut() async {
    if (_signingOut) return;
    final confirmed = await showAppDialog<bool>(
      context: context,
      title: 'Sair da conta?',
      message: 'Seu progresso local não será apagado. Você poderá entrar novamente com o mesmo e-mail.',
      icon: Icons.logout_rounded,
      primaryLabel: 'Sair',
      primaryValue: true,
      secondaryLabel: 'Cancelar',
      secondaryValue: false,
      accent: AppTheme.red,
    );
    if (confirmed != true || !mounted) return;
    setState(() => _signingOut = true);
    try {
      await widget.auth.signOut();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(const SnackBar(content: Text('Você saiu da conta.')));
    } on AuthFailure catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const AppSectionHeader(
        title: 'Conta',
        subtitle: 'Acesso por e-mail, sem senha.',
      ),
      const SizedBox(height: 15),
      AnimatedBuilder(
        animation: widget.auth,
        builder: (context, _) {
          final account = widget.auth.account;
          return AppGroupedList(
            children: [
              if (account == null)
                AppListRow(
                  icon: Icons.person_add_alt_1_rounded,
                  iconColor: AppTheme.primary,
                  title: 'Entrar ou criar conta',
                  subtitle: 'Receba um link de acesso no seu e-mail',
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: context.textSecondary,
                  ),
                  onTap: _openAuth,
                )
              else
                AppListRow(
                  icon: Icons.verified_user_outlined,
                  iconColor: AppTheme.green,
                  title: account.email,
                  subtitle: _signingOut ? 'Saindo…' : 'Conta conectada',
                  trailing: TextButton(
                    onPressed: _signingOut ? null : _signOut,
                    child: const Text('Sair'),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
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
      blur: 0,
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
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  const AppPill(
                    label: 'SUA JORNADA',
                    icon: Icons.auto_awesome_rounded,
                    onDark: true,
                  ),
                  AppPill(
                    label: 'META $nextMilestone',
                    icon: Icons.flag_rounded,
                    onDark: true,
                  ),
                ],
              ),
              const SizedBox(height: 18),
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

class _AchievementRow extends StatelessWidget {
  const _AchievementRow({required this.data, required this.unlocked});

  final GameAchievement data;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return AppListRow(
      icon: unlocked ? data.icon : Icons.lock_outline_rounded,
      title: data.title,
      subtitle: data.description,
      iconColor: unlocked ? AppTheme.orange : context.textSecondary,
      muted: !unlocked,
      trailing: unlocked
          ? const Icon(
              Icons.check_circle_rounded,
              color: AppTheme.green,
              size: 21,
            )
          : null,
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) => GlassContainer(
    blur: 0,
    opacity: context.isDarkTheme ? 0.46 : 0.62,
    borderRadius: 22,
    shadows: const [],
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
    child: Column(
      children: [
        const AppIconBadge(
          icon: Icons.history_rounded,
          color: AppTheme.primary,
          size: 58,
        ),
        const SizedBox(height: 16),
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
            'Progresso e ranking continuam salvos somente neste aparelho.',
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
