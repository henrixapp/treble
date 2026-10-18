import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:treble/data/repositories/remote_game_repository.dart';
import 'package:treble/bloc/remote/remote_match_bloc.dart';
import 'package:treble/bloc/remote/remote_match_event.dart';
import 'package:treble/bloc/remote/remote_match_state.dart';
import 'package:treble/generated/remote_game.pb.dart';

class MockRemoteGameRepository extends Mock implements RemoteGameRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(const Stream<ClientMatchEvent>.empty());
  });

  late MockRemoteGameRepository mockRepository;
  late StreamController<ServerMatchEvent> serverStreamController;

  setUp(() {
    mockRepository = MockRemoteGameRepository();
    serverStreamController = StreamController<ServerMatchEvent>.broadcast();
    when(() => mockRepository.currentToken).thenReturn('test_token');
    when(() => mockRepository.streamMatch(any()))
        .thenAnswer((_) => serverStreamController.stream);
  });

  tearDown(() {
    serverStreamController.close();
  });

  group('RemoteMatchBloc Tests', () {
    test('initial state is RemoteMatchInitial', () {
      final bloc = RemoteMatchBloc(repository: mockRepository);
      expect(bloc.state, const RemoteMatchInitial());
      bloc.close();
    });

    blocTest<RemoteMatchBloc, RemoteMatchState>(
      'starts remote match and receives initial snapshot',
      build: () => RemoteMatchBloc(repository: mockRepository),
      act: (bloc) async {
        bloc.add(const StartRemoteMatch(matchId: 'DRT-123', myPlayerId: 'player_1'));
        await pumpEventQueue();

        final snapshot = MatchSnapshot(
          matchId: 'DRT-123',
          matchCode: 'DRT-123',
          activePlayerId: 'player_1',
          currentLeg: 0,
          currentSet: 0,
          players: [
            PlayerScoreState(playerId: 'player_1', currentScore: 501, isTurn: true),
            PlayerScoreState(playerId: 'player_2', currentScore: 501, isTurn: false),
          ],
        );
        serverStreamController.add(ServerMatchEvent(snapshot: snapshot));
      },
      expect: () => [
        const RemoteMatchConnecting(),
        isA<RemoteMatchInProgress>()
            .having((s) => s.snapshot.matchCode, 'matchCode', 'DRT-123')
            .having((s) => s.isMyTurn, 'isMyTurn', true)
            .having((s) => s.myPlayerId, 'myPlayerId', 'player_1'),
      ],
    );

    blocTest<RemoteMatchBloc, RemoteMatchState>(
      'stages local throw in real-time',
      build: () => RemoteMatchBloc(repository: mockRepository),
      seed: () => RemoteMatchInProgress(
        snapshot: MatchSnapshot(
          matchId: 'DRT-123',
          activePlayerId: 'player_1',
          players: [
            PlayerScoreState(playerId: 'player_1', currentScore: 501),
          ],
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
    );

    blocTest<RemoteMatchBloc, RemoteMatchState>(
      'receives opponent staged throw live before turn commit',
      build: () => RemoteMatchBloc(repository: mockRepository),
      seed: () => RemoteMatchInProgress(
        snapshot: MatchSnapshot(
          matchId: 'DRT-123',
          activePlayerId: 'player_2', // opponent's turn
          players: [
            PlayerScoreState(playerId: 'player_1', currentScore: 501),
            PlayerScoreState(playerId: 'player_2', currentScore: 501),
          ],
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
  });
}
