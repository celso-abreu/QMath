import 'game_mode.dart';

class MathQuestion {
  const MathQuestion({
    required this.expression,
    required this.answer,
    required this.options,
    required this.phase,
    this.isEquation = false,
    this.hasDecimal = false,
  });

  final String expression;
  final num answer;
  final List<num> options;
  final String phase;
  final bool isEquation;
  final bool hasDecimal;

  bool matches(num value) =>
      (value.toDouble() - answer.toDouble()).abs() < 0.0001;
}

class GameResult {
  const GameResult({
    required this.mode,
    required this.score,
    required this.level,
    required this.correct,
    required this.mistakes,
    required this.bestStreak,
    required this.isPractice,
    required this.finishedAt,
  });

  final GameMode mode;
  final int score;
  final int level;
  final int correct;
  final int mistakes;
  final int bestStreak;
  final bool isPractice;
  final DateTime finishedAt;
}
