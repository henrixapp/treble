import 'package:bloc/bloc.dart';
import 'package:treble/model/db.dart';
import 'package:treble/repository.dart';
import 'package:equatable/equatable.dart';

part 'players_stat_event.dart';
part 'players_stat_state.dart';

class PlayersStatBloc extends Bloc<PlayersStatEvent, PlayersStat> {
  Repository rep;
  PlayersStatBloc(this.rep) : super(PlayersInitial()) {
    on<PlayersStatisticsEvent>((event, emit) async {
      emit(PlayersLoading());
      print("eventPl");
      print(event);
      var thrwsStatistics = await rep.loadHeatmap(
        event.player.id.value,
        gameType: event.gameType,
      );
      var thrownDarts = await rep.loadThrownDarts(
        event.player.id.value,
        gameType: event.gameType,
      );
      var matchStats = await rep.getMatchStatistics(
        event.player.id.value,
        event.gameType,
        100,
      );
      print(thrwsStatistics);
      emit(
        PlayersStatisticsState(
          event.player,
          thrwsStatistics,
          thrownDarts,
          matchStats,
          gameType: event.gameType,
        ),
      );
    });
  }
}
