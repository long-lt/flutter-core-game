import 'package:flutter/material.dart';

import 'core/analytics/analytics_service.dart';
import 'core/audio/audio_service.dart';
import 'core/economy/booster_service.dart';
import 'core/economy/wallet_service.dart';
import 'core/reward/level_reward_calculator.dart';
import 'core/reward/reward_service.dart';
import 'core/storage/local_storage.dart';
import 'features/home/home_page.dart';

class CoreGameApp extends StatelessWidget {
  const CoreGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = MemoryLocalStorage();
    final walletService = WalletService(storage);
    final boosterService = BoosterService(storage);

    return MaterialApp(
      title: 'Core Game',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: HomePage(
        analytics: MemoryAnalyticsService(),
        audio: MemoryAudioService(),
        storage: storage,
        walletService: walletService,
        rewardService: RewardService(
          walletService: walletService,
          boosterService: boosterService,
        ),
        levelRewardCalculator: const LevelRewardCalculator(),
      ),
    );
  }
}
