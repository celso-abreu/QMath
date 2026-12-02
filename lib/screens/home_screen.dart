import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/game_mode.dart';
import '../services/progress_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_background.dart';
import '../widgets/app_controls.dart';
import '../widgets/app_pressable.dart';

enum _ArenaGroup { essentials, advanced }

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.progress,
    required this.onStart,
    this.onOpenProgress,
  });

  final PlayerProgress progress;
  final void Function(GameMode mode, bool practice) onStart;
  final VoidCallback? onOpenProgress;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  _ArenaGroup _group = _ArenaGroup.essentials;

  static const _essentialModes = [
    GameMode.addition,
    GameMode.subtraction,
    GameMode.multiplication,
    GameMode.division,
  ];
  static const _advancedModes = [
    GameMode.percentage,
    GameMode.powers,
    GameMode.roots,
    GameMode.fractions,
    GameMode.expressions,
    GameMode.equations,
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    body: AppBackground(
      child: SafeArea(
        bottom: false,
        child: ScrollConfiguration(
          behavior: _HomeScrollBehavior(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final horizontalPadding = width >= 900
                  ? 32.0
                  : width < 340
                  ? 16.0
                  : 20.0;
              final textScale = MediaQuery.textScalerOf(
                context,
              ).scale(1.0);
              final useTwoColumns = width >= 780 && textScale <= 1.3;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: CustomScrollView(
                    key: const PageStorageKey('home-scroll'),
                    physics: const ClampingScrollPhysics(),
                    slivers: [
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _HomeHeaderDelegate(
                          textScale: textScale,
                          horizontalPadding: horizontalPadding,
                          onOpenProgress: widget.onOpenProgress,
                        ),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          8,
                          horizontalPadding,
                          142,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _HeroChallenge(
                                best:
                                    widget.progress.bestCorrect[GameMode
                                        .brutal
                                        .key] ??
                                    0,
                                onPlay: () => _showModeSheet(
                                  context,
                                  GameMode.brutal,
                                ),
                              ),
                              if (widget.progress.sessions > 0) ...[
                                const SizedBox(height: 18),
                                _ProgressSummary(
                                  progress: widget.progress,
                                  onTap: widget.onOpenProgress,
                                ),
                              ],
                              const SizedBox(height: 28),
                              const AppSectionHeader(
                                title: 'Arenas',
                                subtitle:
                                    'Escolha uma operação para começar.',
                              ),
                              const SizedBox(height: 16),
                              if (useTwoColumns)
                                _WideArenaGroups(
                                  bestCorrect: widget.progress.bestCorrect,
                                  onSelect: _openArena,
                                )
                              else ...[
                                _ArenaSegmentedControl(
                                  value: _group,
                                  onChanged: _selectGroup,
                                ),
                                const SizedBox(height: 12),
                                AnimatedSwitcher(
                                  duration: context.motion(
                                    const Duration(milliseconds: 180),
                                  ),
                                  child: KeyedSubtree(
                                    key: ValueKey(_group),
                                    child: _ArenaList(
                                      bestCorrect: widget.progress.bestCorrect,
                                      modes: _group == _ArenaGroup.essentials
                                          ? _essentialModes
                                          : _advancedModes,
                                      onSelect: _openArena,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 14),
                              Text(
                                'Desafios salvam recordes. Treino livre não entra no ranking.',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: context.textSecondary,
                                      height: 1.45,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            );
          },
          ),
        ),
      ),
    ),
  );

  void _selectGroup(_ArenaGroup group) {
    if (_group == group) return;
    HapticFeedback.selectionClick();
    setState(() => _group = group);
  }

  void _openArena(GameMode mode) {
    HapticFeedback.selectionClick();
    _showModeSheet(context, mode);
  }

  Future<void> _showModeSheet(BuildContext context, GameMode mode) async {
    var practice = false;
    var startRequested = false;
    final shouldStart = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withAlpha(100),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: LayoutBuilder(
                builder: (context, sheetConstraints) {
                  final floating = sheetConstraints.maxWidth >= 560;
                  return Container(
                    margin: EdgeInsets.fromLTRB(
                      floating ? 12 : 0,
                      12,
                      floating ? 12 : 0,
                      floating ? 12 : 0,
                    ),
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * 0.86,
                    ),
                    decoration: BoxDecoration(
                      color: context.cardSurface,
                      borderRadius: BorderRadius.vertical(
                        top: const Radius.circular(28),
                        bottom: Radius.circular(floating ? 28 : 0),
                      ),
                      border: Border.all(color: context.hairline),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x24000000),
                          blurRadius: 30,
                          offset: Offset(0, -8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: const Radius.circular(28),
                        bottom: Radius.circular(floating ? 28 : 0),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Container(
                                width: 36,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: context.textSecondary.withAlpha(70),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                AppIconButton(
                                  tooltip: 'Fechar',
                                  onPressed: () =>
                                      Navigator.of(sheetContext).pop(),
                                  icon: Icons.close_rounded,
                                ),
                                Expanded(
                                  child: Text(
                                    mode.title,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                ),
                                const SizedBox(width: 48),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                _ModeIcon(mode: mode, size: 48),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: Text(
                                    mode.subtitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: context.textSecondary,
                                          height: 1.4,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _ModeFacts(mode: mode, practice: practice),
                            const SizedBox(height: 22),
                            if (mode.isBrutal)
                              const _BrutalRules()
                            else ...[
                              Text(
                                'Modo de jogo',
                                style: Theme.of(
                                  context,
                                ).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 12),
                              _TrainingSelector(
                                practice: practice,
                                onChanged: (value) {
                                  if (value == practice) return;
                                  HapticFeedback.selectionClick();
                                  setSheetState(() => practice = value);
                                },
                              ),
                            ],
                            const SizedBox(height: 22),
                            AppButton(
                              label: mode.isBrutal
                                  ? 'Jogar Brutal'
                                  : practice
                                  ? 'Começar treino'
                                  : 'Começar desafio',
                              icon: Icons.play_arrow_rounded,
                              onPressed: () {
                                if (startRequested) return;
                                startRequested = true;
                                Navigator.of(sheetContext).pop(true);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    if (shouldStart == true) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      if (context.mounted) widget.onStart(mode, practice);
    }
  }
}

class _HomeScrollBehavior extends MaterialScrollBehavior {
  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

class _HomeHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _HomeHeaderDelegate({
    required this.textScale,
    required this.horizontalPadding,
    required this.onOpenProgress,
  });

  final double textScale;
  final double horizontalPadding;
  final VoidCallback? onOpenProgress;

  @override
  double get minExtent => 62 + ((textScale - 1).clamp(0.0, 1.0) * 26);

  @override
  double get maxExtent => 118 + ((textScale - 1).clamp(0.0, 1.0) * 42);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final progress = (shrinkOffset / (maxExtent - minExtent))
        .clamp(0.0, 1.0)
        .toDouble();
    final background = Theme.of(context).scaffoldBackgroundColor;
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(
          sigmaX: progress * 18,
          sigmaY: progress * 18,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background.withAlpha((242 * progress).round()),
            border: Border(
              bottom: BorderSide(
                color: context.hairline.withAlpha(
                  (context.hairline.a * 255 * progress).round(),
                ),
              ),
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (progress < 0.8)
                Positioned(
                  left: horizontalPadding,
                  right: horizontalPadding + 56,
                  bottom: 12,
                  child: Opacity(
                    opacity: 1 - progress,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'QMath',
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(color: context.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Sua arena matemática',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: context.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              if (progress > 0.2)
                Positioned(
                  left: 64,
                  right: 64,
                  top: 0,
                  bottom: 0,
                  child: Opacity(
                    opacity: progress,
                    child: Center(
                      child: Text(
                        'QMath',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: context.textPrimary),
                      ),
                    ),
                  ),
                ),
              if (onOpenProgress != null)
                Positioned(
                  right: horizontalPadding - 4,
                  top: 7,
                  child: AppIconButton(
                    icon: Icons.person_outline_rounded,
                    tooltip: 'Ver progresso',
                    onPressed: onOpenProgress,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _HomeHeaderDelegate oldDelegate) =>
      oldDelegate.textScale != textScale ||
      oldDelegate.horizontalPadding != horizontalPadding ||
      oldDelegate.onOpenProgress != onOpenProgress;
}

class _HeroChallenge extends StatelessWidget {
  const _HeroChallenge({required this.best, required this.onPlay});

  final int best;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final largeText = MediaQuery.textScalerOf(context).scale(1.0) > 1.3;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF075EAE), Color(0xFF0753A5), Color(0xFF493B91)],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withAlpha(28)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26004488),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            if (!largeText)
              Positioned(
                right: -8,
                top: -38,
                child: IgnorePointer(
                  child: MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.noScaling),
                    child: Text(
                      '∑',
                      style: TextStyle(
                        color: Colors.white.withAlpha(20),
                        fontSize: 174,
                        height: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppPill(
                      label: 'DESAFIO PRINCIPAL',
                      icon: Icons.bolt_rounded,
                      color: AppTheme.cyan,
                      onDark: true,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Modo Brutal',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '1 vida · 15 s por resposta',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withAlpha(220),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.emoji_events_outlined,
                          size: 18,
                          color: Colors.white.withAlpha(220),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            best > 0
                                ? '$best acertos · recorde'
                                : 'Seu primeiro desafio',
                            style: TextStyle(
                              color: Colors.white.withAlpha(220),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AppButton(
                        label: 'Jogar agora',
                        icon: Icons.play_arrow_rounded,
                        variant: AppButtonVariant.glass,
                        expand: false,
                        onPressed: onPlay,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressSummary extends StatelessWidget {
  const _ProgressSummary({required this.progress, required this.onTap});

  final PlayerProgress progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final largeText = MediaQuery.textScalerOf(context).scale(1.0) > 1.3;
    final metrics = [
      _SummaryMetric(value: formatNumber(progress.sessions), label: 'Partidas'),
      _SummaryMetric(
        value: formatNumber(progress.totalCorrect),
        label: 'Acertos',
      ),
      _SummaryMetric(
        value: formatNumber(progress.bestStreak),
        label: 'Sequência',
      ),
    ];
    return Container(
      decoration: BoxDecoration(
        color: context.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.hairline),
      ),
      child: Column(
        children: [
          Semantics(
            button: onTap != null,
            label: 'Abrir seu progresso',
            child: InkWell(
              onTap: onTap,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Seu progresso',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    if (onTap != null)
                      Icon(
                        Icons.chevron_right_rounded,
                        color: context.textSecondary,
                      ),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            child: largeText
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var index = 0; index < metrics.length; index++) ...[
                        if (index > 0) const SizedBox(height: 14),
                        metrics[index],
                      ],
                    ],
                  )
                : Row(
                    children: metrics
                        .map((metric) => Expanded(child: metric))
                        .toList(growable: false),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 21),
      ),
      const SizedBox(height: 2),
      Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: context.textSecondary),
      ),
    ],
  );
}

class _ArenaSegmentedControl extends StatelessWidget {
  const _ArenaSegmentedControl({required this.value, required this.onChanged});

  final _ArenaGroup value;
  final ValueChanged<_ArenaGroup> onChanged;

  @override
  Widget build(BuildContext context) {
    final essentials = _ArenaSegment(
      label: 'Essenciais',
      selected: value == _ArenaGroup.essentials,
      onTap: () => onChanged(_ArenaGroup.essentials),
    );
    final advanced = _ArenaSegment(
      label: 'Avançadas',
      selected: value == _ArenaGroup.advanced,
      onTap: () => onChanged(_ArenaGroup.advanced),
    );
    final stackSegments =
        MediaQuery.textScalerOf(context).scale(1.0) > 1.3;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: stackSegments
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                essentials,
                const SizedBox(height: 4),
                advanced,
              ],
            )
          : Row(children: [Expanded(child: essentials), Expanded(child: advanced)]),
    );
  }
}

class _ArenaSegment extends StatelessWidget {
  const _ArenaSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: context.motion(const Duration(milliseconds: 160)),
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? context.cardSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: selected ? context.textPrimary : context.textSecondary,
            fontSize: 14,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    ),
  );
}

class _WideArenaGroups extends StatelessWidget {
  const _WideArenaGroups({required this.bestCorrect, required this.onSelect});

  final Map<String, int> bestCorrect;
  final ValueChanged<GameMode> onSelect;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: _ArenaGroupColumn(
          bestCorrect: bestCorrect,
          title: 'Essenciais',
          modes: _HomeScreenState._essentialModes,
          onSelect: onSelect,
        ),
      ),
      const SizedBox(width: 20),
      Expanded(
        child: _ArenaGroupColumn(
          bestCorrect: bestCorrect,
          title: 'Avançadas',
          modes: _HomeScreenState._advancedModes,
          onSelect: onSelect,
        ),
      ),
    ],
  );
}

class _ArenaGroupColumn extends StatelessWidget {
  const _ArenaGroupColumn({
    required this.bestCorrect,
    required this.title,
    required this.modes,
    required this.onSelect,
  });

  final Map<String, int> bestCorrect;
  final String title;
  final List<GameMode> modes;
  final ValueChanged<GameMode> onSelect;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 10),
        child: Text(title, style: Theme.of(context).textTheme.titleSmall),
      ),
      _ArenaList(modes: modes, bestCorrect: bestCorrect, onSelect: onSelect),
    ],
  );
}

class _ArenaList extends StatelessWidget {
  const _ArenaList({
    required this.modes,
    required this.bestCorrect,
    required this.onSelect,
  });

  final List<GameMode> modes;
  final Map<String, int> bestCorrect;
  final ValueChanged<GameMode> onSelect;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: Container(
      decoration: BoxDecoration(
        color: context.cardSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < modes.length; index++) ...[
            if (index > 0)
              const Divider(height: 1, indent: 68, endIndent: 16),
            _ArenaRow(
              mode: modes[index],
              best: bestCorrect[modes[index].key] ?? 0,
              onTap: () => onSelect(modes[index]),
            ),
          ],
        ],
      ),
    ),
  );
}

