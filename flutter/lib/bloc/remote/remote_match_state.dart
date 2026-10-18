import 'package:equatable/equatable.dart';
import '../../generated/remote_game.pb.dart';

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
  final MatchSnapshot snapshot;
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
  });

  bool get isMyTurn => snapshot.activePlayerId == myPlayerId;

  PlayerScoreState? get myScoreState {
    for (final p in snapshot.players) {
      if (p.playerId == myPlayerId) return p;
    }
    return null;
  }

  PlayerScoreState? get activePlayerScoreState {
    for (final p in snapshot.players) {
      if (p.playerId == snapshot.activePlayerId) return p;
    }
    return null;
  }

  PlayerScoreState? get opponentScoreState {
    for (final p in snapshot.players) {
      if (p.playerId != myPlayerId) return p;
    }
    return null;
  }

  List<PlayerScoreState> get allPlayers => snapshot.players;

  RemoteMatchInProgress copyWith({
    MatchSnapshot? snapshot,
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
    bool clearDisconnected = false,
    bool clearLegWon = false,
  }) {
    return RemoteMatchInProgress(
      snapshot: snapshot ?? this.snapshot,
      myPlayerId: myPlayerId ?? this.myPlayerId,
      myStagedThrows: myStagedThrows ?? this.myStagedThrows,
      opponentStagedThrows: opponentStagedThrows ?? this.opponentStagedThrows,
      latestHitZoom: latestHitZoom ?? this.latestHitZoom,
      turnHitZooms: turnHitZooms ?? this.turnHitZooms,
      latestWebRtcSignal: latestWebRtcSignal,
      lastBustPlayerId: lastBustPlayerId,
      disconnectedPlayerId: clearDisconnected
          ? null
          : (disconnectedPlayerId ?? this.disconnectedPlayerId),
      lastLegWonPlayerId: clearLegWon ? null : lastLegWonPlayerId,
      isReconnecting: isReconnecting ?? this.isReconnecting,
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
      ];
}

class RemoteMatchFinished extends RemoteMatchState {
  final MatchSnapshot finalSnapshot;
  final String winnerPlayerId;
  final bool didIWin;

  const RemoteMatchFinished({
    required this.finalSnapshot,
    required this.winnerPlayerId,
    required this.didIWin,
  });

  @override
  List<Object?> get props => [finalSnapshot, winnerPlayerId, didIWin];
}

class RemoteMatchError extends RemoteMatchState {
  final String message;
  const RemoteMatchError(this.message);
  @override
  List<Object?> get props => [message];
}
