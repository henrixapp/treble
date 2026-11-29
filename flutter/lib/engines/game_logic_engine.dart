import 'dart:convert';
import 'dart:core';
import 'dart:math';

import 'package:treble/model/db.dart';
import 'package:treble/repository.dart';
import 'package:drift/drift.dart';
import '../generated/service.pb.dart';
import 'checkouts.dart';
import 'game_statistics.dart';
export 'game_statistics.dart';

class Score {
  final int playerId;
  int score;
  Map<String, Object> statistics;
  Map<int, int>? hits;
  int wonLeg;
  Score(this.playerId, this.score, this.statistics, this.wonLeg);
  @override
  String toString() {
    // TODO: implement toString
    return "Score {$playerId $score $wonLeg}";
  }
}

enum onGoingState {
  inLeg,
  finishedLeg,
  beforeGame, //or Game
  won,
}

abstract class GameLogicEngine {
  final List<int> playerIds_;
  final List<Player> players;
  GameLogicEngine(this.playerIds_, this.players);
  onGoingState onGoing(Mtch? m, List<Score> previous);

  int currentPlayer(Mtch? m, List<Score> previous);
  List<Score> scoreBoard(Mtch? m);
  List<Score> scoreBoardUpdate(
    List<Score> previous,
    Mtch m,
    Turn turn,
    int currP,
  );

  int maxScore(Mtch m, List<Score> previous);
  List<String> shortStatistics() =>
      statDescriptors().where((d) => d.showInCard).map((d) => d.key).toList();
  List<String> hints(Mtch m, List<Score> scoreBoard, List<Thrw> input);

  /// Declarative statistics descriptors for this engine's game mode.
  List<StatDescriptor> statDescriptors() =>
      GameStatRegistry.profileFor(gameType()).descriptors;

  /// Mode-specific configuration persisted alongside match statistics.
  Map<String, Object?> modeConfig() => const {};

  /// Builds a [DMatchStatisticsCompanion] from [score] for persistence.
  ///
  /// Subclasses can override this to populate typed X01 columns in addition
  /// to the generic `extraStats` and `modeConfig` JSON payloads.
  DMatchStatisticsCompanion buildMatchStatistic(Score score, int matchId) {
    final extra = <String, Object?>{};
    score.statistics.forEach((key, value) {
      if (value is num || value is String || value is bool || value is Map || value is List) {
        extra[key] = value;
      }
    });
    return DMatchStatisticsCompanion.insert(
      playerId: score.playerId,
      matchId: Value(matchId),
      gameType: gameType(),
      date: DateTime.now(),
      average: (score.statistics['avg_game'] as num?)?.toDouble() ??
          (score.statistics['mpr'] as num?)?.toDouble() ??
          0.0,
      firstNineAverage:
          (score.statistics['firstNineAverage'] as num?)?.toDouble() ?? 0.0,
      checkoutPercentage:
          (score.statistics['checkout'] as num?)?.toDouble() ?? 0.0,
      extraStats: Value(jsonEncode(extra)),
      modeConfig: Value(jsonEncode(modeConfig())),
    );
  }

  /// Persists the computed [score] onto the most recent turn for [currP] in [m].
  void assignLastTurnScore(Mtch m, int currP, Value<int?> score) {
    for (var g in m.games) {
      if (g.playerId.value == currP &&
          g.legs.isNotEmpty &&
          g.legs.last.turns.isNotEmpty) {
        final turns = g.legs.last.turns;
        turns[turns.length - 1] = turns.last.copy(score: score);
      }
    }
  }

  /// Returns whether the current throw sequence constitutes a bust.
  bool isBust(
    List<Thrw> thrws, {
    Mtch? match,
    List<Score>? scoreBoard,
    int? playerId,
    int? remainingScore,
  }) {
    return false;
  }

  /// Calculates the total points scored in the current turn.
  int calculateTurnScore(
    List<Thrw> thrws, {
    Mtch? match,
    List<Score>? scoreBoard,
    int? playerId,
    int? remainingScore,
  }) {
    return calculateThrowScores(
      thrws,
      match: match,
      scoreBoard: scoreBoard,
      playerId: playerId,
      remainingScore: remainingScore,
    ).fold(0, (sum, score) => sum + score);
  }

