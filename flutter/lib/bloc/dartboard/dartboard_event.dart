import 'package:equatable/equatable.dart';
import '../../data/repositories/dartboard_repository.dart';
import '../../generated/service.pbgrpc.dart';

abstract class DartboardEvent extends Equatable {
  const DartboardEvent();
  @override
  List<Object?> get props => [];
}

class LoadBoardConfig extends DartboardEvent {
  const LoadBoardConfig();
}

class ConnectBoard extends DartboardEvent {
  const ConnectBoard();
}

class LoadCameraPicture extends DartboardEvent {
  final CameraConfig camConfig;
  const LoadCameraPicture(this.camConfig);
  @override
  List<Object?> get props => [camConfig];
}

class CameraConfigured extends DartboardEvent {
  final CameraConfig camConfig;
  const CameraConfigured(this.camConfig);
  @override
  List<Object?> get props => [camConfig];
}

class SubscribeToSingleDartScored extends DartboardEvent {
  const SubscribeToSingleDartScored();
}

class ConnectToBoardRequest extends DartboardEvent {
  final String domain;
  final int port;
  final String? boardName;
  const ConnectToBoardRequest(this.domain, this.port, {this.boardName});
  @override
  List<Object?> get props => [domain, port, boardName];
}

class TriggerAutoReconnect extends DartboardEvent {
  const TriggerAutoReconnect();
}

class BoardSelectionRequestedEvent extends DartboardEvent {
  final List<DiscoveredBoard> boards;
  const BoardSelectionRequestedEvent(this.boards);
  @override
  List<Object?> get props => [boards];
}

class DismissBoardSelection extends DartboardEvent {
  const DismissBoardSelection();
}

class SystemStatusUpdatedEvent extends DartboardEvent {
  final SystemStatus status;
  const SystemStatusUpdatedEvent(this.status);
  @override
  List<Object?> get props => [status];
}

class BoardConnectionStateChangedEvent extends DartboardEvent {
  final BoardConnectionState connectionState;
  const BoardConnectionStateChangedEvent(this.connectionState);
  @override
  List<Object?> get props => [connectionState];
}
