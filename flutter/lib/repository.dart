import 'package:treble/model/db.dart';
import 'package:drift/drift.dart';
import 'package:equatable/equatable.dart';
import '../generated/service.pb.dart';

class Repository {
  late MyDatabase databaseProvider;
  Repository({MyDatabase? databaseProvider}) {
    this.databaseProvider = databaseProvider ?? MyDatabase();
  }
  Future<bool> loadCurrentData() async {
    print("Init State load is called");
    return true;
  }

  Future<List<Player>> loadPlayers() async {
    var players = await databaseProvider.allPlayers;
    var processed = await Future.wait(
      players.map((player) async {
        var playerId = player.id.value;
        var statsQuery = await databaseProvider
            .customSelect(
              "SELECT AVG(average) as a, AVG(checkout_percentage) as c FROM d_match_statistics WHERE player_id = ? AND average > 0 AND leg_start = 501 AND in_type = 0 AND out_type = 1",
              variables: [Variable.withInt(playerId)],
            )
            .getSingleOrNull();

        var dartsQuery = await databaseProvider
            .customSelect(
              "SELECT COUNT(*) as darts_count FROM d_thrws JOIN d_turns ON d_thrws.turn_id = d_turns.id JOIN d_legs ON d_legs.id = d_turns.leg_id JOIN d_games ON d_legs.game_id = d_games.id WHERE d_games.player_id = ?",
              variables: [Variable.withInt(playerId)],
            )
            .getSingleOrNull();
        final dartsCount =
            (dartsQuery?.data["darts_count"] as num?)?.toInt() ?? 0;

        if (statsQuery != null && statsQuery.data["a"] != null) {
          final avg = (statsQuery.data["a"] as num)
              .toDouble()
              .toStringAsFixed(1);
          final checkout = (statsQuery.data["c"] as num)
              .toDouble()
              .toStringAsFixed(1);
          player.stats =
              "Average: $avg | Checkout: $checkout% | Darts: $dartsCount";
        } else if (dartsCount > 0) {
          player.stats = "Darts: $dartsCount";
        } else {
          player.stats = "No data yet";
        }
        return player;
      }),
    );
    return processed;
  }

  Future<List<ThrwStats>> loadHeatmap(int playerId, {int? gameType}) async {
    final buffer = StringBuffer(
      "SELECT multiplicityy, section, COUNT(*) as cnt "
      "FROM d_thrws "
      "JOIN d_turns ON d_thrws.turn_id = d_turns.id "
      "JOIN d_legs ON d_legs.id = d_turns.leg_id "
      "JOIN d_games ON d_legs.game_id = d_games.id ",
    );
    final variables = <Variable>[Variable.withInt(playerId)];
    if (gameType != null) {
      buffer.write("JOIN d_mtchs ON d_games.mtch_id = d_mtchs.id ");
    }
    buffer.write("WHERE d_games.player_id = ? ");
    if (gameType != null) {
      buffer.write("AND d_mtchs.game_type = ? ");
      variables.add(Variable.withInt(gameType));
    }
    buffer.write("GROUP BY multiplicityy, section");

    var sum = await databaseProvider.customSelect(
      buffer.toString(),
      variables: variables,
    );
    return sum.map((entry) {
      return ThrwStats(
        entry.data["cnt"],
        Thrw(
          id: Value<int>.absent(),
          multiplicity: Multiplicity.values[entry.data["multiplicityy"]],
          section: entry.data["section"],
        ),
      );
    }).get();
  }

  Future<int> addGame(Game g) async {
    var id = await databaseProvider.saveGame(g);
    for (var l in g.legs) {
      await addLeg(l.copy(gameId: Value(id)));
    }
    return id;
  }

  Future<int> addMtch(Mtch m) async {
    int id = await databaseProvider.saveMtch(m);
    print("match $id");
    for (var g in m.games) {
      await addGame(g.copy(mtchId: Value(id)));
    }
    return id;
  }

