import 'package:flutter_test/flutter_test.dart';
import 'package:qmath/models/game_mode.dart';
import 'package:qmath/models/game_result.dart';
import 'package:qmath/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  GameResult result({bool practice = false, int score = 1200}) => GameResult(
    mode: GameMode.addition,
    score: score,
    level: 3,
    correct: 12,
    mistakes: 1,
    bestStreak: 8,
    isPractice: practice,
    finishedAt: DateTime.utc(2026, 11, 30),
  );

  test('registra partida e mantém os melhores resultados', () async {
    final first = await ProgressStore.record(result());
    expect(first.sessions, 1);
    expect(first.totalCorrect, 12);
    expect(first.bestStreak, 8);
    expect(first.bestScore[GameMode.addition.key], 1200);
    expect(first.bestCorrect[GameMode.addition.key], 12);
    expect(first.history, hasLength(1));

    final second = await ProgressStore.record(result(score: 900));
    expect(second.sessions, 2);
    expect(second.totalCorrect, 24);
    expect(second.bestScore[GameMode.addition.key], 1200);
    expect(second.history, hasLength(2));

    final restored = await ProgressStore.load();
    expect(restored.sessions, 2);
    expect(restored.bestScore[GameMode.addition.key], 1200);
  });

  test('treino livre não altera progresso ou recordes', () async {
    await ProgressStore.record(result());
    final afterPractice = await ProgressStore.record(result(practice: true));

    expect(afterPractice.sessions, 1);
    expect(afterPractice.totalCorrect, 12);
    expect(afterPractice.history, hasLength(1));
  });
}
