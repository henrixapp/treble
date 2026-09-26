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
  const PlayersStatisticsState(
    this.player,
    this.thrwsStatistics,
    this.thrownDarts,
    this.matchStats,
  );
  @override
  List<Object> get props => [this.player.id.value, ...this.thrwsStatistics, ...this.matchStats];
}