  Future<int> addLeg(Leg m) async {
    int id = await databaseProvider.saveLeg(m);
    print("legid: $id");
    for (var g in m.turns) {
      print("turn $g");
      await addTurn(g.copy(legId: Value(id)));
    }
    return id;
  }

  Future<int> addTurn(Turn t) async {
    int id = await databaseProvider.saveTurn(t);
    print("me $id");
    for (var g in t.thrws) {
      await addThrw(g.copyWith(turnId: Value<int?>(id)));
    }
    return id;
  }

  Future<int> addThrw(Thrw t) async {
    int id = await databaseProvider.saveThrw(t);
    print("meeeo $id");
    return id;
  }

  Future updatePlayer(Player player) async {
    return databaseProvider.updatePlayer(player);
  }

  Future<int> createPlayer(Player player) async {
    return databaseProvider.savePlayer(player);
  }

  Future<dynamic> deletePlayer(Player player) async {
    return databaseProvider.deletePlayer(player);
  }

  Future<List<Thrw>> loadThrownDarts(int playerId, {int? gameType}) async {
    final query = databaseProvider.select(databaseProvider.dThrws).join([
      innerJoin(
        databaseProvider.dTurns,
        databaseProvider.dTurns.id.equalsExp(databaseProvider.dThrws.turnId),
      ),
      innerJoin(
        databaseProvider.dLegs,
        databaseProvider.dLegs.id.equalsExp(databaseProvider.dTurns.legId),
      ),
      innerJoin(
        databaseProvider.dGames,
        databaseProvider.dGames.id.equalsExp(databaseProvider.dLegs.gameId),
      ),
      if (gameType != null)
        innerJoin(
          databaseProvider.dMtchs,
          databaseProvider.dMtchs.id.equalsExp(databaseProvider.dGames.mtchId),
        ),
    ]);

    Expression<bool> predicate =
        databaseProvider.dThrws.xCoord.isNotNull() &
        databaseProvider.dGames.playerId.equals(playerId);
    if (gameType != null) {
      predicate = predicate & databaseProvider.dMtchs.gameType.equals(gameType);
    }

    query
      ..where(predicate)
      ..limit(150);

    final rows = await query.get();
    return rows.map((row) {
      final s = row.readTable(databaseProvider.dThrws);
      return Thrw(
        id: Value<int>(s.id),
        multiplicity:
            Multiplicity.valueOf(s.multiplicityy) ?? Multiplicity.MISS,
        section: s.section,
        xCoord: Value<double>(s.xCoord ?? 0.0),
        yCoord: Value<double>(s.yCoord ?? 0.0),
      );
    }).toList();
  }

  Future<int> saveMatchStatistic(DMatchStatisticsCompanion stat) async {
    return databaseProvider.saveMatchStatistic(stat);
  }

  Future<List<DMatchStatistic>> getMatchStatistics(
    int playerId,
    int gameType,
    int limit,
  ) async {
    return databaseProvider.getMatchStatistics(playerId, gameType, limit);
  }

  Future<List<RecentMatchDisplayInfo>> getRecentMatches({
    int limit = 20,
  }) async {
    return databaseProvider.getRecentMatches(limit);
  }

  Future<List<DMatchStatistic>> getStatisticsForMatch(int matchId) async {
    return databaseProvider.getStatisticsForMatch(matchId);
  }

  Future<Map<int, List<Turn>>> getMatchTurnsGroupedByPlayer(int matchId) async {
    return databaseProvider.getMatchTurnsGroupedByPlayer(matchId);
  }
}

class ThrwStats extends Equatable {
  final int count;
  final Thrw thrw;
  const ThrwStats(this.count, this.thrw);

  @override
  // TODO: implement props
  List<Object> get props => [this.count, this.thrw];
  @override
  String toString() {
    // TODO: implement toString
    return '$count times $thrw';
  }
}
