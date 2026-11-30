import 'package:material_ui/material_ui.dart';

import '../models/game_mode.dart';
import '../services/progress_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_background.dart';
import '../widgets/app_controls.dart';
import '../widgets/glass_container.dart';
import '../widgets/stat_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.progress,
    required this.onStart,
    required this.onOpenProfile,
  });

  final PlayerProgress progress;
  final void Function(GameMode mode, bool practice) onStart;
  final VoidCallback onOpenProfile;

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
            final columns = width >= 980
                ? 4
                : width >= 680
                ? 3
                : 2;
            final regularModes = GameMode.values
                .where((mode) => !mode.isBrutal)
                .toList(growable: false);
            final scaledText = MediaQuery.textScalerOf(context).scale(14) / 14;
            final cardExtent =
                174.0 +
                ((scaledText - 1).clamp(0.0, 1.0) * 48).toDouble();

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: SingleChildScrollView(
                  key: const PageStorageKey('home-scroll'),
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    12,
                    horizontalPadding,
                    126,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppReveal(
                        child: Row(
                          children: [
                            const Expanded(child: AppLogo()),
                            AppIconButton(
                              icon: Icons.person_rounded,
                              tooltip: 'Abrir meu progresso',
                              onPressed: onOpenProfile,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 34),
                      AppReveal(
                        delay: 40,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pequenos desafios.\nGrandes evoluções.',
                              style: Theme.of(context).textTheme.headlineLarge,
                            ),
                            const SizedBox(height: 12),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 520),
                              child: Text(
                                'Escolha uma arena, encontre seu ritmo e supere seu recorde um cálculo por vez.',
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(color: context.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                      AppReveal(
                        delay: 80,
                        child: _HeroChallenge(
                          best:
                              progress.bestCorrect[GameMode.brutal.key] ?? 0,
                          onPlay: () =>
                              _showModeSheet(context, GameMode.brutal),
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppReveal(
                        delay: 120,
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
                                value: formatNumber(progress.totalCorrect),
                                label: 'Acertos',
                                icon: Icons.check_rounded,
                                color: AppTheme.green,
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
                          ],
                        ),
                      ),
                      const SizedBox(height: 36),
                      AppReveal(
                        delay: 150,
                        child: AppSectionHeader(
                          title: 'Explore as arenas',
                          subtitle: 'Treino livre ou desafio contra o tempo.',
                          trailing: width >= 420
                              ? TextButton(
                                  onPressed: onOpenProfile,
                                  child: const Text('Ver progresso'),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 16),
                      GridView.builder(
                        itemCount: regularModes.length,
                        shrinkWrap: true,
                        primary: false,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: cardExtent,
                        ),
                        itemBuilder: (context, index) => AppReveal(
                          delay: 160 + (index * 24).clamp(0, 160).toInt(),
                          child: _ModeCard(
                            mode: regularModes[index],
                            best: progress.bestCorrect[regularModes[index].key] ?? 0,
                            onTap: () => _showModeSheet(
                              context,
                              regularModes[index],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Center(
                        child: Text(
                          'Seu progresso fica salvo com privacidade neste aparelho.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: context.textSecondary,
                          ),
                        ),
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

  void _showModeSheet(BuildContext context, GameMode mode) {
    var practice = false;
    showModalBottomSheet<void>(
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
                blur: 28,
                opacity: context.isDarkTheme ? 0.92 : 0.94,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.84,
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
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
                                  const SizedBox(height: 3),
                                  Text(
                                    mode.isBrutal
                                        ? 'O desafio definitivo'
                                        : 'Arena de ${mode.title.toLowerCase()}',
                                    style: TextStyle(
                                      color: context.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Fechar',
                              onPressed: () =>
                                  Navigator.of(sheetContext).pop(),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          mode.subtitle,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: context.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            AppPill(
                              label: mode.isPracticeLabel(practice),
                              icon: practice
                                  ? Icons.all_inclusive_rounded
                                  : Icons.timer_outlined,
                              color: mode.accent,
                            ),
                            AppPill(
                              label: mode.isBrutal
                                  ? '1 vida'
                                  : practice
                                  ? 'Vidas infinitas'
                                  : '2 vidas',
                              icon: Icons.favorite_rounded,
                              color: AppTheme.red,
                            ),
                            const AppPill(
                              label: '4 alternativas',
                              icon: Icons.grid_view_rounded,
                              color: AppTheme.purple,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        if (mode.isBrutal)
                          const _BrutalRules()
                        else ...[
                          Text(
                            'Como você quer jogar?',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          _TrainingChoice(
                            selected: !practice,
                            icon: Icons.timer_rounded,
                            title: 'Desafio cronometrado',
                            detail: '15 segundos por questão · salva seu recorde',
                            accent: mode.accent,
                            onTap: () =>
                                setSheetState(() => practice = false),
                          ),
                          const SizedBox(height: 10),
                          _TrainingChoice(
                            selected: practice,
                            icon: Icons.self_improvement_rounded,
                            title: 'Treino livre',
                            detail: 'Sem pressa, sem vidas e sem alterar recordes',
                            accent: mode.accent,
                            onTap: () => setSheetState(() => practice = true),
                          ),
                        ],
                        const SizedBox(height: 22),
                        AppButton(
                          label: mode.isBrutal
                              ? 'Entrar no modo Brutal'
                              : practice
                              ? 'Começar treino'
                              : 'Começar desafio',
                          icon: Icons.play_arrow_rounded,
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            onStart(mode, practice);
                          },
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: Text(
                            'Você pode encerrar a partida quando quiser.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: context.textSecondary),
                          ),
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
    blur: 16,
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
              const AppPill(
                label: 'DESAFIO EM DESTAQUE',
                icon: Icons.bolt_rounded,
                onDark: true,
              ),
              const SizedBox(height: 20),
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
                  'Uma vida. Quinze segundos por resposta. Até onde você consegue chegar?',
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
                      best > 0
                          ? 'Seu recorde: $best acertos'
                          : 'Seu primeiro recorde começa aqui',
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

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.mode,
    required this.best,
    required this.onTap,
  });

  final GameMode mode;
  final int best;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GlassContainer(
    blur: 0,
    opacity: context.isDarkTheme ? 0.70 : 0.82,
    borderRadius: 22,
    padding: const EdgeInsets.all(15),
    onTap: onTap,
    semanticLabel: best > 0
        ? '${mode.title}. Recorde de $best acertos. Toque para jogar.'
        : '${mode.title}. Toque para jogar.',
    shadows: const [
      BoxShadow(
        color: Color(0x08000000),
        blurRadius: 18,
        offset: Offset(0, 7),
      ),
    ],
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _ModeIcon(mode: mode, size: 40),
            const Spacer(),
            Icon(
              Icons.arrow_outward_rounded,
              size: 17,
              color: context.textSecondary.withAlpha(150),
            ),
          ],
        ),
        const Spacer(),
        Text(
          mode.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: context.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          best > 0 ? '$best acertos · recorde pessoal' : mode.subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: best > 0 ? mode.accent : context.textSecondary,
            fontSize: 11,
            height: 1.3,
            fontWeight: best > 0 ? FontWeight.w600 : FontWeight.w400,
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
  Widget build(BuildContext context) => GlassContainer(
    blur: 0,
    color: AppTheme.primary,
    opacity: 0.07,
    borderColor: AppTheme.primary.withAlpha(32),
    borderRadius: 20,
    padding: const EdgeInsets.all(16),
    shadows: const [],
    child: const Column(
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

class _TrainingChoice extends StatelessWidget {
  const _TrainingChoice({
    required this.selected,
    required this.icon,
    required this.title,
    required this.detail,
    required this.accent,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String detail;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: GlassContainer(
      blur: 0,
      opacity: selected ? 0.08 : 0.56,
      color: selected ? accent : context.cardSurface,
      borderColor: selected ? accent.withAlpha(120) : context.hairline,
      borderWidth: selected ? 1.5 : 1,
      borderRadius: 20,
      onTap: onTap,
      padding: const EdgeInsets.all(15),
      shadows: const [],
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withAlpha(selected ? 28 : 15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: accent, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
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
          Icon(
            selected
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            color: selected ? accent : context.textSecondary.withAlpha(110),
            size: 23,
          ),
        ],
      ),
    ),
  );
}
