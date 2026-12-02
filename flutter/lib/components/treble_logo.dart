import 'dart:math' as math;
import 'package:flutter/widgets.dart';

/// Minimal geometric Treble brand mark (outer dartboard ring, subtle treble
/// ring track, highlighted cyan T20 treble arc, and center bullseye).
///
/// Mirrors `assets/treble-logo.svg` and `assets/treble-icon.svg` with exact
/// mathematical proportions so the logo renders identically across Flutter,
/// Web, and favicons without requiring external SVG dependencies.
class TrebleLogo extends StatelessWidget {
  final double size;
  final bool showBadge;

  const TrebleLogo({
    super.key,
    this.size = 32,
    this.showBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _TrebleLogoPainter(showBadge: showBadge),
      ),
    );
  }
}

class _TrebleLogoPainter extends CustomPainter {
  final bool showBadge;

  const _TrebleLogoPainter({required this.showBadge});

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final scale = s / 64.0;
    canvas.save();
    canvas.scale(scale, scale);

    if (showBadge) {
      final badgeRect = const Rect.fromLTWH(1, 1, 62, 62);
      final badgeRRect = RRect.fromRectAndRadius(
        badgeRect,
        const Radius.circular(15),
      );
      final bgPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF111622), Color(0xFF0B0E14)],
        ).createShader(const Rect.fromLTWH(0, 0, 64, 64));
      canvas.drawRRect(badgeRRect, bgPaint);

      final borderPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = const Color(0xFF1E293B);
      canvas.drawRRect(badgeRRect, borderPaint);

      canvas.translate(32, 32);
      canvas.scale(0.84, 0.84);
      canvas.translate(-32, -32);
    }

    const center = Offset(32, 32);

    // Outer dartboard ring
    final outerRingPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = showBadge ? 2.75 : 2.5
      ..color = const Color(0xFFE2E8F0);
    canvas.drawCircle(center, 25, outerRingPaint);

    // Subtle treble ring track with ±36° breathing gap around top T20 bed
    const trackRadius = 14.5;
    const gapHalfRad = 36 * math.pi / 180;
    const startAngle = -math.pi / 2 + gapHalfRad;
    const sweepAngle = 2 * math.pi - 2 * gapHalfRad;
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = showBadge ? 1.9 : 1.75
      ..strokeCap = StrokeCap.butt
      ..color = const Color(0xFF64748B).withValues(alpha: showBadge ? 0.6 : 0.55);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: trackRadius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    // Highlighted T20 treble bed (annular sector, ±28° around 12 o'clock)
    const rOut = 17.25;
    const rIn = 11.75;
    const bedHalfRad = 28 * math.pi / 180;
    const bedStart = -math.pi / 2 - bedHalfRad;
    const bedSweep = 2 * bedHalfRad;

    final bedPath = Path()
      ..arcTo(
        Rect.fromCircle(center: center, radius: rOut),
        bedStart,
        bedSweep,
        true,
      )
      ..arcTo(
        Rect.fromCircle(center: center, radius: rIn),
        bedStart + bedSweep,
        -bedSweep,
        false,
      )
      ..close();

    final bedPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF00F2FE), Color(0xFF4FACFE)],
      ).createShader(const Rect.fromLTRB(22, 14, 42, 24));
    canvas.drawPath(bedPath, bedPaint);

    // Center bullseye
    final bullPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFFE2E8F0);
    canvas.drawCircle(center, showBadge ? 3.4 : 3.2, bullPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TrebleLogoPainter oldDelegate) {
    return oldDelegate.showBadge != showBadge;
  }
}