  /// Calculates the points scored for each individual throw in the turn.
  List<int> calculateThrowScores(
    List<Thrw> thrws, {
    Mtch? match,
    List<Score>? scoreBoard,
    int? playerId,
    int? remainingScore,
  }) {
    return thrws.map((t) => t.simpleScore()).toList();
  }

  /// Returns whether the current throw sequence is a valid checkout / winning turn.
  bool isCheckout(
    List<Thrw> thrws, {
    Mtch? match,
    List<Score>? scoreBoard,
    int? playerId,
    int? remainingScore,
  }) {
    return false;
  }

  String playerName(int playerId) {
    final matches = players.where((element) => element.id.value == playerId);
    if (matches.isEmpty) return 'Player $playerId';
    return matches.first.displayName.value;
  }

  Player player(int playerId) {
    return players.firstWhere((element) => element.id.value == playerId);
  }

  List<ThrwStats> playerThrowStats(Mtch match, int playerId) {
    Map<Thrw, int> map = new Map<Thrw, int>();
    print("dfsfe");
    print(match.games.first.legs.length);
    var game = match.games.firstWhere(
      (element) => element.playerId.value == playerId,
    );
    print("FIRSR RUN");
    print(game);
    for (var l in game.legs) {
      for (var t in l.turns) {
        for (var th in t.thrws) {
          var thWithoutId = th.copyWith(id: Value.absent());
          print(thWithoutId);
          if (map.containsKey(thWithoutId)) {
            map[thWithoutId] = map[thWithoutId] ?? 0 + 1;
          } else {
            map[thWithoutId] = 1;
          }
        }
      }
    }
    List<ThrwStats> res = [];
    for (var th in map.keys) {
      print(res);
      res.add(ThrwStats(map[th] ?? 0, th));
    }
    return res;
  }

  //For Statistical purposes
  //0 is classical
  //1 is halfit
  // 2 is cricket
  int gameType();
  //This is per engine specific
  int gameMode();

  String appBarAd();
  Mtch orderGamesAtBeginOfGame(Mtch m);
  Mtch orderGamesAtBeginOfLeg(Mtch m);

  List<Thrw> thrownDarts(Mtch match, int playerId) {
    List<Thrw> result = [];
    var game = match.games.firstWhere(
      (element) => element.playerId.value == playerId,
    );
    for (var l in game.legs) {
      for (var t in l.turns) {
        for (var th in t.thrws) {
          var thWithoutId = th.copyWith(id: Value.absent());
          result.add(th);
        }
      }
    }
    return result;
  }
}

enum BeginnerType { same, next, random, winner, loser }

enum InOutType { single, double, master }

class ClassicalGameEngineSettings {
  int legStart;
  int neededLegsToWin;
  BeginnerType bgType;
  BeginnerType startPlayer;
  InOutType inType;
  InOutType outType;
  ClassicalGameEngineSettings({
    required this.legStart,
    required this.neededLegsToWin,
    required this.bgType,
    required this.inType,
    required this.outType,
    required this.startPlayer,
  });
}

class ClassicalGameEngine extends GameLogicEngine {
  final ClassicalGameEngineSettings engineSettings;

  ClassicalGameEngine(
    this.engineSettings,
    List<int> playerIds,
    List<Player> players,
  ) : super(playerIds, players);
  @override
  int currentPlayer(Mtch? m, List<Score> boards) {
    return currentGame(m, boards).playerId.value!;
  }

  Game currentGame(Mtch? m, List<Score> boards) {
    if (m != null &&
        m.games.isNotEmpty &&
        onGoing(m, boards) == onGoingState.inLeg) {
      //for each player there is a game

      Game current = m.games.first;
      if (current.legs.isNotEmpty) {
        for (Game g in m.games) {
          if (g.legs.last.turns.length < current.legs.last.turns.length) {
            current = g;
          }
        }
      }
      return current;
    }
    if (m != null && onGoing(m, boards) == onGoingState.finishedLeg) {
      switch (engineSettings.startPlayer) {
        case BeginnerType.random:
          var rng = new Random();
          return m.games[rng.nextInt(m.games.length)];
        case BeginnerType.loser:
          return m.games.firstWhere(
            (element) => element.playerId.value == boards.last.playerId,
          );
        case BeginnerType.next:
          return m.games.firstWhere(
            (element) =>
                element.playerId.value ==
                this.playerIds_[m.games.last.legs.length % m.games.length],
          );
        //TODO: andere modi
        default:
          return m.games.first;
      }
    }
    return m!.games.first;
  }

