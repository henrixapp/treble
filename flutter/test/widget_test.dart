import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:treble/bloc/dartboard/dartboard_bloc.dart';
import 'package:treble/bloc/dartboard/dartboard_state.dart';
import 'package:treble/components/system_status_pill.dart';
import 'package:treble/data/repositories/dartboard_repository.dart';
import 'package:treble/generated/service.pb.dart';

class MockDartboardBloc extends Mock implements DartboardBloc {}

void main() {
  late MockDartboardBloc mockDartboardBloc;

  setUp(() {
    mockDartboardBloc = MockDartboardBloc();
  });

  testWidgets('SystemStatusPill displays Ready when status is IDLE', (tester) async {
    when(() => mockDartboardBloc.state).thenReturn(
      DartboardStatusState(
        status: SystemStatus(state: SystemStatus_State.IDLE),
        connectionState: BoardConnectionState.connected,
      ),
    );
    when(() => mockDartboardBloc.stream).thenAnswer((_) => const Stream.empty());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            actions: [
              BlocProvider<DartboardBloc>.value(
                value: mockDartboardBloc,
                child: const SystemStatusPill(),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Ready'), findsOneWidget);
  });

  testWidgets('SystemStatusPill displays Scoring when PROCESSING_DART', (tester) async {
    when(() => mockDartboardBloc.state).thenReturn(
      DartboardStatusState(
        status: SystemStatus(state: SystemStatus_State.PROCESSING_DART),
        connectionState: BoardConnectionState.connected,
      ),
    );
    when(() => mockDartboardBloc.stream).thenAnswer((_) => const Stream.empty());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            actions: [
              BlocProvider<DartboardBloc>.value(
                value: mockDartboardBloc,
                child: const SystemStatusPill(),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Scoring...'), findsOneWidget);
  });
}
