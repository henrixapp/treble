part of 'players_bloc.dart';

abstract class PlayersState extends Equatable {
  const PlayersState();

  @override
  List<Object> get props => [];
}

class PlayersInitial extends PlayersState {
  @override
  List<Object> get props => ["a"];
}

class PlayersLoading extends PlayersState {
  @override
  List<Object> get props => ["b"];
}

class PlayersLoaded extends PlayersState {
  final List<Player> players;
  const PlayersLoaded(this.players);
  @override
  List<Object> get props => [...this.players];
}
