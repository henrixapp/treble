part of 'db.dart';

// ignore: must_be_immutable
class Player extends DPlayersCompanion implements Equatable {
  Player({
    required Value<int> id,
    required String displayName,
    required String avatarLink,
  }) : super(
         avatarLink: Value(avatarLink),
         displayName: Value(displayName),
         id: id,
       );
  Player.fromDPlayer(DPlayer d)
    : super(
        avatarLink: Value(d.avatarLink),
        id: Value(d.id),
        displayName: Value(d.displayName),
      );
  @override
  List<Object> get props => [id, displayName, avatarLink];
  Player copyWith({
    Value<int>? id,
    Value<String>? avatarLink,
    Value<String>? displayName,
  }) => Player(
    id: id ?? this.id,
    avatarLink: avatarLink?.value ?? this.avatarLink.value,
    displayName: displayName?.value ?? this.displayName.value,
  );

  @override
  // TODO: implement stringify
  bool get stringify => true;

  String stats = "No data yet";
}

class Thrw extends DThrwsCompanion implements Equatable {
  Thrw({
    required Value<int> id,
    required Multiplicity multiplicity,
    required int section,
    Value<int?>? turnId,
    Value<double?>? xCoord,
    Value<double?>? yCoord,
  }) : super(
         id: id,
         multiplicityy: Value(multiplicity.value),
         section: Value(section),
         turnId: turnId ?? Value<int?>.absent(),
         xCoord: xCoord ?? Value<double?>.absent(),
         yCoord: yCoord ?? Value<double?>.absent(),
       );
  Multiplicity get multiplicity {
    if (multiplicityy.present) return Multiplicity.values[multiplicityy.value];
    return Multiplicity.MISS;
  }

  Thrw copyWith({
    Value<int>? id,
    Value<int>? multiplicityy,
    Value<int>? section,
    Value<int?>? turnId,
    Value<double?>? xCoord,
    Value<double?>? yCoord,
  }) => Thrw(
    id: id ?? this.id,
    multiplicity:
        Multiplicity.values[multiplicityy?.value ?? this.multiplicity.value],
    section: section?.value ?? this.section.value,
    turnId: turnId != null && turnId.present ? turnId : this.turnId,
    xCoord: xCoord != null && xCoord.present ? xCoord : this.xCoord,
    yCoord: yCoord != null && yCoord.present ? yCoord : this.yCoord,
  );
  bool get stringify => true;

  @override
  List<Object> get props => [id, multiplicity, section, xCoord, yCoord];

  int simpleScore() {
    return section.value * multiplicity.value;
  }
}

// ignore: must_be_immutable
class Turn extends DTurnsCompanion implements Equatable {
  Turn({
    required Value<int> id,
    Value<int?>? legId,
    Value<int?>? score,
    required this.thrws,
  }) : super(
         id: id,
         legId: legId ?? Value.absent(),
         score: score ?? Value.absent(),
       );

  List<Thrw> thrws;
  List<Object> get props => [id, legId ?? -1, ...thrws];
  Turn copy({
    Value<int>? id,
    List<Thrw>? thrws,
    Value<int?>? legId,
    Value<int?>? score,
  }) => Turn(
    id: id ?? this.id,
    legId: legId ?? this.legId,
    thrws: thrws ?? this.thrws,
    score: score ?? this.score,
  );
  bool get stringify => true;
  int simpleScore() {
    int sum = 0;
    for (var t in thrws) {
      sum += t.simpleScore();
    }
    return sum;
  }

  @override
  String toString() {
    // TODO: implement toString
    return super.toString() + "[${this.thrws.toString()}]";
  }
}

class Leg extends DLegsCompanion implements Equatable {
  Leg({
    required Value<int> id,
    required Value<int?>? gameId,
    required this.turns,
  }) : super(id: id, gameId: gameId ?? Value.absent()) {}
  final List<Turn> turns;
  Leg copy({Value<int>? id, List<Turn>? turns, Value<int?>? gameId}) => Leg(
    id: id ?? this.id,
    gameId: gameId ?? this.gameId,
    turns: turns ?? this.turns,
  );
  List<Object> get props => [id, gameId ?? -1, ...turns];
  bool get stringify => true;
  @override
  String toString() {
    // TODO: implement toString
    return super.toString() + "[${this.turns.toString()}]";
  }
}

