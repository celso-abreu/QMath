import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/game_mode.dart';
import '../services/progress_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_background.dart';
import '../widgets/app_controls.dart';
import '../widgets/app_grouped_list.dart';
import '../widgets/app_pressable.dart';
import '../widgets/glass_container.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.progress,
    required this.onStart,
  });

  final PlayerProgress progress;
  final void Function(GameMode mode, bool practice) onStart;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    body: AppBackground(
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final horizontalPadding = width >= 900 ? 32.0 : 20.0;
            final regularModes = GameMode.values
                .where((mode) => !mode.isBrutal)
                .toList(growable: false);

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: SingleChildScrollView(
                  key: const PageStorageKey('home-scroll'),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    12,
                    horizontalPadding,
                    126,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _HeroChallenge(
                        best: progress.bestCorrect[GameMode.brutal.key] ?? 0,
                        onPlay: () => _showModeSheet(context, GameMode.brutal),
                      ),
                      const SizedBox(height: 28),
                      const AppSectionHeader(
                        title: 'Arenas',
                        subtitle: 'Escolha uma operação e supere seu recorde.',
                      ),
                      const SizedBox(height: 16),
                      AppGroupedList(
                        children: regularModes.map((mode) {
                          final best = progress.bestCorrect[mode.key] ?? 0;
                          return AppListRow(
                            icon: mode.icon,
                            iconColor: mode.accent,
                            leading: AppIconBadge(
                              label: mode.symbol,
                              color: mode.accent,
                              size: 44,
                            ),
                            title: mode.title,
                            subtitle: best > 0
                                ? 'Recorde: $best acertos'
                                : mode.subtitle,
                            semanticLabel: best > 0
                                ? '${mode.title}. Recorde de $best acertos. Configurar partida.'
                                : '${mode.title}. Configurar partida.',
                            trailing: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: mode.accent.withAlpha(14),
                              ),
                              child: Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 15,
                                color: mode.accent,
                              ),
                            ),
                            onTap: () => _showModeSheet(context, mode),
                          );
                        }).toList(growable: false),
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
  );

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
              child: GlassContainer(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
                borderRadius: 32,
                blur: 32,
                opacity: context.isDarkTheme ? 0.76 : 0.80,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.84,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 38,
                            height: 5,
                            decoration: BoxDecoration(
                              color: context.textSecondary.withAlpha(65),
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            _ModeIcon(mode: mode, size: 54),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    mode.title,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.headlineSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    mode.subtitle,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: context.textSecondary,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            AppIconButton(
                              tooltip: 'Fechar',
                              size: 44,
                              onPressed: () =>
                                  Navigator.of(sheetContext).pop(),
                              icon: Icons.close_rounded,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _ModeFacts(mode: mode, practice: practice),
                        const SizedBox(height: 24),
                        if (mode.isBrutal)
                          const _BrutalRules()
                        else ...[
                          Text(
                            'Modo de jogo',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          _TrainingSelector(
                            practice: practice,
                            accent: mode.accent,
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
              ),
            ),
          ),
        ),
      ),
    );
    if (shouldStart == true) {
      // Let the sheet finish its reverse transition before pushing the game.
      await Future<void>.delayed(const Duration(milliseconds: 200));
      if (context.mounted) onStart(mode, practice);
    }
  }
}

extension on GameMode {
  String isPracticeLabel(bool practice) => isBrutal
      ? '15 s por questão'
      : practice
      ? 'Sem cronômetro'
      : '15 s por questão';
}

class _HeroChallenge extends StatelessWidget {
  const _HeroChallenge({required this.best, required this.onPlay});

  final int best;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) => GlassContainer(
    blur: 0,
    borderRadius: 30,
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF17243B), Color(0xFF123D68), Color(0xFF493A80)],
    ),
    borderColor: Colors.white.withAlpha(36),
    shadows: const [
      BoxShadow(
        color: Color(0x33002955),
        blurRadius: 30,
        offset: Offset(0, 14),
      ),
    ],
    child: Stack(
      children: [
        Positioned(
          right: -12,
          top: -34,
          child: IgnorePointer(
            child: Text(
              '∑',
              style: TextStyle(
                color: Colors.white.withAlpha(22),
                fontSize: 180,
                height: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        Positioned(
          right: 34,
          bottom: 94,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: -0.14,
              child: Text(
                '×  ÷',
                style: TextStyle(
                  color: Colors.white.withAlpha(24),
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppPill(
                    label: 'DESAFIO PRINCIPAL',
                    icon: Icons.bolt_rounded,
                    color: AppTheme.cyan,
                    onDark: true,
                  ),
                  const Spacer(),
                  const AppIconBadge(
                    icon: Icons.bolt_rounded,
                    color: AppTheme.cyan,
                    size: 42,
                    onDark: true,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Modo Brutal',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 31,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Text(
                  '1 vida · 15 s por resposta',
                  style: TextStyle(
                    color: Colors.white.withAlpha(205),
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(
                    Icons.emoji_events_rounded,
                    size: 17,
                    color: Colors.white.withAlpha(205),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      best > 0 ? 'Recorde: $best acertos' : 'Sem recorde ainda',
                      style: TextStyle(
                        color: Colors.white.withAlpha(205),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Jogar agora',
                icon: Icons.play_arrow_rounded,
                variant: AppButtonVariant.glass,
                onPressed: onPlay,
              ),
            ],
          ),
        ),
      ],
    ),
  );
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
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [mode.accent.withAlpha(32), mode.accent.withAlpha(14)],
      ),
      borderRadius: BorderRadius.circular(size * 0.32),
      border: Border.all(color: mode.accent.withAlpha(22)),
    ),
    alignment: Alignment.center,
    child: Icon(mode.icon, color: mode.accent, size: size * 0.48),
  );
}

class _BrutalRules extends StatelessWidget {
  const _BrutalRules();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    child: Column(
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
    ),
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
  Widget build(BuildContext context) => Wrap(
    spacing: 16,
    runSpacing: 10,
    children: [
      _Fact(
        icon: practice ? Icons.all_inclusive_rounded : Icons.timer_outlined,
        label: mode.isPracticeLabel(practice),
        color: mode.accent,
      ),
      _Fact(
        icon: Icons.favorite_rounded,
        label: mode.isBrutal
            ? '1 vida'
            : practice
            ? 'Vidas infinitas'
            : '2 vidas',
        color: AppTheme.red,
      ),
      const _Fact(
        icon: Icons.keyboard_alt_outlined,
        label: 'Alternativas ou teclado',
        color: AppTheme.purple,
      ),
    ],
  );
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 5),
      Text(
        label,
        style: TextStyle(
          color: context.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}

class _TrainingSelector extends StatelessWidget {
  const _TrainingSelector({
    required this.practice,
    required this.accent,
    required this.onChanged,
  });

  final bool practice;
  final Color accent;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      GlassContainer(
        blur: 0,
        opacity: context.isDarkTheme ? 0.42 : 0.52,
        borderRadius: 18,
        padding: const EdgeInsets.all(4),
        shadows: const [],
        child: Row(
          children: [
            Expanded(
              child: _TrainingOption(
                selected: !practice,
                icon: Icons.timer_rounded,
                label: 'Desafio',
                accent: accent,
                onTap: () => onChanged(false),
              ),
            ),
            Expanded(
              child: _TrainingOption(
                selected: practice,
                icon: Icons.self_improvement_rounded,
                label: 'Treino livre',
                accent: accent,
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
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: AppPressable(
      pressedScale: 0.985,
      child: Material(
        type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: context.reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? accent.withAlpha(28) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 19,
                color: selected ? accent : context.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? accent : context.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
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
