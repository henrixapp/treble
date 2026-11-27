part of 'players_stat_bloc.dart';

abstract class PlayersStatEvent extends Equatable {
  const PlayersStatEvent();

  @override
  List<Object> get props => [];
}

class PlayersStatisticsEvent extends PlayersStatEvent {
  final Player player;
  final int gameType;
  const PlayersStatisticsEvent(this.player, {this.gameType = 0});

  @override
  List<Object> get props => [player.id.value, gameType];
}
