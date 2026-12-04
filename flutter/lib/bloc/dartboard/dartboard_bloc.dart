import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/dartboard_repository.dart';
import '../../generated/service.pb.dart';
import 'dartboard_event.dart';
import 'dartboard_state.dart';

class DartboardBloc extends Bloc<DartboardEvent, DartboardState> {
  final DartboardRepository repository;
  StreamSubscription<SystemStatus>? _statusSub;
  StreamSubscription<BoardConnectionState>? _connSub;
  StreamSubscription<List<DiscoveredBoard>>? _selectionSub;
  BoardConfig? _cachedConfig;
  List<CameraInfo> _cachedCameras = const [];

  DartboardBloc(this.repository)
      : super(
          DartBoardInitial(
            connectionState: repository.connectionState,
            systemStatus: repository.lastStatus,
          ),
        ) {
    on<LoadBoardConfig>(_onLoadBoardConfig);
    on<LoadCameraPicture>(_onLoadCameraPicture);
    on<CameraConfigured>(_onCameraConfigured);
    on<SubscribeToSingleDartScored>(_onSubscribeToSingleDartScored);
    on<ConnectToBoardRequest>(_onConnectToBoardRequest);
    on<TriggerAutoReconnect>(_onTriggerAutoReconnect);
    on<BoardSelectionRequestedEvent>(_onBoardSelectionRequested);
    on<DismissBoardSelection>(_onDismissBoardSelection);
    on<SystemStatusUpdatedEvent>(_onSystemStatusUpdated);
    on<BoardConnectionStateChangedEvent>(_onBoardConnectionStateChanged);

    _statusSub = repository.streamSystemStatus().listen((status) {
      add(SystemStatusUpdatedEvent(status));
    });

    _connSub = repository.connectionStateStream.listen((connState) {
      add(BoardConnectionStateChangedEvent(connState));
    });

    _selectionSub = repository.boardSelectionRequests.listen((boards) {
      add(BoardSelectionRequestedEvent(boards));
    });

    final pendingSelection = repository.pendingBoardSelection;
    if (pendingSelection != null && pendingSelection.isNotEmpty) {
      add(BoardSelectionRequestedEvent(pendingSelection));
    }

    if (repository.isConnected) {
      add(const LoadBoardConfig());
    }
  }

  Future<List<CameraInfo>> _fetchCamerasBestEffort() async {
    try {
      final res = await repository.listCameras();
      _cachedCameras = res.cameras;
      return res.cameras;
    } catch (_) {
      return _cachedCameras;
    }
  }

  Future<void> _onLoadBoardConfig(
    LoadBoardConfig event,
    Emitter<DartboardState> emit,
  ) async {
    emit(BoardConfigLoading(
      systemStatus: state.systemStatus,
      connectionState: state.connectionState,
    ));
    try {
      final config = await repository.getBoardConfig();
      final cameras = await _fetchCamerasBestEffort();
      _cachedConfig = config;
      emit(BoardConfigLoaded(
        config: config,
        cameras: cameras,
        systemStatus: repository.lastStatus ?? state.systemStatus,
        connectionState: repository.connectionState,
      ));
    } catch (e) {
      emit(DartBoardError(
        e.toString(),
        true,
        systemStatus: state.systemStatus,
      ));
    }
  }

  Future<void> _onConnectToBoardRequest(
    ConnectToBoardRequest event,
    Emitter<DartboardState> emit,
  ) async {
    emit(BoardConfigLoading(
      systemStatus: state.systemStatus,
      connectionState: BoardConnectionState.connecting,
    ));
    try {
      await repository.connect(
        event.domain,
        event.port,
        boardName: event.boardName,
      );
      final config = await repository.getBoardConfig();
      final cameras = await _fetchCamerasBestEffort();
      _cachedConfig = config;
      emit(BoardConfigLoaded(
        config: config,
        cameras: cameras,
        systemStatus: repository.lastStatus,
        connectionState: BoardConnectionState.connected,
      ));
    } catch (e) {
      emit(DartBoardError(
        e.toString(),
        true,
        systemStatus: repository.lastStatus,
      ));
    }
  }

  Future<void> _onTriggerAutoReconnect(
    TriggerAutoReconnect event,
    Emitter<DartboardState> emit,
  ) async {
    emit(BoardConfigLoading(
      systemStatus: state.systemStatus,
      connectionState: BoardConnectionState.connecting,
    ));
    final success = await repository.autoReconnect();
    if (success) {
      try {
        final config = await repository.getBoardConfig();
        final cameras = await _fetchCamerasBestEffort();
        _cachedConfig = config;
        emit(BoardConfigLoaded(
          config: config,
          cameras: cameras,
          systemStatus: repository.lastStatus,
          connectionState: BoardConnectionState.connected,
        ));
      } catch (e) {
        emit(DartBoardError(e.toString(), false, systemStatus: repository.lastStatus));
      }
    } else {
      if (repository.pendingBoardSelection == null) {
        emit(DartBoardError("Could not discover TrebleServer on local network", true));
      }
    }
  }

