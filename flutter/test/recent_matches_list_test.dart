import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:drift/drift.dart' as drift;
import 'package:treble/bloc/classical_bloc.dart';
import 'package:treble/components/recent_matches_list.dart';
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
}
