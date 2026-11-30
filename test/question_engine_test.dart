import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:qmath/models/game_mode.dart';
import 'package:qmath/services/question_engine.dart';

void main() {
  group('QuestionEngine', () {
    test('gera quatro alternativas únicas e apenas uma correta', () {
      final engine = QuestionEngine(random: math.Random(42));
      const difficultyLevels = [0, 5, 15, 30, 45, 60, 100];

      for (final mode in GameMode.values) {
        for (final correct in difficultyLevels) {
          for (var index = 0; index < 30; index++) {
            final question = engine.create(mode, correct: correct);
            expect(question.expression, isNotEmpty, reason: mode.title);
            expect(question.options, hasLength(4), reason: mode.title);
            expect(question.options.toSet(), hasLength(4), reason: mode.title);
            expect(
              question.options.every((option) => option >= 0),
              isTrue,
              reason: mode.title,
            );
            expect(
              question.options.where(question.matches),
              hasLength(1),
              reason: '${mode.title}: ${question.expression}',
            );
          }
        }
      }
    });
  });
}
