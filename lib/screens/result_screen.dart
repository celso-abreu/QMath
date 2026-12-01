import 'package:material_ui/material_ui.dart';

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
  });

  final GameResult result;
  final bool isNewRecord;
  final VoidCallback onRetry;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final headline = result.isPractice
        ? 'Treino concluído!'
        : result.correct >= 60
        ? 'Você é uma lenda!'
        : result.correct >= 30
        ? 'Que evolução incrível!'
        : result.correct >= 10
        ? 'Você está evoluindo!'
        : result.correct > 0
        ? 'Bom começo!'
        : 'A próxima é sua!';
    final totalAnswers = result.correct + result.mistakes;
    final accuracy = totalAnswers == 0 ? 0.0 : result.correct / totalAnswers;
    final successColor = context.isDarkTheme
        ? AppTheme.greenBright
        : AppTheme.green;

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
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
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
                          const SizedBox(height: 18),
                          AppReveal(
                            child: GlassContainer(
                              blur: 18,
                              opacity: context.isDarkTheme ? 0.72 : 0.80,
                              borderRadius: 30,
                              padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
                              child: Column(
                                children: [
                                  _ResultEmblem(isNewRecord: isNewRecord),
                                  const SizedBox(height: 20),
                                  AppPill(
                                    label: result.isPractice
                                        ? 'TREINO LIVRE'
                                        : isNewRecord
                                        ? 'NOVO RECORDE PESSOAL'
                                        : 'SESSÃO CONCLUÍDA',
                                    icon: isNewRecord
                                        ? Icons.workspace_premium_rounded
                                        : Icons.flag_rounded,
                                    color: isNewRecord
                                        ? AppTheme.orange
                                        : AppTheme.primary,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    headline,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.headlineMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${result.mode.title} · nível ${result.level}',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.bodyMedium
                                        ?.copyWith(color: context.textSecondary),
                                  ),
                                  const SizedBox(height: 24),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(vertical: 22),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppTheme.primary.withAlpha(
                                            context.isDarkTheme ? 38 : 18,
                                          ),
                                          AppTheme.purple.withAlpha(
                                            context.isDarkTheme ? 30 : 12,
                                          ),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(
                                        color: AppTheme.primary.withAlpha(24),
                                      ),
                                    ),
                                    child: Column(
                                      children: [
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
                                            fontSize: 44,
                                            height: 1,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -1.4,
                                          ),
                                        ),
                                        const SizedBox(height: 7),
                                        Text(
                                          result.isPractice
                                              ? 'treino sem recorde'
                                              : 'pontos nesta partida',
                                          style: TextStyle(
                                            color: context.textSecondary,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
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
                                    value: '${result.correct}',
                                    label: 'Acertos',
                                    icon: Icons.check_rounded,
                                    color: successColor,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: StatCard(
                                    value: '${result.mistakes}',
                                    label: 'Erros',
                                    icon: Icons.close_rounded,
                                    color: context.isDarkTheme
                                        ? AppTheme.redBright
                                        : AppTheme.red,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: StatCard(
                                    value: '${result.bestStreak}',
                                    label: 'Sequência',
                                    icon: Icons.local_fire_department_rounded,
                                    color: AppTheme.orange,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          AppReveal(
                            delay: 120,
                            child: GlassContainer(
                              blur: 0,
                              opacity: context.isDarkTheme ? 0.66 : 0.76,
                              borderRadius: 20,
                              padding: const EdgeInsets.all(17),
                              shadows: const [],
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.track_changes_rounded,
                                        color: successColor,
                                        size: 21,
                                      ),
                                      const SizedBox(width: 9),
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
                                  const SizedBox(height: 13),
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
                              text:
                                  'Este treino não altera seus recordes. Pratique no seu ritmo e volte quando quiser.',
                              color: AppTheme.primary,
                            ),
                          ] else if (result.mode.isBrutal && result.correct >= 15) ...[
                            const SizedBox(height: 14),
                            const _ResultNotice(
                              icon: Icons.shield_rounded,
                              text:
                                  'Marco alcançado: 15 acertos no modo Brutal. A conquista Sobrevivente é sua!',
                              color: AppTheme.green,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                    child: AppReveal(
                      delay: 160,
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
  const _ResultEmblem({required this.isNewRecord});

  final bool isNewRecord;

  @override
  Widget build(BuildContext context) {
    final emblem = Container(
      width: 88,
      height: 88,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: AppTheme.primary.withAlpha(18),
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.primary.withAlpha(28)),
      ),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF39A0FF), AppTheme.primary, AppTheme.purple],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x40007AFF),
              blurRadius: 22,
              offset: Offset(0, 8),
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
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: color.withAlpha(context.isDarkTheme ? 24 : 14),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: color.withAlpha(34)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 21),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: context.textPrimary,
              fontSize: 12,
              height: 1.45,
            ),
          ),
        ),
      ],
    ),
  );
}