  @override
  int maxScore(Mtch m, List<Score> boards) {
    // TODO: implement maxScore
    return engineSettings.legStart;
  }

  @override
  onGoingState onGoing(Mtch? m, List<Score> boards) {
    if (m != null && m.games.isEmpty) {
      return onGoingState.beforeGame;
    }
    if (boards.any((element) => element.score == 0)) {
      if (boards.any(
        (element) => element.wonLeg == engineSettings.neededLegsToWin,
      )) {
        return onGoingState.won;
      }
      return onGoingState.finishedLeg;
    }
    return onGoingState.inLeg;
  }

  @override
  List<Score> scoreBoard(Mtch? m) {
    // TODO: implement scoreBoard
    List<Score> sb = <Score>[];
    if (m == null || m.games.isEmpty) {
      return sb;
    }
    for (var g in m.games) {
      sb.add(
        Score(
          g.playerId.value ?? -1,
          engineSettings.legStart,
          Map<String, Object>(),
          0,
        ),
      );
    }
    var legsCount = m.games.first.legs.length;
    var sumAvg = 0;
    List<int> checkoutTries = <int>[];
    List<int> checkouts = <int>[];
    for (int i = 0; i < playerIds_.length; i++) {
      checkouts.add(0);
      checkoutTries.add(0);
    }
    for (int l = 0; l < legsCount; l++) {
      for (int gId = 0; gId < m.games.length; gId++) {
        sb[gId].score = engineSettings.legStart;
        var sumAvgLeg = 0;
        bool isStarted = engineSettings.inType == InOutType.single;
        print(m.games[gId].legs[l]);
        var turns = m.games[gId].legs[l].turns;
        m.games[gId].legs[l] = m.games[gId].legs[l].copy(
          turns: turns.map((turn) {
            if (isStarted) {
              int prev = sb[gId].score;
              for (var thrw in turn.thrws) {
                if ((engineSettings.outType == InOutType.master ||
                        engineSettings.outType == InOutType.single) &&
                    sb[gId].score <= 60 &&
                    sb[gId].score % 3 == 0) {
                  checkoutTries[gId]++;
                } else if ((sb[gId].score <= 40 && sb[gId].score % 2 == 0) ||
                    sb[gId].score == 50) {
                  checkoutTries[gId]++;
                } else if ((sb[gId].score <= 20 || sb[gId].score == 25) &&
                    engineSettings.outType == InOutType.single) {
                  checkoutTries[gId]++;
                }
                sb[gId].score -= thrw.simpleScore();
              }
              turn = turn.copy(score: Value(turn.simpleScore()));
              bool counted = true;
              if (sb[gId].score == 1 &&
                  engineSettings.outType != InOutType.single) {
                sb[gId].score = prev;
                counted = false;
              }
              if (sb[gId].score == 0) {
                if (engineSettings.outType == InOutType.double) {
                  if (turn.thrws
                          .where((e) => e.section.value != 0)
                          .last
                          .multiplicity !=
                      Multiplicity.DOUBLE) {
                    sb[gId].score = prev;
                    counted = false;
                  }
                }
                if (engineSettings.outType == InOutType.master) {
                  if (turn.thrws
                          .where((e) => e.section.value != 0)
                          .last
                          .multiplicity ==
                      Multiplicity.SINGLE) {
                    sb[gId].score = prev;
                    counted = false;
                  }
                }
                if (sb[gId].score == 0) {
                  sb[gId].wonLeg += 1;
                }
              }
              if (sb[gId].score < 0) {
                sb[gId].score = prev;
                counted = false;
              }
              if (counted) {
                sumAvg += turn.simpleScore();
                sumAvgLeg += turn.simpleScore();
                if (sb[gId].score == 0) {
                  checkouts[gId]++;
                }
              } else {
                turn = turn.copy(score: Value(0));
              }
            } else {
              turn = turn.copy(score: Value(0));
              for (var thr in turn.thrws) {
                // go each throw through
                if ((engineSettings.inType != InOutType.single &&
                        thr.multiplicity == Multiplicity.DOUBLE) ||
                    (engineSettings.inType == InOutType.master &&
                        thr.multiplicity == Multiplicity.TREBLE) ||
                    isStarted) {
                  sb[gId].score -= thr.simpleScore();
                  turn = turn.copy(
                    score: Value(
                      (turn.score.present ? turn.score.value ?? 0 : 0) +
                          thr.simpleScore(),
                    ),
                  );
                  isStarted = true;
                  if (isStarted) {
                    sumAvg += thr.simpleScore();
                    sumAvgLeg += thr.simpleScore();
                  }
                }
              }
            }
            return turn;
          }).toList(),
        );
        int dartsInLeg = 0;
        for (var t in m.games[gId].legs[l].turns) {
          dartsInLeg += t.thrws.length;
        }
        sb[gId].statistics["darts_leg"] = dartsInLeg;
        int currentTotalDarts = ((sb[gId].statistics["darts_game"] as int?) ?? 0) + dartsInLeg;
        sb[gId].statistics["darts_game"] = currentTotalDarts;

        sb[gId].statistics["avg_leg"] = dartsInLeg > 0 ? (sumAvgLeg / dartsInLeg) * 3.0 : 0.0;
        sb[gId].statistics["sumAvgLeg"] = sumAvgLeg;
        int currentTotalSum = ((sb[gId].statistics["sumAvg"] as int?) ?? 0) + sumAvgLeg;
        sb[gId].statistics["sumAvg"] = currentTotalSum;

        sb[gId].statistics["turn_count"] =
            ((sb[gId].statistics["turn_count"] as int?) ?? 0) +
            m.games[gId].legs[l].turns.length;
      }
    }
    for (var gId = 0; gId < m.games.length; gId++) {
      sb[gId].statistics["checkout"] = checkoutTries[gId] == 0
          ? 0.0
          : 100 * (checkouts[gId]) / (checkoutTries[gId]);
          
      var aLeg = sb[gId].statistics["avg_leg"];
      sb[gId].statistics["avg_leg"] =
          (aLeg is double && aLeg.isNaN)
          ? 0.0
          : (aLeg as double? ?? 0.0);
          
      int dGame = (sb[gId].statistics["darts_game"] as int?) ?? 0;
      int sGame = (sb[gId].statistics["sumAvg"] as int?) ?? 0;
      sb[gId].statistics["avg_game"] = dGame > 0 ? (sGame / dGame) * 3.0 : 0.0;
    }
    return sb;
  }

