import 'package:equatable/equatable.dart';

enum Difficulty { 
  easy('Easy', '4 colors, 6 tubes'), 
  medium('Medium', '5 colors, 7 tubes'), 
  hard('Hard', '6 colors, 8 tubes');

  const Difficulty(this.displayName, this.description);
  final String displayName;
  final String description;
}

class GameConfig extends Equatable {
  final int numberOfColors;
  final int ballsPerColor;
  final int numberOfTubes;
  final Difficulty difficulty;

  const GameConfig({
    required this.numberOfColors,
    required this.ballsPerColor,
    required this.numberOfTubes,
    required this.difficulty,
  });

  factory GameConfig.fromDifficulty(Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.easy:
        return GameConfig(
          numberOfColors: 4, 
          ballsPerColor: 4, 
          numberOfTubes: 6, 
          difficulty: difficulty,
        );
      case Difficulty.medium:
        return GameConfig(
          numberOfColors: 5, 
          ballsPerColor: 4, 
          numberOfTubes: 7, 
          difficulty: difficulty,
        );
      case Difficulty.hard:
        return GameConfig(
          numberOfColors: 6, 
          ballsPerColor: 4, 
          numberOfTubes: 8, 
          difficulty: difficulty,
        );
    }
  }

  String get saveKey => difficulty.name;

  @override
  List<Object> get props => [numberOfColors, ballsPerColor, numberOfTubes, difficulty];
}
