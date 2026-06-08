# Phase 3 Economy and Reward Design

## Goal

Add the first reusable economy and reward foundation so level-complete flow can grant real rewards through core services instead of hard-coded UI state.

## Scope

This phase includes:

- Currency model for coin, gem, and energy.
- Immutable wallet model with JSON serialization.
- Wallet service backed by the existing `LocalStorage` interface.
- Booster inventory and booster service for hint, undo, shuffle, and extra slot counts.
- Reward model and reward service that grants currency and booster rewards.
- Level reward calculator that reads reward config from `LevelConfig.data` and falls back to a simple coin formula.
- Home demo integration that grants coin on level complete and displays wallet balance.

This phase does not include a shop, chest UI, daily reward UI, ads, Firebase, or Hive. Those remain later slices.

## Architecture

`core/economy` owns wallet and inventory state. `core/reward` owns reward definitions and reward application. `features/home` consumes those services but does not calculate reward values directly.

Dependency direction:

```txt
features/home -> core/reward -> core/economy -> core/storage
features/home -> core/gameplay
```

Game rules remain independent from economy and rewards. A game can win or lose without knowing how rewards are granted.

## Data Flow

On level complete:

```txt
GameController reports win
  -> LevelRewardCalculator creates rewards
  -> RewardService grants rewards
  -> WalletService / BoosterService persist updated balances
  -> Home updates wallet and result dialog copy
```

## Testing Strategy

- Unit tests for wallet math and JSON serialization.
- Unit tests for wallet persistence and spending behavior.
- Unit tests for booster inventory persistence.
- Unit tests for reward service granting currency and boosters.
- Unit tests for level reward calculator configured and fallback rewards.
- Widget test proving the demo level-complete flow grants and displays coins.

Completion requires `dart format lib test`, `flutter test`, and `flutter analyze`.

