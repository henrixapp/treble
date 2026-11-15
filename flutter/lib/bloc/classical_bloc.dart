export 'game_event.dart';
export 'classical_state.dart';

import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:treble/bloc/classical_state.dart';
import 'package:treble/bloc/game_event.dart';
import 'package:treble/data/repositories/settings_repository.dart';
import 'package:treble/engines/game_logic_engine.dart';
import '../engines/checkout_practice.dart';
import 'package:treble/model/db.dart';
import 'package:treble/repository.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../data/repositories/dartboard_repository.dart';
import '../data/turn_feedback_tracker.dart';
import '../generated/service.pb.dart';
import 'package:grpc/grpc.dart';

import '../generated/service.pbgrpc.dart';
import '../main.dart';
import '../model/db.dart';
import 'game_event.dart';

class ClassicalBloc extends Bloc<GameEvent, ClassicalState> {
  final Repository rep;
  final DartboardRepository dartboardRepository;
  final TurnFeedbackTracker _feedbackTracker = TurnFeedbackTracker();
  StreamSubscription<SingleDartScore>? _scoreSub;
  StreamSubscription<BoardConnectionState>? _connSub;
  StreamSubscription<SystemStatus>? _statusSub;

  List<TurnSlotSnapshot> _toSlotSnapshots(List<Thrw> thrws) => thrws
      .map((t) => (section: t.section.value, multiplicity: t.multiplicity))
      .toList();

