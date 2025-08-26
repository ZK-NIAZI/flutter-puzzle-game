import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/game_cubit.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/utils.dart';
import '../widgets/tube_widget.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GameCubit, GameState>(
      listener: (context, state) {
        if (state.status == GameStatus.solved) {
          _showVictoryDialog(context);
        }
        
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state.status == GameStatus.loading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: AppTheme.backgroundGradient,
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildAppBar(context, state),
                  _buildGameStats(context, state),
                  _buildGameBoard(context, state),
                  _buildBottomControls(context, state),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context, GameState state) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded),
            style: IconButton.styleFrom(
              backgroundColor: AppTheme.surfaceColor,
              foregroundColor: AppTheme.textPrimary,
              elevation: 2,
            ),
          ),
          
          const Spacer(),
          
          Text(
            'Ball Sort Puzzle',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const Spacer(),
          
          IconButton(
            onPressed: state.isPlaying 
                ? () => context.read<GameCubit>().pauseGame()
                : () => context.read<GameCubit>().resumeGame(),
            icon: Icon(state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
            style: IconButton.styleFrom(
              backgroundColor: AppTheme.surfaceColor,
              foregroundColor: AppTheme.textPrimary,
              elevation: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameStats(BuildContext context, GameState state) {
    final cubit = context.read<GameCubit>();
    final bestScore = cubit.getBestScore();
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacing16),
      padding: const EdgeInsets.all(AppTheme.spacing16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.largeRadius),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          _buildStatCard(
            context,
            'Time',
            formatTime(state.elapsedSeconds),
            Icons.timer_rounded,
            AppTheme.primaryColor,
          ),
          
          SizedBox(width: AppTheme.spacing12),
          
          _buildStatCard(
            context,
            'Moves',
            state.moves.toString(),
            Icons.swap_vert_rounded,
            AppTheme.secondaryColor,
          ),
          
          SizedBox(width: AppTheme.spacing12),
          
          _buildStatCard(
            context,
            'Hints',
            state.hintsLeft.toString(),
            Icons.lightbulb_rounded,
            AppTheme.warningColor,
          ),
          
          if (bestScore != null) ...[
            SizedBox(width: AppTheme.spacing12),
            _buildStatCard(
              context,
              'Best',
              '${bestScore['moves']}/${formatTime(bestScore['time']!)}',
              Icons.star_rounded,
              AppTheme.successColor,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacing8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppTheme.smallRadius),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            SizedBox(height: AppTheme.spacing4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameBoard(BuildContext context, GameState state) {
    final config = context.read<GameCubit>().config;
    
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacing8, 
          vertical: AppTheme.spacing12,
        ),
        child: Center(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: IntrinsicHeight(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(
                  state.tubes.length,
                  (index) {
                    final isHinted = state.currentHint != null &&
                        (state.currentHint!['from'] == index ||
                         state.currentHint!['to'] == index);
                    
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacing4),
                      child: TubeWidget(
                        index: index,
                        config: config,
                        balls: state.tubes[index],
                        isSelected: state.selectedTube == index,
                        shouldShake: state.lastInvalidTarget == index,
                        shouldCelebrate: state.lastCelebratedTube == index,
                        isHinted: isHinted,
                        onTap: () => context.read<GameCubit>().selectTube(index),
                      ).animate(delay: (index * 100).ms)
                       .fadeIn(duration: 600.ms)
                       .slideY(begin: 0.5, end: 0),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls(BuildContext context, GameState state) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing16),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: state.canUndo
                  ? () => context.read<GameCubit>().undoMove()
                  : null,
              icon: const Icon(Icons.undo_rounded),
              label: Text('Undo${state.canUndo ? ' (${state.undoStack.length})' : ''}'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.surfaceColor,
                foregroundColor: AppTheme.textPrimary,
                padding: const EdgeInsets.all(AppTheme.spacing12),
              ),
            ),
          ),
          
          SizedBox(width: AppTheme.spacing12),
          
          Expanded(
            child: ElevatedButton.icon(
              onPressed: state.hintsLeft > 0
                  ? () => context.read<GameCubit>().useHint()
                  : null,
              icon: const Icon(Icons.lightbulb_rounded),
              label: Text('Hint (${state.hintsLeft})'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.warningColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(AppTheme.spacing12),
              ),
            ),
          ),
          
          SizedBox(width: AppTheme.spacing12),
          
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _showRestartDialog(context),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Restart'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(AppTheme.spacing12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showVictoryDialog(BuildContext context) {
    final cubit = context.read<GameCubit>();
    final currentState = cubit.state;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.xLargeRadius),
        ),
        title: Row(
          children: [
            Icon(Icons.celebration_rounded, color: AppTheme.successColor),
            SizedBox(width: AppTheme.spacing8),
            Text('Congratulations!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'You solved the puzzle!',
              style: Theme.of(dialogContext).textTheme.titleMedium,
            ),
            SizedBox(height: AppTheme.spacing16),
            Container(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Time:', style: Theme.of(dialogContext).textTheme.bodyMedium),
                      Text(
                        formatTime(currentState.elapsedSeconds),
                        style: Theme.of(dialogContext).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppTheme.spacing8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Moves:', style: Theme.of(dialogContext).textTheme.bodyMedium),
                      Text(
                        currentState.moves.toString(),
                        style: Theme.of(dialogContext).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(); // Close dialog
              Navigator.of(context).pop(); // Return to home
            },
            child: const Text('Home'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(); // Close dialog
              cubit.restartGame();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }

  void _showRestartDialog(BuildContext context) {
    final cubit = context.read<GameCubit>();
    
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.xLargeRadius),
        ),
        title: const Text('Restart Game'),
        content: const Text('Are you sure you want to restart? Your current progress will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              cubit.restartGame();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Restart'),
          ),
        ],
      ),
    );
  }
}