  @override
  List<String> hints(Mtch m, List<Score> scoreBoard, List<Thrw> input) {
    if (scoreBoard.isEmpty) {
      return ["", "", ""];
    }
    var currScore = scoreBoard.firstWhere(
      (element) => element.playerId == currentPlayer(m, scoreBoard),
    );
    int sc = currScore.score;
    for (var i in input) {
      sc -= i.simpleScore();
    }
    
    if (sc > 170) {
      return ["T20", "T20", "T20"]; // Could also be ["", "", ""] depending on preference, but T20 is a good hint for a high score
    }

    if (sc <= 0 || !checkouts.containsKey(sc)) {
      return ["", "", ""];
    }

    List<String> checkoutHints = checkouts[sc]!.toList();
    if (checkoutHints.length > 3 - input.length) {
      return ["", "", ""];
    }

    List<String> res = ["", "", ""];
    for (int i = 0; i < checkoutHints.length; i++) {
        if (input.length + i < 3) {
            res[input.length + i] = checkoutHints[i];
        }
    }
    return res;
  }

  @override
  bool isBust(
    List<Thrw> thrws, {
    Mtch? match,
    List<Score>? scoreBoard,
    int? playerId,
    int? remainingScore,
  }) {
    if (thrws.isEmpty) return false;
    int? currentRemaining = remainingScore;
    if (currentRemaining == null && scoreBoard != null && scoreBoard.isNotEmpty) {
      int pId = playerId ?? currentPlayer(match, scoreBoard);
      var pScore = scoreBoard.where((s) => s.playerId == pId);
      if (pScore.isNotEmpty) {
        currentRemaining = pScore.first.score;
      }
    }
    currentRemaining ??= engineSettings.legStart;

    bool isStarted = (engineSettings.inType == InOutType.single) ||
        currentRemaining != engineSettings.legStart;

    int score = currentRemaining;
    for (int i = 0; i < thrws.length; i++) {
      var t = thrws[i];
      if (!isStarted) {
        if ((engineSettings.inType != InOutType.single &&
                t.multiplicity == Multiplicity.DOUBLE) ||
            (engineSettings.inType == InOutType.master &&
                t.multiplicity == Multiplicity.TREBLE)) {
          isStarted = true;
          score -= t.simpleScore();
        } else {
          continue;
        }
      } else {
        score -= t.simpleScore();
      }

      if (score < 0) return true;
      if (score == 1 && engineSettings.outType != InOutType.single) return true;
      if (score == 0) {
        if (engineSettings.outType == InOutType.double &&
            t.multiplicity != Multiplicity.DOUBLE) {
          return true;
        }
        if (engineSettings.outType == InOutType.master &&
            t.multiplicity == Multiplicity.SINGLE) {
          return true;
        }
      }
    }
    return false;
  }

