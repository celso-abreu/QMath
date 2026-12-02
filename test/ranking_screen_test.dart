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


  test('meta semanal usa apenas desafios de segunda a domingo', () {
    final now = DateTime(2026, 12, 7, 12); // Segunda-feira.
    expect(now.weekday, DateTime.monday);
    final goal = WeeklyGoal.fromProgress(
      PlayerProgress(history: [
        GameRecord(modeKey: 'mix', score: 100, correct: 2, level: 1, streak: 2, finishedAt: now),
        GameRecord(modeKey: 'add', score: 200, correct: 3, level: 1, streak: 3, finishedAt: DateTime(2026, 11, 29, 23, 59)),
        GameRecord(modeKey: 'mul', score: 300, correct: 4, level: 1, streak: 4, finishedAt: DateTime(2026, 12, 6, 23, 59)),
      ]),
      now,
    );
    expect(goal.challengeCount, 1, reason: 'somente a partida de segunda entra');
    expect(goal.totalScore, 100);
    expect(goal.remaining, 2);
    expect(goal.isComplete, isFalse);
  });

  testWidgets('ranking filtra arena e oferece retorno ao resultado geral', (
    tester,
  ) async {
    _setSurface(tester);
    await tester.pumpWidget(_app(RankingScreen(
      progress: _fourEntryProgress,
      onPlay: () {},
      referenceDate: DateTime(2026, 11, 30),
    )));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ranking-title')), findsOneWidget, reason: 'título inicial');
    expect(find.text('Seu top 3'), findsOneWidget, reason: 'top 3');
    expect(find.text('Classificação'), findsOneWidget, reason: 'classificação');
    expect(tester.getTopLeft(find.byKey(const Key('ranking-title'))).dy, lessThan(80));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(DropdownButton<GameMode?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Equações').last);
    await tester.pumpAndSettle();

    expect(find.text('Nenhum resultado nesta arena'), findsOneWidget, reason: 'estado filtrado');
    await tester.ensureVisible(find.text('Ver todas as arenas'));
    await tester.tap(find.text('Ver todas as arenas'));
    await tester.pumpAndSettle();
    expect(find.text('Seu top 3'), findsOneWidget, reason: 'top 3');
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

  testWidgets('ranking com mais de três mostra classificação completa', (tester) async {
    _setSurface(tester);
    final progress = PlayerProgress(history: [
      ..._progress.history,
      _record('div', 6890, correct: 16, day: 22),
    ]);
    await tester.pumpWidget(_app(RankingScreen(progress: progress, onPlay: () {})));
    await tester.pumpAndSettle();
    expect(find.text('Classificação'), findsOneWidget, reason: 'classificação');
    expect(find.text('4º · Divisão'), findsOneWidget, reason: 'quarta posição');
    expect(tester.takeException(), isNull);
  });

  testWidgets('ranking preenchido não apresenta overflow em 320 dp com texto a 200%', (
    tester,
  ) async {
    _setSurface(tester, width: 320, height: 700);
    await tester.pumpWidget(
      _app(
        RankingScreen(
          progress: _fourEntryProgress,
          onPlay: () {},
          referenceDate: DateTime(2026, 11, 30),
        ),
        dark: true,
        textScale: 2,
      ),
    );
    await tester.pumpAndSettle();

    final exception = tester.takeException();
    if (exception != null) debugDumpApp();
    expect(exception, isNull);
    expect(find.text('Seu top 3'), findsOneWidget, reason: 'top 3');
    await tester.ensureVisible(find.text('Classificação'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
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

final _fourEntryProgress = PlayerProgress(history: [
  ..._progress.history,
  _record('div', 6890, correct: 16, day: 22),
]);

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

Widget _app(Widget home, {bool dark = false, double textScale = 1}) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
  child: MaterialApp(
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
  themeMode: dark ? ThemeMode.dark : ThemeMode.light,
  home: home,
),
);