class _ArenaRow extends StatelessWidget {
  const _ArenaRow({
    required this.mode,
    required this.best,
    required this.onTap,
  });

  final GameMode mode;
  final int best;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: best > 0
          ? '${mode.title}. Recorde de $best acertos. Configurar partida.'
          : '${mode.title}. ${mode.subtitle} Configurar partida.',
      excludeSemantics: true,
      child: AppPressable(
        pressedScale: 0.997,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 72),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    _ModeIcon(mode: mode, size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mode.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            best > 0
                                ? 'Recorde: $best acertos'
                                : mode.subtitle,
                            style: TextStyle(
                              color: context.textSecondary,
                              fontSize: 13,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: context.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension on GameMode {
  String isPracticeLabel(bool practice) => isBrutal
      ? '15 s por questão'
      : practice
      ? 'Sem cronômetro'
      : '15 s por questão';
}

class _ModeIcon extends StatelessWidget {
  const _ModeIcon({required this.mode, required this.size});

  final GameMode mode;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: mode.accent.withAlpha(context.isDarkTheme ? 38 : 24),
      borderRadius: BorderRadius.circular(size * 0.28),
    ),
    alignment: Alignment.center,
    child: Text(
      mode.symbol,
      maxLines: 1,
      style: TextStyle(
        color: context.isDarkTheme
            ? Colors.white
            : context.readableAccent(mode.accent),
        fontSize: size * (mode.symbol.length > 1 ? 0.36 : 0.5),
        height: 1,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _BrutalRules extends StatelessWidget {
  const _BrutalRules();

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      _RuleRow(
        icon: Icons.favorite_rounded,
        text: 'Um erro encerra a partida.',
      ),
      SizedBox(height: 12),
      _RuleRow(
        icon: Icons.timer_rounded,
        text: 'O cronômetro não pausa ao sair do app.',
      ),
      SizedBox(height: 12),
      _RuleRow(
        icon: Icons.trending_up_rounded,
        text: 'A dificuldade evolui com seus acertos.',
      ),
    ],
  );
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: AppTheme.primary, size: 19),
      const SizedBox(width: 11),
      Expanded(
        child: Text(
          text,
          style: TextStyle(color: context.textPrimary, fontSize: 13, height: 1.35),
        ),
      ),
    ],
  );
}

