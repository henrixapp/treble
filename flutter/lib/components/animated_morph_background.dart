import 'package:flutter/material.dart';

class AnimatedMorphBackground extends StatefulWidget {
  final Widget child;

  const AnimatedMorphBackground({Key? key, required this.child}) : super(key: key);

  @override
  _AnimatedMorphBackgroundState createState() => _AnimatedMorphBackgroundState();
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
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
    
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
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
        // Morphing gradient from red dominant to green dominant
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(Colors.red.shade900, Colors.green.shade900, _animation.value)!,
                Color.lerp(Colors.red.shade500, Colors.green.shade500, 1 - _animation.value)!,
                Color.lerp(Colors.orange.shade700, Colors.teal.shade700, _animation.value)!,
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
