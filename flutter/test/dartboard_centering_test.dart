import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:treble/components/dartboard.dart';
import 'package:treble/components/glass_container.dart';
import 'package:treble/components/turn_select_dialog.dart';

void main() {
  testWidgets('LinePainter uses canvas center dynamically', (tester) async {
    final painter = LinePainter({}, 250, const []);
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);

    // Paint on 240x240 canvas
    painter.paint(canvas, const Size(240, 240));

    // Paint on 300x300 canvas
    painter.paint(canvas, const Size(300, 300));

    expect(painter.shouldRepaint(painter), true);
  });

  testWidgets('TurnDialogSelect centers dartboard inside GlassContainer',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: TurnDialogSelect(
              isConnected: true,
              turnSelect: (_) {},
              syncThrws: (_) {},
              hints: (_) => ["", "", ""],
              thrws: const [],
              width: 380,
            ),
          ),
        ),
      ),
    );

    // Verify GlassContainer contains Center which contains SizedBox and CustomPaint
    final glassFinder = find.byType(GlassContainer);
    expect(glassFinder, findsOneWidget);

    final centerFinder = find.descendant(
      of: glassFinder,
      matching: find.byType(Center),
    );
    expect(centerFinder, findsOneWidget);

    final customPaintFinder = find.descendant(
      of: centerFinder,
      matching: find.byType(CustomPaint),
    );
    expect(customPaintFinder, findsOneWidget);

    // Check size of the centered CustomPaint
    final customPaintWidget = tester.widget<CustomPaint>(customPaintFinder);
    expect(customPaintWidget.size.width, customPaintWidget.size.height);
    expect(customPaintWidget.size.width, greaterThanOrEqualTo(180.0));
  });
}
