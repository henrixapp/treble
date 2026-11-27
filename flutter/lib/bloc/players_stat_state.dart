part of 'players_stat_bloc.dart';

abstract class PlayersStat extends Equatable {
  const PlayersStat();

  @override
  List<Object> get props => [];
}

class PlayersInitial extends PlayersStat {}

class PlayersLoading extends PlayersStat {}

class PlayersStatisticsState extends PlayersStat {
  final Player player;
  final List<ThrwStats> thrwsStatistics;
  final List<Thrw> thrownDarts;
  final List<DMatchStatistic> matchStats;
  final int gameType;
  const PlayersStatisticsState(
    this.player,
    this.thrwsStatistics,
    this.thrownDarts,
    this.matchStats, {
    this.gameType = 0,
  });
  @override
  List<Object> get props => [
        player.id.value,
        gameType,
        ...thrwsStatistics,
        ...matchStats,
      ];
}
