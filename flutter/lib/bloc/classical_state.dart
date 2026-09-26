import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/model/db.dart';
import 'package:equatable/equatable.dart';

abstract class ClassicalState extends Equatable {
  final GameLogicEngine? engine;
  final bool connected;
  const ClassicalState(this.engine, this.connected);
  ClassicalState copy(bool connected);
  @override
  List<Object> get props => [connected];
}

class GameNotStarted extends ClassicalState {
  GameNotStarted(bool connected) : super(null, connected);

  @override
  ClassicalState copy(bool connected) {
    // TODO: implement copy
    return GameNotStarted(connected);
  }
//show start screen
}

class ClassicalInitial extends ClassicalState {
  ClassicalInitial(GameLogicEngine? engine, bool connected)
      : super(engine, connected);

  @override
  ClassicalState copy(bool connected) {
    return ClassicalInitial(this.engine, connected);
  }
//show start screen
}

class ClassicalEnded extends ClassicalState {
  final Mtch mtch;
  final List<Score> scoreBoard;
  ClassicalEnded(
      this.mtch, this.scoreBoard, GameLogicEngine? engine, bool connected)
      : super(engine, connected);
  @override
  List<Object> get props => [connected, mtch, ...scoreBoard];

  @override
  ClassicalState copy(bool connected) {
    return ClassicalEnded(this.mtch, this.scoreBoard, this.engine, connected);
  }
}

class ClassicalLeg extends ClassicalState {
  final Mtch mtch;
  final List<Score> boards;
  ClassicalLeg(this.mtch, this.boards, GameLogicEngine engine, bool connected)
      : super(engine, connected);
  @override
  List<Object> get props => [connected, mtch];
  @override
  ClassicalState copy(bool connected) {
    return ClassicalEnded(this.mtch, this.boards, this.engine, connected);
  }
}

class ClassicalInProgress extends ClassicalState {
  final List<Score> scoreBoard;
  final Mtch? mtch_;
  final List<Thrw>? syncScores;
  final List<Thrw>? alternatives;
  ClassicalInProgress(GameLogicEngine? engine, bool connected,
      this.alternatives, this.scoreBoard,
      {this.mtch_, this.syncScores})
      : super(engine, connected);
  @override
  List<Object> get props =>
      [connected, mtch_!, ...alternatives!, ...syncScores!, ...scoreBoard];
  @override
  ClassicalState copy(bool connected) {
    return ClassicalInProgress(
        this.engine, connected, alternatives, this.scoreBoard,
        mtch_: this.mtch_, syncScores: this.syncScores);
  }
}
