import 'dart:ui';

import 'package:flutter/material.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color tintColor;
  final double blur;
  final double tintOpacity;
  final double borderOpacity;
  final double shadowOpacity;

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 25,
    this.padding,
    this.tintColor = Colors.white,
    this.blur = 25,
    this.tintOpacity = 0.2,
    this.borderOpacity = 0.35,
    this.shadowOpacity = 0.07,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            color: tintColor.withValues(alpha: tintOpacity),
            border: Border.all(
              color: Colors.white.withValues(alpha: borderOpacity),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: shadowOpacity),
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
