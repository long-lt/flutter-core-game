abstract class GameAnimationController {
  const GameAnimationController();

  Future<void> play(String animationId);
  void stop(String animationId);
}
