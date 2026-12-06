import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:treble/bloc/classical_bloc.dart';
import 'package:treble/bloc/players_bloc.dart';
import 'package:treble/generated/service.pb.dart';
import 'package:treble/model/db.dart';
import 'package:treble/pages/player_managment.dart';
import 'package:treble/repository.dart';

class _FakePlayersBloc extends Fake implements PlayersBloc {
  final PlayersState _state;
  _FakePlayersBloc(this._state);

  @override
  PlayersState get state => _state;

  @override
  Stream<PlayersState> get stream => const Stream.empty();
}

class _FakeClassicalBloc extends Fake implements ClassicalBloc {
  @override
  ClassicalState get state => GameNotStarted(false);

  @override
  Stream<ClassicalState> get stream => const Stream.empty();
}

void main() {
  group('Player roster darts thrown', () {
    late MyDatabase db;
    late Repository repository;

    setUp(() {
      db = MyDatabase.withExecutor(NativeDatabase.memory());
      repository = Repository(databaseProvider: db);
    });

    tearDown(() async {
      await db.close();
    });

    test('loadPlayers includes darts thrown count in player stats', () async {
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
      await repository.createPlayer(
        Player(
          id: const Value.absent(),
          displayName: 'Taylor',
          avatarLink: '',
        ),
      );

      // Alex: 501 match stats + 4 thrown darts
      final matchId = await db.saveMtch(
        Mtch(
          id: const Value.absent(),
          turn: const Value(0),
          games: const [],
          gameMode: 0,
          gameType: 0,
        ),
      );
      final game1Id = await db.saveGame(
        Game(
          id: const Value.absent(),
          playerId: Value(p1Id),
          mtchId: Value(matchId),
          legs: const [],
        ),
      );
      final leg1Id = await db.saveLeg(
        Leg(id: const Value.absent(), gameId: Value(game1Id), turns: const []),
      );
      final turn1Id = await db.saveTurn(
        Turn(id: const Value.absent(), legId: Value(leg1Id), thrws: const []),
      );
      for (var i = 0; i < 4; i++) {
        await db.saveThrw(
          Thrw(
            id: const Value.absent(),
            multiplicity: Multiplicity.SINGLE,
            section: 20,
            turnId: Value(turn1Id),
          ),
        );
      }
      await repository.saveMatchStatistic(
        DMatchStatisticsCompanion.insert(
          playerId: p1Id,
          matchId: Value(matchId),
          gameType: 0,
          date: DateTime(2026, 1, 1),
          average: 75.5,
          firstNineAverage: 80.0,
          checkoutPercentage: 40.0,
          legStart: const Value(501),
          inType: const Value(0),
          outType: const Value(1),
        ),
      );

      // Sam: only non-501 throws (2 darts), no 501 match stats
      final game2Id = await db.saveGame(
        Game(
          id: const Value.absent(),
          playerId: Value(p2Id),
          mtchId: Value(matchId),
          legs: const [],
        ),
      );
      final leg2Id = await db.saveLeg(
        Leg(id: const Value.absent(), gameId: Value(game2Id), turns: const []),
      );
      final turn2Id = await db.saveTurn(
        Turn(id: const Value.absent(), legId: Value(leg2Id), thrws: const []),
      );
      for (var i = 0; i < 2; i++) {
        await db.saveThrw(
          Thrw(
            id: const Value.absent(),
            multiplicity: Multiplicity.TREBLE,
            section: 20,
            turnId: Value(turn2Id),
          ),
        );
      }

      final loaded = await repository.loadPlayers();
      final alex = loaded.firstWhere((p) => p.displayName.value == 'Alex');
      final sam = loaded.firstWhere((p) => p.displayName.value == 'Sam');
      final taylor = loaded.firstWhere((p) => p.displayName.value == 'Taylor');

      expect(alex.stats, 'Average: 75.5 | Checkout: 40.0% | Darts: 4');
      expect(sam.stats, 'Darts: 2');
      expect(taylor.stats, 'No data yet');
    });

    testWidgets('PlayerManagment displays darts thrown in roster', (
      tester,
    ) async {
      final players = [
        Player(
          id: const Value(1),
          displayName: 'Alex',
          avatarLink: '',
        )..stats = 'Average: 75.5 | Checkout: 40.0% | Darts: 120',
        Player(
          id: const Value(2),
          displayName: 'Sam',
          avatarLink: '',
        )..stats = 'Darts: 18',
      ];

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<PlayersBloc>.value(
              value: _FakePlayersBloc(PlayersLoaded(players)),
            ),
            BlocProvider<ClassicalBloc>.value(value: _FakeClassicalBloc()),
          ],
          child: MaterialApp(home: PlayerManagment()),
        ),
      );

      expect(
        find.text('Average: 75.5 | Checkout: 40.0% | Darts: 120'),
        findsOneWidget,
      );
      expect(find.text('Darts: 18'), findsOneWidget);
    });
  });
}
