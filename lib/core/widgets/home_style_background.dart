import 'package:flutter/material.dart';

class HomeStyleBackground extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool safeAreaBottom;

  const HomeStyleBackground({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.safeAreaBottom = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF6FAFD), Color(0xFFE6EEF4), Color(0xFFDCE8F0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -90,
            right: -60,
            child: _ambientGlow(const Color(0x55FFFFFF), 220),
          ),
          Positioned(
            bottom: 120,
            left: -70,
            child: _ambientGlow(const Color(0x3390CAF9), 200),
          ),
          SafeArea(
            bottom: safeAreaBottom,
            child: Padding(
              padding: padding,
              child: child,
            ),
          ),
        ],
      ),
    );
  }

  Widget _ambientGlow(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