  ClassicalBloc(this.rep, this.dartboardRepository)
      : super(GameNotStarted(dartboardRepository.isConnected)) {
    _scoreSub = dartboardRepository.streamScores().listen((message) {
      add(
        ScoreAlternatives([
          Thrw(
            id: Value<int>.absent(),
            multiplicity: message.multiplicity,
            section: message.section.value,
            xCoord: Value<double>(message.coords.x),
            yCoord: Value<double>(message.coords.y),
          ),
        ], sourceScore: message),
      );
    });

    _connSub = dartboardRepository.connectionStateStream.listen((connState) {
      add(ConnectionStatusChanged(connState == BoardConnectionState.connected));
    });

    _statusSub = dartboardRepository.streamSystemStatus().listen((status) {
      if (status.state == SystemStatus_State.OVERMOTION_DETECTED) {
        add(DartRetrievalDetected());
      }
    });

    on<SyncAll>((event, emit) async {
      syncPicturesToWatch();
      syncScoreToWatch();
      emit(state);
    });
    on<ConnectionStatusChanged>((event, emit) {
      emit(state.copy(event.isConnected));
    });
    on<ConnectTo>((event, emit) async {
      await connectTo(event.ip, event.port);
      emit(state.copy(connected()));
    });
    on<NewLegStarted>((event, emit) async {
      print(state);
      if (state is ClassicalLeg) {
        final currentLegState = state as ClassicalLeg;
        final nextMtch = currentLegState.mtch.addLeg();
        final orderedMtch =
            state.engine?.orderGamesAtBeginOfLeg(nextMtch) ?? nextMtch;
        final newScoreBoard = state.engine?.scoreBoardUpdate(
              currentLegState.boards,
              orderedMtch,
              Turn(id: Value<int>.absent(), thrws: []),
              -1,
            ) ??
            [];
        emit(
          ClassicalInProgress(
            state.engine,
            connected(),
            [],
            newScoreBoard,
            mtch_: orderedMtch,
            syncScores: [],
          ),
        );
        syncScoreToWatch();
        return;
      }
      if (state is ClassicalInProgress) {
        final inProgressState = state as ClassicalInProgress;
        if (inProgressState.mtch_ != null) {
          final nextMtch = inProgressState.mtch_!.addLeg();
          final orderedMtch =
              state.engine?.orderGamesAtBeginOfLeg(nextMtch) ?? nextMtch;
          final newScoreBoard = state.engine?.scoreBoardUpdate(
                inProgressState.scoreBoard,
                orderedMtch,
                Turn(id: Value<int>.absent(), thrws: []),
                -1,
              ) ??
              [];
          emit(
            ClassicalInProgress(
              state.engine,
              connected(),
              [],
              newScoreBoard,
              mtch_: orderedMtch,
              syncScores: [],
            ),
          );
          syncScoreToWatch();
          return;
        }
      } else {
        List<Game> g = <Game>[];
        List<Score> boards = [];
        for (var pId in state.engine!.playerIds_) {
          g.add(
            Game(
              legs: [Leg(turns: [], gameId: null, id: Value.absent())],
              id: Value.absent(),
              playerId: Value(pId),
              mtchId: null,
            ),
          );
        }
        emit(
          ClassicalInProgress(
            state.engine,
            connected(),
            [],
            boards,
            mtch_: state.engine?.orderGamesAtBeginOfGame(
              Mtch(
                games: g,
                gameType: state.engine?.gameType() ?? 0,
                gameMode: state.engine?.gameMode() ?? 0,
                id: Value.absent(),
                turn: Value(0),
                date: Value(DateTime.now()),
                baseScore: state.engine is ClassicalGameEngine
                    ? Value(
                        (state.engine as ClassicalGameEngine)
                            .engineSettings
                            .legStart,
                      )
                    : Value.absent(),
              ),
            ),
            syncScores: [],
          ),
        );
        syncScoreToWatch();
      }
    });
    on<NewGameStarted>((event, emit) async {
      List<Game> g = [];
      List<Score> scores = [];
      for (var pId in event.engine.playerIds_) {
        g.add(
          Game(
            id: Value<int>.absent(),
            playerId: Value(pId),
            mtchId: Value.absent(),
            legs: [
              Leg(
                gameId: Value<int>.absent(),
                id: Value<int>.absent(),
                turns: [],
              ),
            ],
          ),
        );
      }
      var m = event.engine.orderGamesAtBeginOfGame(
        Mtch(
          gameType: event.engine.gameType(),
          gameMode: event.engine.gameMode(),
          id: Value<int>.absent(),
          turn: Value(0),
          date: Value(DateTime.now()),
          baseScore: event.engine is ClassicalGameEngine
              ? Value(
                  (event.engine as ClassicalGameEngine).engineSettings.legStart,
                )
              : Value.absent(),
          games: g,
        ),
      );
      var scoreBoard = event.engine.scoreBoardUpdate(
        scores,
        m,
        Turn(id: Value.absent(), thrws: []),
        -1,
      );
      emit(
        ClassicalInProgress(
          event.engine,
          connected(),
          [],
          scoreBoard,
          mtch_: m,
          syncScores: [],
        ),
      );
      syncPicturesToWatch();
      syncScoreToWatch();
    });
    on<ScoreCommited>((event, emit) async {
      final feedbackOutcomes =
          _feedbackTracker.buildOutcomes(_toSlotSnapshots(event.thrws));
      _feedbackTracker.clear();
      unawaited(dartboardRepository.submitTurnFeedback(feedbackOutcomes));

      // if (channelWeb != null) {
      //   channelWeb?.sink.add('commit');
      // }
      var currP = state.engine?.currentPlayer(
        (state as ClassicalInProgress).mtch_,
        (state as ClassicalInProgress).scoreBoard,
      );
      print("HELLO");
      print(currP);
      var match = (state as ClassicalInProgress).mtch_!.addPoints(
        event.thrws,
        currP ?? -1,
      );
      var scoreBoard = state.engine?.scoreBoardUpdate(
        (state as ClassicalInProgress).scoreBoard,
        match,
        Turn(id: Value.absent(), thrws: event.thrws),
        currP ?? -1,
      );
      if ((state as ClassicalInProgress).engine!.onGoing(
            match,
            scoreBoard ?? [],
          ) ==
          onGoingState.finishedLeg) {
        //endgame on watch
        try {
          channel.invokeMethod("sendCurrentPlayerToWatch", -1);
        } on MissingPluginException catch (e) {}
        {
          emit(
            ClassicalLeg(match, scoreBoard ?? [], state.engine!, connected()),
          );
        }
        return;
      }
      if ((state as ClassicalInProgress).engine!.onGoing(
            match,
            scoreBoard ?? [],
          ) ==
          onGoingState.won) {
        print("wait");
        match = match.copy(
          endDate: Value(DateTime.now()),
          winnerId: currP != null ? Value(currP) : Value.absent(),
        );
        int matchId = await rep.addMtch(match);
        match = match.copy(id: Value(matchId));
        print("datae");
        print(match);

        // Save statistics
        if ((state as ClassicalInProgress).engine is ClassicalGameEngine) {
          var engine =
              (state as ClassicalInProgress).engine! as ClassicalGameEngine;
          var settings = engine.engineSettings;
          for (var score in (scoreBoard ?? [])) {
            double avgGame = (score.statistics["avg_game"] as double?) ?? 0.0;
            double checkout = (score.statistics["checkout"] as double?) ?? 0.0;
            double firstNine =
                (score.statistics["firstNineAverage"] as double?) ?? 0.0;
            await rep.saveMatchStatistic(
              DMatchStatisticsCompanion.insert(
                playerId: score.playerId,
                matchId: Value(matchId),
                gameType: state.engine!.gameType(),
                date: DateTime.now(),
                average: avgGame,
                firstNineAverage: firstNine,
                checkoutPercentage: checkout,
                legStart: Value(settings.legStart),
                inType: Value(settings.inType.index),
                outType: Value(settings.outType.index),
                plus60: Value((score.statistics["plus60"] as int?) ?? 0),
                plus80: Value((score.statistics["plus80"] as int?) ?? 0),
                plus100: Value((score.statistics["plus100"] as int?) ?? 0),
                plus120: Value((score.statistics["plus120"] as int?) ?? 0),
                plus140: Value((score.statistics["plus140"] as int?) ?? 0),
                plus180: Value((score.statistics["plus180"] as int?) ?? 0),
              ),
            );
          }
        } else if ((state as ClassicalInProgress).engine is CheckoutPracticeGameEngine) {
          var engine =
              (state as ClassicalInProgress).engine! as CheckoutPracticeGameEngine;
          for (var score in (scoreBoard ?? [])) {
            double avgGame = (score.statistics["avg_game"] as double?) ?? 0.0;
            double checkout = (score.statistics["checkout"] as double?) ?? 0.0;
            await rep.saveMatchStatistic(
              DMatchStatisticsCompanion.insert(
                playerId: score.playerId,
                matchId: Value(matchId),
                gameType: state.engine!.gameType(),
                date: DateTime.now(),
                average: avgGame,
                firstNineAverage: 0.0,
                checkoutPercentage: checkout,
                legStart: Value(engine.engineSettings.targets.first),
                inType: Value(InOutType.single.index),
                outType: Value(InOutType.double.index),
              ),
            );
          }
        }

        //end game on watch
        try {
          channel.invokeMethod("sendCurrentPlayerToWatch", -1);
        } on MissingPluginException catch (e) {}
        {
          emit(
            ClassicalEnded(match, scoreBoard ?? [], state.engine, connected()),
          );
        }
        return;
      }
      print(match);
      print("RRRR");
      emit(
        ClassicalInProgress(
          state.engine,
          connected(),
          [],
          scoreBoard ?? [],
          mtch_: match,
          syncScores: [],
        ),
      );
      syncScoreToWatch();
      return;
    });
    on<ScoreAlternatives>((event, emit) async {
      if (state is ClassicalInProgress) {
        final currentSync = (state as ClassicalInProgress).syncScores ?? [];
        final currentAlts = (state as ClassicalInProgress).alternatives ?? [];

        List<Thrw> newSync = List<Thrw>.from(currentSync);
        if (newSync.length < 3 && event.thrws.isNotEmpty) {
          final slotIndex = newSync.length;
          newSync.add(event.thrws.first);
          if (event.sourceScore != null) {
            _feedbackTracker.recordCameraScore(slotIndex, event.sourceScore!);
          }
        }

        List<Thrw> newAlts = List<Thrw>.from(currentAlts)..addAll(event.thrws);

        emit(
          ClassicalInProgress(
            state.engine,
            connected(),
            newAlts,
            (state as ClassicalInProgress).scoreBoard,
            mtch_: (state as ClassicalInProgress).mtch_,
            syncScores: newSync,
          ),
        );
        syncScoreToWatch();
      }
    });
    on<DartRetrievalDetected>((event, emit) async {
      if (state is ClassicalInProgress) {
        final currentSync = (state as ClassicalInProgress).syncScores ?? [];
        if (currentSync.length >= 3) {
          add(ScoreCommited(currentSync));
        } else if (currentSync.isNotEmpty) {
          final cip = state as ClassicalInProgress;
          if (cip.engine != null &&
              (cip.engine!.isBust(
                    currentSync,
                    match: cip.mtch_,
                    scoreBoard: cip.scoreBoard,
                  ) ||
                  cip.engine!.isCheckout(
                    currentSync,
                    match: cip.mtch_,
                    scoreBoard: cip.scoreBoard,
                  ))) {
            add(ScoreCommited(currentSync));
          }
        }
      }
    });
    on<ScoreSync>((event, emit) async {
      if (state is ClassicalInProgress) {
        _feedbackTracker.onSlotsUpdated(_toSlotSnapshots(event.thrws));
        emit(
          ClassicalInProgress(
            state.engine,
            connected(),
            [],
            (state as ClassicalInProgress).scoreBoard,
            mtch_: (state as ClassicalInProgress).mtch_,
            syncScores: event.thrws,
          ),
        );
        syncScoreToWatch();
      }
    });
    on<SelectedScoreAlternative>((event, emit) async {
      if (state is ClassicalInProgress) {
        sendAlternativeToDevice(event.thrw);
        emit(
          ClassicalInProgress(
            state.engine,
            connected(),
            [],
            (state as ClassicalInProgress).scoreBoard,
            mtch_: (state as ClassicalInProgress).mtch_,
            syncScores: (state as ClassicalInProgress).syncScores,
          ),
        );
      }
    });
    on<GameAborted>((event, emit) async {
      _feedbackTracker.clear();
      //end game on watch
      try {
        channel.invokeMethod("sendCurrentPlayerToWatch", -1);
      } on MissingPluginException catch (e) {}
      {
        emit(GameNotStarted(connected()));
      }
    });
  }
  static const channel = const MethodChannel('myWatchChannel');
  void syncPicturesToWatch() {
    state.engine?.players.forEach((player) {
      if (player.avatarLink.present && player.avatarLink.value != "") {
        print(p.join(appDataPath, player.avatarLink.value));
        try {
          channel.invokeMethod("syncCurrentImageToWatch", [
            "file://" + p.join(appDataPath, player.avatarLink.value),
            player.displayName.value,
            player.id.value,
          ]);
        } on MissingPluginException catch (e) {}
        {}
      } else {
        try {
          channel.invokeMethod(
            //TODO(henrik):Implementit
            "syncPlayerNameToWatch",
            [player.id.value, player.displayName.value],
          );
        } on MissingPluginException catch (e) {}
        {}
      }
    });
  }