  void _onBoardSelectionRequested(
    BoardSelectionRequestedEvent event,
    Emitter<DartboardState> emit,
  ) {
    emit(BoardSelectionRequired(
      boards: event.boards,
      requestId: DateTime.now().microsecondsSinceEpoch,
      systemStatus: state.systemStatus,
      connectionState: repository.connectionState,
    ));
  }

  void _onDismissBoardSelection(
    DismissBoardSelection event,
    Emitter<DartboardState> emit,
  ) {
    repository.clearPendingBoardSelection();
    emit(DartBoardInitial(
      systemStatus: state.systemStatus,
      connectionState: repository.connectionState,
    ));
  }

  Future<void> _onSubscribeToSingleDartScored(
    SubscribeToSingleDartScored event,
    Emitter<DartboardState> emit,
  ) async {
    await emit.forEach<SingleDartScore>(
      repository.streamScores(),
      onData: (score) => SingleDartScored(
        score,
        DateTime.now().millisecondsSinceEpoch,
        systemStatus: state.systemStatus,
        connectionState: state.connectionState,
      ),
      onError: (error, stackTrace) => DartBoardError(
        error.toString(),
        false,
        systemStatus: state.systemStatus,
      ),
    );
  }

  Future<void> _onCameraConfigured(
    CameraConfigured event,
    Emitter<DartboardState> emit,
  ) async {
    emit(BoardConfigLoading(
      systemStatus: state.systemStatus,
      connectionState: state.connectionState,
    ));
    try {
      final status = await repository.setBoardConfig(
        BoardConfig(cameraConfigs: [event.camConfig]),
      );
      if (status.status == StatusType.SUCCESS) {
        final config = await repository.getBoardConfig();
        final cameras = await _fetchCamerasBestEffort();
        _cachedConfig = config;
        emit(BoardConfigLoaded(
          config: config,
          cameras: cameras,
          systemStatus: state.systemStatus,
          connectionState: state.connectionState,
        ));
        return;
      }
      emit(DartBoardError(
        status.statusText,
        false,
        systemStatus: state.systemStatus,
      ));
    } catch (e) {
      emit(DartBoardError(e.toString(), false, systemStatus: state.systemStatus));
    }
  }

  Future<void> _onLoadCameraPicture(
    LoadCameraPicture event,
    Emitter<DartboardState> emit,
  ) async {
    emit(BoardConfigLoading(
      systemStatus: state.systemStatus,
      connectionState: state.connectionState,
    ));
    try {
      final camImg = await repository.getCameraImage(event.camConfig.camId);
      emit(CameraImageLoaded(
        camImg,
        event.camConfig,
        systemStatus: state.systemStatus,
        connectionState: state.connectionState,
      ));
    } catch (e) {
      emit(DartBoardError(e.toString(), false, systemStatus: state.systemStatus));
    }
  }

  void _onSystemStatusUpdated(
    SystemStatusUpdatedEvent event,
    Emitter<DartboardState> emit,
  ) {
    if (state is BoardConfigLoaded) {
      final loaded = state as BoardConfigLoaded;
      emit(BoardConfigLoaded(
        config: loaded.config,
        cameras: loaded.cameras,
        systemStatus: event.status,
        connectionState: BoardConnectionState.connected,
      ));
    } else {
      emit(DartboardStatusState(
        status: event.status,
        connectionState: BoardConnectionState.connected,
        config: _cachedConfig,
      ));
    }
  }

  void _onBoardConnectionStateChanged(
    BoardConnectionStateChangedEvent event,
    Emitter<DartboardState> emit,
  ) {
    if (event.connectionState == BoardConnectionState.connected) {
      if (_cachedConfig != null) {
        emit(BoardConfigLoaded(
          config: _cachedConfig!,
          cameras: _cachedCameras,
          systemStatus: state.systemStatus,
          connectionState: event.connectionState,
        ));
      }
    } else if (event.connectionState == BoardConnectionState.connecting) {
      emit(BoardConfigLoading(
        systemStatus: state.systemStatus,
        connectionState: event.connectionState,
      ));
    } else if (event.connectionState == BoardConnectionState.disconnected ||
        event.connectionState == BoardConnectionState.error) {
      if (state is BoardSelectionRequired &&
          event.connectionState == BoardConnectionState.disconnected) {
        return;
      }
      emit(DartBoardError(
        "Disconnected from TrebleServer",
        true,
        systemStatus: state.systemStatus,
        connectionState: event.connectionState,
      ));
    }
  }

  @override
  Future<void> close() {
    _statusSub?.cancel();
    _connSub?.cancel();
    _selectionSub?.cancel();
    return super.close();
  }
}
