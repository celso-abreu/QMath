import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_mode.dart';
import '../models/game_result.dart';

class GameRecord {
  const GameRecord({
    required this.modeKey,
    required this.score,
    required this.correct,
    required this.level,
    required this.streak,
    required this.finishedAt,
  });

  final String modeKey;
  final int score;
  final int correct;
  final int level;
  final int streak;
  final DateTime finishedAt;

  Map<String, Object?> toJson() => {
    'mode': modeKey,
    'score': score,
    'correct': correct,
    'level': level,
    'streak': streak,
    'at': finishedAt.toIso8601String(),
  };

  factory GameRecord.fromJson(Map<String, dynamic> json) => GameRecord(
    modeKey: json['mode']?.toString() ?? 'mix',
    score: _asInt(json['score']),
    correct: _asInt(json['correct']),
    level: _asInt(json['level'], fallback: 1),
    streak: _asInt(json['streak']),
    finishedAt:
        DateTime.tryParse(json['at']?.toString() ?? '') ?? DateTime.now(),
  );
}

class PlayerProgress {
  const PlayerProgress({
    this.sessions = 0,
    this.totalCorrect = 0,
    this.bestStreak = 0,
    this.bestCorrect = const {},
    this.bestScore = const {},
    this.history = const [],
  });

  final int sessions;
  final int totalCorrect;
  final int bestStreak;
  final Map<String, int> bestCorrect;
  final Map<String, int> bestScore;
  final List<GameRecord> history;

  static PlayerProgress fromJson(Map<String, dynamic> json) {
    final rawCorrect = json['bestCorrect'];
    final rawScore = json['bestScore'];
    final rawHistory = json['history'];
    return PlayerProgress(
      sessions: _asInt(json['sessions']),
      totalCorrect: _asInt(json['totalCorrect']),
      bestStreak: _asInt(json['bestStreak']),
      bestCorrect: _intMap(rawCorrect),
      bestScore: _intMap(rawScore),
      history: rawHistory is List<Object?>
          ? rawHistory
                .whereType<Map<Object?, Object?>>()
                .map(
                  (item) =>
                      GameRecord.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
    );
  }

  Map<String, Object?> toJson() => {
    'sessions': sessions,
    'totalCorrect': totalCorrect,
    'bestStreak': bestStreak,
    'bestCorrect': bestCorrect,
    'bestScore': bestScore,
    'history': history.map((item) => item.toJson()).toList(),
  };
}

class ProgressStore {
  static const _storageKey = 'qmath_flutter_progress_v1';

  static Future<PlayerProgress> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const PlayerProgress();

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return PlayerProgress.fromJson(decoded);
      }
      if (decoded is Map<Object?, Object?>) {
        return PlayerProgress.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Se o cache estiver corrompido, começa com o progresso vazio.
    }
    return const PlayerProgress();
  }

  static Future<PlayerProgress> record(GameResult result) async {
    final current = await load();
    if (result.isPractice) return current;

    final bestCorrect = Map<String, int>.from(current.bestCorrect);
    final bestScore = Map<String, int>.from(current.bestScore);
    bestCorrect[result.mode.key] = _max(
      bestCorrect[result.mode.key] ?? 0,
      result.correct,
    );
    bestScore[result.mode.key] = _max(
      bestScore[result.mode.key] ?? 0,
      result.score,
    );

    final newRecord = GameRecord(
      modeKey: result.mode.key,
      score: result.score,
      correct: result.correct,
      level: result.level,
      streak: result.bestStreak,
      finishedAt: result.finishedAt,
    );
    final history = <GameRecord>[
      newRecord,
      ...current.history,
    ].take(50).toList();
    final updated = PlayerProgress(
      sessions: current.sessions + 1,
      totalCorrect: current.totalCorrect + result.correct,
      bestStreak: _max(current.bestStreak, result.bestStreak),
      bestCorrect: bestCorrect,
      bestScore: bestScore,
      history: history,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(updated.toJson()));
    return updated;
  }
}

int _asInt(Object? value, {int fallback = 0}) =>
    value is num ? value.toInt() : fallback;

Map<String, int> _intMap(Object? value) {
  if (value is! Map) return const {};
  return value.map((key, item) => MapEntry(key.toString(), _asInt(item)));
}

int _max(int a, int b) => a > b ? a : b;