  void processMessageFromDevice(String message) {
    print(message);
    if (message == "acknowledged") {
      //TODO(henrik): Feedback to UI
    } else {
      List<Thrw> thrws = [];
      for (var p in message.split("|")) {
        var m = p.split("x");
        if (m.length == 2)
          thrws.add(
            Thrw(
              turnId: null,
              id: Value<int>.absent(),
              section: int.parse(m[1]),
              multiplicity: Multiplicity.values[int.parse(m[0])],
            ),
          );
      }
      this.add(ScoreAlternatives(thrws));
    }
  }

  bool connected() {
    return dartboardRepository.isConnected;
  }

  Future<void> connectTo(String adress, int port) async {
    print("Connecting to $adress:$port");
    await dartboardRepository.connect(adress, port);
  }

  void syncScoreToDevice() {
    if (state is ClassicalInProgress) {
      var zustand = state as ClassicalInProgress;
      print("sp");
      print(zustand.engine?.onGoing(zustand.mtch_, zustand.scoreBoard));
      var plId = zustand.engine?.currentPlayer(
        zustand.mtch_,
        zustand.scoreBoard,
      );
      var player = zustand.engine?.player(plId!);
      var score = 0;
      var sb = zustand.scoreBoard;
      if (sb.isNotEmpty) {
        score = sb.where((element) => element.playerId == plId).first.score;
      }
      print(plId);
      print(score);
      print("Sxnc");
      var scores = zustand.syncScores;
      print("scores $scores");
      List<List<int>> punkte = [];
      for (var score in scores!) {
        punkte.add([score.multiplicity.value, score.section.value]);
      }
      while (punkte.length < 3) {
        punkte.add([2, 0]);
      }
      if (dartboardRepository.isConnected) {
        var data = "";
        for (var p in punkte) {
          data += "|${p[0]}x${p[1]}";
        }
      }
    }
  }

