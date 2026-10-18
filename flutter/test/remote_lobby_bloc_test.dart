import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:treble/data/repositories/remote_game_repository.dart';
import 'package:treble/bloc/remote/remote_lobby_bloc.dart';
import 'package:treble/bloc/remote/remote_lobby_event.dart';
import 'package:treble/bloc/remote/remote_lobby_state.dart';
import 'package:treble/generated/remote_game.pb.dart';

class MockRemoteGameRepository extends Mock implements RemoteGameRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(GameConfig());
  });

  late MockRemoteGameRepository mockRepository;
  late StreamController<LobbyState> lobbyStreamController;

  setUp(() {
    mockRepository = MockRemoteGameRepository();
    lobbyStreamController = StreamController<LobbyState>.broadcast();
    when(() => mockRepository.watchLobby(any()))
        .thenAnswer((_) => lobbyStreamController.stream);
  });

  tearDown(() {
    lobbyStreamController.close();
  });

  group('RemoteLobbyBloc Tests', () {
    test('initial state is RemoteLobbyInitial', () {
      final bloc = RemoteLobbyBloc(repository: mockRepository);
      expect(bloc.state, const RemoteLobbyInitial());
      bloc.close();
    });

    blocTest<RemoteLobbyBloc, RemoteLobbyState>(
      'creates lobby, subscribes to watch stream, and receives opponent join',
      build: () {
        when(() => mockRepository.createLobby(any())).thenAnswer((_) async {
          return LobbyState(
            matchCode: 'DRT-123',
            matchId: 'match_123',
            participants: [
              LobbyParticipant(playerId: 'host_1', displayName: 'Host', isHost: true),
            ],
            gameStarted: false,
          );
        });
        return RemoteLobbyBloc(repository: mockRepository);
      },
      act: (bloc) async {
        bloc.add(CreateLobbyRequested(GameConfig()));
        await pumpEventQueue();

        // Simulate opponent joining the room via the watch stream
        lobbyStreamController.add(LobbyState(
          matchCode: 'DRT-123',
          matchId: 'match_123',
          participants: [
            LobbyParticipant(playerId: 'host_1', displayName: 'Host', isHost: true),
            LobbyParticipant(playerId: 'guest_2', displayName: 'Challenger', isHost: false),
          ],
          gameStarted: false,
        ));
      },
      expect: () => [
        const RemoteLobbyLoading(),
        isA<RemoteLobbyActive>().having(
          (s) => s.lobby.participants.length,
          'initial participants',
          1,
        ),
        isA<RemoteLobbyActive>().having(
          (s) => s.lobby.participants.length,
          'updated participants after opponent joins',
          2,
        ),
      ],
      verify: (_) {
        verify(() => mockRepository.createLobby(any())).called(1);
        verify(() => mockRepository.watchLobby('DRT-123')).called(1);
      },
    );

    blocTest<RemoteLobbyBloc, RemoteLobbyState>(
      'starts match via host action',
      build: () {
        when(() => mockRepository.startLobbyMatch(any())).thenAnswer((_) async {
          return LobbyState(
            matchCode: 'DRT-123',
            matchId: 'match_123',
            participants: [
              LobbyParticipant(playerId: 'host_1', displayName: 'Host', isHost: true),
              LobbyParticipant(playerId: 'guest_2', displayName: 'Challenger', isHost: false),
            ],
            gameStarted: true,
          );
        });
        return RemoteLobbyBloc(repository: mockRepository);
      },
      seed: () => RemoteLobbyActive(LobbyState(
        matchCode: 'DRT-123',
        matchId: 'match_123',
        participants: [
          LobbyParticipant(playerId: 'host_1', displayName: 'Host', isHost: true),
          LobbyParticipant(playerId: 'guest_2', displayName: 'Challenger', isHost: false),
        ],
        gameStarted: false,
      )),
      act: (bloc) => bloc.add(const StartMatchRequested()),
      expect: () => [
        isA<RemoteLobbyActive>().having(
          (s) => s.lobby.gameStarted,
          'gameStarted is true',
          true,
        ),
      ],
      verify: (_) {
        verify(() => mockRepository.startLobbyMatch('DRT-123')).called(1);
      },
    );

    blocTest<RemoteLobbyBloc, RemoteLobbyState>(
      'leave lobby cancels stream and resets to initial',
      build: () {
        when(() => mockRepository.leaveLobby(any())).thenAnswer((_) async {
          return LobbyState(matchCode: 'DRT-123', isClosed: true);
        });
        return RemoteLobbyBloc(repository: mockRepository);
      },
      seed: () => RemoteLobbyActive(LobbyState(
        matchCode: 'DRT-123',
        matchId: 'match_123',
        participants: [
          LobbyParticipant(playerId: 'host_1', displayName: 'Host', isHost: true),
        ],
        gameStarted: false,
      )),
      act: (bloc) => bloc.add(const LeaveLobbyRequested()),
      expect: () => [
        const RemoteLobbyInitial(),
      ],
      verify: (_) {
        verify(() => mockRepository.leaveLobby('DRT-123')).called(1);
      },
    );
  });
}
