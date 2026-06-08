# Phase 3 Economy and Reward Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add reusable economy and reward services, then grant level-complete rewards in the demo flow.

**Architecture:** Keep economy state in `core/economy`, reward logic in `core/reward`, and persistence behind existing `LocalStorage`. Home receives services and displays the resulting wallet balance without embedding reward calculation.

**Tech Stack:** Flutter, Dart, `flutter_test`.

---

### Task 1: Economy Models and Services

**Files:**
- Create: `lib/core/economy/currency_type.dart`
- Create: `lib/core/economy/wallet.dart`
- Create: `lib/core/economy/wallet_service.dart`
- Create: `lib/core/economy/booster_type.dart`
- Create: `lib/core/economy/booster_inventory.dart`
- Create: `lib/core/economy/booster_service.dart`
- Test: `test/core/economy/wallet_test.dart`
- Test: `test/core/economy/wallet_service_test.dart`
- Test: `test/core/economy/booster_service_test.dart`

Steps:

- [ ] Write failing tests for wallet math, wallet persistence, and booster persistence.
- [ ] Run targeted tests and verify missing-file failures.
- [ ] Implement economy files.
- [ ] Run targeted economy tests and verify they pass.

### Task 2: Reward Models and Services

**Files:**
- Create: `lib/core/reward/reward_type.dart`
- Create: `lib/core/reward/reward.dart`
- Create: `lib/core/reward/reward_service.dart`
- Create: `lib/core/reward/level_reward_calculator.dart`
- Test: `test/core/reward/reward_service_test.dart`
- Test: `test/core/reward/level_reward_calculator_test.dart`

Steps:

- [ ] Write failing tests for reward granting and level reward calculation.
- [ ] Run targeted tests and verify missing-file failures.
- [ ] Implement reward files.
- [ ] Run targeted reward tests and verify they pass.

### Task 3: Demo Integration

**Files:**
- Modify: `lib/app.dart`
- Modify: `lib/features/home/home_page.dart`
- Modify: `lib/games/demo/demo_game_controller.dart`
- Modify: `test/widget_test.dart`

Steps:

- [ ] Write failing widget test proving level complete grants and displays coins.
- [ ] Add demo level reward config.
- [ ] Inject wallet, booster, and reward services into Home.
- [ ] Grant rewards on level complete and refresh wallet UI.
- [ ] Run widget tests and verify they pass.

### Task 4: Verification

**Files:**
- Modify: formatter-touched files.

Steps:

- [ ] Run `dart format lib test`.
- [ ] Run `flutter test`.
- [ ] Run `flutter analyze`.
- [ ] Run `git diff --check`.
- [ ] Commit local Phase 3 work without staging untracked `plan_core_game.md`.

