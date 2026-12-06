import 'dart:math';
import '../generated/service.pb.dart';

import 'package:treble/model/db.dart';
import 'package:equatable/equatable.dart';

import 'game_logic_engine.dart';
import 'package:drift/drift.dart' as drift;

enum HitType {
  Any,
  //Only the number counts
  ThisNumber,
  //any double counts
  AnyDouble,
  //any triple counts
  AnyTriple,
}

class HalfChoice extends Equatable {
  final int point;
  final HitType hitType;
  const HalfChoice({required this.point, required this.hitType});

  @override
  // TODO: implement props
  List<Object> get props => [point, hitType];
}

class HalfGameEngineSettings {
  int neededLegsToWin;
  int startPoints;
  BeginnerType startPlayer;
  List<HalfChoice> targets;
  HalfGameEngineSettings({
    required this.neededLegsToWin,
    required this.targets,
    required this.startPlayer,
    required this.startPoints,
  });
}

class HalfGameEngine extends GameLogicEngine {
  final HalfGameEngineSettings engineSettings;

  HalfGameEngine(this.engineSettings, List<int> playerIds, List<Player> players)
    : super(playerIds, players);
  @override
  int currentPlayer(Mtch? m, List<Score> boards) {
    if (m != null &&
        m.games.isNotEmpty &&
        onGoing(m, boards) == onGoingState.inLeg) {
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
    if (onGoing(m, boards) == onGoingState.finishedLeg) {
      switch (engineSettings.startPlayer) {
        case BeginnerType.random:
          var rng = new Random();
          return this.playerIds_[rng.nextInt(this.playerIds_.length)];
        case BeginnerType.loser:
          //TODO(henrik): this is not sorted
          return boards.last.playerId;
        //TODO: andere modi
        default:
          return this.playerIds_[0];
      }
    }
    if (onGoing(m, boards) == onGoingState.beforeGame) {
      switch (engineSettings.startPlayer) {
        default:
          return this.playerIds_[0];
      }
    }
    return -1;
  }

  @override
  int maxScore(Mtch m, List<Score> boards) {
    // TODO: implement maxScore
    var score = engineSettings.startPoints;
    for (var point in engineSettings.targets) {
      score += point.point * Multiplicity.TREBLE.value;
    }
    return score;
  }

  @override
  onGoingState onGoing(Mtch? m, List<Score> boards) {
    // TODO: implement onGoing
    if (m != null && m.games.isEmpty) {
      return onGoingState.beforeGame;
    }
    if (boards.any(
      (element) => element.wonLeg == engineSettings.neededLegsToWin,
    )) {
      return onGoingState.won;
    }
    if (m != null &&
        m.games.last.legs.last.turns.length == engineSettings.targets.length) {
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
        Score(g.playerId.value ?? -1, engineSettings.startPoints, Map(), 0),
      );
    }
    var legsCount = m.games.first.legs.length;
    for (int l = 0; l < legsCount; l++) {
      for (int gId = 0; gId < m.games.length; gId++) {
        sb[gId].score = engineSettings.startPoints;
        var turnId = 0;
        var turns = m.games[gId].legs[l].turns;
        m.games[gId].legs[l] = m.games[gId].legs[l].copy(
          turns: turns.map((turn) {
            var half = true;
            turn = turn.copy(score: drift.Value(0));

            for (var thrw in turn.thrws) {
              if (thrw.multiplicity == Multiplicity.TREBLE &&
                  engineSettings.targets[turnId].hitType == HitType.AnyTriple &&
                  thrw.section.value != 0) {
                sb[gId].score += thrw.section.value * thrw.multiplicity.value;
                turn = turn.copy(
                  score: drift.Value(
                    (turn.score.present ? turn.score.value ?? 0 : 0) +
                        thrw.simpleScore(),
                  ),
                );
                half = false;
              } else if (thrw.multiplicity == Multiplicity.DOUBLE &&
                  engineSettings.targets[turnId].hitType == HitType.AnyDouble &&
                  thrw.section.value != 0) {
                sb[gId].score += thrw.section.value * thrw.multiplicity.value;
                half = false;
                turn = turn.copy(
                  score: drift.Value(
                    (turn.score.present ? turn.score.value ?? 0 : 0) +
                        thrw.simpleScore(),
                  ),
                );
              } else if (thrw.section.value ==
                      engineSettings.targets[turnId].point &&
                  (engineSettings.targets[turnId].hitType !=
                      HitType.AnyDouble) &&
                  (engineSettings.targets[turnId].hitType !=
                      HitType.AnyTriple)) {
                sb[gId].score += thrw.section.value * thrw.multiplicity.value;
                half = false;
                turn = turn.copy(
                  score: drift.Value(
                    (turn.score.present ? turn.score.value ?? 0 : 0) +
                        thrw.simpleScore(),
                  ),
                );
              }
            }
            if (half) {
              sb[gId].score = (sb[gId].score / 2.0).ceil();
              turn = turn.copy(
                score: drift.Value(-(sb[gId].score / 2.0).floor()),
              );
            }
            turnId++;
            return turn;
          }).toList(),
        );
        sb[gId].statistics["turn_count"] =
            ((sb[gId].statistics["turn_count"] as int?) ?? 0) +
            m.games[gId].legs[l].turns.length;
      }
      if (m.games.last.legs[l].turns.length == engineSettings.targets.length) {
        var winnerId = 0;
        for (int gId = 0; gId < m.games.length; gId++) {
          if (sb[gId].score > sb[winnerId].score) {
            winnerId = gId;
          }
        }
        sb[winnerId].wonLeg += 1;
      }
    }
    return sb;
  }