class Game extends DGamesCompanion implements Equatable {
  Game({
    required Value<int> id,
    required Value<int?>? playerId,
    required Value<int?>? mtchId,
    required this.legs,
  }) : super(
         id: id,
         playerId: playerId ?? Value.absent(),
         mtchId: mtchId ?? Value.absent(),
       );

  final List<Leg> legs;
  Game copy({
    Value<int>? id,
    List<Leg>? legs,
    Value<int?>? mtchId,
    Value<int?>? playerId,
  }) => Game(
    id: id ?? this.id,
    mtchId: mtchId ?? this.mtchId,
    playerId: playerId ?? this.playerId,
    legs: legs ?? this.legs,
  );
  List<Object> get props => [id, mtchId ?? -1, ...legs];
  bool get stringify => true;
  @override
  String toString() {
    // TODO: implement toString
    return super.toString() + "[${this.legs.toString()}]";
  }
}

class Mtch extends DMtchsCompanion implements Equatable {
  Mtch({
    required Value<int> id,
    required Value<int> turn,
    required int gameMode,
    required int gameType,
    Value<DateTime>? date,
    Value<DateTime?>? endDate,
    Value<int?>? winnerId,
    Value<int?>? baseScore,
    Value<bool>? isRemote,
    Value<String?>? remoteMatchId,
    required this.games,
  }) : super(
         id: id,
         gameMode: Value(gameMode),
         gameType: Value(gameType),
         turn: turn,
         date: date ?? Value.absent(),
         endDate: endDate ?? Value.absent(),
         winnerId: winnerId ?? Value.absent(),
         baseScore: baseScore ?? Value.absent(),
         isRemote: isRemote ?? Value.absent(),
         remoteMatchId: remoteMatchId ?? Value.absent(),
       );
  Mtch addLeg() {
    List<Game> newGames = this.games.map((g) {
      return g.copy(
        legs: [
          ...g.legs,
          Leg(id: Value<int>.absent(), gameId: null, turns: []),
        ],
      );
    }).toList();
    return copy(games: newGames);
  }

  Mtch addPoints(List<Thrw> thrws, int playerId) {
    List<Game> games = this.games;
    for (var g in games) {
      if (g.playerId.value == playerId) {
        print("gade");
        g.legs.last.turns.add(
          Turn(
            legId: g.legs.last.id,
            id: Value<int>.absent(),
            thrws: thrws
                .where(
                  (element) =>
                      !(element.multiplicity == Multiplicity.DOUBLE &&
                          element.section.value == 0),
                )
                .toList(),
          ),
        );
      }
    }
    return (Mtch(
      id: Value<int>.absent(),
      gameType: gameType.value,
      gameMode: gameMode.value,
      turn: Value(turn.value ?? 0 + 1),
      date: date,
      endDate: endDate,
      winnerId: winnerId,
      baseScore: baseScore,
      isRemote: isRemote,
      remoteMatchId: remoteMatchId,
      games: games,
    ));
  }

  Mtch copy({
    Value<int>? id,
    List<Game>? games,
    int? gameMode,
    int? gameType,
    Value<DateTime>? date,
    Value<DateTime?>? endDate,
    Value<int?>? winnerId,
    Value<int?>? baseScore,
    Value<bool>? isRemote,
    Value<String?>? remoteMatchId,
  }) => Mtch(
    id: id ?? this.id,
    turn: this.turn,
    gameMode: (gameMode ?? this.gameMode.value),
    gameType: (gameType ?? this.gameType.value),
    date: date ?? this.date,
    endDate: endDate ?? this.endDate,
    winnerId: winnerId ?? this.winnerId,
    baseScore: baseScore ?? this.baseScore,
    isRemote: isRemote ?? this.isRemote,
    remoteMatchId: remoteMatchId ?? this.remoteMatchId,
    games: games ?? this.games,
  );
  final List<Game> games;

  @override
  List<Object> get props => [id, turn, ...games];
  @override
  String toString() {
    // TODO: implement toString
    return super.toString() + "[${this.games.toString()}]";
  }

  bool get stringify => true;
}
