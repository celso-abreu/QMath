import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qmath/models/game_mode.dart';
import 'package:qmath/models/ranking_entry.dart';
import 'package:qmath/screens/ranking_screen.dart';
import 'package:qmath/services/progress_store.dart';
import 'package:qmath/theme/app_theme.dart';

void main() {
  test('ranking ordena, desempata, filtra e limita resultados reais', () {
    final progress = PlayerProgress(
      history: [
        _record('add', 1000, correct: 10, day: 1),
        _record('mul', 1000, correct: 12, day: 2),
        _record('add', 2000, correct: 20, day: 3),
        _record('div', 500, correct: 5, day: 4),
      ],
    );

    final ranking = buildRanking(progress);
    expect(ranking.map((entry) => entry.record.score), [2000, 1000, 1000, 500]);
    expect(ranking[1].mode, GameMode.multiplication);
    expect(ranking.map((entry) => entry.position), [1, 2, 3, 4]);

    final addition = buildRanking(progress, filter: GameMode.addition);
    expect(addition, hasLength(2));
    expect(addition.every((entry) => entry.mode == GameMode.addition), isTrue);
    expect(buildRanking(progress, limit: 2), hasLength(2));
  });

  testWidgets('ranking filtra arena e oferece retorno ao resultado geral', (
    tester,
  ) async {
    _setSurface(tester);
    await tester.pumpWidget(_app(RankingScreen(progress: _progress, onPlay: () {})));
    await tester.pumpAndSettle();

    expect(find.text('Ranking'), findsOneWidget);
    expect(find.text('Seu top 3'), findsOneWidget);
    expect(find.text('Classificação'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Ranking')).dy, lessThan(80));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(DropdownButton<GameMode?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Equações').last);
    await tester.pumpAndSettle();

    expect(find.text('Nenhum resultado nesta arena'), findsOneWidget);
    await tester.tap(find.text('Ver todas as arenas'));
    await tester.pumpAndSettle();
    expect(find.text('Seu top 3'), findsOneWidget);
  });

  testWidgets('ranking vazio leva o jogador às arenas', (tester) async {
    var playRequested = false;
    await tester.pumpWidget(
      _app(
        RankingScreen(
          progress: const PlayerProgress(),
          onPlay: () => playRequested = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Escolher desafio'));
    expect(playRequested, isTrue);
  });

  testWidgets('ranking preenchido não apresenta overflow em 320 dp', (
    tester,
  ) async {
    _setSurface(tester, width: 320, height: 700);
    await tester.pumpWidget(
      _app(
        RankingScreen(progress: _progress, onPlay: () {}),
        dark: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Seu top 3'), findsOneWidget);
  });
}

GameRecord _record(
  String mode,
  int score, {
  required int correct,
  required int day,
}) => GameRecord(
  modeKey: mode,
  score: score,
  correct: correct,
  level: 2,
  streak: correct,
  finishedAt: DateTime(2026, 11, day),
);

final _progress = PlayerProgress(
  history: [
    _record('mix', 18420, correct: 27, day: 30),
    _record('mul', 11250, correct: 25, day: 28),
    _record('add', 9280, correct: 22, day: 25),
    _record('div', 6890, correct: 16, day: 22),
  ],
);

void _setSurface(
  WidgetTester tester, {
  double width = 390,
  double height = 844,
}) {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = Size(width * 2, height * 2);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Widget _app(Widget home, {bool dark = false}) => MaterialApp(
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
  themeMode: dark ? ThemeMode.dark : ThemeMode.light,
  home: home,
);
