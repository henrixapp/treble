import 'package:equatable/equatable.dart';
import '../../generated/remote_game.pb.dart';

class RemotePlayerState extends Equatable {
  final String playerId;
  final String displayName;
  final int currentScore;
  final int legsWon;
  final double average;
  final double firstNineAverage;
  final double checkoutPercentage;
  final Map<int, int> hits;
  Map<int, int> get cricketHits => hits;
  final int plus60;
  final int plus80;
  final int plus100;
  final int plus140;
  final int plus180;
  final List<DartThrow> matchThrows;
  final bool isTurn;

  const RemotePlayerState({
    required this.playerId,
    required this.displayName,
    required this.currentScore,
    required this.legsWon,
    this.average = 0.0,
    this.firstNineAverage = 0.0,
    this.checkoutPercentage = 0.0,
    this.hits = const {},
    this.plus60 = 0,
    this.plus80 = 0,
    this.plus100 = 0,
    this.plus140 = 0,
    this.plus180 = 0,
    this.matchThrows = const [],
    this.isTurn = false,
  });

  @override
  List<Object?> get props => [
        playerId,
        displayName,
        currentScore,
        legsWon,
        average,
        firstNineAverage,
        checkoutPercentage,
        hits,
        plus60,
        plus80,
        plus100,
        plus140,
        plus180,
        matchThrows,
        isTurn,
      ];
}

class RemoteMatchSnapshot extends Equatable {
  final String matchId;
  final String matchCode;
  final String activePlayerId;
  final int currentLeg;
  final int currentSet;
  final List<RemotePlayerState> players;
  final GameConfig config;
  final bool isFinished;
  final String winnerPlayerId;
  final String stateHash;

  const RemoteMatchSnapshot({
    required this.matchId,
    required this.matchCode,
    required this.activePlayerId,
    required this.currentLeg,
    required this.currentSet,
    required this.players,
    required this.config,
    this.isFinished = false,
    this.winnerPlayerId = '',
    this.stateHash = '',
  });

  RemotePlayerState? get activePlayerScoreState =>
      players.where((p) => p.playerId == activePlayerId).firstOrNull;

  @override
  List<Object?> get props => [
        matchId,
        matchCode,
        activePlayerId,
        currentLeg,
        currentSet,
        players,
        config,
        isFinished,
        winnerPlayerId,
        stateHash,
      ];
}

abstract class RemoteMatchState extends Equatable {
  const RemoteMatchState();
  @override
  List<Object?> get props => [];
}

class RemoteMatchInitial extends RemoteMatchState {
  const RemoteMatchInitial();
}

class RemoteMatchConnecting extends RemoteMatchState {
  const RemoteMatchConnecting();
}

class RemoteMatchInProgress extends RemoteMatchState {
  final RemoteMatchSnapshot snapshot;
  final String myPlayerId;
  final List<DartThrow> myStagedThrows;
  final List<DartThrow> opponentStagedThrows;
  final HitZoomData? latestHitZoom;
  final Map<int, HitZoomData> turnHitZooms;
  final WebRtcSignal? latestWebRtcSignal;
  final String? lastBustPlayerId;
  final String? disconnectedPlayerId;
  final String? lastLegWonPlayerId;
  final bool isReconnecting;
  final bool isAwaitingRecovery;
  final String? stateMismatchError;

  const RemoteMatchInProgress({
    required this.snapshot,
    required this.myPlayerId,
    this.myStagedThrows = const [],
    this.opponentStagedThrows = const [],
    this.latestHitZoom,
    this.turnHitZooms = const {},
    this.latestWebRtcSignal,
    this.lastBustPlayerId,
    this.disconnectedPlayerId,
    this.lastLegWonPlayerId,
    this.isReconnecting = false,
    this.isAwaitingRecovery = false,
    this.stateMismatchError,
  });

  bool get isMyTurn => snapshot.activePlayerId == myPlayerId;

  RemotePlayerState? get myScoreState {
    for (final p in snapshot.players) {
      if (p.playerId == myPlayerId) return p;
    }
    return null;
  }

  RemotePlayerState? get activePlayerScoreState {
    for (final p in snapshot.players) {
      if (p.playerId == snapshot.activePlayerId) return p;
    }
    return null;
  }

  RemotePlayerState? get opponentScoreState {
    for (final p in snapshot.players) {
      if (p.playerId != myPlayerId) return p;
    }
    return null;
  }

  List<RemotePlayerState> get allPlayers => snapshot.players;

  RemoteMatchInProgress copyWith({
    RemoteMatchSnapshot? snapshot,
    String? myPlayerId,
    List<DartThrow>? myStagedThrows,
    List<DartThrow>? opponentStagedThrows,
    HitZoomData? latestHitZoom,
    Map<int, HitZoomData>? turnHitZooms,
    WebRtcSignal? latestWebRtcSignal,
    String? lastBustPlayerId,
    String? disconnectedPlayerId,
    String? lastLegWonPlayerId,
    bool? isReconnecting,
    bool? isAwaitingRecovery,
    String? stateMismatchError,
    bool clearDisconnected = false,
    bool clearLegWon = false,
    bool clearBust = false,
    bool clearStateMismatch = false,
  }) {
    return RemoteMatchInProgress(
      snapshot: snapshot ?? this.snapshot,
      myPlayerId: myPlayerId ?? this.myPlayerId,
      myStagedThrows: myStagedThrows ?? this.myStagedThrows,
      opponentStagedThrows: opponentStagedThrows ?? this.opponentStagedThrows,
      latestHitZoom: latestHitZoom ?? this.latestHitZoom,
      turnHitZooms: turnHitZooms ?? this.turnHitZooms,
      latestWebRtcSignal: latestWebRtcSignal,
      lastBustPlayerId: clearBust ? null : (lastBustPlayerId ?? this.lastBustPlayerId),
      disconnectedPlayerId: clearDisconnected
          ? null
          : (disconnectedPlayerId ?? this.disconnectedPlayerId),
      lastLegWonPlayerId: clearLegWon ? null : (lastLegWonPlayerId ?? this.lastLegWonPlayerId),
      isReconnecting: isReconnecting ?? this.isReconnecting,
      isAwaitingRecovery: isAwaitingRecovery ?? this.isAwaitingRecovery,
      stateMismatchError: clearStateMismatch ? null : (stateMismatchError ?? this.stateMismatchError),
    );
  }

  @override
  List<Object?> get props => [
        snapshot,
        myPlayerId,
        myStagedThrows,
        opponentStagedThrows,
        latestHitZoom,
        turnHitZooms,
        latestWebRtcSignal,
        lastBustPlayerId,
        disconnectedPlayerId,
        lastLegWonPlayerId,
        isReconnecting,
        isAwaitingRecovery,
        stateMismatchError,
      ];
}

class RemoteMatchFinished extends RemoteMatchState {
  final RemoteMatchSnapshot finalSnapshot;
  final String winnerPlayerId;
  final bool didIWin;
  final List<PlayerMatchStats> playerStats;

  const RemoteMatchFinished({
    required this.finalSnapshot,
    required this.winnerPlayerId,
    required this.didIWin,
    this.playerStats = const [],
  });

  @override
  List<Object?> get props => [finalSnapshot, winnerPlayerId, didIWin, playerStats];
}

class RemoteMatchError extends RemoteMatchState {
  final String message;
  const RemoteMatchError(this.message);
  @override
  List<Object?> get props => [message];
}
