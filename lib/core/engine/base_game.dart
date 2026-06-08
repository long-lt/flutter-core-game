import 'package:flame/game.dart';

import '../gameplay/game_controller.dart';
import '../gameplay/move_result.dart';
import 'game_lifecycle.dart';
import 'game_scene.dart';

class BaseGame<TState, TMove> extends FlameGame implements GameLifecycle {
  final GameController<TState, TMove> controller;
  GameScene _scene;

  BaseGame({required this.controller})
    : _scene = GameScene.fromPlayState(controller.playState);

  GameScene get scene => _scene;

  MoveResult<TState> handleMove(TMove move) {
    final result = controller.handleMove(move);
    _syncScene();
    return result;
  }

  @override
  void onStart() {
    controller.start();
    _syncScene();
  }

  @override
  void onPause() {
    controller.pause();
    _syncScene();
  }

  @override
  void onResume() {
    controller.resume();
    _syncScene();
  }

  @override
  void onExit() {
    controller.exit();
    _syncScene();
  }

  void _syncScene() {
    _scene = GameScene.fromPlayState(controller.playState);
  }
}
