import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/game_mode.dart';
import '../models/ranking_entry.dart';
import '../services/progress_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_background.dart';
import '../widgets/app_controls.dart';
import '../widgets/app_grouped_list.dart';
import '../widgets/glass_container.dart';

class RankingScreen extends StatefulWidget {
  const RankingScreen({
    super.key,
    required this.progress,
    required this.onPlay,
    this.referenceDate,
  });

  final PlayerProgress progress;
  final VoidCallback onPlay;
  final DateTime? referenceDate;

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  GameMode? _filter;

  @override
  Widget build(BuildContext context) {
    final entries = buildRanking(widget.progress, filter: _filter);
    final weeklyGoal = WeeklyGoal.fromProgress(
      widget.progress,
      widget.referenceDate ?? DateTime.now(),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  key: const PageStorageKey('ranking-scroll'),
                  padding: EdgeInsets.fromLTRB(
                    constraints.maxWidth >= 700 ? 28 : constraints.maxWidth < 340 ? 16 : 20,
                    18,
                    constraints.maxWidth >= 700 ? 28 : constraints.maxWidth < 340 ? 16 : 20,
                    142,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 470),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ranking',
                                  key: const Key('ranking-title'),
                                  style: Theme.of(context).textTheme.headlineLarge,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Supere seus próprios recordes.',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: context.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          const AppPill(
                            label: 'LOCAL',
                            icon: Icons.lock_outline_rounded,
                            color: AppTheme.green,
                          ),
                        ],
                      ),
                      if (widget.progress.history.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        _WeeklyGoalCard(goal: weeklyGoal, onPlay: widget.onPlay),
                      ],
                      const SizedBox(height: 16),
                      _ArenaFilter(
                        value: _filter,
                        onChanged: (mode) {
                          HapticFeedback.selectionClick();
                          setState(() => _filter = mode);
                        },
                      ),
                      const SizedBox(height: 20),
                      if (entries.isEmpty)
                        _EmptyRanking(
                          filtered: _filter != null,
                          onPlay: widget.onPlay,
                          onClearFilter: () => setState(() => _filter = null),
                        )
                      else ...[
                        const AppSectionHeader(
                          title: 'Seu top 3',
                          subtitle: 'Sua melhor partida e os próximos resultados.',
                        ),
                        const SizedBox(height: 14),
                        _TopThree(entries: entries.take(3).toList()),
                        if (entries.length > 3) ...[
                          const SizedBox(height: 30),
                          const AppSectionHeader(
                            title: 'Classificação',
                            subtitle: 'Até 20 desafios cronometrados.',
                          ),
                          const SizedBox(height: 16),
                          AppGroupedList(
                            singleColumn: true,
                            children: entries
                                .skip(3)
                                .map((entry) => _RankingRow(entry: entry))
                                .toList(growable: false),
                          ),
                        ],
                        const SizedBox(height: 22),
                        const _RankingFootnote(),
                      ],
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

class _WeeklyGoalCard extends StatelessWidget {
  const _WeeklyGoalCard({required this.goal, required this.onPlay});

