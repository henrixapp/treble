import '../lib/engines/game_logic_engine.dart';
import '../lib/generated/service.pb.dart';
import '../lib/model/db.dart';
import 'package:drift/drift.dart';

void main() {
  var settings = ClassicalGameEngineSettings(
    legStart: 10,
    bgType: BeginnerType.next,
    startPlayer: BeginnerType.random,
    neededLegsToWin: 1,
    inType: InOutType.single,
    outType: InOutType.single,
  );
  var p1 = Player(id: const Value(1), displayName: "P1", avatarLink: "");
  var engine = ClassicalGameEngine(settings, [1], [p1]);
  var m = Mtch(
    id: const Value.absent(),
    turn: const Value(1),
    gameMode: engine.gameMode(),
    gameType: engine.gameType(),
    games: [
      Game(
        id: const Value.absent(),
        playerId: const Value(1),
        mtchId: const Value.absent(),
        legs: [
          Leg(id: const Value.absent(), gameId: const Value.absent(), turns: [])
        ]
      )
    ]
  );
  
  var board = engine.scoreBoardUpdate([], m, Turn(id: const Value.absent(), thrws: []), -1);
  print(board);
  
  var thrw = Thrw(id: const Value.absent(), turnId: const Value.absent(), multiplicity: Multiplicity.SINGLE, section: 10);
  board = engine.scoreBoardUpdate(board, m, Turn(id: const Value.absent(), thrws: [thrw]), 1);
  
  var state = engine.onGoing(m, board);
  print("State returned: $state");
}