class _ModeFacts extends StatelessWidget {
  const _ModeFacts({required this.mode, required this.practice});

  final GameMode mode;
  final bool practice;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Wrap(
      spacing: 16,
      runSpacing: 10,
      children: [
        _Fact(
          icon: practice ? Icons.all_inclusive_rounded : Icons.timer_outlined,
          label: mode.isPracticeLabel(practice),
          color: mode.accent,
          maxWidth: constraints.maxWidth,
        ),
        _Fact(
          icon: Icons.favorite_rounded,
          label: mode.isBrutal
              ? '1 vida'
              : practice
              ? 'Vidas infinitas'
              : '2 vidas',
          color: AppTheme.red,
          maxWidth: constraints.maxWidth,
        ),
        _Fact(
          icon: Icons.keyboard_alt_outlined,
          label: 'Alternativas ou teclado',
          color: AppTheme.purple,
          maxWidth: constraints.maxWidth,
        ),
      ],
    ),
  );
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.icon,
    required this.label,
    required this.color,
    required this.maxWidth,
  });

  final IconData icon;
  final String label;
  final Color color;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: maxWidth),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              color: context.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

class _TrainingSelector extends StatelessWidget {
  const _TrainingSelector({required this.practice, required this.onChanged});

  final bool practice;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(
              child: _TrainingOption(
                selected: !practice,
                label: 'Desafio',
                onTap: () => onChanged(false),
              ),
            ),
            Expanded(
              child: _TrainingOption(
                selected: practice,
                label: 'Treino livre',
                onTap: () => onChanged(true),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          practice
              ? 'Sem cronômetro · não salva recorde'
              : '15 s por questão · salva recorde',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.textSecondary),
        ),
      ),
    ],
  );
}

class _TrainingOption extends StatelessWidget {
  const _TrainingOption({
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: AnimatedContainer(
        duration: context.motion(const Duration(milliseconds: 160)),
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? context.cardSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: TextStyle(
            color: selected ? context.textPrimary : context.textSecondary,
            fontSize: 15,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    ),
  );
}
