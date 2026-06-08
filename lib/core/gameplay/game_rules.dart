import 'level_config.dart';

abstract class GameRules<TState, TMove> {
  const GameRules();

  TState createInitialState(LevelConfig level);
  bool canMove(TState state, TMove move);
  TState applyMove(TState state, TMove move);
  bool isWin(TState state);
  bool isLose(TState state);
  int calculateScore(TState state);
}
