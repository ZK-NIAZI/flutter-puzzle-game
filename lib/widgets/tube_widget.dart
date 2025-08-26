import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import 'animated_ball.dart';

class TubeWidget extends StatelessWidget {
  final int index;
  final GameConfig config;
  final List<int> balls;
  final bool isSelected;
  final bool shouldShake;
  final bool shouldCelebrate;
  final bool isHinted;
  final VoidCallback onTap;

  const TubeWidget({
    super.key,
    required this.index,
    required this.config,
    required this.balls,
    required this.onTap,
    this.isSelected = false,
    this.shouldShake = false,
    this.shouldCelebrate = false,
    this.isHinted = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final tubeWidth = _calculateTubeWidth(screenSize.width);
    final ballSize = _calculateBallSize(tubeWidth, screenSize.height);
    final tubeHeight = _calculateTubeHeight(ballSize, screenSize.height);
    
    final isComplete = balls.isNotEmpty && 
        balls.length == config.ballsPerColor && 
        balls.every((ball) => ball == balls.first);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: tubeWidth + AppTheme.spacing16,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Selection indicator
            AnimatedContainer(
              duration: AppTheme.normalAnimation,
              width: tubeWidth * 0.8,
              height: isSelected ? 6 : 4,
              decoration: BoxDecoration(
                color: isSelected 
                    ? AppTheme.primaryColor 
                    : isHinted
                        ? AppTheme.warningColor
                        : AppTheme.textSecondary.withOpacity(0.3),
                borderRadius: BorderRadius.circular(AppTheme.smallRadius),
                boxShadow: isSelected || isHinted 
                    ? [
                        BoxShadow(
                          color: (isSelected ? AppTheme.primaryColor : AppTheme.warningColor)
                              .withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : null,
              ),
            ),
            
            SizedBox(height: AppTheme.spacing8),
            
            // Main tube container
            Container(
              width: tubeWidth,
              height: tubeHeight,
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(AppTheme.largeRadius),
                border: Border.all(
                  color: isComplete 
                      ? AppTheme.successColor
                      : isSelected
                          ? AppTheme.primaryColor
                          : AppTheme.cardColor,
                  width: isComplete ? 3 : 2,
                ),
                boxShadow: AppTheme.tubeShadow,
              ),
              child: Stack(
                children: [
                  // Tube interior
                  Positioned.fill(
                    child: Container(
                      margin: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundColor,
                        borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
                      ),
                    ),
                  ),
                  
                  // Balls
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.all(AppTheme.spacing8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: _buildBalls(ballSize, tubeHeight),
                      ),
                    ),
                  ),
                  
                  // Celebration effect
                  if (shouldCelebrate)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppTheme.largeRadius),
                          gradient: RadialGradient(
                            colors: [
                              AppTheme.successColor.withOpacity(0.3),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ).animate(
                        onPlay: (controller) => controller.repeat(),
                      ).shimmer(
                        duration: 1000.ms,
                        color: AppTheme.successColor.withOpacity(0.5),
                      ),
                    ),
                ],
              ),
            )
            .animate(target: shouldShake ? 1 : 0)
            .shake(hz: 20, curve: Curves.easeInOut),
            
            SizedBox(height: AppTheme.spacing8),
            
            // Tube label
            Text(
              '${index + 1}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected 
                    ? AppTheme.primaryColor 
                    : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateTubeWidth(double screenWidth) {
    final baseWidth = screenWidth / config.numberOfTubes;
    return (baseWidth - AppTheme.spacing16).clamp(45.0, 75.0);
  }

  double _calculateBallSize(double tubeWidth, double screenHeight) {
    // Calculate available height for the entire game board
    final availableHeight = screenHeight * 0.6; // Leave space for UI elements
    final maxBallHeight = (availableHeight - 100) / config.ballsPerColor; // Reserve space for tube padding and labels
    
    final sizeFromWidth = (tubeWidth - AppTheme.spacing16).clamp(25.0, 45.0);
    final sizeFromHeight = maxBallHeight.clamp(25.0, 45.0);
    
    return math.min(sizeFromWidth, sizeFromHeight);
  }

  double _calculateTubeHeight(double ballSize, double screenHeight) {
    final ballHeight = ballSize * 0.75; // Reduced overlap to save space
    final totalBallHeight = ballHeight * config.ballsPerColor;
    final padding = AppTheme.spacing12; // Reduced padding
    final calculatedHeight = totalBallHeight + padding + AppTheme.spacing8;
    
    // Ensure tube height doesn't exceed available space
    final maxHeight = screenHeight * 0.55;
    return math.min(calculatedHeight, maxHeight);
  }

  List<Widget> _buildBalls(double ballSize, double tubeHeight) {
    final widgets = <Widget>[];
    final availableSpace = (tubeHeight - AppTheme.spacing16) / config.ballsPerColor;
    final actualBallSize = math.min(ballSize, availableSpace * 0.85);
    
    // Add empty slots with fixed height
    for (int i = balls.length; i < config.ballsPerColor; i++) {
      widgets.insert(0, SizedBox(height: actualBallSize * 0.8));
    }
    
    // Add actual balls with minimal spacing
    for (int i = 0; i < balls.length; i++) {
      final colorIndex = balls[i];
      final color = AppTheme.ballColors[colorIndex % AppTheme.ballColors.length];
      final isTopBall = i == balls.length - 1;
      
      widgets.add(
        Container(
          height: actualBallSize,
          alignment: Alignment.center,
          child: AnimatedBall(
            color: color,
            size: actualBallSize,
            isHighlighted: isSelected && isTopBall,
            shouldGlow: shouldCelebrate,
          ),
        ),
      );
    }
    
    return widgets;
  }
}
