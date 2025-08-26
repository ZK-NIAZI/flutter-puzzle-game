import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

class GameCubit extends Cubit<GameState> {
  final GameConfig config;
  final SharedPreferences _prefs;
  Timer? _timer;
  final math.Random _random = math.Random();

  static const String _savePrefix = 'ballsort_saved_';
  static const String _bestPrefix = 'ballsort_best_';

  GameCubit(this.config, this._prefs) : super(const GameState(tubes: [])) {
    _initializeGame();
  }

  Future<void> _initializeGame() async {
    emit(state.copyWith(status: GameStatus.loading));
    
    try {
      // Try to load saved game
      final savedState = await _loadSavedGame();
      if (savedState != null) {
        emit(savedState);
        if (savedState.isPlaying) {
          _startTimer();
        }
      } else {
        // Create new game
        _createNewGame();
      }
    } catch (e) {
      emit(state.copyWith(
        status: GameStatus.error,
        errorMessage: 'Failed to initialize game: $e',
      ));
    }
  }

  void _createNewGame() {
    final solvedTubes = _generateSolvedBoard();
    final shuffledTubes = _shuffleBoard(solvedTubes);
    
    emit(GameState(
      tubes: shuffledTubes,
      status: GameStatus.initial,
      hintsLeft: 3,
    ));
    
    _saveGame();
  }

  List<List<int>> _generateSolvedBoard() {
    final tubes = <List<int>>[];
    
    // Create tubes with uniform colors
    for (int colorId = 0; colorId < config.numberOfColors; colorId++) {
      tubes.add(List<int>.filled(config.ballsPerColor, colorId));
    }
    
    // Add empty tubes
    final emptyTubes = config.numberOfTubes - config.numberOfColors;
    for (int i = 0; i < emptyTubes; i++) {
      tubes.add(<int>[]);
    }
    
    return tubes;
  }

  List<List<int>> _shuffleBoard(List<List<int>> solvedTubes) {
    final tubes = solvedTubes.map((t) => List<int>.from(t)).toList();
    int lastFrom = -1, lastTo = -1;
    
    // Perform random valid moves to shuffle
    for (int i = 0; i < 300; i++) {
      final possibleMoves = _getPossibleMoves(tubes);
      if (possibleMoves.isEmpty) break;
      
      // Filter out immediate reversals
      final filteredMoves = possibleMoves.where((move) {
        return !(lastFrom == move['to'] && lastTo == move['from']);
      }).toList();
      
      if (filteredMoves.isEmpty) break;
      
      final move = filteredMoves[_random.nextInt(filteredMoves.length)];
      final from = move['from']!;
      final to = move['to']!;
      
      final ball = tubes[from].removeLast();
      tubes[to].add(ball);
      
      lastFrom = from;
      lastTo = to;
    }
    
    return tubes;
  }

  List<Map<String, int>> _getPossibleMoves(List<List<int>> tubes) {
    final moves = <Map<String, int>>[];
    
    for (int from = 0; from < tubes.length; from++) {
      if (tubes[from].isEmpty) continue;
      
      final topBall = tubes[from].last;
      
      for (int to = 0; to < tubes.length; to++) {
        if (from == to) continue;
        if (tubes[to].length >= config.ballsPerColor) continue;
        if (tubes[to].isEmpty || tubes[to].last == topBall) {
          moves.add({'from': from, 'to': to});
        }
      }
    }
    
    return moves;
  }

  bool _canMove(int from, int to) {
    if (from == to) return false;
    
    final fromTube = state.tubes[from];
    final toTube = state.tubes[to];
    
    if (fromTube.isEmpty) return false;
    if (toTube.length >= config.ballsPerColor) return false;
    if (toTube.isEmpty) return true;
    
    return fromTube.last == toTube.last;
  }

  bool _isSolved(List<List<int>> tubes) {
    for (final tube in tubes) {
      if (tube.isEmpty) continue;
      
      final expectedColor = tube.first;
      if (tube.length != config.ballsPerColor) return false;
      if (!tube.every((ball) => ball == expectedColor)) return false;
    }
    return true;
  }

  void selectTube(int tubeIndex) {
    if (state.status != GameStatus.playing && state.status != GameStatus.initial) return;
    
    final currentSelected = state.selectedTube;
    
    if (currentSelected == null) {
      // Select tube if it has balls
      if (state.tubes[tubeIndex].isNotEmpty) {
        emit(state.copyWith(
          selectedTube: tubeIndex,
          status: GameStatus.playing,
        ));
      }
    } else if (currentSelected == tubeIndex) {
      // Deselect
      emit(state.copyWith(clearSelectedTube: true));
    } else {
      // Try to move
      moveSelectedTo(tubeIndex);
    }
  }