  @override
  bool isCheckout(
    List<Thrw> thrws, {
    Mtch? match,
    List<Score>? scoreBoard,
    int? playerId,
    int? remainingScore,
  }) {
    if (thrws.isEmpty) return false;
    int? currentRemaining = remainingScore;
    if (currentRemaining == null && scoreBoard != null && scoreBoard.isNotEmpty) {
      int pId = playerId ?? currentPlayer(match, scoreBoard);
      var pScore = scoreBoard.where((s) => s.playerId == pId);
      if (pScore.isNotEmpty) {
        currentRemaining = pScore.first.score;
      }
    }
    currentRemaining ??= engineSettings.legStart;

    bool isStarted = (engineSettings.inType == InOutType.single) ||
        currentRemaining != engineSettings.legStart;

    int score = currentRemaining;
    for (int i = 0; i < thrws.length; i++) {
      var t = thrws[i];
      if (!isStarted) {
        if ((engineSettings.inType != InOutType.single &&
                t.multiplicity == Multiplicity.DOUBLE) ||
            (engineSettings.inType == InOutType.master &&
                t.multiplicity == Multiplicity.TREBLE)) {
          isStarted = true;
          score -= t.simpleScore();
        } else {
          continue;
        }
      } else {
        score -= t.simpleScore();
      }

      if (score == 0) {
        if (engineSettings.outType == InOutType.double) {
          return t.multiplicity == Multiplicity.DOUBLE;
        }
        if (engineSettings.outType == InOutType.master) {
          return t.multiplicity == Multiplicity.DOUBLE ||
              t.multiplicity == Multiplicity.TREBLE;
        }
        return true;
      }
      if (score < 0 || (score == 1 && engineSettings.outType != InOutType.single)) {
        return false;
      }
    }
    return false;
  }

  @override
  List<int> calculateThrowScores(
    List<Thrw> thrws, {
    Mtch? match,
    List<Score>? scoreBoard,
    int? playerId,
    int? remainingScore,
  }) {
    if (thrws.isEmpty) return [];
    int? currentRemaining = remainingScore;
    if (currentRemaining == null && scoreBoard != null && scoreBoard.isNotEmpty) {
      int pId = playerId ?? currentPlayer(match, scoreBoard);
      var pScore = scoreBoard.where((s) => s.playerId == pId);
      if (pScore.isNotEmpty) {
        currentRemaining = pScore.first.score;
      }
    }
    currentRemaining ??= engineSettings.legStart;

    bool isStarted = (engineSettings.inType == InOutType.single) ||
        currentRemaining != engineSettings.legStart;

    List<int> result = [];
    for (var t in thrws) {
      if (!isStarted) {
        if ((engineSettings.inType != InOutType.single &&
                t.multiplicity == Multiplicity.DOUBLE) ||
            (engineSettings.inType == InOutType.master &&
                t.multiplicity == Multiplicity.TREBLE)) {
          isStarted = true;
          result.add(t.simpleScore());
        } else {
          result.add(0);
        }
      } else {
        result.add(t.simpleScore());
      }
    }
    return result;
  }

