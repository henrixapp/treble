import 'package:equatable/equatable.dart';
import '../../generated/remote_game.pb.dart';

abstract class RemoteLobbyEvent extends Equatable {
  const RemoteLobbyEvent();
  @override
  List<Object?> get props => [];
}

class CreateLobbyRequested extends RemoteLobbyEvent {
  final GameConfig config;
  const CreateLobbyRequested(this.config);
  @override
  List<Object?> get props => [config];
}

class JoinLobbyRequested extends RemoteLobbyEvent {
  final String matchCode;
  const JoinLobbyRequested(this.matchCode);
  @override
  List<Object?> get props => [matchCode];
}

class LobbyUpdated extends RemoteLobbyEvent {
  final LobbyState lobby;
  const LobbyUpdated(this.lobby);
  @override
  List<Object?> get props => [lobby];
}

class StartMatchRequested extends RemoteLobbyEvent {
  const StartMatchRequested();
}

class LeaveLobbyRequested extends RemoteLobbyEvent {
  const LeaveLobbyRequested();
}

class RematchRequested extends RemoteLobbyEvent {
  const RematchRequested();
}
