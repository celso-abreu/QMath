import 'dart:math' as math;

import '../models/game_mode.dart';
import '../models/game_result.dart';

class _Draft {
  const _Draft({
    required this.expression,
    required this.answer,
    this.hasDecimal = false,
    this.isEquation = false,
    this.phase = 'Aquecimento',
  });

  final String expression;
  final num answer;
  final bool hasDecimal;
  final bool isEquation;
  final String phase;
}

class QuestionEngine {
  QuestionEngine({math.Random? random}) : _random = random ?? math.Random();

  final math.Random _random;

  MathQuestion create(GameMode mode, {required int correct}) {
    final phase = _phaseName(correct);
    final draft = mode == GameMode.brutal
        ? _makeBrutal(correct, phase)
        : _makeArena(mode, correct, phase);
    return MathQuestion(
      expression: draft.expression,
      answer: draft.answer,
      options: _makeOptions(draft.answer, draft.hasDecimal),
      phase: draft.phase,
      isEquation: draft.isEquation,
      hasDecimal: draft.hasDecimal,
    );
  }

  _Draft _makeBrutal(int correct, String phase) {
    final operations = correct < 19
        ? const ['add', 'sub', 'mul', 'div']
        : const ['add', 'sub', 'mul', 'div', 'percent'];
    final operation = operations[_random.nextInt(operations.length)];
    final useDecimal =
        correct >= 19 &&
        operation != 'percent' &&
        _random.nextDouble() < (correct < 30 ? 0.35 : 0.26);

    var draft = useDecimal
        ? _decimalBase(operation, correct, phase)
        : _integerBase(operation, correct, phase);

    if (correct >= 30) {
      final roll = _random.nextDouble();
      final complexity = correct < 45
          ? (roll < 0.35 ? 1 : 2)
          : (roll < 0.23
                ? 1
                : roll < 0.86
                ? 2
                : 3);
      if (complexity >= 2) {
        final first = _rand(correct >= 45 ? 7 : 5, correct >= 45 ? 72 : 45);
        final subtractFirst =
            draft.answer > first && _random.nextDouble() < 0.36;
        draft = _extend(draft, subtractFirst ? '−' : '+', first, phase);

        if (complexity >= 3) {
          if (_random.nextDouble() < 0.45) {
            final multiplier = _rand(2, correct >= 45 ? 6 : 4);
            draft = _multiplyDraft(draft, multiplier);
          } else {
            final change = _rand(10, correct >= 45 ? 140 : 90);
            final canSubtract = draft.answer > change;
            final subtract = canSubtract && _random.nextDouble() < 0.25;
            draft = _extend(draft, subtract ? '−' : '+', change, phase);
          }
        }
      }
    }
    return draft;
  }

  _Draft _integerBase(String operation, int correct, String phase) {
    final range = correct < 5
        ? 0
        : correct < 15
        ? 1
        : correct < 19
        ? 2
        : correct < 30
        ? 3
        : correct < 45
        ? 4
        : correct < 60
        ? 5
        : 6;

    switch (operation) {
      case 'add':
        const ranges = [
          [2, 12, 2, 12],
          [10, 39, 4, 29],
          [20, 65, 15, 45],
          [25, 98, 11, 65],
          [30, 145, 15, 95],
          [40, 240, 18, 140],
          [45, 340, 25, 200],
        ];
        final r = ranges[range];
        final a = _rand(r[0], r[1]);
        final b = _rand(r[2], r[3]);
        return _Draft(expression: '$a + $b', answer: a + b, phase: phase);
      case 'sub':
        const ranges = [
          [8, 25, 1, 9],
          [22, 67, 3, 28],
          [44, 100, 10, 48],
          [58, 150, 12, 78],
          [70, 240, 18, 120],
          [95, 375, 22, 185],
          [120, 540, 24, 250],
        ];
        final r = ranges[range];
        final a = _rand(r[0], r[1]);
        final b = _rand(r[2], math.min(a - 1, r[3]).toInt());
        return _Draft(expression: '$a − $b', answer: a - b, phase: phase);
      case 'mul':
        const ranges = [
          [2, 6, 2, 6],
          [3, 9, 3, 9],
          [5, 12, 3, 9],
          [5, 14, 3, 12],
          [7, 18, 3, 13],
          [8, 24, 4, 17],
          [9, 32, 4, 23],
        ];
        final r = ranges[range];
        final a = _rand(r[0], r[1]);
        final b = _rand(r[2], r[3]);
        return _Draft(expression: '$a × $b', answer: a * b, phase: phase);
      case 'div':
        const ranges = [
          [2, 6, 2, 6],
          [2, 9, 3, 10],
          [3, 10, 4, 13],
          [3, 12, 4, 16],
          [3, 13, 5, 20],
          [3, 16, 6, 26],
          [4, 19, 7, 34],
        ];
        final r = ranges[range];
        final divisor = _rand(r[0], r[1]);
        final quotient = _rand(r[2], r[3]);
        return _Draft(
          expression: '${divisor * quotient} ÷ $divisor',
          answer: quotient,
          phase: phase,
        );
      case 'percent':
        final possible = correct < 30
            ? const [10, 20, 25, 50, 75]
            : const [5, 10, 12, 15, 20, 25, 30, 40, 50, 75];
        final percent = possible[_random.nextInt(possible.length)];
        final factor = 100 ~/ _gcd(100, percent);
        final multiplier = _rand(correct < 30 ? 2 : 4, correct < 30 ? 15 : 36);
        final base = factor * multiplier;
        return _Draft(
          expression: '$percent% de $base',
          answer: percent * base ~/ 100,
          phase: phase,
        );
      default:
        throw StateError('Operação Brutal desconhecida: $operation');
    }
  }

