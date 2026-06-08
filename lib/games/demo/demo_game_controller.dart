import '../../core/gameplay/game_controller.dart';
import '../../core/gameplay/level_config.dart';
import 'demo_move.dart';
import 'demo_rules.dart';
import 'demo_state.dart';

class DemoGameController extends GameController<DemoState, DemoMove> {
  static const levels = [
    LevelConfig(
      id: 'demo_001',
      gameId: 'demo',
      levelNumber: 1,
      difficulty: 1,
      data: {
        'targetScore': 5,
        'rewards': [
          {'type': 'currency', 'currency': 'coin', 'amount': 25},
        ],
      },
    ),
    LevelConfig(
      id: 'demo_002',
      gameId: 'demo',
      levelNumber: 2,
      difficulty: 1,
      data: {'targetScore': 7},
    ),
  ];

  DemoGameController({LevelConfig? level})
    : super(rules: const DemoRules(), level: level ?? levels.first);
}
