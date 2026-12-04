import 'package:equatable/equatable.dart';
import '../../data/repositories/dartboard_repository.dart';
import '../../generated/service.pb.dart';

abstract class DartboardState extends Equatable {
  final SystemStatus? systemStatus;
  final BoardConnectionState connectionState;

  const DartboardState({
    this.systemStatus,
    this.connectionState = BoardConnectionState.disconnected,
  });

  @override
  List<Object?> get props => [systemStatus, connectionState];
}

class DartBoardInitial extends DartboardState {
  const DartBoardInitial({
    super.systemStatus,
    super.connectionState = BoardConnectionState.disconnected,
  });
}

class BoardConfigLoading extends DartboardState {
  const BoardConfigLoading({
    super.systemStatus,
    super.connectionState = BoardConnectionState.connecting,
  });
}

class BoardConfigLoaded extends DartboardState {
  final BoardConfig config;
  final List<CameraInfo> cameras;

  const BoardConfigLoaded({
    required this.config,
    this.cameras = const [],
    super.systemStatus,
    super.connectionState = BoardConnectionState.connected,
  });

  @override
  List<Object?> get props => [config, cameras, systemStatus, connectionState];
}

class DartBoardError extends DartboardState {
  final String message;
  final bool is_disconnected;

  const DartBoardError(
    this.message,
    this.is_disconnected, {
    super.systemStatus,
    super.connectionState = BoardConnectionState.error,
  });

  @override
  List<Object?> get props => [
    message,
    is_disconnected,
    systemStatus,
    connectionState,
  ];
}

class CameraImageLoading extends DartboardState {
  const CameraImageLoading({super.systemStatus, super.connectionState});
}

class CameraImageLoaded extends DartboardState {
  final CameraImage image;
  final CameraConfig cameraConfig;

  const CameraImageLoaded(
    this.image,
    this.cameraConfig, {
    super.systemStatus,
    super.connectionState,
  });

  @override
  List<Object?> get props => [
    image,
    cameraConfig,
    systemStatus,
    connectionState,
  ];
}

class SingleDartScored extends DartboardState {
  final SingleDartScore singleDartScore;
  final num time;

  const SingleDartScored(
    this.singleDartScore,
    this.time, {
    super.systemStatus,
    super.connectionState,
  });

  @override
  List<Object?> get props => [
    singleDartScore,
    time,
    systemStatus,
    connectionState,
  ];
}

class DartboardStatusState extends DartboardState {
  final BoardConfig? config;

  const DartboardStatusState({
    required SystemStatus status,
    BoardConnectionState connectionState = BoardConnectionState.connected,
    this.config,
  }) : super(systemStatus: status, connectionState: connectionState);

  @override
  List<Object?> get props => [systemStatus, connectionState, config];
}

class BoardSelectionRequired extends DartboardState {
  final List<DiscoveredBoard> boards;
  final int requestId;

  const BoardSelectionRequired({
    required this.boards,
    required this.requestId,
    super.systemStatus,
    super.connectionState = BoardConnectionState.disconnected,
  });

  @override
  List<Object?> get props => [boards, requestId, systemStatus, connectionState];
}
