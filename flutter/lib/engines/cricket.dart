import 'dart:math';

import "package:drift/drift.dart" as drift;
import 'package:treble/model/db.dart';

import 'game_logic_engine.dart';

class CricketGameEngineSettings {
  int neededToOpen;
  BeginnerType startPlayer;
  List<int> targets;
  CricketGameEngineSettings({
    required this.targets,
    required this.startPlayer,
    required this.neededToOpen,
  });
}

class CricketGameEngine extends GameLogicEngine {
  final CricketGameEngineSettings engineSettings;
  CricketGameEngine(
    this.engineSettings,
    List<int> playerIds,
    List<Player> players,
  ) : super(playerIds, players);
  @override
  String appBarAd() {
    // TODO: implement appBarAd
    return "Cricket";
  }

  @override
  int currentPlayer(Mtch? m, List<Score> scoreBoard) {
    if (m != null &&
        m.games.isNotEmpty &&
        onGoing(m, scoreBoard) == onGoingState.inLeg) {
      //for each player there is a game
      Game g;
      Game current = m.games.first;
      if (current.legs.isNotEmpty) {
        for (g in m.games) {
          if (g.legs.last.turns.length < current.legs.last.turns.length) {
            current = g;
          }
        }
      }
      return current.playerId.value ?? -1;
    }
    if (onGoing(m, scoreBoard) == onGoingState.finishedLeg) {
      switch (engineSettings.startPlayer) {
        case BeginnerType.random:
          var rng = new Random();
          return this.playerIds_[rng.nextInt(this.playerIds_.length)];
        case BeginnerType.loser:
          //TODO(henrik): this is not sorted
          return scoreBoard.last.playerId;
        //TODO: andere modi
        default:
          return this.playerIds_[0];
      }
    }
    if (onGoing(m, scoreBoard) == onGoingState.beforeGame) {
      switch (engineSettings.startPlayer) {
        default:
          return this.playerIds_[0];
      }
    }
    return -1;
  }

  @override
  int gameMode() {
    // TODO: implement gameMode
    return 0;
  }

  @override
  int gameType() {
    return 2;
  }

  @override
  List<String> hints(Mtch m, List<Score> scoreBoard, List<Thrw> input) {
    // TODO: implement hints
    return ["", "", ""];
  }

  @override
  int maxScore(Mtch m, List<Score> boards) {
    int sc = 0;
    for (var board in boards) {
      if (sc < board.score) sc = board.score;
    }
    return sc + 1;
  }

  bool hitAllAtLeast(Map<int, int>? map) {
    if (map == null) {
      return false;
    }
    for (var target in engineSettings.targets) {
      if (map!.containsKey(target)) {
        if ((map[target] ?? 0) < engineSettings.neededToOpen) return false;
      } else
        return false;
    }
    return true;
  }

  @override
  onGoingState onGoing(Mtch? m, List<Score> boards) {
    // TODO: implement onGoing
    if (m != null && m.games.isEmpty) {
      return onGoingState.beforeGame;
    }
    if (boards.any((element) => hitAllAtLeast(element.hits))) {
      int highscore = 0;
      for (var b in boards) {
        if (b.score > highscore) highscore = b.score;
      }
      if (boards.any(
        (element) => hitAllAtLeast(element.hits) && highscore == element.score,
      )) {
        return onGoingState.won;
      }
    }
    return onGoingState.inLeg;
  }

  @override
  Mtch orderGamesAtBeginOfGame(Mtch? m) {
    // TODO: implement orderGamesAtBeginOfGame
    switch (engineSettings.startPlayer) {
      case BeginnerType.same:
        return m!;
      default:
        m?.games.shuffle();
        return m!;
    }
  }

  @override
  Mtch orderGamesAtBeginOfLeg(Mtch m) {
    // TODO: implement orderGamesAtBeginOfGame
    switch (engineSettings.startPlayer) {
      case BeginnerType.same:
        return m;
      default:
        m.games.shuffle();
        return m;
    }
  }

