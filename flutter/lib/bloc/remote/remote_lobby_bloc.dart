import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/remote_game_repository.dart';
import 'remote_lobby_event.dart';
import 'remote_lobby_state.dart';

class RemoteLobbyBloc extends Bloc<RemoteLobbyEvent, RemoteLobbyState> {
  final RemoteGameRepository repository;

  RemoteLobbyBloc({required this.repository}) : super(const RemoteLobbyInitial()) {
    on<CreateLobbyRequested>(_onCreateLobbyRequested);
    on<JoinLobbyRequested>(_onJoinLobbyRequested);
    on<LobbyUpdated>(_onLobbyUpdated);
    on<LeaveLobbyRequested>(_onLeaveLobbyRequested);
  }

  Future<void> _onCreateLobbyRequested(
    CreateLobbyRequested event,
    Emitter<RemoteLobbyState> emit,
  ) async {
    emit(const RemoteLobbyLoading());
    try {
      final lobby = await repository.createLobby(event.config);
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
      emit(RemoteLobbyActive(lobby));
    } catch (e) {
      emit(RemoteLobbyError(e.toString()));
    }
  }

  void _onLobbyUpdated(
    LobbyUpdated event,
    Emitter<RemoteLobbyState> emit,
  ) {
    emit(RemoteLobbyActive(event.lobby));
  }

  void _onLeaveLobbyRequested(
    LeaveLobbyRequested event,
    Emitter<RemoteLobbyState> emit,
  ) {
    emit(const RemoteLobbyInitial());
  }
}
