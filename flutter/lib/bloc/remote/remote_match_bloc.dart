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
    _clientEventController = StreamController<ClientMatchEvent>.broadcast();

    try {
      final serverStream = repository.streamMatch(_clientEventController!.stream);
      _serverEventSub = serverStream.listen(
        (serverEvent) {
          _isReconnecting = false;
          add(ServerEventReceived(serverEvent));
        },
        onError: (e) => _handleStreamDisconnect(),
        onDone: () => _handleStreamDisconnect(),
      );

      // Send join event
      _clientEventController!.add(ClientMatchEvent(
        matchId: _currentMatchId ?? '',
        joinToken: repository.currentToken ?? '',
      ));
    } catch (e) {
      if (!_isReconnecting) {
        add(DisconnectMatchEvent());
      }
    }
  }

  void _handleStreamDisconnect() {
    if (state is RemoteMatchInProgress && !_isReconnecting) {
      _isReconnecting = true;
      add(ServerEventReceived(ServerMatchEvent()..errorMessage = "Connection lost. Reconnecting..."));

      _reconnectTimer?.cancel();
      _reconnectTimer = Timer(const Duration(seconds: 2), () {
        if (_isReconnecting && _currentMatchId != null) {
          _initStream();
        }
      });
    } else if (state is! RemoteMatchInProgress) {
      add(const DisconnectMatchEvent());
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
    emit(curr.copyWith(myStagedThrows: updatedStaged));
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
      emit(curr.copyWith(opponentStagedThrows: updatedOpponentThrows));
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
      emit(curr.copyWith(latestHitZoom: se.hitZoom));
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
    await _clientEventController?.close();
    _clientEventController = null;
  }

  @override
  Future<void> close() async {
    await _cleanupStream();
    return super.close();
  }
}
