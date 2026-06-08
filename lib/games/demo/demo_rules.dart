import '../../core/gameplay/game_rules.dart';
import '../../core/gameplay/level_config.dart';
import 'demo_move.dart';
import 'demo_state.dart';

class DemoRules extends GameRules<DemoState, DemoMove> {
  const DemoRules();

  @override
  DemoState createInitialState(LevelConfig level) {
    return DemoState(
      score: 0,
      moves: 0,
      targetScore: level.data['targetScore'] as int,
    );
  }

  @override
  bool canMove(DemoState state, DemoMove move) => move.points > 0;

  @override
  DemoState applyMove(DemoState state, DemoMove move) {
    return DemoState(
      score: state.score + move.points,
      moves: state.moves + 1,
      targetScore: state.targetScore,
    );
  }

  @override
  bool isWin(DemoState state) => state.score >= state.targetScore;

  @override
  bool isLose(DemoState state) => false;

  @override
  int calculateScore(DemoState state) => state.score;
}
