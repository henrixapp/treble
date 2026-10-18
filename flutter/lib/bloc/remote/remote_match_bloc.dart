import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/remote_game_repository.dart';
import '../../generated/remote_game.pb.dart';
import 'remote_match_event.dart';
import 'remote_match_state.dart';

class RemoteMatchBloc extends Bloc<RemoteMatchEvent, RemoteMatchState> {
  final RemoteGameRepository repository;
  StreamController<ClientMatchEvent>? _clientEventController;
  StreamSubscription<ServerMatchEvent>? _serverEventSub;
  String? _currentMatchId;
  String? _myPlayerId;
  bool _isReconnecting = false;
  Timer? _reconnectTimer;

  RemoteMatchBloc({required this.repository}) : super(const RemoteMatchInitial()) {
    on<StartRemoteMatch>(_onStartRemoteMatch);
    on<StageThrowEvent>(_onStageThrow);
    on<ClearSlotEvent>(_onClearSlot);
    on<CommitTurnEvent>(_onCommitTurn);
    on<SendWebRtcSignalEvent>(_onSendWebRtcSignal);
    on<SendHitZoomEvent>(_onSendHitZoom);
    on<ServerEventReceived>(_onServerEventReceived);
    on<DisconnectMatchEvent>(_onDisconnectMatch);
  }

  Future<void> _onStartRemoteMatch(
    StartRemoteMatch event,
    Emitter<RemoteMatchState> emit,
  ) async {
    emit(const RemoteMatchConnecting());
    _currentMatchId = event.matchId;
    _myPlayerId = event.myPlayerId;

    await _initStream();
  }

  Future<void> _initStream() async {
    await _cleanupStream();
    // Use a single-subscription StreamController so the initial join event is
    // buffered until grpc-dart asynchronously establishes the HTTP/2 connection
    // and subscribes to the request stream.
    _clientEventController = StreamController<ClientMatchEvent>();

    try {
      final serverStream = repository.streamMatch(_clientEventController!.stream);
      _serverEventSub = serverStream.listen(
        (serverEvent) {
          _isReconnecting = false;
          add(ServerEventReceived(serverEvent));
        },
        onError: (e) => _handleStreamDisconnect(e),
        onDone: () => _handleStreamDisconnect(),
      );

      // Send join event
      _clientEventController!.add(ClientMatchEvent(
        matchId: _currentMatchId ?? '',
        joinToken: repository.currentToken ?? '',
      ));
    } catch (e) {
      _handleStreamDisconnect(e);
    }
  }

  void _handleStreamDisconnect([Object? error]) {
    if (state is RemoteMatchInProgress && !_isReconnecting) {
      _isReconnecting = true;
      add(ServerEventReceived(ServerMatchEvent()..errorMessage = "Connection lost. Reconnecting..."));

      _reconnectTimer?.cancel();
      _reconnectTimer = Timer(const Duration(seconds: 2), () {
        if (_isReconnecting && _currentMatchId != null) {
          _initStream();
        }
      });
    } else if (state is RemoteMatchConnecting) {
      final msg = error != null
          ? 'Unable to connect to match server: $error'
          : 'Match stream closed before receiving initial game state.';
      add(ServerEventReceived(ServerMatchEvent()..errorMessage = msg));
    }
  }

  void _onStageThrow(
    StageThrowEvent event,
    Emitter<RemoteMatchState> emit,
  ) {
    if (state is! RemoteMatchInProgress) return;
    final curr = state as RemoteMatchInProgress;
    if (!curr.isMyTurn) return;

    final dartThrow = DartThrow(
      slotIndex: event.slotIndex,
      sector: event.sector,
      multiplier: event.multiplier,
      coordX: event.coordX,
      coordY: event.coordY,
    );

    _clientEventController?.add(ClientMatchEvent(
      matchId: _currentMatchId ?? '',
      stageThrow: dartThrow,
    ));

    final updatedStaged = List<DartThrow>.from(curr.myStagedThrows);
    final existingIdx = updatedStaged.indexWhere((t) => t.slotIndex == event.slotIndex);
    if (existingIdx >= 0) {
      updatedStaged[existingIdx] = dartThrow;
    } else {
      updatedStaged.add(dartThrow);
    }

    emit(curr.copyWith(myStagedThrows: updatedStaged));
  }

  void _onClearSlot(
    ClearSlotEvent event,
    Emitter<RemoteMatchState> emit,
  ) {
    if (state is! RemoteMatchInProgress) return;
    final curr = state as RemoteMatchInProgress;

    _clientEventController?.add(ClientMatchEvent(
      matchId: _currentMatchId ?? '',
      clearSlot: event.slotIndex,
    ));

    final updatedStaged = curr.myStagedThrows
        .where((t) => t.slotIndex != event.slotIndex)
        .toList();
    final updatedZooms = Map<int, HitZoomData>.from(curr.turnHitZooms)
      ..remove(event.slotIndex);
    emit(curr.copyWith(
      myStagedThrows: updatedStaged,
      turnHitZooms: updatedZooms,
    ));
  }

  void _onCommitTurn(
    CommitTurnEvent event,
    Emitter<RemoteMatchState> emit,
  ) {
    if (state is! RemoteMatchInProgress) return;
    final curr = state as RemoteMatchInProgress;
    if (!curr.isMyTurn) return;

    _clientEventController?.add(ClientMatchEvent(
      matchId: _currentMatchId ?? '',
      commitTurn: true,
    ));
  }

  void _onSendWebRtcSignal(
    SendWebRtcSignalEvent event,
    Emitter<RemoteMatchState> emit,
  ) {
    _clientEventController?.add(ClientMatchEvent(
      matchId: _currentMatchId ?? '',
      webrtcSignal: event.signal,
    ));
  }

