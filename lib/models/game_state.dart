import 'dart:convert';
import 'package:equatable/equatable.dart';

enum GameStatus { 
  initial,
  loading, 
  playing, 
  paused, 
  solved, 
  error 
}

enum AnimationType { 
  none, 
  shake, 
  celebration,
  hint
}

class GameState extends Equatable {
  final List<List<int>> tubes;
  final int moves;
  final int elapsedSeconds;
  final int? selectedTube;
  final int hintsLeft;
  final GameStatus status;
  final List<List<List<int>>> undoStack;
  final int lastInvalidTarget;
  final int lastCelebratedTube;
  final String? errorMessage;
  final Map<String, int>? currentHint;

  const GameState({
    required this.tubes,
    this.moves = 0,
    this.elapsedSeconds = 0,
    this.selectedTube,
    this.hintsLeft = 3,
    this.status = GameStatus.initial,
    this.undoStack = const [],
    this.lastInvalidTarget = -1,
    this.lastCelebratedTube = -1,
    this.errorMessage,
    this.currentHint,
  });

  bool get isSolved => status == GameStatus.solved;
  bool get isPlaying => status == GameStatus.playing;
  bool get canUndo => undoStack.isNotEmpty;

  GameState copyWith({
    List<List<int>>? tubes,
    int? moves,
    int? elapsedSeconds,
    int? selectedTube,
    int? hintsLeft,
    GameStatus? status,
    List<List<List<int>>>? undoStack,
    int? lastInvalidTarget,
    int? lastCelebratedTube,
    String? errorMessage,
    Map<String, int>? currentHint,
    bool clearSelectedTube = false,
    bool clearErrorMessage = false,
    bool clearCurrentHint = false,
  }) {
    return GameState(
      tubes: tubes ?? this.tubes.map((t) => List<int>.from(t)).toList(),
      moves: moves ?? this.moves,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      selectedTube: clearSelectedTube ? null : (selectedTube ?? this.selectedTube),
      hintsLeft: hintsLeft ?? this.hintsLeft,
      status: status ?? this.status,
      undoStack: undoStack ?? List<List<List<int>>>.from(
        this.undoStack.map((s) => s.map((t) => List<int>.from(t)).toList())
      ),
      lastInvalidTarget: lastInvalidTarget ?? -1,
      lastCelebratedTube: lastCelebratedTube ?? -1,
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      currentHint: clearCurrentHint ? null : (currentHint ?? this.currentHint),
    );
  }

  Map<String, dynamic> toJson() => {
    'tubes': tubes,
    'moves': moves,
    'elapsedSeconds': elapsedSeconds,
    'selectedTube': selectedTube,
    'hintsLeft': hintsLeft,
    'status': status.name,
    'undoStack': undoStack,
  };

  factory GameState.fromJson(Map<String, dynamic> json) {
    List<List<int>> parseTubes(dynamic src) {
      return (src as List).map((e) => (e as List).map((x) => x as int).toList()).toList();
    }

    return GameState(
      tubes: parseTubes(json['tubes']),
      moves: json['moves'] ?? 0,
      elapsedSeconds: json['elapsedSeconds'] ?? 0,
      selectedTube: json['selectedTube'],
      hintsLeft: json['hintsLeft'] ?? 3,
      status: GameStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => GameStatus.initial,
      ),
      undoStack: (json['undoStack'] as List? ?? [])
          .map((s) => (s as List)
              .map((t) => (t as List).map((x) => x as int).toList())
              .toList())
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
    tubes,
    moves,
    elapsedSeconds,
    selectedTube,
    hintsLeft,
    status,
    undoStack,
    lastInvalidTarget,
    lastCelebratedTube,
    errorMessage,
    currentHint,
  ];
}
