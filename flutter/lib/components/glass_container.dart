import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double width;
  final double height;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final BorderRadiusGeometry borderRadius;
  final Color? borderColor;
  final Color? backgroundColor;

  const GlassContainer({
    Key? key,
    required this.child,
    this.width = double.infinity,
    this.height = double.infinity,
    this.padding = const EdgeInsets.all(12.0),
    this.margin = const EdgeInsets.all(8.0),
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.borderColor,
    this.backgroundColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isHighlighted = borderColor != null;
    final effectiveBorderColor =
        borderColor ?? Colors.white.withValues(alpha: 0.12);

    return Padding(
      padding: margin,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final safeWidth =
              (width == double.infinity && !constraints.hasBoundedWidth)
              ? null
              : width;
          final safeHeight =
              (height == double.infinity && !constraints.hasBoundedHeight)
              ? null
              : height;

          return Container(
            width: safeWidth,
            height: safeHeight,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              boxShadow: [
                BoxShadow(
                  color: isHighlighted
                      ? borderColor!.withValues(alpha: 0.16)
                      : const Color(0xFF020617).withValues(alpha: 0.45),
                  blurRadius: isHighlighted ? 20 : 16,
                  spreadRadius: isHighlighted ? 1 : 0,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: borderRadius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
                child: Container(
                  padding: padding,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: backgroundColor != null
                          ? [backgroundColor!, backgroundColor!]
                          : [
                              AppTheme.surfaceElevated.withValues(alpha: 0.72),
                              AppTheme.surfaceSlate.withValues(alpha: 0.58),
                            ],
                    ),
                    borderRadius: borderRadius,
                    border: Border.all(
                      color: effectiveBorderColor,
                      width: isHighlighted ? 1.5 : 1.0,
                    ),
                  ),
                  child: child,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
