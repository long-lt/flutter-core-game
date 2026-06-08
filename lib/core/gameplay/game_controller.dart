import 'game_play_state.dart';
import 'game_rules.dart';
import 'level_config.dart';
import 'move_result.dart';

class GameController<TState, TMove> {
  final GameRules<TState, TMove> rules;
  final LevelConfig level;

  late TState _state;
  bool _hasStarted = false;
  GamePlayState _playState = GamePlayState.idle;

  GameController({required this.rules, required this.level});

  TState get state {
    if (!_hasStarted) {
      return start();
    }
    return _state;
  }

  bool get isPlaying => _playState.canAcceptMoves;

  GamePlayState get playState => _playState;

  TState start() {
    _state = rules.createInitialState(level);
    _hasStarted = true;
    _playState = GamePlayState.playing;
    return _state;
  }

  TState restart() => start();

  void pause() {
    if (_playState == GamePlayState.playing) {
      _playState = GamePlayState.paused;
    }
  }

  void resume() {
    if (_playState == GamePlayState.paused) {
      _playState = GamePlayState.playing;
    }
  }

  void exit() {
    _hasStarted = false;
    _playState = GamePlayState.idle;
  }

  MoveResult<TState> handleMove(TMove move) {
    final currentState = state;
    if (!isPlaying) {
      return MoveResult<TState>(
        accepted: false,
        state: currentState,
        score: rules.calculateScore(currentState),
        isWin: rules.isWin(currentState),
        isLose: rules.isLose(currentState),
        reason: 'Game is not playing',
      );
    }

    if (!rules.canMove(currentState, move)) {
      return MoveResult<TState>(
        accepted: false,
        state: currentState,
        score: rules.calculateScore(currentState),
        isWin: rules.isWin(currentState),
        isLose: rules.isLose(currentState),
        reason: 'Move rejected by rules',
      );
    }

    _state = rules.applyMove(currentState, move);
    final won = rules.isWin(_state);
    final lost = rules.isLose(_state);
    if (won) {
      _playState = GamePlayState.win;
    } else if (lost) {
      _playState = GamePlayState.lose;
    }

    return MoveResult<TState>(
      accepted: true,
      state: _state,
      score: rules.calculateScore(_state),
      isWin: won,
      isLose: lost,
    );
  }
}
