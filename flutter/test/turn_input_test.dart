import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:treble/components/phone_field.dart';
import 'package:treble/components/turn_select_dialog.dart';
import 'package:treble/model/db.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:drift/drift.dart' as drift;
import 'package:treble/generated/service.pb.dart';

void main() {
  testWidgets('TurnDialogSelect displays 3 slot cards and hints', (tester) async {
    List<Thrw> currentThrws = [];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TurnDialogSelect(
            turnSelect: (_) {},
            syncThrws: (t) => currentThrws = t,
            hints: (_) => ["T20", "T20", "D16"],
            thrws: currentThrws,
            remainingScore: 501,
          ),
        ),
      ),
    );

    expect(find.text('Dart 1'), findsOneWidget);
    expect(find.text('Dart 2'), findsOneWidget);
    expect(find.text('Dart 3'), findsOneWidget);
    expect(find.text('Turn Score: 0'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('Clear'), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);
  });

  testWidgets('TurnDialogSelect allows entering darts via DartPhoneField and undoing', (tester) async {
    List<Thrw> stagedThrws = [];
    List<Thrw>? committedThrws;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: TurnDialogSelect(
                turnSelect: (thrws) => committedThrws = thrws,
                syncThrws: (thrws) {
                  setState(() {
                    stagedThrws = thrws;
                  });
                },
                hints: (_) => ["T20", "T20", "T20"],
                thrws: stagedThrws,
                remainingScore: 501,
              ),
            );
          },
        ),
      ),
    );

    // Tap number 20 button
    final btn20 = find.widgetWithText(OutlinedButton, '20');
    expect(btn20, findsOneWidget);
    await tester.tap(btn20);
    await tester.pumpAndSettle();

    // Verify 1 dart was added (20 Single = 20 pts)
    expect(stagedThrws.length, 1);
    expect(stagedThrws.first.section.value, 20);
    expect(stagedThrws.first.multiplicity, Multiplicity.SINGLE);
    expect(find.text('Turn Score: 20'), findsOneWidget);

    // Tap Undo
    final undoBtn = find.text('Undo');
    await tester.tap(undoBtn);
    await tester.pumpAndSettle();

    // Verify dart was removed
    expect(stagedThrws.isEmpty, true);
    expect(find.text('Turn Score: 0'), findsOneWidget);
  });

  testWidgets('TurnDialogSelect identifies Bust and Checkout states', (tester) async {
    List<Thrw> bustThrws = [
      Thrw(
        id: drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.TREBLE,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TurnDialogSelect(
            turnSelect: (_) {},
            syncThrws: (_) {},
            hints: (_) => ["", "", ""],
            thrws: bustThrws,
            remainingScore: 32, // Remaining score 32 - 60 = -28 (Bust)
            outType: InOutType.double,
          ),
        ),
      ),
    );

    expect(find.text('BUST (0 pts)'), findsOneWidget);
  });

  testWidgets(
      'Dartboard is shown by default when isConnected is true and phone edit is hidden',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TurnDialogSelect(
            isConnected: true,
            turnSelect: (_) {},
            syncThrws: (_) {},
            hints: (_) => ["", "", ""],
            thrws: const [],
          ),
        ),
      ),
    );

    // Dartboard toggle button shows "Show Keypad" because dartboard is currently active
    expect(find.byTooltip('Show Keypad'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    // DartPhoneField is hidden by default when connected
    expect(find.byType(DartPhoneField), findsNothing);
  });

  testWidgets(
      'Tapping on a dart card switches directly to phone edit when connected',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TurnDialogSelect(
            isConnected: true,
            turnSelect: (_) {},
            syncThrws: (_) {},
            hints: (_) => ["", "", ""],
            thrws: const [],
          ),
        ),
      ),
    );

    // Initially Dartboard is showing
    expect(find.byTooltip('Show Keypad'), findsOneWidget);
    expect(find.byType(DartPhoneField), findsNothing);

    // Tap Dart 1 card
    await tester.tap(find.text('Dart 1'));
    await tester.pumpAndSettle();

    // Now phone edit is shown directly
    expect(find.byTooltip('Show Dartboard'), findsOneWidget);
    expect(find.byType(DartPhoneField), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
  });

  testWidgets(
      'Toggle button switches between dartboard and phone edit',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TurnDialogSelect(
            isConnected: true,
            turnSelect: (_) {},
            syncThrws: (_) {},
            hints: (_) => ["", "", ""],
            thrws: const [],
          ),
        ),
      ),
    );

    // Initially on Dartboard
    expect(find.byTooltip('Show Keypad'), findsOneWidget);
    expect(find.byType(DartPhoneField), findsNothing);

    // Tap toggle button -> switches to keypad
    await tester.tap(find.byTooltip('Show Keypad'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Show Dartboard'), findsOneWidget);
    expect(find.byType(DartPhoneField), findsOneWidget);

    // Tap toggle button -> switches back to dartboard
    await tester.tap(find.byTooltip('Show Dartboard'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Show Keypad'), findsOneWidget);
    expect(find.byType(DartPhoneField), findsNothing);
  });

  testWidgets(
      'Phone edit is shown directly by default when isConnected is false (no connection)',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TurnDialogSelect(
            isConnected: false,
            turnSelect: (_) {},
            syncThrws: (_) {},
            hints: (_) => ["", "", ""],
            thrws: const [],
          ),
        ),
      ),
    );

    // When disconnected, phone edit is shown directly by default
    expect(find.byTooltip('Show Dartboard'), findsOneWidget);
    expect(find.byType(DartPhoneField), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
  });
}
