import '../economy/booster_service.dart';
import '../economy/booster_type.dart';
import '../economy/currency_type.dart';
import '../economy/wallet_service.dart';
import 'reward.dart';
import 'reward_type.dart';

class RewardGrantSummary {
  final Map<CurrencyType, int> totalCurrency;
  final Map<BoosterType, int> totalBoosters;

  const RewardGrantSummary({
    required this.totalCurrency,
    required this.totalBoosters,
  });
}

class RewardService {
  final WalletService walletService;
  final BoosterService boosterService;

  const RewardService({
    required this.walletService,
    required this.boosterService,
  });

  Future<RewardGrantSummary> grantAll(List<Reward> rewards) async {
    final totalCurrency = <CurrencyType, int>{};
    final totalBoosters = <BoosterType, int>{};

    for (final reward in rewards) {
      switch (reward.type) {
        case RewardType.currency:
          final currency = reward.currencyType;
          if (currency == null) {
            throw ArgumentError.value(reward, 'reward', 'Missing currency');
          }
          await walletService.addCurrency(currency, reward.amount);
          totalCurrency[currency] =
              (totalCurrency[currency] ?? 0) + reward.amount;
        case RewardType.booster:
          final booster = reward.boosterType;
          if (booster == null) {
            throw ArgumentError.value(reward, 'reward', 'Missing booster');
          }
          await boosterService.addBooster(booster, reward.amount);
          totalBoosters[booster] =
              (totalBoosters[booster] ?? 0) + reward.amount;
      }
    }

    return RewardGrantSummary(
      totalCurrency: totalCurrency,
      totalBoosters: totalBoosters,
    );
  }
}
