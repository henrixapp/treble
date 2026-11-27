import 'dart:math';

import 'package:treble/model/db.dart';
import 'package:drift/drift.dart';
import '../generated/service.pb.dart';
import 'checkouts.dart';
import 'game_logic_engine.dart';

class CheckoutPracticeGameEngineSettings {
  final List<int> targets;
  final int? turnLimit;
  final BeginnerType startPlayer;

  CheckoutPracticeGameEngineSettings({
    required this.targets,
    this.turnLimit,
    this.startPlayer = BeginnerType.winner,
  }) : assert(targets.isNotEmpty, 'Targets list cannot be empty');
}

class CheckoutPracticeGameEngine extends GameLogicEngine {
  final CheckoutPracticeGameEngineSettings engineSettings;

  CheckoutPracticeGameEngine(
    this.engineSettings,
    List<int> playerIds,
    List<Player> players,
  ) : super(playerIds, players);

  int targetForLeg(int legIndex) {
    if (engineSettings.targets.isEmpty) return 60;
    if (legIndex < 0) return engineSettings.targets.first;
    if (legIndex >= engineSettings.targets.length) {
      return engineSettings.targets.last;
    }
    return engineSettings.targets[legIndex];
  }

  @override
  String appBarAd() => "Checkout";

  @override
  int gameType() => 3;

  @override
  int gameMode() => engineSettings.turnLimit ?? 0;

  @override
  List<String> shortStatistics() => ["checkout", "avg_game"];

  @override
  Map<String, Object?> modeConfig() => {
        'targets': engineSettings.targets,
        if (engineSettings.turnLimit != null)
          'turnLimit': engineSettings.turnLimit,
      };

  @override
  DMatchStatisticsCompanion buildMatchStatistic(Score score, int matchId) {
    return super.buildMatchStatistic(score, matchId).copyWith(
          legStart: Value(engineSettings.targets.first),
          inType: Value(InOutType.single.index),
          outType: Value(InOutType.double.index),
        );
  }

  @override
  int maxScore(Mtch m, List<Score> previous) {
    if (engineSettings.targets.isEmpty) return 60;
    return engineSettings.targets.reduce(max);
  }