  @override
  int calculateTurnScore(
    List<Thrw> thrws, {
    Mtch? match,
    List<Score>? scoreBoard,
    int? playerId,
    int? remainingScore,
  }) {
    if (isBust(
      thrws,
      match: match,
      scoreBoard: scoreBoard,
      playerId: playerId,
      remainingScore: remainingScore,
    )) {
      return 0;
    }
    return calculateThrowScores(
      thrws,
      match: match,
      scoreBoard: scoreBoard,
      playerId: playerId,
      remainingScore: remainingScore,
    ).fold(0, (sum, score) => sum + score);
  }

  @override
  List<String> shortStatistics() {
    return ["avg_leg", "avg_game"];
  }

  @override
  Map<String, Object?> modeConfig() => {
        'legStart': engineSettings.legStart,
        'inType': engineSettings.inType.index,
        'outType': engineSettings.outType.index,
      };

  @override
  DMatchStatisticsCompanion buildMatchStatistic(Score score, int matchId) {
    final extra = <String, Object?>{};
    score.statistics.forEach((key, value) {
      if (value is num || value is String || value is bool) {
        extra[key] = value;
      }
    });
    return DMatchStatisticsCompanion.insert(
      playerId: score.playerId,
      matchId: Value(matchId),
      gameType: gameType(),
      date: DateTime.now(),
      average: (score.statistics['avg_game'] as num?)?.toDouble() ?? 0.0,
      firstNineAverage:
          (score.statistics['firstNineAverage'] as num?)?.toDouble() ?? 0.0,
      checkoutPercentage:
          (score.statistics['checkout'] as num?)?.toDouble() ?? 0.0,
      legStart: Value(engineSettings.legStart),
      inType: Value(engineSettings.inType.index),
      outType: Value(engineSettings.outType.index),
      plus60: Value((score.statistics['plus60'] as int?) ?? 0),
      plus80: Value((score.statistics['plus80'] as int?) ?? 0),
      plus100: Value((score.statistics['plus100'] as int?) ?? 0),
      plus120: Value((score.statistics['plus120'] as int?) ?? 0),
      plus140: Value((score.statistics['plus140'] as int?) ?? 0),
      plus180: Value((score.statistics['plus180'] as int?) ?? 0),
      extraStats: Value(jsonEncode(extra)),
      modeConfig: Value(jsonEncode(modeConfig())),
    );
  }

  @override
  int gameType() {
    // TODO: implement gameType
    return 0;
  }

  @override
  int gameMode() {
    // TODO: implement gameMode
    return engineSettings.inType.index * 3 + engineSettings.outType.index;
  }

  @override
  String appBarAd() {
    // TODO: implement appBarAd
    return "${engineSettings.legStart}${['S', 'D', 'M'][engineSettings.outType.index]}";
  }

  @override
  Mtch orderGamesAtBeginOfGame(Mtch m) {
    // TODO: implement orderGamesAtBeginOfGame
    switch (engineSettings.bgType) {
      case BeginnerType.same:
        return m;
      default:
        m.games.shuffle();
        return m;
    }
  }

  @override
  Mtch orderGamesAtBeginOfLeg(Mtch m) {
    // TODO: implement orderGamesAtBeginOfLeg
    switch (engineSettings.bgType) {
      case BeginnerType.same:
        return m;
      case BeginnerType.next:
        Game g1 = m.games.removeAt(0);
        m.games.add(g1);
        return m;
      default:
        m.games.shuffle();
        return m;
    }
  }

