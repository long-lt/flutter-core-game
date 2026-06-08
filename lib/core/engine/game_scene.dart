import 'game_play_state.dart';

enum GameSceneType { loading, playing, paused, result }

class GameScene {
  final GameSceneType type;
  final GamePlayState playState;

  const GameScene._({required this.type, required this.playState});

  const GameScene.loading()
    : this._(type: GameSceneType.loading, playState: GamePlayState.idle);

  const GameScene.playing()
    : this._(type: GameSceneType.playing, playState: GamePlayState.playing);

  const GameScene.paused()
    : this._(type: GameSceneType.paused, playState: GamePlayState.paused);

  factory GameScene.result(GamePlayState playState) {
    assert(playState == GamePlayState.win || playState == GamePlayState.lose);
    return GameScene._(type: GameSceneType.result, playState: playState);
  }

  factory GameScene.fromPlayState(GamePlayState playState) {
    return switch (playState) {
      GamePlayState.idle => const GameScene.loading(),
      GamePlayState.playing => const GameScene.playing(),
      GamePlayState.paused => const GameScene.paused(),
      GamePlayState.win || GamePlayState.lose => GameScene.result(playState),
    };
  }

  bool get isResult => type == GameSceneType.result;

  bool get isTerminal => playState.isTerminal;
}
