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
  });

  final PlayerProgress progress;
  final VoidCallback onPlay;

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  GameMode? _filter;

  @override
  Widget build(BuildContext context) {
    final entries = buildRanking(widget.progress, filter: _filter);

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
                    constraints.maxWidth >= 700 ? 28 : 20,
                    18,
                    constraints.maxWidth >= 700 ? 28 : 20,
                    142,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ranking',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineLarge,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Seus melhores resultados neste aparelho',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: context.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Padding(
                            padding: EdgeInsets.only(top: 5),
                            child: AppPill(
                              label: 'LOCAL',
                              icon: Icons.lock_outline_rounded,
                              color: AppTheme.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _ArenaFilter(
                        value: _filter,
                        onChanged: (mode) {
                          HapticFeedback.selectionClick();
                          setState(() => _filter = mode);
                        },
                      ),
                      const SizedBox(height: 28),
                      if (entries.isEmpty)
                        _EmptyRanking(
                          filtered: _filter != null,
                          onPlay: widget.onPlay,
                          onClearFilter: () =>
                              setState(() => _filter = null),
                        )
                      else ...[
                        const AppSectionHeader(title: 'Seu top 3'),
                        const SizedBox(height: 16),
                        _TopThree(entries: entries.take(3).toList()),
                        if (entries.length > 3) ...[
                          const SizedBox(height: 30),
                          const AppSectionHeader(title: 'Classificação'),
                          const SizedBox(height: 16),
                          AppGroupedList(
                            children: entries
                                .skip(3)
                                .map((entry) => _RankingRow(entry: entry))
                                .toList(growable: false),
                          ),
                        ],
                        const SizedBox(height: 22),
                        Text(
                          'Desafios cronometrados salvos neste aparelho. Treino livre não entra no ranking.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: context.textSecondary),
                        ),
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

class _ArenaFilter extends StatelessWidget {
  const _ArenaFilter({required this.value, required this.onChanged});

  final GameMode? value;
  final ValueChanged<GameMode?> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 52),
    decoration: BoxDecoration(
      color: context.cardSurface.withAlpha(context.isDarkTheme ? 120 : 190),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: context.hairline),
    ),
    child: Row(
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 10),
          child: AppIconBadge(
            icon: Icons.filter_list_rounded,
            color: AppTheme.primary,
            size: 34,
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
  );
}

class _TopThree extends StatelessWidget {
  const _TopThree({required this.entries});

  final List<RankingEntry> entries;

  @override
  Widget build(BuildContext context) => GlassContainer(
    blur: 0,
    opacity: context.isDarkTheme ? 0.54 : 0.72,
    borderRadius: 28,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 22),
    shadows: const [],
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: entries.length > 1
              ? _PodiumPlace(entry: entries[1])
              : const SizedBox(height: 112),
        ),
        Expanded(
          child: _PodiumPlace(entry: entries.first, featured: true),
        ),
        Expanded(
          child: entries.length > 2
              ? _PodiumPlace(entry: entries[2])
              : const SizedBox(height: 112),
        ),
      ],
    ),
  );
}

class _PodiumPlace extends StatelessWidget {
  const _PodiumPlace({required this.entry, this.featured = false});

  final RankingEntry entry;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkTheme;
    final color = switch (entry.position) {
      1 => Color(isDark ? 0xFFF2C14E : 0xFF9A6700),
      2 => Color(isDark ? 0xFFB7C0CE : 0xFF667085),
      _ => Color(isDark ? 0xFFD99A78 : 0xFF965132),
    };
    final badgeSize = featured ? 64.0 : 50.0;

    return Semantics(
      label:
          '${entry.position}º lugar: ${entry.mode.title}, '
          '${entry.record.score} pontos',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (featured) ...[
            Icon(Icons.workspace_premium_rounded, color: color, size: 25),
            const SizedBox(height: 8),
          ],
          Container(
            width: badgeSize,
            height: badgeSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withAlpha(context.isDarkTheme ? 38 : 24),
              border: Border.all(color: color.withAlpha(150), width: 1.4),
              boxShadow: featured
                  ? [BoxShadow(color: color.withAlpha(38), blurRadius: 20)]
                  : null,
            ),
            child: Text(
              '${entry.position}º',
              style: TextStyle(
                color: color,
                fontSize: featured ? 23 : 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            entry.mode.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 5),
          Text(
            formatNumber(entry.record.score),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.textPrimary,
              fontSize: featured ? 21 : 17,
              height: 1,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'pontos',
            style: TextStyle(color: context.textSecondary, fontSize: 10),
          ),
          const SizedBox(height: 7),
          Text(
            '${entry.record.correct} acertos',
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: featured ? 84 : 70,
            height: featured ? 34 : 24,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [color.withAlpha(38), color.withAlpha(12)],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              border: Border.all(color: color.withAlpha(28)),
            ),
          ),
        ],
      ),
    );
  }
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
      title: '${entry.position}º  ${entry.mode.title}',
      subtitle:
          '${record.correct} acertos · ${formatShortDate(record.finishedAt)}',
      semanticLabel:
          '${entry.position}º lugar: ${entry.mode.title}, '
          '${record.score} pontos, ${record.correct} acertos',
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
            style: TextStyle(color: context.textSecondary, fontSize: 10),
          ),
        ],
      ),
    );
  }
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
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 54),
    child: Column(
      children: [
        AppIconBadge(
          icon: filtered
              ? Icons.filter_alt_off_rounded
              : Icons.leaderboard_rounded,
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
              ? 'Conclua um desafio nesta arena ou veja todas as posições.'
              : 'Conclua um desafio cronometrado para registrar sua primeira pontuação.',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: context.textSecondary),
        ),
        const SizedBox(height: 24),
        AppButton(
          label: filtered ? 'Ver todas as arenas' : 'Escolher desafio',
          icon: filtered ? Icons.filter_alt_off_rounded : Icons.play_arrow,
          expand: false,
          onPressed: filtered ? onClearFilter : onPlay,
        ),
      ],
    ),
  );
}
