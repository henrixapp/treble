import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class AnimatedMorphBackground extends StatefulWidget {
  final Widget child;

  const AnimatedMorphBackground({Key? key, required this.child})
    : super(key: key);

  @override
  _AnimatedMorphBackgroundState createState() =>
      _AnimatedMorphBackgroundState();
}

class _AnimatedMorphBackgroundState extends State<AnimatedMorphBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final t = _animation.value;
        final angle = t * pi * 0.35;
        return Container(
          decoration: const BoxDecoration(
            color: AppTheme.bgDeep,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Base ambient mesh gradient
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(-0.8 + 0.3 * sin(angle), -1.0),
                    end: Alignment(0.8 - 0.3 * cos(angle), 1.0),
                    colors: [
                      const Color(0xFF0A0E17),
                      Color.lerp(
                        const Color(0xFF101929),
                        const Color(0xFF0E212B),
                        t,
                      )!,
                      const Color(0xFF090D14),
                    ],
                    stops: const [0.0, 0.52, 1.0],
                  ),
                ),
              ),
              // Subtle top-right cyan/emerald radial glow
              Positioned(
                top: -120 + (40 * t),
                right: -100 + (30 * (1 - t)),
                width: 420,
                height: 420,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppTheme.primaryCyan.withValues(alpha: 0.08),
                          AppTheme.accentEmerald.withValues(alpha: 0.03),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
              // Subtle bottom-left deep indigo/teal ambient glow
              Positioned(
                bottom: -140 + (30 * (1 - t)),
                left: -100 + (40 * t),
                width: 460,
                height: 460,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF0EA5E9).withValues(alpha: 0.07),
                          AppTheme.accentEmerald.withValues(alpha: 0.025),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
              if (child != null) child,
            ],
          ),
        );
      },
      child: widget.child,
    );
  }
}