  @override
  List<Score> scoreBoardUpdate(
    List<Score> previous,
    Mtch m,
    Turn turn,
    int currP,
  ) {
    // TODO: implement scoreBoard
    var values = [...previous];
    if (values.isEmpty) {
      print("Länge;");
      print(m.games.length);
      for (var g in m.games) {
        values.add(
          Score(
            g.playerId.value ?? -1,
            engineSettings.legStart,
            Map<String, Object>(),
            0,
          ),
        );
      }
    }
    if (previous.any((element) => element.score == 0)) {
      for (var i = 0; i < values.length; i++) {
        values[i].score = engineSettings.legStart;
        values[i].statistics["sumAvgLeg"] = 0;
        values[i].statistics["turn_count_leg"] = 0;
        values[i].statistics["firstNineSumLeg"] = 0;
      }
    }
    var currentPlayerScoreIdx = previous.indexWhere(
      (element) => element.playerId == currP,
    );
    if (currentPlayerScoreIdx == -1) {
      return values;
    }
    var currentPlayerScore = values[currentPlayerScoreIdx];
    int checkoutTries =
        (currentPlayerScore.statistics["checkoutTries"] as int?) ?? 0;
    int sumAvg = (currentPlayerScore.statistics["sumAvg"] as int?) ?? 0;
    int sumAvgLeg = (currentPlayerScore.statistics["sumAvgLeg"] as int?) ?? 0;
    int turnCountLeg = (currentPlayerScore.statistics["turn_count_leg"] as int?) ?? 0;
    int firstNineSum = (currentPlayerScore.statistics["firstNineSum"] as int?) ?? 0;
    int firstNineTurns = (currentPlayerScore.statistics["firstNineTurns"] as int?) ?? 0;
    int plus60 = (currentPlayerScore.statistics["plus60"] as int?) ?? 0;
    int plus80 = (currentPlayerScore.statistics["plus80"] as int?) ?? 0;
    int plus100 = (currentPlayerScore.statistics["plus100"] as int?) ?? 0;
    int plus120 = (currentPlayerScore.statistics["plus120"] as int?) ?? 0;
    int plus140 = (currentPlayerScore.statistics["plus140"] as int?) ?? 0;
    int plus180 = (currentPlayerScore.statistics["plus180"] as int?) ?? 0;
    bool isStarted =
        (engineSettings.inType == InOutType.single) ||
        currentPlayerScore.score != engineSettings.legStart;
    if (isStarted) {
      int prev = currentPlayerScore.score;
      for (var thrw in turn.thrws) {
        if ((engineSettings.outType == InOutType.master ||
                engineSettings.outType == InOutType.single) &&
            currentPlayerScore.score <= 60 &&
            currentPlayerScore.score % 3 == 0) {
          checkoutTries++;
        } else if ((currentPlayerScore.score <= 40 &&
                currentPlayerScore.score % 2 == 0) ||
            currentPlayerScore.score == 50) {
          checkoutTries++;
        } else if ((currentPlayerScore.score <= 20 ||
                currentPlayerScore.score == 25) &&
            engineSettings.outType == InOutType.single) {
          checkoutTries++;
        }
        currentPlayerScore.score -= thrw.simpleScore();
      }
      turn = turn.copy(score: Value(turn.simpleScore()));
      bool counted = true;
      if (currentPlayerScore.score == 1 &&
          engineSettings.outType != InOutType.single) {
        currentPlayerScore.score = prev;
        counted = false;
      }
      if (currentPlayerScore.score == 0) {
        if (engineSettings.outType == InOutType.double) {
          if (turn.thrws.where((e) => e.section.value != 0).last.multiplicity !=
              Multiplicity.DOUBLE) {
            currentPlayerScore.score = prev;
            counted = false;
          }
        }
        if (engineSettings.outType == InOutType.master) {
          if (turn.thrws.where((e) => e.section.value != 0).last.multiplicity ==
              Multiplicity.SINGLE) {
            currentPlayerScore.score = prev;
            counted = false;
          }
        }
        if (currentPlayerScore.score == 0) {
          currentPlayerScore.wonLeg += 1;
        }
      }
      if (currentPlayerScore.score < 0) {
        currentPlayerScore.score = prev;
        counted = false;
      }
      if (counted) {
        sumAvg += turn.simpleScore();
        sumAvgLeg += turn.simpleScore();
        if (currentPlayerScore.score == 0) {
          currentPlayerScore.statistics["checkouts"] =
              ((currentPlayerScore.statistics["checkouts"] as int?) ?? 0) + 1;
        }
      } else {
        turn = turn.copy(score: Value(0));
      }
    } else {
      turn = turn.copy(score: Value(0));
      for (var thr in turn.thrws) {
        // go each throw through
        if ((engineSettings.inType != InOutType.single &&
                thr.multiplicity == Multiplicity.DOUBLE) ||
            (engineSettings.inType == InOutType.master &&
                thr.multiplicity == Multiplicity.TREBLE) ||
            isStarted) {
          currentPlayerScore.score -= thr.simpleScore();
          turn = turn.copy(
            score: Value(
              (turn.score.present ? turn.score.value ?? 0 : 0) +
                  thr.simpleScore(),
            ),
          );
          isStarted = true;
          if (isStarted) {
            sumAvg += thr.simpleScore();
            sumAvgLeg += thr.simpleScore();
          }
        }
      }
    }
    assignLastTurnScore(m, currP, turn.score);
    //TODO(henrik): Check if calcs are correct
    int turnScore = turn.score.present ? (turn.score.value ?? 0) : 0;
    if (turnScore >= 180) { plus180++; }
    else if (turnScore >= 140) { plus140++; }
    else if (turnScore >= 120) { plus120++; }
    else if (turnScore >= 100) { plus100++; }
    else if (turnScore >= 80) { plus80++; }
    else if (turnScore >= 60) { plus60++; }
    
    currentPlayerScore.statistics["checkoutTries"] = checkoutTries;
    currentPlayerScore.statistics["sumAvg"] = sumAvg;
    currentPlayerScore.statistics["sumAvgLeg"] = sumAvgLeg;
    
    currentPlayerScore.statistics["turn_count"] =
        ((currentPlayerScore.statistics["turn_count"] as int?) ?? 0) + 1;
    turnCountLeg++;
    currentPlayerScore.statistics["turn_count_leg"] = turnCountLeg;

    int thrownNow = turn.thrws.length;
    int dartsLeg = (currentPlayerScore.statistics["darts_leg"] as int?) ?? 0;
    int dartsGame = (currentPlayerScore.statistics["darts_game"] as int?) ?? 0;
    dartsLeg += thrownNow;
    dartsGame += thrownNow;
    currentPlayerScore.statistics["darts_leg"] = dartsLeg;
    currentPlayerScore.statistics["darts_game"] = dartsGame;

    if (turnCountLeg <= 3) {
      firstNineTurns++;
      firstNineSum += turnScore;
    }
    
    currentPlayerScore.statistics["firstNineSum"] = firstNineSum;
    currentPlayerScore.statistics["firstNineTurns"] = firstNineTurns;
    currentPlayerScore.statistics["plus60"] = plus60;
    currentPlayerScore.statistics["plus80"] = plus80;
    currentPlayerScore.statistics["plus100"] = plus100;
    currentPlayerScore.statistics["plus120"] = plus120;
    currentPlayerScore.statistics["plus140"] = plus140;
    currentPlayerScore.statistics["plus180"] = plus180;
    
    currentPlayerScore.statistics["firstNineAverage"] = 
        firstNineTurns == 0 ? 0.0 : firstNineSum / firstNineTurns;

    currentPlayerScore.statistics["avg_leg"] =
        dartsLeg > 0 ? (sumAvgLeg / dartsLeg) * 3.0 : 0.0;

    currentPlayerScore.statistics["avg_game"] =
        dartsGame > 0 ? (sumAvg / dartsGame) * 3.0 : 0.0;

    currentPlayerScore.statistics["checkout"] = checkoutTries == 0
        ? 0.0
        : 100 * (currentPlayerScore.wonLeg) / (checkoutTries);
    values[currentPlayerScoreIdx] = currentPlayerScore;

    return values;
  }
}
