part of 'players_stat_bloc.dart';

abstract class PlayersStatEvent extends Equatable {
  const PlayersStatEvent();

  @override
  List<Object> get props => [];
}

class PlayersStatisticsEvent extends PlayersStatEvent {
  final Player player;
  PlayersStatisticsEvent(this.player);
}
