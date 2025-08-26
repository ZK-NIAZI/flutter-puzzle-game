String formatTime(int seconds) {
  final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
  final secs = (seconds % 60).toString().padLeft(2, '0');
  return '$minutes:$secs';
}

String formatMoves(int moves) {
  return moves.toString();
}

String getDifficultyDescription(String difficulty) {
  switch (difficulty.toLowerCase()) {
    case 'easy':
      return 'Perfect for beginners';
    case 'medium':
      return 'A good challenge';
    case 'hard':
      return 'For puzzle masters';
    default:
      return 'Unknown difficulty';
  }
}