  _Draft _decimalBase(String operation, int correct, String phase) {
    final easy = correct < 30;
    switch (operation) {
      case 'add':
        final a = _rand(easy ? 15 : 30, easy ? 85 : 185);
        final b = _rand(easy ? 10 : 21, easy ? 60 : 125);
        return _Draft(
          expression: '${_tenths(a)} + ${_tenths(b)}',
          answer: (a + b) / 10,
          hasDecimal: true,
          phase: phase,
        );
      case 'sub':
        final a = _rand(easy ? 35 : 65, easy ? 115 : 245);
        final b = _rand(12, math.min(a - 5, easy ? 65 : 130).toInt());
        return _Draft(
          expression: '${_tenths(a)} − ${_tenths(b)}',
          answer: (a - b) / 10,
          hasDecimal: true,
          phase: phase,
        );
      case 'mul':
        final tenths = easy
            ? const [15, 25, 35, 45, 55, 65, 75, 85]
            : const [15, 25, 35, 45, 55, 65, 75, 85, 95, 125];
        final a = tenths[_random.nextInt(tenths.length)];
        final b = _rand(2, easy ? 5 : 8);
        return _Draft(
          expression: '${_tenths(a)} × $b',
          answer: a * b / 10,
          hasDecimal: true,
          phase: phase,
        );
      case 'div':
        final divisor = _rand(2, easy ? 4 : 7);
        final quotientTenths = _rand(easy ? 15 : 24, easy ? 65 : 130);
        final dividendTenths = divisor * quotientTenths;
        return _Draft(
          expression: '${_tenths(dividendTenths)} ÷ $divisor',
          answer: quotientTenths / 10,
          hasDecimal: true,
          phase: phase,
        );
      default:
        return _integerBase(operation, correct, phase);
    }
  }

  _Draft _extend(_Draft draft, String operation, int value, String phase) {
    final nextAnswer = operation == '−'
        ? draft.answer.toDouble() - value
        : draft.answer.toDouble() + value;
    return _Draft(
      expression: '(${draft.expression}) $operation $value',
      answer: draft.hasDecimal ? _roundOne(nextAnswer) : nextAnswer.round(),
      hasDecimal: draft.hasDecimal,
      phase: phase,
    );
  }

  _Draft _multiplyDraft(_Draft draft, int multiplier) => _Draft(
    expression: '(${draft.expression}) × $multiplier',
    answer: draft.hasDecimal
        ? _roundOne(draft.answer.toDouble() * multiplier)
        : draft.answer.toInt() * multiplier,
    hasDecimal: draft.hasDecimal,
    phase: draft.phase,
  );

