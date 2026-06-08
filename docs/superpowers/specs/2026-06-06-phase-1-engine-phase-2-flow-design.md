# Phase 1 Engine Completion and Phase 2 Flow Design

## Goal

Complete the missing Phase 1 engine foundation from `plan_core_game.md`, then add the first Phase 2 gameplay-flow primitives: level management, save progress, and a reusable result dialog.

## Scope

This work includes:

- Add Flame as the game engine dependency.
- Add `BaseGame` as the shared Flame base class for future game modules.
- Add `GameScene` and clearer lifecycle/play-state handling.
- Add small engine interfaces for input and animation so planned files exist without coupling to a specific game.
- Add `LevelManager` for ordered level flow.
- Add `ProgressStorage` on top of `LocalStorage`.
- Add `LevelResultDialog` for win/lose UI reuse.
- Wire the demo Home flow through the new level manager/progress/result dialog where practical.

This work does not build Card Sort, economy, reward, ads, Hive, Firebase, or production Flame components. Those remain later phases.

## Architecture

`core/gameplay` remains the business-rules layer. Game rules decide move validity, state transitions, win/lose, and score. `core/engine` owns Flame-specific lifecycle and scene concepts. `core/storage` owns persistence adapters. `core/ui` owns reusable Flutter widgets.

Dependency direction stays one way:

```txt
features/home -> games/demo -> core/gameplay
features/home -> core/ui
features/home -> core/storage
core/engine -> core/gameplay
```

Core gameplay must not import demo-game code.

## Phase 1 Details

`BaseGame<TState, TMove>` wraps a `GameController<TState, TMove>` and exposes lifecycle hooks: start, pause, resume, and exit. It extends Flame's `FlameGame`, but the rules/controller remain pure Dart and testable without rendering.

`GameScene` represents the current scene as loading, playing, paused, or result. Result scenes carry `GamePlayState.win` or `GamePlayState.lose`.

`GameController` gets explicit `playState`, `pause()`, and `resume()` behavior instead of relying only on `isPlaying`.

## Phase 2 Details

`ProgressStorage` stores current level and completed level IDs through the existing `LocalStorage` interface.

`LevelManager` loads saved progress, exposes current level, completes levels, writes progress, and advances to the next level when available.

`LevelResultDialog` is a reusable dialog widget for level complete/fail flows. The demo Home page shows it when the demo game reaches its target score.

## Testing Strategy

Use TDD for each slice:

- Engine tests for `GameScene`, `GameController` pause/resume/play-state, and `BaseGame` lifecycle.
- Storage tests for `ProgressStorage`.
- Gameplay tests for `LevelManager`.
- Widget tests for `LevelResultDialog` and the demo Home win flow.

Completion requires:

```bash
dart format lib test
flutter test
flutter analyze
```