  @override
  List<Score> scoreBoard(Mtch? m) {
    List<Score> sb = [];
    if (m != null && m.games.isEmpty) {
      return sb;
    }
    for (var g in m!.games) {
      sb.add(Score(g.playerId.value ?? -1, 0, Map(), 0));
    }
    var legsCount = m.games.first.legs.length;
    for (int l = 0; l < legsCount; l++) {
      Map<int, int> open = Map(); //how  many are open at a given position
      var turnL = m.games.first.legs[l].turns.length;
      for (int turnId = 0; turnId < turnL; turnId++) {
        //iterate over each turn
        for (int gId = 0; gId < m.games.length; gId++) {
          if (m.games[gId].legs[l].turns.length <= turnId) {
            break;
          }
          var turn = m.games[gId].legs[l].turns[turnId];
          turn = turn.copy(score: drift.Value(0));
          for (var thrw in turn.thrws) {
            if (engineSettings.targets.contains(thrw.section.value)) {
              int before = 0;
              if (sb[gId].hits != null &&
                  sb[gId].hits!.containsKey(thrw.section.value))
                before = sb[gId].hits![thrw.section.value]!;
              int beforeHits = before;
              sb[gId].hits![thrw.section.value] =
                  before + thrw.multiplicity.value;
              if ((sb[gId].hits![thrw.section.value] ?? 0) >=
                      engineSettings.neededToOpen &&
                  beforeHits != engineSettings.neededToOpen &&
                  (sb[gId].hits![thrw.section.value] ?? 0) -
                          thrw.multiplicity.value <
                      engineSettings.neededToOpen) {
                before = 0;
                if (open.containsKey(thrw.section.value)) {
                  before = open[thrw.section.value] ?? 0;
                }
                open[thrw.section.value] = before + 1;
              }
              if ((sb[gId].hits![thrw.section.value] ?? 0) >
                  engineSettings.neededToOpen) {
                var multi = thrw.multiplicity.value;
                if ((sb[gId].hits![thrw.section.value] ?? 0) -
                        thrw.multiplicity.value <
                    engineSettings.neededToOpen) {
                  multi -=
                      engineSettings.neededToOpen -
                      ((sb[gId].hits![thrw.section.value] ?? 0) -
                          thrw.multiplicity.value);
                }
                if ((open[thrw.section.value] ?? 0) < playerIds_.length) {
                  print(multi);
                  print(thrw.multiplicity.value);
                  turn = turn.copy(
                    score: drift.Value(
                      (turn.score.present ? turn.score.value ?? 0 : 0) +
                          thrw.section.value * (multi),
                    ),
                  );
                  sb[gId].score += thrw.section.value * (multi);
                } else {
                  sb[gId].hits![thrw.section.value] =
                      beforeHits > engineSettings.neededToOpen
                      ? beforeHits
                      : engineSettings.neededToOpen;
                }
              }
            }
          }
          m.games[gId].legs[l].turns[turnId] = turn;
        }
      }
      open.forEach((key, value) {
        print("${key} opened by ${value} players");
      });
    }
    for (int gId = 0; gId < m.games.length; gId++) {
      sb[gId].statistics["avg_leg"] =
          sb[gId].hits!.entries.fold(
            0,
            (previousValue, element) => (previousValue as int) + element.value,
          ) /
          m.games[gId].legs.first.turns.length;
    }
    return sb;
  }

  @override
  List<String> shortStatistics() {
    return [];
  }

  @override
  List<Score> scoreBoardUpdate(
    List<Score> previous,
    Mtch m,
    Turn turn,
    int currP,
  ) {
    Map<int, int> open = Map();
    for (var sb in previous) {
      sb.hits!.forEach((key, value) {
        if (value >= engineSettings.neededToOpen) {
          open[key] = (open[key] ?? 0) + 1;
        }
      });
    }
    print("PREV,");
    print(previous);
    print(currP);
    var values = [...previous];
    if (values.isEmpty) {
      print("Länge;");
      print(m.games.length);
      for (var g in m.games) {
        values.add(
          Score(g.playerId.value ?? -1, 0, Map<String, Object>(), 0)
            ..hits = Map(),
        );
      }
    }
    if (currP == -1) {
      print("early exit");
      return values;
    }
    var currentPlayerScoreIdx = values.indexWhere(
      (element) => element.playerId == currP,
    );
    var currentPlayerScore = values[currentPlayerScoreIdx];
    turn = turn.copy(score: drift.Value(0));
    print(turn);
    print("fflfff");
    for (var thrw in turn.thrws) {
      if (engineSettings.targets.contains(thrw.section.value)) {
        int before = 0;
        if (currentPlayerScore.hits != null &&
            currentPlayerScore.hits!.containsKey(thrw.section.value))
          before = currentPlayerScore.hits![thrw.section.value] ?? 0;
        int beforeHits = before;
        currentPlayerScore.hits![thrw.section.value] =
            before + thrw.multiplicity.value;
        if ((currentPlayerScore.hits![thrw.section.value] ?? 0) >=
                engineSettings.neededToOpen &&
            beforeHits != engineSettings.neededToOpen &&
            currentPlayerScore.hits![thrw.section.value]! -
                    thrw.multiplicity.value <
                engineSettings.neededToOpen) {
          before = 0;
          if (open.containsKey(thrw.section.value)) {
            before = open[thrw.section.value]!;
          }
          open[thrw.section.value] = before + 1;
        }
        print(open);
        if ((currentPlayerScore.hits![thrw.section.value] ?? 0) >
            engineSettings.neededToOpen) {
          var multi = thrw.multiplicity.value;
          if ((currentPlayerScore.hits![thrw.section.value] ?? 0) -
                  thrw.multiplicity.value <
              engineSettings.neededToOpen) {
            multi -=
                engineSettings.neededToOpen -
                ((currentPlayerScore.hits![thrw.section.value] ?? 0) -
                    thrw.multiplicity.value);
          }
          if ((open[thrw.section.value] ?? 0) < playerIds_.length) {
            print(multi);
            print(thrw.multiplicity.value);
            turn = turn.copy(
              score: drift.Value(
                (turn.score.value ?? 0) + thrw.section.value * (multi),
              ),
            );
            currentPlayerScore.score += thrw.section.value * (multi);
          } else {
            currentPlayerScore.hits![thrw.section.value] =
                beforeHits > engineSettings.neededToOpen
                ? beforeHits
                : engineSettings.neededToOpen;
          }
        }
      }
    }
    values[currentPlayerScoreIdx] = currentPlayerScore;
    return values;
  }
}