  @override
  List<String> hints(Mtch m, List<Score> scoreBoard, List<Thrw> input) {
    if (scoreBoard.isEmpty) {
      return ["", "", ""];
    }
    int currP = currentPlayer(m, scoreBoard);
    var currScoreList = scoreBoard.where((element) => element.playerId == currP);
    if (currScoreList.isEmpty) {
      return ["", "", ""];
    }
    int sc = currScoreList.first.score;
    for (var i in input) {
      sc -= i.simpleScore();
    }

    if (sc > 170) {
      return ["T20", "T20", "T20"];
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
    currentRemaining ??= (match != null &&
            match.games.isNotEmpty &&
            match.games.first.legs.isNotEmpty)
        ? targetForLeg(match.games.first.legs.length - 1)
        : targetForLeg(0);

    int score = currentRemaining;
    for (int i = 0; i < thrws.length; i++) {
      var t = thrws[i];
      score -= t.simpleScore();
      if (score < 0) return true;
      if (score == 1) return true;
      if (score == 0 && t.multiplicity != Multiplicity.DOUBLE) return true;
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
    currentRemaining ??= (match != null &&
            match.games.isNotEmpty &&
            match.games.first.legs.isNotEmpty)
        ? targetForLeg(match.games.first.legs.length - 1)
        : targetForLeg(0);

    int score = currentRemaining;
    for (int i = 0; i < thrws.length; i++) {
      var t = thrws[i];
      score -= t.simpleScore();
      if (score == 0) {
        return t.multiplicity == Multiplicity.DOUBLE;
      }
      if (score < 0 || score == 1) {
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
    return thrws.map((t) => t.simpleScore()).toList();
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
  List<Score> scoreBoard(Mtch? m) {
    List<Score> sb = <Score>[];
    if (m == null || m.games.isEmpty) {
      return sb;
    }
    for (var g in m.games) {
      sb.add(
        Score(
          g.playerId.value ?? -1,
          targetForLeg(0),
          <String, Object>{},
          0,
        ),
      );
    }

    int legsCount = m.games.first.legs.length;
    List<int> checkoutTries = List.filled(m.games.length, 0);
    List<int> checkouts = List.filled(m.games.length, 0);
    List<int> totalDartsGame = List.filled(m.games.length, 0);
    List<int> totalSumGame = List.filled(m.games.length, 0);
    List<int> totalTurnsGame = List.filled(m.games.length, 0);

    for (int l = 0; l < legsCount; l++) {
      int legTarget = targetForLeg(l);
      for (int gId = 0; gId < m.games.length; gId++) {
        sb[gId].score = legTarget;
        int sumAvgLeg = 0;
        int dartsInLeg = 0;
        int turnsInLeg = 0;
        var leg = m.games[gId].legs[l];

        for (int tIdx = 0; tIdx < leg.turns.length; tIdx++) {
          var turn = leg.turns[tIdx];
          turnsInLeg++;
          dartsInLeg += turn.thrws.length;
          int prev = sb[gId].score;

          for (var thrw in turn.thrws) {
            if ((sb[gId].score <= 40 && sb[gId].score % 2 == 0) ||
                sb[gId].score == 50) {
              checkoutTries[gId]++;
            }
            sb[gId].score -= thrw.simpleScore();
          }

          bool counted = true;
          if (sb[gId].score < 0 || sb[gId].score == 1) {
            sb[gId].score = prev;
            counted = false;
          }
          if (sb[gId].score == 0) {
            var validThrows = turn.thrws.where((e) => e.section.value != 0);
            if (validThrows.isEmpty ||
                validThrows.last.multiplicity != Multiplicity.DOUBLE) {
              sb[gId].score = prev;
              counted = false;
            } else {
              sb[gId].wonLeg += 1;
              checkouts[gId]++;
            }
          }
          if (counted) {
            sumAvgLeg += turn.simpleScore();
          }
          leg.turns[tIdx] = turn.copy(
            score: Value(counted ? turn.simpleScore() : 0),
          );
        }

        totalDartsGame[gId] += dartsInLeg;
        totalSumGame[gId] += sumAvgLeg;
        totalTurnsGame[gId] += turnsInLeg;

        sb[gId].statistics["darts_leg"] = dartsInLeg;
        sb[gId].statistics["darts_game"] = totalDartsGame[gId];
        sb[gId].statistics["avg_leg"] =
            dartsInLeg > 0 ? (sumAvgLeg / dartsInLeg) * 3.0 : 0.0;
        sb[gId].statistics["avg_game"] = totalDartsGame[gId] > 0
            ? (totalSumGame[gId] / totalDartsGame[gId]) * 3.0
            : 0.0;
        sb[gId].statistics["turn_count_leg"] = turnsInLeg;
        sb[gId].statistics["turn_count"] = totalTurnsGame[gId];
        sb[gId].statistics["checkoutTries"] = checkoutTries[gId];
        sb[gId].statistics["checkouts"] = checkouts[gId];
        sb[gId].statistics["current_target"] = legTarget;
        sb[gId].statistics["checkout"] = checkoutTries[gId] == 0
            ? 0.0
            : (100.0 * checkouts[gId]) / checkoutTries[gId];
        if (engineSettings.turnLimit != null) {
          int remainingTurns = engineSettings.turnLimit! - turnsInLeg;
          sb[gId].statistics["turns_remaining"] =
              remainingTurns < 0 ? 0 : remainingTurns;
        }
      }
    }
    return sb;
  }

  @override
  List<Score> scoreBoardUpdate(
    List<Score> previous,
    Mtch m,
    Turn turn,
    int currP,
  ) {
    return scoreBoard(m);
  }

  @override
  onGoingState onGoing(Mtch? m, List<Score> boards) {
    if (m == null || m.games.isEmpty) {
      return onGoingState.beforeGame;
    }
    if (boards.isEmpty) {
      return onGoingState.beforeGame;
    }

    int currentLegIndex = m.games.first.legs.length - 1;
    bool isLastLeg = currentLegIndex >= engineSettings.targets.length - 1;

    // Check if anyone checked out this leg
    if (boards.any((element) => element.score == 0)) {
      return isLastLeg ? onGoingState.won : onGoingState.finishedLeg;
    }

    // Check if Turn Limit (k turns) is active and exhausted by all players
    if (engineSettings.turnLimit != null) {
      int k = engineSettings.turnLimit!;
      bool allExhausted = m.games.every(
        (g) => g.legs.isNotEmpty && g.legs.last.turns.length >= k,
      );
      if (allExhausted) {
        return isLastLeg ? onGoingState.won : onGoingState.finishedLeg;
      }
    }

    return onGoingState.inLeg;
  }

  @override
  int currentPlayer(Mtch? m, List<Score> boards) {
    return currentGame(m, boards).playerId.value!;
  }

  Game currentGame(Mtch? m, List<Score> boards) {
    if (m != null &&
        m.games.isNotEmpty &&
        onGoing(m, boards) == onGoingState.inLeg) {
      Game current = m.games.first;
      if (current.legs.isNotEmpty) {
        for (Game g in m.games) {
          if (engineSettings.turnLimit != null) {
            int k = engineSettings.turnLimit!;
            if (current.legs.last.turns.length >= k &&
                g.legs.last.turns.length < k) {
              current = g;
              continue;
            }
          }
          if (g.legs.last.turns.length < current.legs.last.turns.length) {
            current = g;
          }
        }
      }
      return current;
    }
    if (m != null && onGoing(m, boards) == onGoingState.finishedLeg) {
      int? winnerId = findLastLegWinner(m);
      switch (engineSettings.startPlayer) {
        case BeginnerType.winner:
          if (winnerId != null) {
            return m.games.firstWhere(
              (element) => element.playerId.value == winnerId,
              orElse: () => m.games.first,
            );
          }
          int nextIdx = m.games.last.legs.length % m.games.length;
          return m.games[nextIdx];
        case BeginnerType.random:
          var rng = Random();
          return m.games[rng.nextInt(m.games.length)];
        case BeginnerType.next:
          int nextIdx = m.games.last.legs.length % m.games.length;
          return m.games[nextIdx];
        case BeginnerType.same:
        default:
          return m.games.first;
      }
    }
    return m?.games.isNotEmpty == true
        ? m!.games.first
        : Game(
            id: const Value.absent(),
            playerId: const Value.absent(),
            mtchId: const Value.absent(),
            legs: [],
          );
  }

  int? findLastLegWinner(Mtch m) {
    if (m.games.isEmpty || m.games.first.legs.isEmpty) return null;
    int legIdx = m.games.first.legs.length - 1;
    return _findWinnerForLegIndex(m, legIdx);
  }

  int? _findWinnerForLegIndex(Mtch m, int legIdx) {
    for (var g in m.games) {
      if (g.legs.length > legIdx) {
        var leg = g.legs[legIdx];
        int score = targetForLeg(legIdx);
        for (var t in leg.turns) {
          int prev = score;
          for (var th in t.thrws) {
            score -= th.simpleScore();
          }
          if (score < 0 || score == 1) {
            score = prev;
          } else if (score == 0) {
            var valid = t.thrws.where((e) => e.section.value != 0);
            if (valid.isNotEmpty &&
                valid.last.multiplicity == Multiplicity.DOUBLE) {
              return g.playerId.value;
            } else {
              score = prev;
            }
          }
        }
      }
    }
    return null;
  }

  @override
  Mtch orderGamesAtBeginOfGame(Mtch m) {
    switch (engineSettings.startPlayer) {
      case BeginnerType.same:
        return m;
      case BeginnerType.random:
        m.games.shuffle();
        return m;
      default:
        return m;
    }
  }

  @override
  Mtch orderGamesAtBeginOfLeg(Mtch m) {
    if (m.games.length <= 1) return m;

    int completedLegIdx = m.games.first.legs.length - 2;
    int? winnerId;
    if (completedLegIdx >= 0) {
      winnerId = _findWinnerForLegIndex(m, completedLegIdx);
    }

    switch (engineSettings.startPlayer) {
      case BeginnerType.winner:
        if (winnerId != null) {
          int winnerGameIdx = m.games.indexWhere(
            (g) => g.playerId.value == winnerId,
          );
          if (winnerGameIdx > 0) {
            List<Game> newGames = [...m.games];
            Game wg = newGames.removeAt(winnerGameIdx);
            newGames.insert(0, wg);
            return m.copy(games: newGames);
          }
          return m;
        }
        // Fallback when unawarded leg: rotate
        List<Game> newGames = [...m.games];
        Game g1 = newGames.removeAt(0);
        newGames.add(g1);
        return m.copy(games: newGames);

      case BeginnerType.next:
        List<Game> newGames = [...m.games];
        Game g1 = newGames.removeAt(0);
        newGames.add(g1);
        return m.copy(games: newGames);

      case BeginnerType.random:
        List<Game> newGames = [...m.games]..shuffle();
        return m.copy(games: newGames);

      case BeginnerType.same:
      default:
        return m;
    }
  }
}
