
import 'package:bloc/bloc.dart';
import 'package:treble/model/db.dart';
import 'package:treble/repository.dart';
import 'package:equatable/equatable.dart';
import 'package:path_provider/path_provider.dart';

import '../main.dart';

part 'players_event.dart';
part 'players_state.dart';

class PlayersBloc extends Bloc<PlayersEvent, PlayersState> {
  Repository rep;
  PlayersBloc(this.rep) : super(PlayersInitial()) {
    print("const");
    on<PlayersLoadEvent>((event, emit) async {
      //emit(PlayersLoading());
      print("triggered");
      final dbFolder = await getApplicationDocumentsDirectory();
      appDataPath = dbFolder.path;
      var l = await rep.loadPlayers();
      print(l);
      emit(PlayersLoaded(l));
    });
    on<PlayerUpdateEvent>((event, emit) async {
      await rep.updatePlayer(event.player);
      var l = await rep.loadPlayers();
      emit(PlayersLoaded(l));
    });
    on<PlayersAddEvent>((event, emit) async {
      print(event.player);
      await rep.createPlayer(event.player);
      print(event.player);
      var l = await rep.loadPlayers();
      emit(PlayersLoaded(l));
    });
    on<PlayerDeleteEvent>((event, emit) async {
      print(event.player);
      await rep.deletePlayer(event.player);
      print(event.player);
      var l = await rep.loadPlayers();
      emit(PlayersLoaded(l));
    });
  }
}
