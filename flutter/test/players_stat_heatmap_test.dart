import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:treble/bloc/players_stat_bloc.dart';
import 'package:treble/engines/game_statistics.dart';
import 'package:treble/generated/service.pb.dart';
import 'package:treble/model/db.dart';
import 'package:treble/repository.dart';

void main() {
  group('Player statistics heatmap gameType filtering', () {
    late MyDatabase db;
    late Repository repository;

    setUp(() {
      db = MyDatabase.withExecutor(NativeDatabase.memory());
      repository = Repository(databaseProvider: db);
    });

    tearDown(() async {
      await db.close();
    });

    Future<void> insertThrow({
      required int playerId,
      required int gameType,
      required Multiplicity multiplicity,
      required int section,
      double? xCoord,
      double? yCoord,
    }) async {
      final matchId = await db.saveMtch(
        Mtch(
          id: const Value.absent(),
          turn: const Value(0),
          games: const [],
          gameMode: 0,
          gameType: gameType,
        ),
      );
      final gameId = await db.saveGame(
        Game(
          id: const Value.absent(),
          playerId: Value(playerId),
          mtchId: Value(matchId),
          legs: const [],
        ),
      );
      final legId = await db.saveLeg(
        Leg(id: const Value.absent(), gameId: Value(gameId), turns: const []),
      );
      final turnId = await db.saveTurn(
        Turn(id: const Value.absent(), legId: Value(legId), thrws: const []),
      );
      await db.saveThrw(
        Thrw(
          id: const Value.absent(),
          multiplicity: multiplicity,
          section: section,
          turnId: Value(turnId),
          xCoord: xCoord != null ? Value(xCoord) : const Value.absent(),
          yCoord: yCoord != null ? Value(yCoord) : const Value.absent(),
        ),
      );
    }

    test('loadHeatmap and loadThrownDarts filter by gameType', () async {
      final p1Id = await repository.createPlayer(
        Player(
          id: const Value.absent(),
          displayName: 'Alex',
          avatarLink: '',
        ),
      );
      final p2Id = await repository.createPlayer(
        Player(
          id: const Value.absent(),
          displayName: 'Sam',
          avatarLink: '',
        ),
      );

      // X01 throws for Alex (2x T20)
      await insertThrow(
        playerId: p1Id,
        gameType: GameStatRegistry.gameTypeX01,
        multiplicity: Multiplicity.TREBLE,
        section: 20,
        xCoord: 0.1,
        yCoord: 0.2,
      );
      await insertThrow(
        playerId: p1Id,
        gameType: GameStatRegistry.gameTypeX01,
        multiplicity: Multiplicity.TREBLE,
        section: 20,
        xCoord: 0.15,
        yCoord: 0.25,
      );

      // Cricket throw for Alex (1x D16)
      await insertThrow(
        playerId: p1Id,
        gameType: GameStatRegistry.gameTypeCricket,
        multiplicity: Multiplicity.DOUBLE,
        section: 16,
        xCoord: -0.3,
        yCoord: 0.4,
      );

      // X01 throw for Sam (should never appear in Alex's stats)
      await insertThrow(
        playerId: p2Id,
        gameType: GameStatRegistry.gameTypeX01,
        multiplicity: Multiplicity.SINGLE,
        section: 19,
        xCoord: 0.5,
        yCoord: -0.5,
      );

      final x01Heatmap = await repository.loadHeatmap(
        p1Id,
        gameType: GameStatRegistry.gameTypeX01,
      );
      expect(x01Heatmap, hasLength(1));
      expect(x01Heatmap.first.count, 2);
      expect(x01Heatmap.first.thrw.section.value, 20);
      expect(x01Heatmap.first.thrw.multiplicity.value, Multiplicity.TREBLE.value);

      final x01Darts = await repository.loadThrownDarts(
        p1Id,
        gameType: GameStatRegistry.gameTypeX01,
      );
      expect(x01Darts, hasLength(2));
      expect(x01Darts.every((d) => d.section.value == 20), isTrue);

      final cricketHeatmap = await repository.loadHeatmap(
        p1Id,
        gameType: GameStatRegistry.gameTypeCricket,
      );
      expect(cricketHeatmap, hasLength(1));
      expect(cricketHeatmap.first.count, 1);
      expect(cricketHeatmap.first.thrw.section.value, 16);
      expect(
        cricketHeatmap.first.thrw.multiplicity.value,
        Multiplicity.DOUBLE.value,
      );

      final cricketDarts = await repository.loadThrownDarts(
        p1Id,
        gameType: GameStatRegistry.gameTypeCricket,
      );
      expect(cricketDarts, hasLength(1));
      expect(cricketDarts.first.section.value, 16);
      expect(cricketDarts.first.xCoord.value, -0.3);

      final aimHeatmap = await repository.loadHeatmap(
        p1Id,
        gameType: GameStatRegistry.gameTypeAimAssessment,
      );
      expect(aimHeatmap, isEmpty);

      final aimDarts = await repository.loadThrownDarts(
        p1Id,
        gameType: GameStatRegistry.gameTypeAimAssessment,
      );
      expect(aimDarts, isEmpty);
    });

    test('PlayersStatBloc emits gameType-specific heatmap data', () async {
      final p1Id = await repository.createPlayer(
        Player(
          id: const Value.absent(),
          displayName: 'Alex',
          avatarLink: '',
        ),
      );
      final player = (await db.allPlayers).firstWhere((p) => p.id.value == p1Id);

      await insertThrow(
        playerId: p1Id,
        gameType: GameStatRegistry.gameTypeX01,
        multiplicity: Multiplicity.TREBLE,
        section: 20,
        xCoord: 0.1,
        yCoord: 0.2,
      );
      await insertThrow(
        playerId: p1Id,
        gameType: GameStatRegistry.gameTypeCricket,
        multiplicity: Multiplicity.SINGLE,
        section: 15,
        xCoord: -0.2,
        yCoord: 0.3,
      );

      final bloc = PlayersStatBloc(repository);
      addTearDown(bloc.close);

      bloc.add(
        PlayersStatisticsEvent(player, gameType: GameStatRegistry.gameTypeX01),
      );
      final x01State = await bloc.stream
          .where((s) => s is PlayersStatisticsState)
          .cast<PlayersStatisticsState>()
          .first;
      expect(x01State.gameType, GameStatRegistry.gameTypeX01);
      expect(x01State.thrwsStatistics, hasLength(1));
      expect(x01State.thrwsStatistics.first.thrw.section.value, 20);
      expect(x01State.thrownDarts, hasLength(1));
      expect(x01State.thrownDarts.first.section.value, 20);

      bloc.add(
        PlayersStatisticsEvent(
          player,
          gameType: GameStatRegistry.gameTypeCricket,
        ),
      );
      final cricketState = await bloc.stream
          .where((s) => s is PlayersStatisticsState)
          .cast<PlayersStatisticsState>()
          .first;
      expect(cricketState.gameType, GameStatRegistry.gameTypeCricket);
      expect(cricketState.thrwsStatistics, hasLength(1));
      expect(cricketState.thrwsStatistics.first.thrw.section.value, 15);
      expect(cricketState.thrownDarts, hasLength(1));
      expect(cricketState.thrownDarts.first.section.value, 15);
    });
  });
}
