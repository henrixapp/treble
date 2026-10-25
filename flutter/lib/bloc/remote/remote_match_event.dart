import 'package:equatable/equatable.dart';
import '../../generated/remote_game.pb.dart';

abstract class RemoteMatchEvent extends Equatable {
  const RemoteMatchEvent();
  @override
  List<Object?> get props => [];
}

class StartRemoteMatch extends RemoteMatchEvent {
  final String matchId;
  final String myPlayerId;
  final GameConfig? config;
  final List<String>? playerIds;
  final List<LobbyParticipant>? participants;

  const StartRemoteMatch({
    required this.matchId,
    required this.myPlayerId,
    this.config,
    this.playerIds,
    this.participants,
  });

  @override
  List<Object?> get props => [matchId, myPlayerId, config, playerIds, participants];
}

class StageThrowEvent extends RemoteMatchEvent {
  final int slotIndex;
  final int sector;
  final int multiplier;
  final double coordX;
  final double coordY;

  const StageThrowEvent({
    required this.slotIndex,
    required this.sector,
    required this.multiplier,
    this.coordX = 0.0,
    this.coordY = 0.0,
  });

  @override
  List<Object?> get props => [slotIndex, sector, multiplier, coordX, coordY];
}

class ClearSlotEvent extends RemoteMatchEvent {
  final int slotIndex;
  const ClearSlotEvent(this.slotIndex);
  @override
  List<Object?> get props => [slotIndex];
}

class CommitTurnEvent extends RemoteMatchEvent {
  const CommitTurnEvent();
}

class SendWebRtcSignalEvent extends RemoteMatchEvent {
  final WebRtcSignal signal;
  const SendWebRtcSignalEvent(this.signal);
  @override
  List<Object?> get props => [signal];
}

class SendHitZoomEvent extends RemoteMatchEvent {
  final HitZoomData hitZoom;
  const SendHitZoomEvent(this.hitZoom);
  @override
  List<Object?> get props => [hitZoom];
}

class ServerEventReceived extends RemoteMatchEvent {
  final ServerMatchEvent event;
  const ServerEventReceived(this.event);
  @override
  List<Object?> get props => [event];
}

class DisconnectMatchEvent extends RemoteMatchEvent {
  const DisconnectMatchEvent();
}