  void syncScoreToWatch() {
    syncScoreToDevice();
    if (state is ClassicalInProgress) {
      var zustand = state as ClassicalInProgress;
      print("sp");
      print(zustand.engine?.onGoing(zustand.mtch_, zustand.scoreBoard));
      var plId = zustand.engine?.currentPlayer(
        zustand.mtch_,
        zustand.scoreBoard,
      );
      var player = zustand.engine?.player(plId!);
      var score = 0;
      var sb = zustand.scoreBoard;
      if (sb.isNotEmpty) {
        score = sb.where((element) => element.playerId == plId).first.score;
      }
      print(plId);
      print(score);
      print("Sxnc");
      try {
        channel.invokeMethod("sendCurrentPlayerToWatch", player?.id.value);
        channel.invokeMethod("sendCurrentScoreToWatch", score);
      } on MissingPluginException catch (e) {}
      {}
      var scores = zustand.syncScores;
      print("scores $scores");
      List<List<int>> punkte = [];
      for (var score in scores!) {
        punkte.add([score.multiplicity.value, score.section.value]);
      }
      while (punkte.length < 3) {
        punkte.add([2, 0]);
      }

      print("punkte${punkte.toString()}");
      try {
        channel.invokeMethod("syncCurrentScoreToWatch", punkte);
      } on MissingPluginException catch (e) {}
      {}
    }
  }

  void sendAlternativeToDevice(Thrw thrw) {
    // if (channelWeb != null) {
    //   channelWeb?.sink.add("a${thrw.multiplicity.value}x${thrw.section.value}");
    // }
  }

  @override
  Future<void> close() {
    _scoreSub?.cancel();
    _connSub?.cancel();
    _statusSub?.cancel();
    return super.close();
  }
}
