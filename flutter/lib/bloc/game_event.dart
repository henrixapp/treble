import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/model/db.dart';
import 'package:equatable/equatable.dart';
import '../generated/service.pb.dart';

abstract class GameEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class ScoreCommited extends GameEvent {
  final List<Thrw> thrws;

  ScoreCommited(this.thrws);
}

class ScoreSync extends GameEvent {
  final List<Thrw> thrws;

  ScoreSync(this.thrws);
}

class NewLegStarted extends GameEvent {}

class NewGameStarted extends GameEvent {
  final GameLogicEngine engine;

  NewGameStarted(this.engine);
}

class GameAborted extends GameEvent {}

class SyncAll extends GameEvent {}

class ConnectTo extends GameEvent {
  final int port;
  final String ip;
  ConnectTo(this.ip, this.port);
}

class ScoreAlternatives extends GameEvent {
  final List<Thrw> thrws;
  final SingleDartScore? sourceScore;

  ScoreAlternatives(this.thrws, {this.sourceScore});
}

class SelectedScoreAlternative extends GameEvent {
  final Thrw thrw;

  SelectedScoreAlternative(this.thrw);
}

class ConnectionStatusChanged extends GameEvent {
  final bool isConnected;
  ConnectionStatusChanged(this.isConnected);
  @override
  List<Object> get props => [isConnected];
}

class DartRetrievalDetected extends GameEvent {}
