import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/remote_game_repository.dart';
import '../../generated/remote_game.pb.dart';
import 'remote_lobby_event.dart';
import 'remote_lobby_state.dart';

class RemoteLobbyBloc extends Bloc<RemoteLobbyEvent, RemoteLobbyState> {
  final RemoteGameRepository repository;
  StreamSubscription<LobbyState>? _watchSub;

  RemoteLobbyBloc({required this.repository}) : super(const RemoteLobbyInitial()) {
    on<CreateLobbyRequested>(_onCreateLobbyRequested);
    on<JoinLobbyRequested>(_onJoinLobbyRequested);
    on<LobbyUpdated>(_onLobbyUpdated);
    on<StartMatchRequested>(_onStartMatchRequested);
    on<LeaveLobbyRequested>(_onLeaveLobbyRequested);
    on<RematchRequested>(_onRematchRequested);
  }

  void _subscribeToWatch(String matchCode) {
    _watchSub?.cancel();
    _watchSub = repository.watchLobby(matchCode).listen(
      (lobby) => add(LobbyUpdated(lobby)),
      onError: (e) {
        // Ignored or handled gracefully
      },
      onDone: () {},
    );
  }

  Future<void> _cancelWatch() async {
    await _watchSub?.cancel();
    _watchSub = null;
  }

  Future<void> _onCreateLobbyRequested(
    CreateLobbyRequested event,
    Emitter<RemoteLobbyState> emit,
  ) async {
    emit(const RemoteLobbyLoading());
    try {
      final lobby = await repository.createLobby(event.config);
      _subscribeToWatch(lobby.matchCode);
      emit(RemoteLobbyActive(lobby));
    } catch (e) {
      emit(RemoteLobbyError(e.toString()));
    }
  }

  Future<void> _onJoinLobbyRequested(
    JoinLobbyRequested event,
    Emitter<RemoteLobbyState> emit,
  ) async {
    emit(const RemoteLobbyLoading());
    try {
      final lobby = await repository.joinLobby(event.matchCode);
      _subscribeToWatch(lobby.matchCode);
      emit(RemoteLobbyActive(lobby));
    } catch (e) {
      emit(RemoteLobbyError(e.toString()));
    }
  }

  Future<void> _onStartMatchRequested(
    StartMatchRequested event,
    Emitter<RemoteLobbyState> emit,
  ) async {
    if (state is! RemoteLobbyActive) return;
    final active = state as RemoteLobbyActive;
    try {
      final lobby = await repository.startLobbyMatch(active.lobby.matchCode);
      emit(RemoteLobbyActive(lobby));
    } catch (e) {
      emit(RemoteLobbyError(e.toString()));
    }
  }

  Future<void> _onLeaveLobbyRequested(
    LeaveLobbyRequested event,
    Emitter<RemoteLobbyState> emit,
  ) async {
    if (state is RemoteLobbyActive) {
      final active = state as RemoteLobbyActive;
      try {
        await repository.leaveLobby(active.lobby.matchCode);
      } catch (_) {}
    }
    await _cancelWatch();
    emit(const RemoteLobbyInitial());
  }

  Future<void> _onRematchRequested(
    RematchRequested event,
    Emitter<RemoteLobbyState> emit,
  ) async {
    if (state is! RemoteLobbyActive) return;
    final active = state as RemoteLobbyActive;
    try {
      final lobby = await repository.rematchLobby(active.lobby.matchCode);
      emit(RemoteLobbyActive(lobby));
    } catch (e) {
      emit(RemoteLobbyError(e.toString()));
    }
  }

  void _onLobbyUpdated(
    LobbyUpdated event,
    Emitter<RemoteLobbyState> emit,
  ) {
    if (event.lobby.isClosed) {
      _cancelWatch();
      emit(const RemoteLobbyError("Room was closed by the host."));
    } else {
      emit(RemoteLobbyActive(event.lobby));
    }
  }

  @override
  Future<void> close() async {
    await _cancelWatch();
    return super.close();
  }
}
