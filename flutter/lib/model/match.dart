part of 'db.dart';

//This is the top level play, sozusagen ein spiel
// game speichert infos jeweils zu einem Spieler.
//TODO(henrik) insert structure for game mode

class DMtchs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get mtchId => integer().nullable()();
  IntColumn get playerId => integer().nullable()();
  IntColumn get gameType => integer()();
  IntColumn get gameMode => integer()();
  IntColumn get turn => integer()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get endDate => dateTime().nullable()();
  IntColumn get winnerId => integer().nullable()();
  IntColumn get baseScore => integer().nullable()();
  BoolColumn get isRemote => boolean().withDefault(const Constant(false))();
  TextColumn get remoteMatchId => text().nullable()();
  /*
  @override
  List<Object> get props => [id, turn, ...games];

  @override
  String toString() => 'Mtch { id: $id  games: $games}';

  Mtch addLeg() {
    List<Game> games = this.games;
    for (var g in games) {
      g.legs.add(Leg(turns: [], id: -1, gameId: g.id));
    }
    return Mtch(id: -1, games: games, gameType: gameType, turn: 0);
  }

  Mtch addPoints(List<Thrw> thrws, int playerId) {
    List<Game> games = this.games;
    for (var g in games) {
      if (g.playerId == playerId) {
        g.legs.last.turns.add(Turn(
            legId: g.legs.last.id,
            thrws: thrws
                .where((element) =>
                    !(element.multiplicity == Multiplicity.DOUBLE &&
                        element.section == 0))
                .toList(),
            id: -1));
      }
    }
    return Mtch(id: -1, games: games, gameType: gameType, turn: turn + 1);
    
  }*/
}
