import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cubit/game_cubit.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/utils.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Difficulty _selectedDifficulty = Difficulty.medium;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacing20),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // App Title
                          Text(
                            'Ball Sort',
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              foreground: Paint()
                                ..shader = AppTheme.primaryGradient.createShader(
                                  const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0),
                                ),
                            ),
                          ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.3),
                          
                          SizedBox(height: AppTheme.spacing8),
                          
                          Text(
                            'Puzzle Master',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppTheme.textSecondary,
                              letterSpacing: 2.0,
                            ),
                          ).animate(delay: 200.ms).fadeIn(duration: 600.ms).slideY(begin: 0.3),
                          
                          SizedBox(height: AppTheme.spacing32 * 2),
                          
                          // Difficulty Selection
                          Card(
                            elevation: 8,
                            shadowColor: AppTheme.primaryColor.withOpacity(0.2),
                            child: Padding(
                              padding: const EdgeInsets.all(AppTheme.spacing24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Choose Difficulty',
                                    style: Theme.of(context).textTheme.headlineSmall,
                                  ),
                                  
                                  SizedBox(height: AppTheme.spacing20),
                                  
                                  // Difficulty Cards
                                  Row(
                                    children: Difficulty.values.map((difficulty) {
                                      return Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppTheme.spacing8,
                                          ),
                                          child: _DifficultyCard(
                                            difficulty: difficulty,
                                            isSelected: _selectedDifficulty == difficulty,
                                            onTap: () {
                                              setState(() {
                                                _selectedDifficulty = difficulty;
                                              });
                                            },
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  
                                  SizedBox(height: AppTheme.spacing24),
                                  
                                  // Start Button
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () => _startGame(context),
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.all(AppTheme.spacing16),
                                        backgroundColor: AppTheme.primaryColor,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
                                        ),
                                        elevation: 4,
                                        shadowColor: AppTheme.primaryColor.withOpacity(0.3),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.play_arrow_rounded, size: 28),
                                          SizedBox(width: AppTheme.spacing8),
                                          Text(
                                            'Start Game',
                                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ).animate(delay: 400.ms).fadeIn(duration: 600.ms).slideY(begin: 0.3),
                          
                          SizedBox(height: AppTheme.spacing32),
                          
                          // Instructions
                          Container(
                            padding: const EdgeInsets.all(AppTheme.spacing16),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceColor.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
                              border: Border.all(
                                color: AppTheme.primaryColor.withOpacity(0.2),
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  color: AppTheme.primaryColor,
                                  size: 32,
                                ),
                                SizedBox(height: AppTheme.spacing8),
                                Text(
                                  'How to Play',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: AppTheme.spacing8),
                                Text(
                                  'Sort balls by color into separate tubes. Tap a tube to select it, then tap another tube to move the top ball. You can only place a ball on an empty tube or on top of the same color.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ).animate(delay: 600.ms).fadeIn(duration: 600.ms),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _startGame(BuildContext context) async {
    final config = GameConfig.fromDifficulty(_selectedDifficulty);
    final prefs = await SharedPreferences.getInstance();
    
    if (!mounted) return;
    
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => BlocProvider(
          create: (context) => GameCubit(config, prefs),
          child: const GameScreen(),
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: animation.drive(
              Tween(begin: const Offset(1.0, 0.0), end: Offset.zero),
            ),
            child: child,
          );
        },
      ),
    );
  }
}

class _DifficultyCard extends StatelessWidget {
  final Difficulty difficulty;
  final bool isSelected;
  final VoidCallback onTap;

  const _DifficultyCard({
    required this.difficulty,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppTheme.normalAnimation,
        padding: const EdgeInsets.all(AppTheme.spacing12),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppTheme.primaryColor.withOpacity(0.1) 
              : AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
          border: Border.all(
            color: isSelected 
                ? AppTheme.primaryColor 
                : AppTheme.cardColor,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected 
              ? [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        child: Column(
          children: [
            Text(
              difficulty.displayName,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
              ),
            ),
            SizedBox(height: AppTheme.spacing4),
            Text(
              difficulty.description,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