  _Draft _makeArena(GameMode mode, int correct, String phase) {
    final step = correct < 10
        ? 0
        : correct < 20
        ? 1
        : correct < 30
        ? 2
        : correct < 45
        ? 3
        : 4;
    switch (mode) {
      case GameMode.addition:
        final a = _rand(step == 0 ? 3 : 25, step == 0 ? 69 : 240);
        final b = _rand(step == 0 ? 2 : 18, step == 0 ? 59 : 180);
        return _Draft(expression: '$a + $b', answer: a + b, phase: phase);
      case GameMode.subtraction:
        final a = _rand(step == 0 ? 12 : 75, step == 0 ? 95 : 400);
        final b = _rand(2, math.min(a - 1, step == 0 ? 70 : 280).toInt());
        return _Draft(expression: '$a − $b', answer: a - b, phase: phase);
      case GameMode.multiplication:
        final a = _rand(step == 0 ? 2 : 9, step == 0 ? 12 : 22);
        final b = _rand(step == 0 ? 2 : 7, step == 0 ? 11 : 19);
        return _Draft(expression: '$a × $b', answer: a * b, phase: phase);
      case GameMode.division:
        final divisor = _rand(2, step == 0 ? 10 : 14);
        final quotient = _rand(2, step == 0 ? 12 : 27);
        return _Draft(
          expression: '${divisor * quotient} ÷ $divisor',
          answer: quotient,
          phase: phase,
        );
      case GameMode.percentage:
        final values = step == 0
            ? const [5, 10, 20, 25, 50, 75]
            : const [10, 15, 20, 25, 30, 40, 50, 60, 75];
        final percent = values[_random.nextInt(values.length)];
        final factor = 100 ~/ _gcd(100, percent);
        final base = factor * _rand(1, step == 0 ? 10 : 25);
        return _Draft(
          expression: '$percent% de $base',
          answer: percent * base ~/ 100,
          phase: phase,
        );
      case GameMode.powers:
        final base = _rand(2, step < 2 ? 6 : 10);
        final exponent = _rand(2, step < 2 ? 3 : 4);
        final answer = math.pow(base, exponent).toInt();
        final superscript = switch (exponent) {
          2 => '²',
          3 => '³',
          _ => '⁴',
        };
        return _Draft(
          expression: '$base$superscript',
          answer: answer,
          phase: phase,
        );
      case GameMode.roots:
        final root = _rand(2, step == 0 ? 10 : 20);
        return _Draft(
          expression: '√${root * root}',
          answer: root,
          phase: phase,
        );
      case GameMode.fractions:
        final denominator = [2, 3, 4, 5, 6, 8][_random.nextInt(6)];
        final numerator = _rand(1, denominator - 1);
        final whole = denominator * _rand(2, step < 2 ? 9 : 20);
        return _Draft(
          expression: '$numerator/$denominator de $whole',
          answer: numerator * (whole ~/ denominator),
          phase: phase,
        );
      case GameMode.expressions:
        final a = _rand(2, step == 0 ? 15 : 58);
        final b = _rand(2, step == 0 ? 6 : 12);
        final c = _rand(2, step == 0 ? 5 : 12);
        if (step < 2) {
          return _Draft(
            expression: '$a + $b × $c',
            answer: a + b * c,
            phase: phase,
          );
        }
        return _Draft(
          expression: '($a + $b) × $c',
          answer: (a + b) * c,
          phase: phase,
        );
      case GameMode.equations:
        final x = _rand(2, step < 2 ? 15 : 35);
        final coefficient = _rand(2, 8);
        final constant = _rand(2, 18);
        final total = coefficient * x + constant;
        return _Draft(
          expression: 'Encontre x: ${coefficient}x + $constant = $total',
          answer: x,
          isEquation: true,
          phase: phase,
        );
      case GameMode.brutal:
        return _makeBrutal(correct, phase);
    }
  }

  List<num> _makeOptions(num answer, bool decimal) {
    final values = <double>[answer.toDouble()];
    var attempts = 0;
    while (values.length < 4 && attempts++ < 100) {
      final distance = decimal ? _rand(1, 18) / 10 : _rand(1, 9).toDouble();
      final direction = _random.nextBool() ? 1 : -1;
      final candidate = answer.toDouble() + distance * direction;
      if (candidate < 0) continue;
      final value = decimal ? _roundOne(candidate) : candidate.roundToDouble();
      if (!values.any((existing) => (existing - value).abs() < 0.0001)) {
        values.add(value);
      }
    }
    var fallback = 1;
    while (values.length < 4) {
      final candidate = answer.toDouble() + fallback++ * (decimal ? 0.1 : 1.0);
      if (!values.any((existing) => (existing - candidate).abs() < 0.0001)) {
        values.add(candidate);
      }
    }
    final result =
        values
            .map<num>((value) => decimal ? _roundOne(value) : value.round())
            .toList()
          ..shuffle(_random);
    return result;
  }

  int _rand(int min, int max) => min + _random.nextInt(max - min + 1);

  int _gcd(int a, int b) {
    while (b != 0) {
      final remainder = a % b;
      a = b;
      b = remainder;
    }
    return a;
  }

  String _phaseName(int correct) => correct < 15
      ? 'Aquecimento'
      : correct < 30
      ? 'Evolução'
      : correct < 45
      ? 'Desafio'
      : correct < 60
      ? 'Avançado'
      : 'Genius';

  String _tenths(int value) =>
      (value / 10).toStringAsFixed(1).replaceAll('.', ',');

  double _roundOne(double value) => (value * 10).roundToDouble() / 10;
}
