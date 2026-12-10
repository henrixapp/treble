import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:treble/components/turn_select_dialog.dart';
import 'package:treble/model/db.dart';
import 'package:drift/drift.dart' as drift;
import 'package:treble/generated/service.pb.dart';

void main() {
  testWidgets('TurnDialogSelect lays out safely in landscape and portrait without unconstrained flex errors', (tester) async {
    // 1. Test Landscape (800 x 600)
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OrientationBuilder(
            builder: (context, orientation) {
              return Flex(
                direction: orientation == Orientation.portrait
                    ? Axis.vertical
                    : Axis.horizontal,
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            Container(width: 200, height: 100, color: Colors.blue),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  Container(width: 150, height: 80, color: Colors.red),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  TurnDialogSelect(
                    turnSelect: (_) {},
                    syncThrws: (_) {},
                    hints: (_) => ["T20", "D20", "D16"],
                    thrws: [
                      Thrw(
                        id: drift.Value.absent(),
                        section: 20,
                        multiplicity: Multiplicity.TREBLE,
                      ),
                    ],
                    remainingScore: 501,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Dart 1'), findsOneWidget);
    expect(find.text('T20'), findsOneWidget);

    // 2. Rotate to Portrait (400 x 800)
    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpAndSettle();
    expect(find.text('Dart 1'), findsOneWidget);
    expect(find.text('T20'), findsOneWidget);
  });
}
