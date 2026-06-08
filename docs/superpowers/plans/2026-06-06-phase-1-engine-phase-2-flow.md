# Phase 1 Engine and Phase 2 Flow Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Finish the planned Phase 1 engine foundation with Flame and add Phase 2 level/progress/result flow primitives.

**Architecture:** Keep rules and controllers pure Dart, put Flame-specific behavior in `core/engine`, persistence in `core/storage`, and reusable result UI in `core/ui`. The demo game exercises the new core without making core depend on demo code.

**Tech Stack:** Flutter, Dart, Flame, `flutter_test`.

---

### Task 1: Flame Engine Foundation

**Files:**
- Modify: `pubspec.yaml`
- Create: `lib/core/engine/base_game.dart`
- Create: `lib/core/engine/game_scene.dart`
- Create: `lib/core/engine/game_state.dart`
- Create: `lib/core/engine/input_controller.dart`
- Create: `lib/core/engine/animation_controller.dart`
- Modify: `lib/core/engine/game_lifecycle.dart`
- Modify: `lib/core/engine/game_play_state.dart`
- Modify: `lib/core/gameplay/game_controller.dart`
- Test: `test/core/engine/game_scene_test.dart`
- Test: `test/core/engine/base_game_test.dart`
- Test: `test/core/gameplay/game_controller_test.dart`

Steps:

- [ ] Write failing tests for game scene mapping, controller pause/resume, and `BaseGame` lifecycle.
- [ ] Run the targeted tests and verify they fail because Flame/new engine files are missing.
- [ ] Add Flame dependency with `flutter pub add flame`.
- [ ] Implement engine files and controller state changes.
- [ ] Run targeted engine/gameplay tests and verify they pass.

### Task 2: Progress Storage and Level Manager

**Files:**
- Create: `lib/core/storage/progress_storage.dart`
- Create: `lib/core/gameplay/level_manager.dart`
- Test: `test/core/storage/progress_storage_test.dart`
- Test: `test/core/gameplay/level_manager_test.dart`

Steps:

- [ ] Write failing tests for saving current/completed levels.
- [ ] Write failing tests for loading level manager progress and completing the current level.
- [ ] Run targeted tests and verify they fail because files are missing.
- [ ] Implement `ProgressStorage`.
- [ ] Implement `LevelManager`.
- [ ] Run targeted storage/gameplay tests and verify they pass.

### Task 3: Result Dialog and Demo Flow

**Files:**
- Create: `lib/core/ui/level_result_dialog.dart`
- Modify: `lib/features/home/home_page.dart`
- Modify: `lib/app.dart`
- Test: `test/core/ui/level_result_dialog_test.dart`
- Test: `test/widget_test.dart`

Steps:

- [ ] Write failing widget tests for the reusable result dialog.
- [ ] Extend Home widget test to win the demo level and see the result dialog.
- [ ] Run targeted widget tests and verify they fail because the dialog/integration is missing.
- [ ] Implement `LevelResultDialog`.
- [ ] Wire Home through `ProgressStorage` and `LevelManager`.
- [ ] Run targeted widget tests and verify they pass.

### Task 4: Verification and Review

**Files:**
- Modify: files touched by formatter.

Steps:

- [ ] Run `dart format lib test`.
- [ ] Run `flutter test`.
- [ ] Run `flutter analyze`.
- [ ] Review `git diff --stat` and `git diff --check`.
- [ ] Commit implementation while leaving untracked `plan_core_game.md` untouched.