  final WeeklyGoal goal;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final title = goal.isComplete
        ? 'Meta semanal concluída!'
        : goal.challengeCount == 0
        ? 'Comece sua meta semanal'
        : 'Faltam ${goal.remaining} ${goal.remaining == 1 ? 'desafio' : 'desafios'}';
    return Semantics(
      label:
          'Meta semanal: ${goal.challengeCount} de ${WeeklyGoal.targetChallenges} '
          'desafios e ${goal.totalScore} pontos. $title',
      child: GlassContainer(
        blur: 0,
        borderRadius: 28,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF142C4B), Color(0xFF075FAF), Color(0xFF58428C)],
        ),
        borderColor: Colors.white.withAlpha(34),
        padding: const EdgeInsets.all(18),
        shadows: const [
          BoxShadow(
            color: Color(0x26075FAF),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
        child: Stack(
          children: [
            if (MediaQuery.textScalerOf(context).scale(1.0) <= 1.3)
            Positioned(
              right: -18,
              top: -44,
              child: Icon(
                Icons.emoji_events_rounded,
                size: 152,
                color: Colors.white.withAlpha(14),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    const AppPill(
                      label: 'META SEMANAL',
                      icon: Icons.bolt_rounded,
                      onDark: true,
                    ),
                    AppPill(
                      label: '${goal.challengeCount}/${WeeklyGoal.targetChallenges} DESAFIOS',
                      icon: Icons.flag_rounded,
                      onDark: true,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  '${formatNumber(goal.totalScore)} pontos em qualquer arena',
                  style: TextStyle(
                    color: Colors.white.withAlpha(215),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: goal.progress,
                    minHeight: 8,
                    color: Colors.white,
                    backgroundColor: Colors.white.withAlpha(45),
                    semanticsLabel: 'Progresso da meta semanal',
                    semanticsValue: '${(goal.progress * 100).round()}',
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  goal.isComplete
                      ? 'Você completou 3 desafios. Continue para elevar seu recorde.'
                      : 'Complete ${WeeklyGoal.targetChallenges} desafios cronometrados de segunda a domingo.',
                  style: TextStyle(
                    color: Colors.white.withAlpha(215),
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppButton(
                    label: goal.isComplete ? 'Jogar novamente' : 'Jogar agora',
                    icon: Icons.play_arrow_rounded,
                    variant: AppButtonVariant.glass,
                    expand: false,
                    onPressed: onPlay,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ArenaFilter extends StatelessWidget {
  const _ArenaFilter({required this.value, required this.onChanged});

  final GameMode? value;
  final ValueChanged<GameMode?> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Filtrar ranking por arena',
    child: Container(
      constraints: const BoxConstraints(minHeight: 52),
      decoration: BoxDecoration(
        color: context.cardSurface.withAlpha(context.isDarkTheme ? 120 : 190),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: context.hairline),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: AppIconBadge(
              icon: value?.icon ?? Icons.filter_list_rounded,
              color: value?.accent ?? AppTheme.primary,
              size: 36,
            ),
          ),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<GameMode?>(
                value: value,
                isExpanded: true,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                borderRadius: BorderRadius.circular(18),
                dropdownColor: context.cardSurface,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: context.textSecondary,
                ),
                style: Theme.of(context).textTheme.titleSmall,
                items: [
                  const DropdownMenuItem<GameMode?>(
                    value: null,
                    child: Text('Todas as arenas'),
                  ),
                  ...GameMode.values.map(
                    (mode) => DropdownMenuItem<GameMode?>(
                      value: mode,
                      child: Text(mode.title),
                    ),
                  ),
                ],
                onChanged: (mode) {
                  if (mode != value) onChanged(mode);
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _TopThree extends StatelessWidget {
  const _TopThree({required this.entries});

  final List<RankingEntry> entries;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _ChampionCard(entry: entries.first),
      if (entries.length > 1) ...[
        const SizedBox(height: 12),
        AppGroupedList(
          children: entries
              .skip(1)
              .map((entry) => _RankingRow(entry: entry))
              .toList(growable: false),
        ),
      ],
    ],
  );
}

class _ChampionCard extends StatelessWidget {
  const _ChampionCard({required this.entry});

  final RankingEntry entry;

  @override
  Widget build(BuildContext context) {
    final record = entry.record;
    return Semantics(
      label:
          'Primeiro lugar: ${entry.mode.title}, ${record.score} pontos, '
          '${record.correct} acertos, nível ${record.level} e sequência ${record.streak}',
      excludeSemantics: true,
      child: GlassContainer(
        blur: 0,
        borderRadius: 26,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(
              entry.mode.accent.withAlpha(52),
              const Color(0xFF142C4B),
            ),
            const Color(0xFF44356E),
          ],
        ),
        borderColor: Colors.white.withAlpha(32),
        padding: const EdgeInsets.all(21),
        shadows: const [],
        child: Stack(
          children: [
            if (MediaQuery.textScalerOf(context).scale(1.0) <= 1.3)
            Positioned(
              right: -8,
              top: -20,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
                child: Icon(
                Icons.workspace_premium_rounded,
                size: 122,
                color: Colors.white.withAlpha(14),
              ),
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
                      label: '1º LUGAR',
                      icon: Icons.workspace_premium_rounded,
                      color: AppTheme.orange,
                      onDark: true,
                    ),
                    AppPill(
                      label: 'NÍVEL ${record.level}',
                      icon: Icons.military_tech_rounded,
                      onDark: true,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    AppIconBadge(
                      icon: entry.mode.icon,
                      size: 48,
                      onDark: true,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.mode.title,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            formatShortDate(record.finishedAt),
                            style: TextStyle(
                              color: Colors.white.withAlpha(200),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 10,
                  children: [
                    Text(
                      formatNumber(record.score),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: MediaQuery.textScalerOf(context).scale(1.0) > 1.3
                            ? 30
                            : 42,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.2,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        'pontos',
                        style: TextStyle(
                          color: Colors.white.withAlpha(205),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 18,
                  runSpacing: 10,
                  children: [
                    _ChampionMetric(
                      icon: Icons.check_circle_outline_rounded,
                      label: '${record.correct} acertos',
                    ),
                    _ChampionMetric(
                      icon: Icons.local_fire_department_rounded,
                      label: 'sequência ${record.streak}',
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChampionMetric extends StatelessWidget {
  const _ChampionMetric({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
      Icon(icon, size: 18, color: Colors.white.withAlpha(220)),
      ConstrainedBox(
        constraints: BoxConstraints(maxWidth: constraints.maxWidth),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      ],
    ),
  );
}

class _RankingRow extends StatelessWidget {
  const _RankingRow({required this.entry});

  final RankingEntry entry;

  @override
  Widget build(BuildContext context) {
    final record = entry.record;
    return AppListRow(
      icon: entry.mode.icon,
      iconColor: entry.mode.accent,
      title: '${entry.position}º · ${entry.mode.title}',
      subtitle:
          'Nível ${record.level} · sequência ${record.streak}\n'
          '${record.correct} acertos · ${formatShortDate(record.finishedAt)}',
      semanticLabel:
          '${entry.position}º lugar: ${entry.mode.title}, ${record.score} pontos, '
          '${record.correct} acertos, nível ${record.level}, sequência ${record.streak}',
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            formatNumber(record.score),
            style: TextStyle(
              color: context.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'pontos',
            style: TextStyle(color: context.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _RankingFootnote extends StatelessWidget {
  const _RankingFootnote();

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(Icons.info_outline_rounded, size: 19, color: context.textSecondary),
      const SizedBox(width: 9),
      Expanded(
        child: Text(
          'Somente desafios cronometrados deste aparelho. Treino livre não entra no ranking.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: context.textSecondary,
            height: 1.45,
          ),
        ),
      ),
    ],
  );
}

class _EmptyRanking extends StatelessWidget {
  const _EmptyRanking({
    required this.filtered,
    required this.onPlay,
    required this.onClearFilter,
  });

  final bool filtered;
  final VoidCallback onPlay;
  final VoidCallback onClearFilter;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 42),
    child: Column(
      children: [
        AppIconBadge(
          icon: filtered
              ? Icons.filter_alt_off_rounded
              : Icons.emoji_events_outlined,
          color: filtered ? AppTheme.purple : AppTheme.primary,
          size: 82,
        ),
        const SizedBox(height: 18),
        Text(
          filtered ? 'Nenhum resultado nesta arena' : 'Seu ranking começa aqui',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          filtered
              ? 'Conclua um desafio nesta arena ou volte para o ranking geral.'
              : 'Complete um desafio cronometrado. Sua pontuação aparecerá aqui automaticamente.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: context.textSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        AppButton(
          label: filtered ? 'Ver todas as arenas' : 'Escolher desafio',
          icon: filtered ? Icons.filter_alt_off_rounded : Icons.play_arrow,
          expand: false,
          onPressed: filtered ? onClearFilter : onPlay,
        ),
        if (!filtered) ...[
          const SizedBox(height: 18),
          Text(
            'Sem competidores fictícios · somente seus resultados',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: context.textSecondary,
            ),
          ),
        ],
      ],
    ),
  );
}
