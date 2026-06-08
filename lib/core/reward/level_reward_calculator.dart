import '../economy/currency_type.dart';
import '../gameplay/level_config.dart';
import 'reward.dart';

class LevelRewardCalculator {
  const LevelRewardCalculator();

  List<Reward> calculate(LevelConfig level) {
    final configuredRewards = level.data['rewards'];
    if (configuredRewards is List) {
      return configuredRewards
          .cast<Map<String, dynamic>>()
          .map(Reward.fromJson)
          .toList(growable: false);
    }

    return [
      Reward.currency(
        type: CurrencyType.coin,
        amount: 10 + level.difficulty * 10,
      ),
    ];
  }
}
