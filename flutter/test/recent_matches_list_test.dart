import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:drift/drift.dart' as drift;
import 'package:treble/bloc/classical_bloc.dart';
import 'package:treble/components/recent_matches_list.dart';
import 'package:treble/engines/game_statistics.dart';
import 'package:treble/model/db.dart';
import 'package:treble/repository.dart';

class MockClassicalBloc extends Mock implements ClassicalBloc {}
class MockRepository extends Mock implements Repository {}

void main() {
  late MockClassicalBloc mockClassicalBloc;
  late MockRepository mockRepository;

  setUp(() {
    mockClassicalBloc = MockClassicalBloc();
    mockRepository = MockRepository();
    when(() => mockClassicalBloc.rep).thenReturn(mockRepository);
    when(() => mockClassicalBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  testWidgets('RecentMatchesList displays REMOTE badge for remote matches and hides for local matches',
      (tester) async {
    final player1 = Player(
      id: const drift.Value(1),
      displayName: 'Player One',
      avatarLink: '',
    );
    final player2 = Player(
      id: const drift.Value(2),
      displayName: 'Player Two',
      avatarLink: '',
    );

    final matches = [
      RecentMatchDisplayInfo(
        1,
        DateTime.now(),
        null,
        0,
        0,
        null,
        [player1, player2],
        501,
        isRemote: true,
        remoteMatchId: 'REMOTE-123',
      ),
      RecentMatchDisplayInfo(
        2,
        DateTime.now(),
        null,
        0,
        0,
        null,
        [player1, player2],
        501,
        isRemote: false,
      ),
    ];

    when(() => mockRepository.getRecentMatches(limit: any(named: 'limit')))
        .thenAnswer((_) async => matches);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<ClassicalBloc>.value(
            value: mockClassicalBloc,
            child: RecentMatchesList(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('remote_badge_1')), findsOneWidget);
    expect(find.text('REMOTE'), findsOneWidget);
    expect(find.byKey(const Key('remote_badge_2')), findsNothing);
  });

  testWidgets('RecentMatchesList displays distinct game mode badges for all modes',
      (tester) async {
    final player1 = Player(
      id: const drift.Value(1),
      displayName: 'Player One',
      avatarLink: '',
    );

    final matches = [
      RecentMatchDisplayInfo(
        1,
        DateTime(2026, 12, 1, 10, 0),
        null,
        0,
        GameStatRegistry.gameTypeX01,
        null,
        [player1],
        501,
      ),
      RecentMatchDisplayInfo(
        2,
        DateTime(2026, 12, 1, 11, 0),
        null,
        0,
        GameStatRegistry.gameTypeHalfIt,
        null,
        [player1],
        0,
      ),
      RecentMatchDisplayInfo(
        3,
        DateTime(2026, 12, 1, 12, 0),
        null,
        0,
        GameStatRegistry.gameTypeCricket,
        null,
        [player1],
        0,
      ),
      RecentMatchDisplayInfo(
        4,
        DateTime(2026, 12, 1, 13, 0),
        null,
        0,
        GameStatRegistry.gameTypeCheckoutPractice,
        null,
        [player1],
        0,
      ),
      RecentMatchDisplayInfo(
        5,
        DateTime(2026, 12, 1, 14, 0),
        null,
        0,
        GameStatRegistry.gameTypeAimAssessment,
        null,
        [player1],
        0,
      ),
    ];

    when(() => mockRepository.getRecentMatches(limit: any(named: 'limit')))
        .thenAnswer((_) async => matches);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<ClassicalBloc>.value(
            value: mockClassicalBloc,
            child: RecentMatchesList(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('501'), findsOneWidget);
    expect(find.text('X01'), findsOneWidget);

    expect(find.text('HLF'), findsOneWidget);
    expect(find.text('Half-It'), findsOneWidget);

    expect(find.text('CRK'), findsOneWidget);
    expect(find.text('Cricket'), findsOneWidget);

    expect(find.text('CHK'), findsOneWidget);
    expect(find.text('Checkout'), findsOneWidget);

    expect(find.text('AIM'), findsOneWidget);
    expect(find.text('Aim'), findsOneWidget);
  });
}
