import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:treble/data/repositories/remote_game_repository.dart';
import 'package:treble/bloc/remote/remote_match_bloc.dart';
import 'package:treble/bloc/remote/remote_match_event.dart';
import 'package:treble/bloc/remote/remote_match_state.dart';
import 'package:treble/generated/remote_game.pb.dart';
import 'package:treble/model/db.dart';
import 'package:treble/repository.dart';

class MockRemoteGameRepository extends Mock implements RemoteGameRepository {}
class MockRepository extends Mock implements Repository {}

class FakePlayer extends Fake implements Player {}
class FakeMtch extends Fake implements Mtch {}
class FakeDartThrow extends Fake implements DartThrow {}
class FakeTurnCommit extends Fake implements TurnCommit {}
class FakeHostRecoverySnapshot extends Fake implements HostRecoverySnapshot {}
class FakeFinishMatchRequest extends Fake implements FinishMatchRequest {}

void main() {
  setUpAll(() {
    registerFallbackValue(const Stream<ClientMatchEvent>.empty());
    registerFallbackValue(StreamController<ClientMatchEvent>());
    registerFallbackValue(FakePlayer());
    registerFallbackValue(FakeMtch());
    registerFallbackValue(FakeDartThrow());
    registerFallbackValue(FakeTurnCommit());
    registerFallbackValue(FakeHostRecoverySnapshot());
    registerFallbackValue(FakeFinishMatchRequest());
  });

  late MockRemoteGameRepository mockRepository;
  late MockRepository mockLocalRepository;
  late StreamController<ServerMatchEvent> serverStreamController;

  setUp(() {
    mockRepository = MockRemoteGameRepository();
    mockLocalRepository = MockRepository();
    serverStreamController = StreamController<ServerMatchEvent>.broadcast();

    when(() => mockRepository.currentToken).thenReturn('test_token');
    when(() => mockRepository.streamMatch(any()))
        .thenAnswer((_) => serverStreamController.stream);
    when(() => mockRepository.attachMatchEventSink(any(), matchId: any(named: 'matchId')))
        .thenReturn(null);
    when(() => mockRepository.detachMatchEventSink()).thenReturn(null);
    when(() => mockRepository.stageThrow(any(), matchId: any(named: 'matchId')))
        .thenReturn(null);
    when(() => mockRepository.clearSlot(any(), matchId: any(named: 'matchId')))
        .thenReturn(null);
    when(() => mockRepository.commitTurn(any(), matchId: any(named: 'matchId')))
        .thenReturn(null);
    when(() => mockRepository.sendRecoverySnapshot(any(), matchId: any(named: 'matchId')))
        .thenReturn(null);
    when(() => mockRepository.finishMatch(any(), matchId: any(named: 'matchId')))
        .thenReturn(null);

    when(() => mockLocalRepository.loadPlayers()).thenAnswer((_) async => []);
    int nextPlayerId = 1;
    when(() => mockLocalRepository.createPlayer(any()))
        .thenAnswer((_) async => nextPlayerId++);
    when(() => mockLocalRepository.addMtch(any())).thenAnswer((_) async => 1);
  });

  tearDown(() {
    serverStreamController.close();
  });

  RemoteMatchBloc buildBloc() {
    return RemoteMatchBloc(
      repository: mockRepository,
      localRepository: mockLocalRepository,
    );
  }

  group('RemoteMatchBloc Tests', () {
    test('initial state is RemoteMatchInitial', () {
      final bloc = buildBloc();
      expect(bloc.state, const RemoteMatchInitial());
      bloc.close();
    });

    blocTest<RemoteMatchBloc, RemoteMatchState>(
      'starts remote match and receives replay_turns response',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const StartRemoteMatch(
          matchId: 'DRT-123',
          myPlayerId: 'player_1',
        ));
        await pumpEventQueue();

        final replay = ReplayTurnsResponse(
          config: GameConfig(
            gameMode: 'x01',
            rulesetVersion: '1.0.0',
            settingsJson: '{"starting_score": 501, "legs_to_win": 3}',
          ),
          playerIds: ['player_1', 'player_2'],
          turns: [],
        );
        serverStreamController.add(ServerMatchEvent(replayTurns: replay));
      },
      expect: () => [
        const RemoteMatchConnecting(),
        isA<RemoteMatchInProgress>()
            .having((s) => s.snapshot.matchId, 'matchId', 'DRT-123')
            .having((s) => s.isMyTurn, 'isMyTurn', true)
            .having((s) => s.myPlayerId, 'myPlayerId', 'player_1')
            .having((s) => s.snapshot.players.length, 'player count', 2),
      ],
    );

    blocTest<RemoteMatchBloc, RemoteMatchState>(
      'stages local throw in real-time',
      build: buildBloc,
      seed: () => RemoteMatchInProgress(
        snapshot: RemoteMatchSnapshot(
          matchId: 'DRT-123',
          matchCode: 'DRT-123',
          activePlayerId: 'player_1',
          currentLeg: 0,
          currentSet: 0,
          players: const [
            RemotePlayerState(playerId: 'player_1', displayName: 'P1', currentScore: 501, legsWon: 0, isTurn: true),
          ],
          config: GameConfig(gameMode: 'x01'),
        ),
        myPlayerId: 'player_1',
      ),
      act: (bloc) {
        bloc.add(const StageThrowEvent(
          slotIndex: 0,
          sector: 20,
          multiplier: 3, // T20
        ));
      },
      expect: () => [
        isA<RemoteMatchInProgress>()
            .having((s) => s.myStagedThrows.length, 'myStagedThrows length', 1)
            .having((s) => s.myStagedThrows.first.sector, 'sector', 20)
            .having((s) => s.myStagedThrows.first.multiplier, 'multiplier', 3),
      ],
      verify: (_) {
        verify(() => mockRepository.stageThrow(any(), matchId: any(named: 'matchId'))).called(1);
      },
    );

    blocTest<RemoteMatchBloc, RemoteMatchState>(
      'receives opponent staged throw live before turn commit',
      build: buildBloc,
      seed: () => RemoteMatchInProgress(
        snapshot: RemoteMatchSnapshot(
          matchId: 'DRT-123',
          matchCode: 'DRT-123',
          activePlayerId: 'player_2', // opponent's turn
          currentLeg: 0,
          currentSet: 0,
          players: const [
            RemotePlayerState(playerId: 'player_1', displayName: 'P1', currentScore: 501, legsWon: 0),
            RemotePlayerState(playerId: 'player_2', displayName: 'P2', currentScore: 501, legsWon: 0, isTurn: true),
          ],
          config: GameConfig(gameMode: 'x01'),
        ),
        myPlayerId: 'player_1',
      ),
      act: (bloc) {
        bloc.add(ServerEventReceived(ServerMatchEvent(
          throwStaged: DartThrow(
            slotIndex: 0,
            sector: 19,
            multiplier: 3, // T19
          ),
        )));
      },
      expect: () => [
        isA<RemoteMatchInProgress>()
            .having((s) => s.opponentStagedThrows.length, 'opponentStagedThrows length', 1)
            .having((s) => s.opponentStagedThrows.first.sector, 'sector', 19)
            .having((s) => s.opponentStagedThrows.first.multiplier, 'multiplier', 3),
      ],
    );

    blocTest<RemoteMatchBloc, RemoteMatchState>(
      'buffers initial join event when gRPC subscribes asynchronously to request stream',
      build: () {
        when(() => mockRepository.streamMatch(any())).thenAnswer((invocation) {
          final clientStream =
              invocation.positionalArguments[0] as Stream<ClientMatchEvent>;
          Future.microtask(() {
            clientStream.listen((clientEvent) {
              if (clientEvent.matchId == 'match_456' &&
                  clientEvent.joinToken == 'test_token') {
                serverStreamController.add(ServerMatchEvent(
                  replayTurns: ReplayTurnsResponse(
                    config: GameConfig(gameMode: 'x01'),
                    playerIds: ['player_1'],
                  ),
                ));
              }
            });
          });
          return serverStreamController.stream;
        });
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(const StartRemoteMatch(
          matchId: 'match_456',
          myPlayerId: 'player_1',
        ));
        await pumpEventQueue();
      },
      expect: () => [
        const RemoteMatchConnecting(),
        isA<RemoteMatchInProgress>()
            .having((s) => s.snapshot.matchId, 'matchId', 'match_456')
            .having((s) => s.isMyTurn, 'isMyTurn', true),
      ],
    );

    blocTest<RemoteMatchBloc, RemoteMatchState>(
      'emits RemoteMatchError when stream fails during connect',
      build: () {
        when(() => mockRepository.streamMatch(any())).thenAnswer(
          (_) => Stream<ServerMatchEvent>.error('gRPC connection refused'),
        );
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(const StartRemoteMatch(
          matchId: 'match_789',
          myPlayerId: 'player_1',
        ));
        await pumpEventQueue();
      },
      expect: () => [
        const RemoteMatchConnecting(),
        isA<RemoteMatchError>().having(
          (s) => s.message,
          'error message',
          contains('gRPC connection refused'),
        ),
      ],
    );

    blocTest<RemoteMatchBloc, RemoteMatchState>(
      'tracks turnHitZooms per slot and clears them when slot is cleared',
      build: buildBloc,
      seed: () => RemoteMatchInProgress(
        snapshot: RemoteMatchSnapshot(
          matchId: 'DRT-123',
          matchCode: 'DRT-123',
          activePlayerId: 'player_1',
          currentLeg: 0,
          currentSet: 0,
          players: const [
            RemotePlayerState(playerId: 'player_1', displayName: 'P1', currentScore: 501, legsWon: 0, isTurn: true),
          ],
          config: GameConfig(gameMode: 'x01'),
        ),
        myPlayerId: 'player_1',
      ),
      act: (bloc) {
        bloc.add(SendHitZoomEvent(
          HitZoomData(slotIndex: 0, sector: 20, imageJpeg: [1, 2, 3]),
        ));
        bloc.add(SendHitZoomEvent(
          HitZoomData(slotIndex: 1, sector: 19, imageJpeg: [4, 5, 6]),
        ));
        bloc.add(const ClearSlotEvent(0));
      },
      expect: () => [
        isA<RemoteMatchInProgress>()
            .having((s) => s.turnHitZooms.length, '1 zoom stored', 1)
            .having((s) => s.turnHitZooms[0]?.sector, 'slot 0 sector', 20),
        isA<RemoteMatchInProgress>()
            .having((s) => s.turnHitZooms.length, '2 zooms stored', 2)
            .having((s) => s.turnHitZooms[1]?.sector, 'slot 1 sector', 19),
        isA<RemoteMatchInProgress>()
            .having((s) => s.turnHitZooms.length, 'slot 0 removed', 1)
            .having((s) => s.turnHitZooms.containsKey(0), 'contains 0', false),
      ],
    );

    blocTest<RemoteMatchBloc, RemoteMatchState>(
      'receives turn committed broadcast and handles state mismatch',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const StartRemoteMatch(
          matchId: 'match_999',
          myPlayerId: 'player_2', // guest
        ));
        await pumpEventQueue();

        // Initialize game via replay turns
        serverStreamController.add(ServerMatchEvent(
          replayTurns: ReplayTurnsResponse(
            config: GameConfig(
              gameMode: 'x01',
              settingsJson: '{"starting_score": 501, "legs_to_win": 3}',
            ),
            playerIds: ['player_1', 'player_2'],
          ),
        ));
        await pumpEventQueue();

        // Host commits turn with deliberate hash mismatch to test desync detection
        serverStreamController.add(ServerMatchEvent(
          turnCommitted: TurnBroadcast(
            turnIndex: 0,
            playerId: 'player_1',
            throws: [
              DartThrow(slotIndex: 0, sector: 20, multiplier: 3),
              DartThrow(slotIndex: 1, sector: 20, multiplier: 3),
              DartThrow(slotIndex: 2, sector: 20, multiplier: 3),
            ],
            stateHash: 'deliberate_mismatched_hash_123',
            legIndex: 0,
          ),
        ));
      },
      expect: () => [
        const RemoteMatchConnecting(),
        isA<RemoteMatchInProgress>(),
        isA<RemoteMatchInProgress>()
            .having((s) => s.isAwaitingRecovery, 'isAwaitingRecovery', true)
            .having((s) => s.stateMismatchError, 'has error', contains('State desync detected')),
      ],
    );

    blocTest<RemoteMatchBloc, RemoteMatchState>(
      'commits local turn, updates engine, computes state hash, and sends commitTurn',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const StartRemoteMatch(
          matchId: 'match_commit',
          myPlayerId: 'player_1',
        ));
        await pumpEventQueue();

        serverStreamController.add(ServerMatchEvent(
          replayTurns: ReplayTurnsResponse(
            config: GameConfig(
              gameMode: 'x01',
              settingsJson: '{"starting_score": 501, "legs_to_win": 3}',
            ),
            playerIds: ['player_1', 'player_2'],
          ),
        ));
        await pumpEventQueue();

        bloc.add(const StageThrowEvent(slotIndex: 0, sector: 20, multiplier: 3));
        bloc.add(const StageThrowEvent(slotIndex: 1, sector: 20, multiplier: 3));
        bloc.add(const StageThrowEvent(slotIndex: 2, sector: 20, multiplier: 3));
        await pumpEventQueue();

        bloc.add(const CommitTurnEvent());
      },
      expect: () => [
        const RemoteMatchConnecting(),
        isA<RemoteMatchInProgress>(), // from replay turns
        isA<RemoteMatchInProgress>().having((s) => s.myStagedThrows.length, '1 staged', 1),
        isA<RemoteMatchInProgress>().having((s) => s.myStagedThrows.length, '2 staged', 2),
        isA<RemoteMatchInProgress>().having((s) => s.myStagedThrows.length, '3 staged', 3),
        isA<RemoteMatchInProgress>()
            .having((s) => s.myStagedThrows.isEmpty, 'cleared staged', true)
            .having((s) => s.snapshot.players.first.currentScore, 'player 1 score', 321),
      ],
      verify: (_) {
        verify(() => mockRepository.commitTurn(any(), matchId: any(named: 'matchId'))).called(1);
      },
    );

    blocTest<RemoteMatchBloc, RemoteMatchState>(
      'receives match finished event and saves match to Drift DB with isRemote=true and remoteMatchId',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const StartRemoteMatch(
          matchId: 'match_finished_test',
          myPlayerId: 'player_1',
        ));
        await pumpEventQueue();

        serverStreamController.add(ServerMatchEvent(
          replayTurns: ReplayTurnsResponse(
            config: GameConfig(
              gameMode: 'x01',
              settingsJson: '{"starting_score": 501, "legs_to_win": 3}',
            ),
            playerIds: ['player_1', 'player_2'],
          ),
        ));
        await pumpEventQueue();

        serverStreamController.add(ServerMatchEvent(
          matchFinished: MatchFinishedEvent(
            winnerPlayerId: 'player_1',
            playerStats: [
              PlayerMatchStats(playerId: 'player_1', average: 100.0),
              PlayerMatchStats(playerId: 'player_2', average: 75.0),
            ],
          ),
        ));
      },
      expect: () => [
        const RemoteMatchConnecting(),
        isA<RemoteMatchInProgress>(),
        isA<RemoteMatchFinished>()
            .having((s) => s.winnerPlayerId, 'winner', 'player_1')
            .having((s) => s.didIWin, 'didIWin', true),
      ],
      verify: (_) {
        verify(() => mockLocalRepository.addMtch(any(
          that: isA<Mtch>()
              .having((m) => m.isRemote.value, 'isRemote', true)
              .having((m) => m.remoteMatchId.value, 'remoteMatchId', 'match_finished_test'),
        ))).called(1);
      },
    );
  });
}
