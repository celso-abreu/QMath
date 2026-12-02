import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/game_mode.dart';
import '../models/game_result.dart';
import '../services/question_engine.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/answer_input.dart';
import '../widgets/app_background.dart';
import '../widgets/app_controls.dart';
import '../widgets/app_dialog.dart';
import '../widgets/glass_container.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.mode,
    required this.isPractice,
    this.questionEngine,
  });

  final GameMode mode;
  final bool isPractice;

  /// Optional deterministic engine for widget tests and visual captures.
  final QuestionEngine? questionEngine;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late final QuestionEngine _engine;
  final _remainingNotifier = ValueNotifier<int>(15000);
  final _typedAnswerController = TextEditingController();
  final _typedAnswerFocusNode = FocusNode();
  Timer? _timer;
  Timer? _transitionTimer;
  DateTime? _deadline;
  bool _needsResumePrompt = false;
  MathQuestion? _question;

  int _remainingMs = 15000;
  int _level = 1;
  int _progressInLevel = 0;
  int _correct = 0;
  int _score = 0;
  int _streak = 0;
  int _bestStreak = 0;
  int _mistakes = 0;
  int _questions = 0;
  int _lives = 2;
  bool _locked = false;
  bool _paused = false;
  bool _finished = false;
  bool _allowRoutePop = false;
  int? _selectedIndex;
  AnswerInputMode _inputMode = AnswerInputMode.alternatives;
  String? _inputError;
  String? _feedback;
  bool? _lastAnswerWasCorrect;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _engine = widget.questionEngine ?? QuestionEngine();
    _lives = widget.isPractice ? 0 : (widget.mode.isBrutal ? 1 : 2);
    _question = _engine.create(widget.mode, correct: _correct);
    _questions = 1;
    if (!widget.isPractice) _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _transitionTimer?.cancel();
    _remainingNotifier.dispose();
    _typedAnswerController.dispose();
    _typedAnswerFocusNode.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final leftApp =
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden;
    final canPause = !widget.isPractice && !widget.mode.isBrutal;

    if (leftApp && canPause && !_finished && !_paused) {
      // Pause during answer feedback too. Otherwise the advance timer can
      // create a new question and restart the countdown in the background.
      _typedAnswerFocusNode.unfocus();
      _freezeTimer();
      _transitionTimer?.cancel();
      setState(() {
        _paused = true;
        _needsResumePrompt = true;
      });
    } else if (state == AppLifecycleState.resumed && _needsResumePrompt) {
      _needsResumePrompt = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_finished) _showResumePrompt();
      });
    }
  }

  void _startTimer() {
    _timer?.cancel();
    if (widget.isPractice || _finished || _paused || _locked) return;

    _deadline = DateTime.now().add(Duration(milliseconds: _remainingMs));
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || _locked || _paused || _finished || _deadline == null) {
        return;
      }
      final remaining = _deadline!.difference(DateTime.now()).inMilliseconds;
      if (remaining <= 0) {
        _timeout();
      } else {
        _remainingMs = remaining;
        // Only the timer subtree is rebuilt at 10 Hz, not the whole arena.
        _remainingNotifier.value = remaining;
      }
    });
  }

  void _freezeTimer() {
    _timer?.cancel();
    if (_deadline != null) {
      _remainingMs = _deadline!
          .difference(DateTime.now())
          .inMilliseconds
          .clamp(0, 15000)
          .toInt();
      _remainingNotifier.value = _remainingMs;
    }
    _deadline = null;
  }

  Future<void> _showResumePrompt() async {
    final action = await showAppDialog<String>(
      context: context,
      icon: Icons.pause_rounded,
      title: 'Partida pausada',
      message:
          'Pausamos o cronômetro enquanto você estava fora do app. Continue quando estiver pronto.',
      primaryLabel: 'Continuar',
      primaryValue: 'resume',
      secondaryLabel: 'Finalizar partida',
      secondaryValue: 'end',
      secondaryColor: context.isDarkTheme ? AppTheme.redBright : AppTheme.red,
    );

    if (!mounted || _finished) return;
    if (action == 'end') {
      _finish();
    } else {
      _resumeActivePlay();
    }
  }

  void _resumeActivePlay() {
    if (!mounted || _finished) return;
    setState(() => _paused = false);
    if (_locked) {
      _queueAdvance();
    } else {
      _startTimer();
      _focusKeyboard();
    }
  }

  void _setInputMode(AnswerInputMode mode) {
    if (_locked || _paused || _finished || _inputMode == mode) return;
    _typedAnswerFocusNode.unfocus();
    setState(() {
      _inputMode = mode;
      _inputError = null;
    });
    if (mode == AnswerInputMode.keyboard) _focusKeyboard();
  }

  void _focusKeyboard() {
    if (_inputMode != AnswerInputMode.keyboard ||
        _locked ||
        _paused ||
        _finished) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_locked && !_paused && !_finished) {
        _typedAnswerFocusNode.requestFocus();
      }
    });
  }

  void _submitTypedAnswer() {
    if (_locked || _paused || _finished) return;
    final value = parseAnswerInput(_typedAnswerController.text);
    if (value == null) {
      setState(() => _inputError = 'Digite um número válido.');
      _typedAnswerFocusNode.requestFocus();
      return;
    }
    _answer(value, -1);
  }

  void _answer(num value, int index) {
    if (_locked || _paused || _finished || _question == null) return;
    _typedAnswerFocusNode.unfocus();
    _freezeTimer();
    if (!widget.isPractice && _remainingMs <= 0) {
      _timeout();
      return;
    }
    final isCorrect = _question!.matches(value);
    if (isCorrect) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.mediumImpact();
    }

    setState(() {
      _locked = true;
      _selectedIndex = index;
      _inputError = null;
      _lastAnswerWasCorrect = isCorrect;

      if (isCorrect) {
        _correct += 1;
        _progressInLevel += 1;
        _streak += 1;
        if (_streak > _bestStreak) _bestStreak = _streak;

        final streakBonus = _streak < 15 ? _streak : 15;
        final earned = widget.isPractice
            ? 0
            : 100 + _level * 20 + (_remainingMs ~/ 1000) * 8 + streakBonus * 10;
        _score += earned;
        _feedback = widget.isPractice
            ? 'Resposta certa'
            : '+$earned pontos · sequência $_streak';

        if (_progressInLevel >= 5) {
          _level += 1;
          _progressInLevel = 0;
        }
      } else {
        _mistakes += 1;
        _streak = 0;
        if (!widget.isPractice) _lives -= 1;
        _feedback =
            'Correta: ${formatAnswer(_question!.answer, forceDecimal: _question!.hasDecimal)}';
      }
    });

    _queueAdvance();
  }

  void _timeout() {
    if (_locked || _finished) return;
    _typedAnswerFocusNode.unfocus();
    HapticFeedback.mediumImpact();
    _timer?.cancel();
    _deadline = null;
    _remainingMs = 0;
    _remainingNotifier.value = 0;
    setState(() {
      _locked = true;
      _inputError = null;
      _lastAnswerWasCorrect = false;
      _mistakes += 1;
      _streak = 0;
      if (!widget.isPractice) _lives -= 1;
      _feedback =
          'Tempo esgotado · correta: ${formatAnswer(_question!.answer, forceDecimal: _question!.hasDecimal)}';
    });

    _queueAdvance();
  }

  void _queueAdvance() {
    _transitionTimer?.cancel();
    // Correct answers keep the pace; incorrect answers stay long enough to
    // read the correction. The player can explicitly advance sooner.
    final delay = _lastAnswerWasCorrect ?? false
        ? const Duration(milliseconds: 1100)
        : const Duration(milliseconds: 1800);
    _transitionTimer = Timer(delay, _advanceAfterFeedback);
  }

  void _advanceAfterFeedback() {
    if (!mounted || _finished || _paused || !_locked) return;
    if (!widget.isPractice && _lives <= 0) {
      _finish();
    } else {
      _nextQuestion();
    }
  }

  void _nextQuestion() {
    if (!mounted || _finished) return;
    _timer?.cancel();
    _transitionTimer?.cancel();
    _deadline = null;
    _remainingMs = 15000;
    _remainingNotifier.value = _remainingMs;
    setState(() {
      _question = _engine.create(widget.mode, correct: _correct);
      _questions += 1;
      _locked = false;
      _selectedIndex = null;
      _inputError = null;
      _typedAnswerController.clear();
      _feedback = null;
      _lastAnswerWasCorrect = null;
    });
    if (!widget.isPractice) _startTimer();
    _focusKeyboard();
  }

  void _finish() {
    if (_finished) return;
    _typedAnswerFocusNode.unfocus();
    _timer?.cancel();
    _transitionTimer?.cancel();
    _deadline = null;
    final result = GameResult(
      mode: widget.mode,
      score: _score,
      level: _level,
      correct: _correct,
      mistakes: _mistakes,
      bestStreak: _bestStreak,
      isPractice: widget.isPractice,
      finishedAt: DateTime.now(),
    );
    setState(() {
      _finished = true;
      _allowRoutePop = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(result);
    });
  }

  Future<void> _confirmEnd() async {
    if (_finished || _paused) return;
    _typedAnswerFocusNode.unfocus();
    _freezeTimer();
    _transitionTimer?.cancel();
    setState(() => _paused = true);

    final shouldEnd = await showAppDialog<bool>(
      context: context,
      icon: Icons.flag_rounded,
      title: widget.isPractice ? 'Encerrar treino?' : 'Encerrar desafio?',
      message: widget.isPractice
          ? 'Você verá o resumo deste treino. Se preferir, continue sem limite de tempo.'
          : 'Você verá seu resultado parcial. Se preferir, continue de onde parou sem perder tempo.',
      primaryLabel: widget.isPractice ? 'Continuar treino' : 'Continuar jogando',
      primaryValue: false,
      secondaryLabel: 'Encerrar partida',
      secondaryValue: true,
      accent: AppTheme.orange,
      secondaryColor: context.isDarkTheme ? AppTheme.redBright : AppTheme.red,
    );

    if (!mounted || _finished) return;
    if (shouldEnd == true) {
      _finish();
    } else {
      _resumeActivePlay();
    }
  }

  Future<void> _pause() async {
    if (widget.mode.isBrutal ||
        widget.isPractice ||
        _locked ||
        _paused ||
        _finished) {
      return;
    }
    _typedAnswerFocusNode.unfocus();
    _freezeTimer();
    setState(() => _paused = true);

    final action = await showAppDialog<String>(
      context: context,
      icon: Icons.pause_rounded,
      title: 'Desafio pausado',
      message: 'O cronômetro está pausado.',
      primaryLabel: 'Continuar',
      primaryValue: 'resume',
      secondaryLabel: 'Finalizar partida',
      secondaryValue: 'end',
      secondaryColor: context.isDarkTheme ? AppTheme.redBright : AppTheme.red,
    );

    if (!mounted || _finished) return;
    if (action == 'end') {
      _finish();
    } else {
      _resumeActivePlay();
    }
  }

  void _onPopInvoked(bool didPop, GameResult? result) {
    if (!didPop) _confirmEnd();
  }

  @override
  Widget build(BuildContext context) {
    final question = _question;
    if (question == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return PopScope<GameResult>(
      canPop: _allowRoutePop,
      onPopInvokedWithResult: _onPopInvoked,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AppBackground(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale =
                        MediaQuery.textScalerOf(context).scale(16) / 16;
                    final answerExtent =
                        88.0 +
                        ((textScale - 1).clamp(0.0, 1.0) * 50).toDouble();
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                      child: Column(
                        children: [
                          _GameToolbar(
                            mode: widget.mode,
                            questionNumber: _questions,
                            canPause:
                                !widget.mode.isBrutal && !widget.isPractice,
                            onExit: _confirmEnd,
                            onPause: _locked || _paused ? null : _pause,
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.topCenter,
                              child: SizedBox(
                                width: constraints.maxWidth - 40,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                          _GameHud(
                            score: _score,
                            level: _level,
                            levelProgress: _progressInLevel,
                            lives: _lives,
                            isPractice: widget.isPractice,
                          ),
                          const SizedBox(height: 16),
                          ValueListenableBuilder<int>(
                            valueListenable: _remainingNotifier,
                            builder: (context, remaining, _) {
                              final timerProgress = widget.isPractice
                                  ? 1.0
                                  : (remaining / 15000)
                                        .clamp(0.0, 1.0)
                                        .toDouble();
                              final timerColor = widget.isPractice
                                  ? AppTheme.green
                                  : timerProgress < 0.25
                                  ? (context.isDarkTheme
                                        ? AppTheme.redBright
                                        : AppTheme.red)
                                  : AppTheme.primary;
                              final timerLabel = widget.isPractice
                                  ? 'Sem limite'
                                  : '${(remaining / 1000).toStringAsFixed(1).replaceAll('.', ',')} s';
                              return AnimatedSwitcher(
                                duration: context.motion(
                                  const Duration(milliseconds: 180),
                                ),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                child: _QuestionCard(
                                  key: ValueKey('question-$_questions'),
                                  question: question,
                                  timerProgress: timerProgress,
                                  timerLabel: timerLabel,
                                  timerColor: timerColor,
                                  isPractice: widget.isPractice,
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          AnswerInputSelector(
                            value: _inputMode,
                            onChanged: _locked || _paused
                                ? null
                                : _setInputMode,
                          ),
                          const SizedBox(height: 12),
                          AnimatedSwitcher(
                            duration: context.motion(
                              const Duration(milliseconds: 180),
                            ),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: _inputMode == AnswerInputMode.alternatives
                                ? _AnswerGrid(
                                    key: ValueKey('answer-panel-$_questions'),
                                    question: question,
                                    columns: constraints.maxWidth >= 650
                                        ? 4
                                        : 2,
                                    answerExtent: answerExtent,
                                    locked: _locked,
                                    selectedIndex: _selectedIndex,
                                    onAnswer: _answer,
                                  )
                                : KeyboardAnswer(
                                    key: ValueKey('answer-panel-$_questions'),
                                    controller: _typedAnswerController,
                                    focusNode: _typedAnswerFocusNode,
                                    decimal: question.hasDecimal,
                                    locked: _locked,
                                    errorText: _inputError,
                                    onChanged: (value) {
                                      if (_inputError != null) {
                                        setState(() => _inputError = null);
                                      }
                                    },
                                    onClear: () {
                                      _typedAnswerController.clear();
                                      if (_inputError != null) {
                                        setState(() => _inputError = null);
                                      }
                                    },
                                    onSubmit: _submitTypedAnswer,
                                  ),
                          ),
                          const SizedBox(height: 14),
                          AnimatedSwitcher(
                            duration: context.motion(
                              const Duration(milliseconds: 200),
                            ),
                            child: _feedback == null
                                ? const SizedBox(
                                    height: 64,
                                    key: ValueKey('empty-feedback'),
                                  )
                                : _FeedbackBanner(
                                    key: ValueKey(
                                      'feedback-$_questions-$_feedback',
                                    ),
                                    text: _feedback!,
                                    isCorrect: _lastAnswerWasCorrect ?? false,
                                    continueLabel:
                                        !widget.isPractice && _lives <= 0
                                        ? 'Ver resultado'
                                        : 'Próxima',
                                    onContinue: _advanceAfterFeedback,
                                  ),
                          ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GameToolbar extends StatelessWidget {
  const _GameToolbar({
    required this.mode,
    required this.questionNumber,
    required this.canPause,
    required this.onExit,
    required this.onPause,
  });

  final GameMode mode;
  final int questionNumber;
  final bool canPause;
  final VoidCallback onExit;
  final VoidCallback? onPause;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AppIconButton(
        tooltip: 'Encerrar desafio',
        icon: Icons.close_rounded,
        onPressed: onExit,
      ),
      Expanded(
        child: Column(
          children: [
            Text(
              mode.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 3),
            Text(
              'Questão ${questionNumber.toString().padLeft(2, '0')}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: context.textSecondary),
            ),
          ],
        ),
      ),
      if (canPause)
        AppIconButton(
          tooltip: 'Pausar desafio',
          icon: Icons.pause_rounded,
          onPressed: onPause,
        )
      else
        const SizedBox(width: 48, height: 48),
    ],
  );
}

class _GameHud extends StatelessWidget {
  const _GameHud({
    required this.score,
    required this.level,
    required this.levelProgress,
    required this.lives,
    required this.isPractice,
  });

  final int score;
  final int level;
  final int levelProgress;
  final int lives;
  final bool isPractice;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _HudMetric(
                label: 'PONTOS',
                value: formatNumber(score),
                color: AppTheme.primary,
              ),
            ),
            _HudDivider(),
            Expanded(
              child: _HudMetric(
                label: 'NÍVEL',
                value: '$level',
                color: AppTheme.purple,
              ),
            ),
            _HudDivider(),
            Expanded(child: _Lives(lives: lives, isPractice: isPractice)),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          label: 'Progresso do nível: $levelProgress de 5 acertos',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              minHeight: 5,
              value: levelProgress / 5,
              backgroundColor: AppTheme.primary.withAlpha(15),
              color: AppTheme.primary,
            ),
          ),
        ),
      ],
    ),
  );
}

class _HudMetric extends StatelessWidget {
  const _HudMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        label,
        style: TextStyle(
          color: context.textSecondary,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
      const SizedBox(height: 5),
      Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 20,
          height: 1,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
    ],
  );
}

class _Lives extends StatelessWidget {
  const _Lives({required this.lives, required this.isPractice});

  final int lives;
  final bool isPractice;

  @override
  Widget build(BuildContext context) {
    final heartColor = context.isDarkTheme ? AppTheme.redBright : AppTheme.red;
    return Semantics(
      label: isPractice
          ? 'Vidas infinitas'
          : lives == 1
          ? '1 vida restante'
          : '$lives vidas restantes',
      child: Column(
        children: [
          Text(
            'VIDAS',
            style: TextStyle(
              color: context.textSecondary,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 23,
            child: isPractice
                ? const Center(
                    child: Text(
                      '∞',
                      style: TextStyle(
                        color: AppTheme.green,
                        fontSize: 25,
                        height: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List<Widget>.generate(
                      lives.clamp(0, 2).toInt(),
                      (index) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Icon(
                          Icons.favorite_rounded,
                          color: heartColor,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _HudDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 34,
    margin: const EdgeInsets.symmetric(horizontal: 8),
    color: context.hairline,
  );
}

class _QuestionMeta extends StatelessWidget {
  const _QuestionMeta({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 5),
      Flexible(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    super.key,
    required this.question,
    required this.timerProgress,
    required this.timerLabel,
    required this.timerColor,
    required this.isPractice,
  });

  final MathQuestion question;
  final double timerProgress;
  final String timerLabel;
  final Color timerColor;
  final bool isPractice;

  @override
  Widget build(BuildContext context) {
    final expression = question.isEquation
        ? question.expression
        : '${question.expression} = ?';
    final fontSize = expression.length > 28 ? 27.0 : 36.0;

    return GlassContainer(
      blur: 0,
      opacity: context.isDarkTheme ? 0.72 : 0.82,
      borderRadius: 28,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      shadows: const [
        BoxShadow(
          color: Color(0x0D000000),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
      ],
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _QuestionMeta(
                    label: question.phase,
                    icon: Icons.auto_awesome_rounded,
                    color: AppTheme.purple,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _QuestionMeta(
                label: timerLabel,
                icon: isPractice
                    ? Icons.all_inclusive_rounded
                    : Icons.timer_rounded,
                color: timerColor,
              ),
            ],
          ),
          const SizedBox(height: 26),
          Semantics(
            liveRegion: true,
            label: expression,
            child: Text(
              expression,
              textAlign: TextAlign.center,
              maxLines: 3,
              style: TextStyle(
                color: context.textPrimary,
                fontSize: fontSize,
                height: 1.2,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.8,
              ),
            ),
          ),
          if (question.isEquation) ...[
            const SizedBox(height: 10),
            Text(
              'Qual é o valor de x?',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: context.textSecondary),
            ),
          ],
          const SizedBox(height: 22),
          Semantics(
            label: isPractice
                ? 'Treino sem limite de tempo'
                : 'Tempo restante: $timerLabel',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: timerProgress, end: timerProgress),
                duration: context.reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 100),
                builder: (context, value, _) => LinearProgressIndicator(
                  minHeight: 6,
                  value: value,
                  backgroundColor: timerColor.withAlpha(16),
                  color: timerColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnswerGrid extends StatelessWidget {
  const _AnswerGrid({
    super.key,
    required this.question,
    required this.columns,
    required this.answerExtent,
    required this.locked,
    required this.selectedIndex,
    required this.onAnswer,
  });

  final MathQuestion question;
  final int columns;
  final double answerExtent;
  final bool locked;
  final int? selectedIndex;
  final void Function(num value, int index) onAnswer;

  @override
  Widget build(BuildContext context) {
    final rowCount = (question.options.length / columns).ceil();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var row = 0; row < rowCount; row += 1) ...[
          if (row > 0) const SizedBox(height: 12),
          Row(
            children: [
              for (var column = 0; column < columns; column += 1) ...[
                if (column > 0) const SizedBox(width: 12),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final index = row * columns + column;
                      if (index >= question.options.length) {
                        return const SizedBox.shrink();
                      }
                      return SizedBox(
                        height: answerExtent,
                        child: _AnswerCard(
                          value: question.options[index],
                          index: index,
                          question: question,
                          locked: locked,
                          selected: selectedIndex == index,
                          onTap: () =>
                              onAnswer(question.options[index], index),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({
    required this.value,
    required this.index,
    required this.question,
    required this.locked,
    required this.selected,
    required this.onTap,
  });

  final num value;
  final int index;
  final MathQuestion question;
  final bool locked;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isCorrect = question.matches(value);
    final success = context.isDarkTheme ? AppTheme.greenBright : AppTheme.green;
    final error = context.isDarkTheme ? AppTheme.redBright : AppTheme.red;
    var foreground = context.textPrimary;
    var border = context.hairline;
    var background = context.cardSurface;
    var opacity = context.isDarkTheme ? 0.72 : 0.84;
    IconData? stateIcon;

    if (locked && isCorrect) {
      foreground = success;
      border = success.withAlpha(110);
      background = success;
      opacity = context.isDarkTheme ? 0.17 : 0.10;
      stateIcon = Icons.check_circle_rounded;
    } else if (locked && selected) {
      foreground = error;
      border = error.withAlpha(100);
      background = error;
      opacity = context.isDarkTheme ? 0.16 : 0.09;
      stateIcon = Icons.cancel_rounded;
    }

    final letter = String.fromCharCode(65 + index);
    final answerLabel = formatAnswer(
      value,
      forceDecimal: question.hasDecimal,
    );
    final stateLabel = locked && isCorrect
        ? ', resposta correta'
        : locked && selected
        ? ', resposta selecionada incorreta'
        : '';

    return AnimatedOpacity(
      duration: context.reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 180),
      opacity: locked && !isCorrect && !selected ? 0.48 : 1,
      child: AnimatedScale(
        duration: context.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 160),
        scale: locked && selected ? 0.97 : 1,
        child: Semantics(
          button: true,
          enabled: !locked,
          label: 'Alternativa $letter: $answerLabel$stateLabel',
          child: GlassContainer(
            blur: 0,
            color: background,
            opacity: opacity,
            borderColor: border,
            borderWidth: locked && (isCorrect || selected) ? 1.5 : 1,
            borderRadius: 22,
            onTap: locked ? null : onTap,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            shadows: const [],
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  child: SizedBox(
                    width: 25,
                    height: 25,
                    child: Center(
                      child: Text(
                        letter,
                        style: TextStyle(
                          color: context.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        answerLabel,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ),
                ),
                if (stateIcon != null)
                  Positioned(
                    top: 1,
                    right: 0,
                    child: Icon(stateIcon, color: foreground, size: 21),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({
    super.key,
    required this.text,
    required this.isCorrect,
    required this.continueLabel,
    required this.onContinue,
  });

  final String text;
  final bool isCorrect;
  final String continueLabel;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final tint = isCorrect
        ? (context.isDarkTheme ? AppTheme.greenBright : AppTheme.green)
        : (context.isDarkTheme ? AppTheme.redBright : AppTheme.red);
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.only(left: 14, right: 5, top: 7, bottom: 7),
        decoration: BoxDecoration(
          color: tint.withAlpha(context.isDarkTheme ? 24 : 15),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: tint.withAlpha(38)),
        ),
        child: Row(
          children: [
            Icon(
              isCorrect ? Icons.check_circle_rounded : Icons.info_rounded,
              color: tint,
              size: 19,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: tint,
                  fontSize: 12,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 4),
            TextButton(
              onPressed: onContinue,
              style: TextButton.styleFrom(
                foregroundColor: tint,
                minimumSize: const Size(52, 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Text(continueLabel),
            ),
          ],
        ),
      ),
    );
  }
}
