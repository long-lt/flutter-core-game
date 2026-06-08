import '../economy/booster_type.dart';
import '../economy/currency_type.dart';
import 'reward_type.dart';

class Reward {
  final RewardType type;
  final int amount;
  final CurrencyType? currencyType;
  final BoosterType? boosterType;
  final String? itemId;

  Reward({
    required this.type,
    required this.amount,
    this.currencyType,
    this.boosterType,
    this.itemId,
  }) {
    if (amount < 0) {
      throw ArgumentError.value(amount, 'amount', 'Must not be negative');
    }
    if (type == RewardType.currency && currencyType == null) {
      throw ArgumentError.value(this, 'reward', 'Missing currency type');
    }
    if (type == RewardType.booster && boosterType == null) {
      throw ArgumentError.value(this, 'reward', 'Missing booster type');
    }
  }

  const Reward.currency({required CurrencyType type, required this.amount})
    : type = RewardType.currency,
      currencyType = type,
      boosterType = null,
      itemId = null,
      assert(amount >= 0);

  const Reward.booster({required BoosterType type, required this.amount})
    : type = RewardType.booster,
      boosterType = type,
      currencyType = null,
      itemId = null,
      assert(amount >= 0);

  factory Reward.fromJson(Map<String, dynamic> json) {
    final rewardType = RewardType.values.byName(json['type'] as String);
    final amount = json['amount'] as int;

    return switch (rewardType) {
      RewardType.currency => Reward.currency(
        type: CurrencyType.values.byName(json['currency'] as String),
        amount: amount,
      ),
      RewardType.booster => Reward.booster(
        type: BoosterType.values.byName(json['booster'] as String),
        amount: amount,
      ),
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'amount': amount,
      if (currencyType != null) 'currency': currencyType!.key,
      if (boosterType != null) 'booster': boosterType!.key,
      if (itemId != null) 'itemId': itemId,
    };
  }
}
