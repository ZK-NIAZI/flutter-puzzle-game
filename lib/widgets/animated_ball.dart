import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_theme.dart';

class AnimatedBall extends StatelessWidget {
  final Color color;
  final double size;
  final bool isHighlighted;
  final bool shouldGlow;

  const AnimatedBall({
    super.key,
    required this.color,
    required this.size,
    this.isHighlighted = false,
    this.shouldGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withOpacity(0.9),
            color,
            color.withOpacity(0.8),
          ],
          stops: const [0.0, 0.7, 1.0],
          center: const Alignment(-0.3, -0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
          // Inner highlight - simulate inset with light color
          BoxShadow(
            color: Colors.white.withOpacity(0.6),
            blurRadius: 2,
            offset: const Offset(-2, -2),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Main ball
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withOpacity(0.9),
                  color,
                ],
                center: const Alignment(-0.2, -0.2),
              ),
            ),
          ),
          
          // Glossy highlight
          Positioned(
            top: size * 0.15,
            left: size * 0.2,
            child: Container(
              width: size * 0.25,
              height: size * 0.25,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withOpacity(0.8),
                    Colors.white.withOpacity(0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          
          // Smaller highlight
          Positioned(
            top: size * 0.1,
            left: size * 0.15,
            child: Container(
              width: size * 0.12,
              height: size * 0.12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ),
        ],
      ),
    )
    .animate(target: isHighlighted ? 1 : 0)
    .scale(
      duration: AppTheme.normalAnimation,
      begin: const Offset(1, 1),
      end: const Offset(1.1, 1.1),
      curve: Curves.easeInOut,
    )
    .animate(target: shouldGlow ? 1 : 0)
    .shimmer(
      duration: 1500.ms,
      color: Colors.white.withOpacity(0.5),
    );
  }
}
