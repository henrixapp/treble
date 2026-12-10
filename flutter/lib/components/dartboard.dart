import 'dart:math';

import 'package:material_ui/material_ui.dart';
import '../model/db.dart';
import '../theme/app_theme.dart';

double radians(double degr) {
  return degr * pi / 180.0;
}

const List<int> order = [
  6,
  10,
  15,
  2,
  17,
  3,
  19,
  7,
  16,
  8,
  11,
  14,
  9,
  12,
  5,
  20,
  1,
  18,
  4,
  13,
];

class LinePainter extends CustomPainter {
  Map<String, Color> colors;
  List<Thrw> thrws;
  double scale_;

  LinePainter(this.colors, this.scale_, this.thrws);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = 170.0 / scale_;
    final center_board = (size.width > 0 && size.height > 0)
        ? Offset(size.width / 2, size.height / 2)
        : const Offset(150, 150);

    final diameter_outer = scale * (2.0 * 170.0);
    final diameter_outer_single = scale * (2.0 * 170.0 - 16.0);
    final diameter_outer_triple = scale * 2.0 * 107.0;
    final diameter_inner_single = scale * (2.0 * 107.0 - 16.0);
    final single_bull = scale * 31.8 * 0.5;
    final double_bull = scale * 12.7 * 0.5;

