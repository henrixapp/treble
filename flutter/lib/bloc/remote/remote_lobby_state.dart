import 'package:equatable/equatable.dart';
import '../../generated/remote_game.pb.dart';

abstract class RemoteLobbyState extends Equatable {
  const RemoteLobbyState();
  @override
  List<Object?> get props => [];
}

class RemoteLobbyInitial extends RemoteLobbyState {
  const RemoteLobbyInitial();
}

class RemoteLobbyLoading extends RemoteLobbyState {
  const RemoteLobbyLoading();
}

class RemoteLobbyActive extends RemoteLobbyState {
  final LobbyState lobby;
  const RemoteLobbyActive(this.lobby);
  @override
  List<Object?> get props => [lobby];
}

class RemoteLobbyError extends RemoteLobbyState {
  final String message;
  const RemoteLobbyError(this.message);
  @override
  List<Object?> get props => [message];
}
