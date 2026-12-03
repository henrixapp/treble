import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:treble/bloc/classical_bloc.dart';
import 'package:treble/bloc/classical_state.dart';
import 'package:treble/bloc/game_event.dart';
import 'package:treble/components/treble_app_bar_title.dart';
import 'package:treble/components/treble_logo.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/model/db.dart';

class _FakeClassicalBloc extends Fake implements ClassicalBloc {
  ClassicalState _state;
  final List<GameEvent> addedEvents = [];

  _FakeClassicalBloc(this._state);

  @override
  ClassicalState get state => _state;

  @override
  Stream<ClassicalState> get stream => const Stream.empty();

  @override
  void add(GameEvent event) {
    addedEvents.add(event);
    if (event is GameAborted) {
      _state = GameNotStarted(false);
    }
  }
}

class _FakeEngine extends Fake implements GameLogicEngine {}

void main() {
  testWidgets(
    'TrebleAppBarTitle shows logo and navigates home when no match is active',
    (tester) async {
      final bloc = _FakeClassicalBloc(GameNotStarted(false));

      await tester.pumpWidget(
        BlocProvider<ClassicalBloc>.value(
          value: bloc,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => Scaffold(
                          appBar: AppBar(
                            title: const TrebleAppBarTitle(
                              title: 'Player Roster',
                            ),
                          ),
                          body: const Text('Subpage'),
                        ),
                      ),
                    );
                  },
                  child: const Text('Go Subpage'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Go Subpage'));
      await tester.pumpAndSettle();
      expect(find.text('Subpage'), findsOneWidget);
      expect(find.byType(TrebleLogo), findsOneWidget);

      await tester.tap(find.byType(TrebleAppBarTitle));
      await tester.pumpAndSettle();

      expect(find.text('Go Subpage'), findsOneWidget);
      expect(find.text('End current match?'), findsNothing);
    },
  );

  testWidgets(
    'TrebleAppBarTitle asks to quit game when a local match is active',
    (tester) async {
      final bloc = _FakeClassicalBloc(
        ClassicalInProgress(
          _FakeEngine(),
          false,
          const [],
          const [],
          mtch_: Mtch(
            id: const Value(1),
            turn: const Value(0),
            gameType: 0,
            gameMode: 0,
            baseScore: const Value(501),
            games: const [],
          ),
          syncScores: const [],
        ),
      );

      await tester.pumpWidget(
        BlocProvider<ClassicalBloc>.value(
          value: bloc,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => Scaffold(
                          appBar: AppBar(
                            title: const TrebleAppBarTitle(
                              title: 'Board Calibration',
                            ),
                          ),
                          body: const Text('Subpage'),
                        ),
                      ),
                    );
                  },
                  child: const Text('Go Subpage'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Go Subpage'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TrebleAppBarTitle));
      await tester.pumpAndSettle();

      expect(find.text('End current match?'), findsOneWidget);

      await tester.tap(find.text('End Match'));
      await tester.pumpAndSettle();

      expect(bloc.addedEvents.whereType<GameAborted>(), hasLength(1));
      expect(find.text('Go Subpage'), findsOneWidget);
    },
  );

  test('ClassicalLeg.copy preserves ClassicalLeg state', () {
    final legState = ClassicalLeg(
      Mtch(
        id: const Value(1),
        turn: const Value(0),
        gameType: 0,
        gameMode: 0,
        baseScore: const Value(501),
        games: const [],
      ),
      const [],
      _FakeEngine(),
      false,
    );

    final copied = legState.copy(true);
    expect(copied, isA<ClassicalLeg>());
    expect(copied.connected, isTrue);
  });
}
