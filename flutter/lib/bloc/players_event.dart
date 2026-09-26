part of 'players_bloc.dart';

abstract class PlayersEvent extends Equatable {
  const PlayersEvent();

  @override
  List<Object> get props => [];
}

class PlayersLoadEvent extends PlayersEvent {
  PlayersLoadEvent();
}

class PlayersAddEvent extends PlayersEvent {
  final Player player;
  PlayersAddEvent(this.player);
}

class PlayerDeleteEvent extends PlayersEvent {
  final Player player;
  PlayerDeleteEvent(this.player);
}

class PlayerUpdateEvent extends PlayersEvent {
  final Player player;
  PlayerUpdateEvent(this.player);
}
