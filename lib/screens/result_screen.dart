import 'package:material_ui/material_ui.dart';

import '../models/achievement.dart';
import '../models/game_mode.dart';
import '../models/game_result.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_background.dart';
import '../widgets/app_controls.dart';
import '../widgets/glass_container.dart';
import '../widgets/stat_card.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.result,
    required this.isNewRecord,
    required this.onRetry,
    required this.onHome,
    this.newAchievements = const [],
  });

  final GameResult result;
  final bool isNewRecord;
  final VoidCallback onRetry;
  final VoidCallback onHome;
  final List<GameAchievement> newAchievements;

  @override
  Widget build(BuildContext context) {
    final totalAnswers = result.correct + result.mistakes;
    final accuracy = totalAnswers == 0 ? 0.0 : result.correct / totalAnswers;
    final successColor = context.isDarkTheme
        ? AppTheme.greenBright
        : AppTheme.green;
    final isCompact = MediaQuery.sizeOf(context).height < 740;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Resumo da partida',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              AppIconButton(
                                tooltip: 'Voltar ao início',
                                icon: Icons.close_rounded,
                                onPressed: onHome,
                              ),
                            ],
                          ),
                          SizedBox(height: isCompact ? 8 : 18),
                          AppReveal(
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: isCompact ? 14 : 22,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppTheme.primary.withAlpha(
                                      context.isDarkTheme ? 24 : 12,
                                    ),
                                    AppTheme.purple.withAlpha(
                                      context.isDarkTheme ? 20 : 8,
                                    ),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(32),
                                border: Border.all(
                                  color: AppTheme.primary.withAlpha(18),
                                ),
                              ),
                              child: Column(
                                children: [
                                  _ResultEmblem(
                                    isNewRecord: isNewRecord,
                                    isCompact: isCompact,
                                  ),
                                  SizedBox(height: isCompact ? 12 : 20),
                                  AppPill(
                                    label: result.isPractice
                                        ? 'TREINO LIVRE'
                                        : isNewRecord
                                        ? 'NOVO RECORDE'
                                        : 'SESSÃO CONCLUÍDA',
                                    icon: isNewRecord
                                        ? Icons.workspace_premium_rounded
                                        : Icons.flag_rounded,
                                    color: isNewRecord
                                        ? AppTheme.orange
                                        : AppTheme.primary,
                                  ),
                                  SizedBox(height: isCompact ? 10 : 14),
                                  Text(
                                    '${result.mode.title} · nível ${result.level}',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.bodyMedium
                                        ?.copyWith(color: context.textSecondary),
                                  ),
                                  SizedBox(height: isCompact ? 12 : 22),
                                  Text(
                                    'PONTUAÇÃO',
                                    style: TextStyle(
                                      color: context.textSecondary,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    result.isPractice
                                        ? '—'
                                        : formatNumber(result.score),
                                    style: const TextStyle(
                                      color: AppTheme.primary,
                                      fontSize: 48,
                                      height: 1,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: isCompact ? 8 : 14),
                          AppReveal(
                            delay: 80,
                            child: StatCardGroup(
                              children: [
                                StatCard(
                                  value: '${result.correct}',
                                  label: 'Acertos',
                                  icon: Icons.check_rounded,
                                  color: successColor,
                                ),
                                StatCard(
                                  value: '${result.mistakes}',
                                  label: 'Erros',
                                  icon: Icons.close_rounded,
                                  color: context.isDarkTheme
                                      ? AppTheme.redBright
                                      : AppTheme.red,
                                ),
                                StatCard(
                                  value: '${result.bestStreak}',
                                  label: 'Sequência',
                                  icon: Icons.local_fire_department_rounded,
                                  color: AppTheme.orange,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: isCompact ? 8 : 14),
                          AppReveal(
                            delay: 120,
                            child: GlassContainer(
                              blur: 0,
                              opacity: context.isDarkTheme ? 0.44 : 0.58,
                              borderRadius: 20,
                              shadows: const [],
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      AppIconBadge(
                                        icon: Icons.track_changes_rounded,
                                        color: successColor,
                                        size: 32,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'Precisão nesta partida',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleSmall,
                                        ),
                                      ),
                                      Text(
                                        '${(accuracy * 100).round()}%',
                                        style: TextStyle(
                                          color: successColor,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: isCompact ? 9 : 13),
                                  Semantics(
                                    label:
                                        'Precisão de ${(accuracy * 100).round()} por cento',
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: LinearProgressIndicator(
                                        value: accuracy,
                                        minHeight: 7,
                                        color: successColor,
                                        backgroundColor: successColor.withAlpha(18),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (result.isPractice) ...[
                            const SizedBox(height: 14),
                            const _ResultNotice(
                              icon: Icons.self_improvement_rounded,
                              text: 'Treino livre não altera recordes.',
                              color: AppTheme.primary,
                            ),
                          ],
                          for (final achievement in newAchievements) ...[
                            const SizedBox(height: 14),
                            _ResultNotice(
                              icon: achievement.icon,
                              text:
                                  'Conquista desbloqueada: ${achievement.title}.',
                              color: AppTheme.orange,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppButton(
                          label: 'Jogar novamente',
                          icon: Icons.replay_rounded,
                          onPressed: onRetry,
                        ),
                        const SizedBox(height: 10),
                        AppButton(
                          label: 'Escolher outro desafio',
                          icon: Icons.grid_view_rounded,
                          variant: AppButtonVariant.secondary,
                          onPressed: onHome,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultEmblem extends StatelessWidget {
  const _ResultEmblem({
    required this.isNewRecord,
    required this.isCompact,
  });

  final bool isNewRecord;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final accent = isNewRecord ? AppTheme.orange : AppTheme.primary;
    final emblem = Container(
      width: isCompact ? 72 : 88,
      height: isCompact ? 72 : 88,
      padding: EdgeInsets.all(isCompact ? 6 : 7),
      decoration: BoxDecoration(
        color: accent.withAlpha(18),
        shape: BoxShape.circle,
        border: Border.all(color: accent.withAlpha(28)),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isNewRecord
                ? const [
                    Color(0xFFFFC65C),
                    AppTheme.orange,
                    Color(0xFFD96B00),
                  ]
                : const [
                    Color(0xFF39A0FF),
                    AppTheme.primary,
                    AppTheme.purple,
                  ],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: accent.withAlpha(64),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(
          isNewRecord
              ? Icons.workspace_premium_rounded
              : Icons.emoji_events_rounded,
          color: Colors.white,
          size: 38,
        ),
      ),
    );

    if (context.reduceMotion) return emblem;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.65, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.elasticOut,
      builder: (context, value, child) =>
          Transform.scale(scale: value, child: child),
      child: emblem,
    );
  }
}

class _ResultNotice extends StatelessWidget {
  const _ResultNotice({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withAlpha(context.isDarkTheme ? 20 : 10),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: color.withAlpha(20)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AppIconBadge(icon: icon, color: color, size: 34),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: context.textPrimary,
              fontSize: 12,
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
