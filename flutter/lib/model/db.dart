import 'package:drift/drift.dart';

// These imports are only needed to open the database
import 'dart:io';
import '../generated/service.pb.dart';
import 'package:drift/native.dart';
import 'package:equatable/equatable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
part 'game.dart';
part 'leg.dart';
part 'match.dart';
part 'player.dart';
part 'thrw.dart';
part 'turn.dart';
part 'match_statistic.dart';
part 'db.g.dart';
part 'hightypes.dart';

// this annotation tells drift to prepare a database class that uses both of the
// tables we just defined. We'll see how to use that database class in a moment.
@DriftDatabase(
  tables: [DLegs, DGames, DMtchs, DPlayers, DThrws, DTurns, DMatchStatistics],
)
class MyDatabase extends _$MyDatabase {
  // we tell the database where to store the data with this constructor
  MyDatabase() : super(_openConnection());
  MyDatabase.withExecutor(super.e);
  Future<List<Player>> get allPlayers async =>
      (await select(dPlayers).get()).map((e) => Player.fromDPlayer(e)).toList();
  Future<int> saveGame(Game g) {
    return into(dGames).insert(g);
  }

  Future<int> savePlayer(Player g) {
    return into(dPlayers).insert(g);
  }

  Future<void> updatePlayer(Player g) {
    return update(dPlayers).replace(g);
  }

  Future deletePlayer(Player g) {
    return delete(dPlayers).delete(g);
  }

  Future<int> saveMtch(Mtch g) {
    return into(dMtchs).insert(g);
  }

  Future<int> saveLeg(Leg g) {
    return into(dLegs).insert(g);
  }

  Future<int> saveTurn(Turn g) {
    return into(dTurns).insert(g);
  }

  Future<int> saveThrw(Thrw g) {
    return into(dThrws).insert(g);
  }

  Future<int> saveMatchStatistic(DMatchStatisticsCompanion stat) {
    return into(dMatchStatistics).insert(stat);
  }

  Future<List<DMatchStatistic>> getMatchStatistics(
    int playerId,
    int gameType,
    int limit,
  ) {
    return (select(dMatchStatistics)
          ..where(
            (t) => t.playerId.equals(playerId) & t.gameType.equals(gameType),
          )
          ..orderBy([
            (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
          ])
          ..limit(limit))
        .get();
  }

  Future<List<RecentMatchDisplayInfo>> getRecentMatches(int limit) async {
    final matches =
        await (select(dMtchs)
              ..orderBy([
                (t) =>
                    OrderingTerm(expression: t.date, mode: OrderingMode.desc),
              ])
              ..limit(limit))
            .get();

    List<RecentMatchDisplayInfo> result = [];
    for (var m in matches) {
      Player? winner;
      if (m.winnerId != null) {
        winner =
            await (select(dPlayers)..where((t) => t.id.equals(m.winnerId!)))
                .getSingleOrNull()
                .then((val) => val != null ? Player.fromDPlayer(val) : null);
      }

      final gamesForMatch = await (select(
        dGames,
      )..where((t) => t.mtchId.equals(m.id))).get();
      List<Player> playersForMatch = [];
      for (var g in gamesForMatch) {
        if (g.playerId != null) {
          var plyr =
              await (select(dPlayers)..where((t) => t.id.equals(g.playerId!)))
                  .getSingleOrNull()
                  .then((val) => val != null ? Player.fromDPlayer(val) : null);
          if (plyr != null) playersForMatch.add(plyr);
        }
      }

      result.add(
        RecentMatchDisplayInfo(
          m.id,
          m.date,
          m.endDate,
          m.gameMode,
          m.gameType,
          winner,
          playersForMatch,
          m.baseScore ?? 501,
          isRemote: m.isRemote,
          remoteMatchId: m.remoteMatchId,
        ),
      );
    }
    return result;
  }

  Future<List<DMatchStatistic>> getStatisticsForMatch(int matchId) {
    return (select(
      dMatchStatistics,
    )..where((t) => t.matchId.equals(matchId))).get();
  }

  Future<Map<int, List<Turn>>> getMatchTurnsGroupedByPlayer(int matchId) async {
    final games = await (select(
      dGames,
    )..where((t) => t.mtchId.equals(matchId))).get();
    Map<int, List<Turn>> playerTurns = {};

    for (var g in games) {
      if (g.playerId == null) continue;

      final legs = await (select(
        dLegs,
      )..where((t) => t.gameId.equals(g.id))).get();
      List<Turn> allTurnsForPlayer = [];

      for (var l in legs) {
        final turnsList = await (select(
          dTurns,
        )..where((t) => t.legId.equals(l.id))).get();
        for (var dt in turnsList) {
          final thrwsList = await (select(
            dThrws,
          )..where((t) => t.turnId.equals(dt.id))).get();
          final ths = thrwsList
              .map(
                (t) => Thrw(
                  id: Value(t.id),
                  multiplicity: Multiplicity.values[t.multiplicityy],
                  section: t.section,
                  turnId: Value(t.turnId),
                  xCoord: Value(t.xCoord),
                  yCoord: Value(t.yCoord),
                ),
              )
              .toList();
          allTurnsForPlayer.add(
            Turn(
              id: Value(dt.id),
              legId: Value(l.id),
              score: Value(dt.score),
              thrws: ths,
            ),
          );
        }
      }
      playerTurns[g.playerId!] = allTurnsForPlayer;
    }
    return playerTurns;
  }

  // you should bump this number whenever you change or add a table definition.
  // Migrations are covered later in the documentation.

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        final directory = await getApplicationDocumentsDirectory();
        print('$directory');
        if (from < 3 && to >= 3) {
          // Add the DMatchStatistics table introduced in v3
          await m.createTable(dMatchStatistics);
        }
        if (from < 4 && to >= 4) {
          // Add detailed mode settings for X01 stats
          print("$to, $from!");
          await m.addColumn(dMatchStatistics, dMatchStatistics.legStart);
          await m.addColumn(dMatchStatistics, dMatchStatistics.inType);
          await m.addColumn(dMatchStatistics, dMatchStatistics.outType);
        }
        if (from < 5 && to >= 5) {
          await m.alterTable(TableMigration(dMtchs));
          await m.addColumn(dMatchStatistics, dMatchStatistics.matchId);
        }
        if (from < 7 && to >= 7) {
          await m.addColumn(dMtchs, dMtchs.isRemote);
          await m.addColumn(dMtchs, dMtchs.remoteMatchId);
        }
        if (from < 8 && to >= 8) {
          await m.addColumn(dMatchStatistics, dMatchStatistics.extraStats);
          await m.addColumn(dMatchStatistics, dMatchStatistics.modeConfig);
        }
      },
    );
  }
}

LazyDatabase _openConnection() {
  // the LazyDatabase util lets us find the right location for the file async.
  return LazyDatabase(() async {
    // put the database file, called db.sqlite here, into the documents folder
    // for your app.
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));
    return NativeDatabase(file);
  });
}

class RecentMatchDisplayInfo {
  final int matchId;
  final DateTime date;
  final DateTime? endDate;
  final int gameMode;
  final int gameType;
  final Player? winner;
  final List<Player> players;
  final int baseScore;
  final bool isRemote;
  final String? remoteMatchId;

  RecentMatchDisplayInfo(
    this.matchId,
    this.date,
    this.endDate,
    this.gameMode,
    this.gameType,
    this.winner,
    this.players,
    this.baseScore, {
    this.isRemote = false,
    this.remoteMatchId,
  });
}