  void _onSendHitZoom(
    SendHitZoomEvent event,
    Emitter<RemoteMatchState> emit,
  ) {
    _clientEventController?.add(ClientMatchEvent(
      matchId: _currentMatchId ?? '',
      hitZoom: event.hitZoom,
    ));

    if (state is RemoteMatchInProgress) {
      final curr = state as RemoteMatchInProgress;
      final updatedZooms = Map<int, HitZoomData>.from(curr.turnHitZooms)
        ..[event.hitZoom.slotIndex] = event.hitZoom;
      emit(curr.copyWith(
        latestHitZoom: event.hitZoom,
        turnHitZooms: updatedZooms,
      ));
    }
  }

  void _onServerEventReceived(
    ServerEventReceived event,
    Emitter<RemoteMatchState> emit,
  ) {
    final se = event.event;

    if (se.hasSnapshot()) {
      final snap = se.snapshot;
      if (snap.isFinished) {
        emit(RemoteMatchFinished(
          finalSnapshot: snap,
          winnerPlayerId: snap.winnerPlayerId,
          didIWin: snap.winnerPlayerId == _myPlayerId,
        ));
      } else if (state is RemoteMatchInProgress) {
        final curr = state as RemoteMatchInProgress;
        emit(curr.copyWith(
          snapshot: snap,
          isReconnecting: false,
        ));
      } else {
        emit(RemoteMatchInProgress(
          snapshot: snap,
          myPlayerId: _myPlayerId ?? '',
          myStagedThrows: const [],
          opponentStagedThrows: const [],
          isReconnecting: false,
        ));
      }
      return;
    }

    if (se.hasErrorMessage()) {
      if (state is RemoteMatchInProgress) {
        final curr = state as RemoteMatchInProgress;
        if (_isReconnecting) {
          emit(curr.copyWith(isReconnecting: true));
        }
      } else {
        emit(RemoteMatchError(se.errorMessage));
      }
      return;
    }

    if (state is! RemoteMatchInProgress) return;
    final curr = state as RemoteMatchInProgress;

    if (se.hasThrowStaged()) {
      final t = se.throwStaged;
      final updatedOpponentThrows = List<DartThrow>.from(curr.opponentStagedThrows);
      final idx = updatedOpponentThrows.indexWhere((dt) => dt.slotIndex == t.slotIndex);
      if (idx >= 0) {
        updatedOpponentThrows[idx] = t;
      } else {
        updatedOpponentThrows.add(t);
      }
      emit(curr.copyWith(opponentStagedThrows: updatedOpponentThrows));
    } else if (se.hasSlotCleared()) {
      final clearedSlot = se.slotCleared;
      final updatedOpponentThrows = curr.opponentStagedThrows
          .where((dt) => dt.slotIndex != clearedSlot)
          .toList();
      final updatedZooms = Map<int, HitZoomData>.from(curr.turnHitZooms)
        ..remove(clearedSlot);
      emit(curr.copyWith(
        opponentStagedThrows: updatedOpponentThrows,
        turnHitZooms: updatedZooms,
      ));
    } else if (se.hasTurnCommitted()) {
      final snap = se.turnCommitted;
      if (snap.isFinished) {
        emit(RemoteMatchFinished(
          finalSnapshot: snap,
          winnerPlayerId: snap.winnerPlayerId,
          didIWin: snap.winnerPlayerId == _myPlayerId,
        ));
      } else {
        emit(curr.copyWith(
          snapshot: snap,
          myStagedThrows: const [],
          opponentStagedThrows: const [],
          turnHitZooms: const {},
        ));
      }
    } else if (se.hasLegWon()) {
      emit(curr.copyWith(lastLegWonPlayerId: se.legWon));
    } else if (se.hasMatchWon()) {
      emit(RemoteMatchFinished(
        finalSnapshot: curr.snapshot,
        winnerPlayerId: se.matchWon,
        didIWin: se.matchWon == _myPlayerId,
      ));
    } else if (se.hasBustOccurred()) {
      emit(curr.copyWith(lastBustPlayerId: se.bustOccurred));
    } else if (se.hasWebrtcSignal()) {
      emit(curr.copyWith(latestWebRtcSignal: se.webrtcSignal));
    } else if (se.hasHitZoom()) {
      final updatedZooms = Map<int, HitZoomData>.from(curr.turnHitZooms)
        ..[se.hitZoom.slotIndex] = se.hitZoom;
      emit(curr.copyWith(
        latestHitZoom: se.hitZoom,
        turnHitZooms: updatedZooms,
      ));
    } else if (se.hasPlayerDisconnected()) {
      emit(curr.copyWith(disconnectedPlayerId: se.playerDisconnected));
    } else if (se.hasPlayerReconnected()) {
      emit(curr.copyWith(clearDisconnected: true));
    }
  }

  void _onDisconnectMatch(
    DisconnectMatchEvent event,
    Emitter<RemoteMatchState> emit,
  ) {
    _cleanupStream();
    emit(const RemoteMatchInitial());
  }

  Future<void> _cleanupStream() async {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    await _serverEventSub?.cancel();
    _serverEventSub = null;
    final controller = _clientEventController;
    _clientEventController = null;
    if (controller != null) {
      if (!controller.hasListener) {
        try {
          await controller.stream.listen((_) {}).cancel();
        } catch (_) {}
      }
      await controller.close();
    }
  }

  @override
  Future<void> close() async {
    await _cleanupStream();
    return super.close();
  }
}
