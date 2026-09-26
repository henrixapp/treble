import '../lib/engines/game_logic_engine.dart';
import '../lib/generated/service.pb.dart';
import '../lib/model/db.dart';
import 'package:drift/drift.dart';

void main() {
  var settings = ClassicalGameEngineSettings(
    legStart: 501,
    bgType: BeginnerType.next,
    startPlayer: BeginnerType.random,
    neededLegsToWin: 1,
    inType: InOutType.single,
    outType: InOutType.single,
  );
  var engine = ClassicalGameEngine(settings, [1], []);
  var m = Mtch(
    id: Value.absent(),
    turn: Value(1),
    gameMode: engine.gameMode(),
    gameType: engine.gameType(),
    games: [
      Game(
        id: Value.absent(),
        playerId: Value(1),
        mtchId: Value.absent(),
        legs: [
          Leg(id: Value.absent(), gameId: Value.absent(), turns: [])
        ]
      )
    ]
  );
  var board = engine.scoreBoardUpdate([], m, Turn(id: Value.absent(), thrws: []), -1);
  print(board);
  var thrw = Thrw(id: Value.absent(), turnId: Value.absent(), multiplicity: Multiplicity.SINGLE, section: 501);
  print("Throwing 501...");
  board = engine.scoreBoardUpdate(board, m, Turn(id: Value.absent(), thrws: [thrw]), 1);
  print(board);
  var state = engine.onGoing(m, board);
  print("State: $state");
}