  void moveSelectedTo(int targetIndex) {
    final selectedIndex = state.selectedTube;
    if (selectedIndex == null) return;
    
    if (!_canMove(selectedIndex, targetIndex)) {
      // Invalid move - trigger shake animation
      emit(state.copyWith(
        lastInvalidTarget: targetIndex,
        clearSelectedTube: true,
      ));
      
      // Clear animation trigger after a short delay
      Future.delayed(const Duration(milliseconds: 100), () {
        if (!isClosed) {
          emit(state.copyWith(lastInvalidTarget: -1));
        }
      });
      return;
    }
    
    // Valid move - execute it
    final newTubes = state.tubes.map((t) => List<int>.from(t)).toList();
    final ball = newTubes[selectedIndex].removeLast();
    newTubes[targetIndex].add(ball);
    
    // Save current state to undo stack
    final newUndoStack = List<List<List<int>>>.from(state.undoStack);
    newUndoStack.add(state.tubes.map((t) => List<int>.from(t)).toList());
    if (newUndoStack.length > 100) {
      newUndoStack.removeAt(0);
    }
    
    // Check for celebration (completed tube)
    int celebratedTube = -1;
    final targetTube = newTubes[targetIndex];
    if (targetTube.length == config.ballsPerColor && 
        targetTube.every((ball) => ball == targetTube.first)) {
      celebratedTube = targetIndex;
    }
    
    final isSolved = _isSolved(newTubes);
    final newStatus = isSolved ? GameStatus.solved : GameStatus.playing;
    
    emit(state.copyWith(
      tubes: newTubes,
      moves: state.moves + 1,
      clearSelectedTube: true,
      undoStack: newUndoStack,
      lastCelebratedTube: celebratedTube,
      status: newStatus,
    ));
    
    if (isSolved) {
      _stopTimer();
      _saveBestScore();
    } else {
      _startTimer();
    }
    
    _saveGame();
    
    // Clear celebration animation after delay
    if (celebratedTube != -1) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!isClosed) {
          emit(state.copyWith(lastCelebratedTube: -1));
        }
      });
    }
  }

  void undoMove() {
    if (!state.canUndo) return;
    
    final previousTubes = state.undoStack.last;
    final newUndoStack = List<List<List<int>>>.from(state.undoStack);
    newUndoStack.removeLast();
    
    emit(state.copyWith(
      tubes: previousTubes.map((t) => List<int>.from(t)).toList(),
      moves: math.max(0, state.moves - 1),
      undoStack: newUndoStack,
      clearSelectedTube: true,
      status: GameStatus.playing,
    ));
    
    _saveGame();
  }

  void restartGame() {
    _stopTimer();
    _createNewGame();
  }

  void pauseGame() {
    if (state.isPlaying) {
      _stopTimer();
      emit(state.copyWith(status: GameStatus.paused));
    }
  }

  void resumeGame() {
    if (state.status == GameStatus.paused) {
      _startTimer();
      emit(state.copyWith(status: GameStatus.playing));
    }
  }

  Map<String, int>? getHint() {
    if (state.hintsLeft <= 0) return null;
    
    final possibleMoves = _getPossibleMoves(state.tubes);
    return possibleMoves.isNotEmpty ? possibleMoves.first : null;
  }

  void useHint() {
    if (state.hintsLeft <= 0) return;
    
    final hint = getHint();
    if (hint != null) {
      emit(state.copyWith(
        hintsLeft: state.hintsLeft - 1,
        currentHint: hint,
      ));
      
      _saveGame();
      
      // Clear hint after showing it
      Future.delayed(const Duration(seconds: 2), () {
        if (!isClosed) {
          emit(state.copyWith(clearCurrentHint: true));
        }
      });
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!isClosed && state.isPlaying) {
        emit(state.copyWith(elapsedSeconds: state.elapsedSeconds + 1));
        
        // Save periodically
        if (state.elapsedSeconds % 10 == 0) {
          _saveGame();
        }
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _saveGame() async {
    try {
      final key = '$_savePrefix${config.saveKey}';
      final jsonString = jsonEncode(state.toJson());
      await _prefs.setString(key, jsonString);
    } catch (e) {
      // Handle save error silently
    }
  }

  Future<GameState?> _loadSavedGame() async {
    try {
      final key = '$_savePrefix${config.saveKey}';
      final jsonString = _prefs.getString(key);
      if (jsonString != null) {
        final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
        return GameState.fromJson(jsonData);
      }
    } catch (e) {
      // Handle load error silently
    }
    return null;
  }

  Future<void> _saveBestScore() async {
    try {
      final baseKey = '$_bestPrefix${config.saveKey}';
      final movesKey = '${baseKey}_moves';
      final timeKey = '${baseKey}_time';
      
      final currentBestMoves = _prefs.getInt(movesKey);
      final currentBestTime = _prefs.getInt(timeKey);
      
      bool shouldSave = false;
      
      if (currentBestMoves == null || state.moves < currentBestMoves) {
        shouldSave = true;
      } else if (state.moves == currentBestMoves && 
                 (currentBestTime == null || state.elapsedSeconds < currentBestTime)) {
        shouldSave = true;
      }
      
      if (shouldSave) {
        await _prefs.setInt(movesKey, state.moves);
        await _prefs.setInt(timeKey, state.elapsedSeconds);
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Map<String, int>? getBestScore() {
    try {
      final baseKey = '$_bestPrefix${config.saveKey}';
      final moves = _prefs.getInt('${baseKey}_moves');
      final time = _prefs.getInt('${baseKey}_time');
      
      if (moves != null && time != null) {
        return {'moves': moves, 'time': time};
      }
    } catch (e) {
      // Handle error silently
    }
    return null;
  }

  Future<void> clearSavedGame() async {
    try {
      final key = '$_savePrefix${config.saveKey}';
      await _prefs.remove(key);
    } catch (e) {
      // Handle error silently
    }
  }

  @override
  Future<void> close() {
    _stopTimer();
    return super.close();
  }
}