    // Outer dark surround ring
    final surroundPaint = Paint()
      ..color = const Color(0xFF0D1119)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center_board, (diameter_outer / 2.0) + 10, surroundPaint);

    final surroundRimPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(
      center_board,
      (diameter_outer / 2.0) + 10,
      surroundRimPaint,
    );

    bool isLightSector = true;
    for (int i = 0; i < 20; i++) {
      final sec = order[i];
      colors["${sec}_2"] ??= isLightSector
          ? AppTheme.boardGreen
          : AppTheme.boardRed;
      colors["${sec}_2_b"] ??= isLightSector
          ? AppTheme.boardGreen
          : AppTheme.boardRed;
      colors["${sec}_1"] ??= isLightSector
          ? AppTheme.boardCream
          : AppTheme.boardBlack;
      colors["${sec}_1_b"] ??= isLightSector
          ? AppTheme.boardCream
          : AppTheme.boardBlack;
      colors["${sec}_3"] ??= isLightSector
          ? AppTheme.boardGreen
          : AppTheme.boardRed;
      colors["${sec}_3_b"] ??= isLightSector
          ? AppTheme.boardGreen
          : AppTheme.boardRed;
      isLightSector = !isLightSector;
    }

    colors["25_2"] ??= const Color.fromARGB(0, 0, 0, 0);
    colors["25_1"] ??= const Color.fromARGB(0, 0, 0, 0);

    final wirePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Draw Double Ring
    for (int i = 0; i < 20; i++) {
      final sec = order[i];
      final rect = Rect.fromCenter(
        center: center_board,
        width: diameter_outer,
        height: diameter_outer,
      );
      final startAngle = radians(i * 18.0 - 9.0);
      final sweepAngle = radians(18.0);

      final paintB = Paint()..color = colors["${sec}_2_b"] ?? Colors.white;
      canvas.drawArc(rect, startAngle, sweepAngle, true, paintB);

      final paintC = Paint()..color = colors["${sec}_2"]!;
      canvas.drawArc(rect, startAngle, sweepAngle, true, paintC);
    }

    // Draw Outer Single
    for (int i = 0; i < 20; i++) {
      final sec = order[i];
      final rect = Rect.fromCenter(
        center: center_board,
        width: diameter_outer_single,
        height: diameter_outer_single,
      );
      final startAngle = radians(i * 18.0 - 9.0);
      final sweepAngle = radians(18.0);

      final paintB = Paint()..color = colors["${sec}_1_b"] ?? Colors.orange;
      canvas.drawArc(rect, startAngle, sweepAngle, true, paintB);

      final paintC = Paint()..color = colors["${sec}_1"] ?? Colors.blue;
      canvas.drawArc(rect, startAngle, sweepAngle, true, paintC);
    }

    // Draw Treble Ring
    for (int i = 0; i < 20; i++) {
      final sec = order[i];
      final rect = Rect.fromCenter(
        center: center_board,
        width: diameter_outer_triple,
        height: diameter_outer_triple,
      );
      final startAngle = radians(i * 18.0 - 9.0);
      final sweepAngle = radians(18.0);

      final paintB = Paint()..color = colors["${sec}_3_b"] ?? Colors.purple;
      canvas.drawArc(rect, startAngle, sweepAngle, true, paintB);

      final paintC = Paint()..color = colors["${sec}_3"]!;
      canvas.drawArc(rect, startAngle, sweepAngle, true, paintC);
    }

    // Draw Inner Single
    for (int i = 0; i < 20; i++) {
      final sec = order[i];
      final rect = Rect.fromCenter(
        center: center_board,
        width: diameter_inner_single,
        height: diameter_inner_single,
      );
      final startAngle = radians(i * 18.0 - 9.0);
      final sweepAngle = radians(18.0);

      final paintB = Paint()..color = colors["${sec}_1_b"] ?? Colors.yellow;
      canvas.drawArc(rect, startAngle, sweepAngle, true, paintB);

      final paintC = Paint()..color = colors["${sec}_1"]!;
      canvas.drawArc(rect, startAngle, sweepAngle, true, paintC);
    }

    // Spider wire rings & radial dividers
    canvas.drawCircle(center_board, diameter_outer / 2.0, wirePaint);
    canvas.drawCircle(center_board, diameter_outer_single / 2.0, wirePaint);
    canvas.drawCircle(center_board, diameter_outer_triple / 2.0, wirePaint);
    canvas.drawCircle(center_board, diameter_inner_single / 2.0, wirePaint);

    for (int i = 0; i < 20; i++) {
      final angle = radians(i * 18.0 - 9.0);
      final innerPt = Offset(
        center_board.dx + cos(angle) * single_bull,
        center_board.dy + sin(angle) * single_bull,
      );
      final outerPt = Offset(
        center_board.dx + cos(angle) * (diameter_outer / 2.0),
        center_board.dy + sin(angle) * (diameter_outer / 2.0),
      );
      canvas.drawLine(innerPt, outerPt, wirePaint);
    }

    // Bulls
    final paintB = Paint()
      ..color = colors["25_1_b"] ?? AppTheme.boardGreen
      ..strokeWidth = 15;
    canvas.drawCircle(center_board, single_bull, paintB);
    final paintC = Paint()
      ..color = colors["25_1"]!
      ..strokeWidth = 15;
    canvas.drawCircle(center_board, single_bull, paintC);
    canvas.drawCircle(center_board, single_bull, wirePaint);

    final paintB2 = Paint()
      ..color = colors["25_2_b"] ?? AppTheme.boardRed
      ..strokeWidth = 15;
    canvas.drawCircle(center_board, double_bull, paintB2);
    final paintC2 = Paint()
      ..color = colors["25_2"]!
      ..strokeWidth = 15;
    canvas.drawCircle(center_board, double_bull, paintC2);
    canvas.drawCircle(center_board, double_bull, wirePaint);

    // Thrown Darts Markers with glowing cyan pin
    final glowPaint = Paint()
      ..color = AppTheme.primaryCyan.withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final pinPaint = Paint()..color = AppTheme.primaryCyan;
    final pinBorder = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final t in thrws) {
      if (t.xCoord.value == null || t.yCoord.value == null) continue;
      final Offset pos = Offset(t.xCoord.value!, -t.yCoord.value!);
      final dartPoint = center_board + pos * (diameter_outer / 2.0);
      canvas.drawCircle(dartPoint, 5.5, glowPaint);
      canvas.drawCircle(dartPoint, 3.8, pinPaint);
      canvas.drawCircle(dartPoint, 3.8, pinBorder);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return true;
  }
}