  @override
  List<String> hints(Mtch m, List<Score> scoreBoard, List<Thrw> thrw) {
    // TODO: implement hints
    if (m.games.isEmpty) {
      return ["", "", ""];
    }
    if (m.games.last.legs.isEmpty) {
      return ["", "", ""];
    }
    var v = engineSettings.targets[m.games.last.legs.last.turns.length];
    String hint = "${v.point}";
    if (v.hitType == HitType.AnyDouble) {
      hint = "D";
    }
    if (v.hitType == HitType.AnyTriple) {
      hint = "T";
    }
    return [hint, hint, hint];
  }

  @override
  List<String> shortStatistics() {
    // TODO: implement shortStatistics
    return ["turn_count"];
  }

  @override
  int gameType() {
    // TODO: implement gameType
    return 1;
  }

  @override
  int gameMode() {
    // TODO: implement gameMode
    return 0;
  }

  @override
  String appBarAd() {
    // TODO: implement appBarAd
    return "HalfIt";
  }

  @override
  Mtch orderGamesAtBeginOfGame(Mtch m) {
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
  Mtch orderGamesAtBeginOfLeg(Mtch m) {
    // TODO: implement orderGamesAtBeginOfLeg
    switch (engineSettings.startPlayer) {
      case BeginnerType.same:
        return m;
      case BeginnerType.next:
        Game g1 = m.games.removeAt(0);
        return m..games.add(g1);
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
    // TODO: implement scoreBoardUpdate
    var values = [...previous];
    if (values.isEmpty) {
      for (var g in m.games) {
        values.add(
          Score(g.playerId.value ?? 0, engineSettings.startPoints, Map(), 0),
        );
      }
    }
    var currentPlayerScoreIdx = previous.indexWhere(
      (element) => element.playerId == currP,
    );
    if (currentPlayerScoreIdx == -1) {
      return values;
    }
    var currentPlayerScore = values[currentPlayerScoreIdx];
    var half = true;
    turn = turn.copy(score: drift.Value(0));
    int turnId = (currentPlayerScore.statistics["turn_count"] as int?) ?? 0;
    for (var thrw in turn.thrws) {
      if (thrw.multiplicity == Multiplicity.TREBLE &&
          engineSettings.targets[turnId].hitType == HitType.AnyTriple &&
          thrw.section.value != 0) {
        currentPlayerScore.score +=
            thrw.section.value * thrw.multiplicity.value;
        turn = turn.copy(
          score: drift.Value(
            (turn.score.present ? turn.score.value ?? 0 : 0) +
                thrw.simpleScore(),
          ),
        );
        half = false;
      } else if (thrw.multiplicity == Multiplicity.DOUBLE &&
          engineSettings.targets[turnId].hitType == HitType.AnyDouble &&
          thrw.section.value != 0) {
        currentPlayerScore.score +=
            thrw.section.value * thrw.multiplicity.value;
        half = false;
        turn = turn.copy(
          score: drift.Value(
            (turn.score.present ? turn.score.value ?? 0 : 0) +
                thrw.simpleScore(),
          ),
        );
      } else if (thrw.section.value == engineSettings.targets[turnId].point &&
          (engineSettings.targets[turnId].hitType != HitType.AnyDouble) &&
          (engineSettings.targets[turnId].hitType != HitType.AnyTriple)) {
        currentPlayerScore.score +=
            thrw.section.value * thrw.multiplicity.value;
        half = false;
        turn = turn.copy(
          score: drift.Value(
            (turn.score.present ? turn.score.value ?? 0 : 0) +
                thrw.simpleScore(),
          ),
        );
      }
    }
    if (half) {
      currentPlayerScore.score = (currentPlayerScore.score / 2.0).ceil();
      turn = turn.copy(
        score: drift.Value(-(currentPlayerScore.score / 2.0).floor()),
      );
    }

    assignLastTurnScore(m, currP, turn.score);
    turnId++;
    currentPlayerScore.statistics["turn_count"] = turnId;
    values[currentPlayerScoreIdx] = currentPlayerScore;
    if (turnId == engineSettings.targets.length) {
      var winnerId = 0;
      for (int gId = 0; gId < m.games.length; gId++) {
        if (values[gId].score > values[winnerId].score) {
          winnerId = gId;
        }
      }
      values[winnerId].wonLeg += 1;
    }
    return values;
  }
}
