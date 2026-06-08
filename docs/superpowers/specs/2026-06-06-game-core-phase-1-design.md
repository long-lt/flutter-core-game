# Game Core Phase 1 Design

## Goal

Build the first reusable Flutter game-core foundation in an empty workspace. This phase creates a runnable app, a reusable gameplay core, mock infrastructure services, and tests that prove the core can run a simple demo game loop.

## Scope

This phase includes:

- Flutter app scaffold for Android, iOS, and Web.
- `lib/core` modules for engine, gameplay, storage, audio, and analytics.
- `lib/features/home` with a simple Home screen and Play Demo flow.
- `lib/games/demo` with a minimal counter-style demo game that exercises the core rules/controller contract.
- Unit and widget tests for the reusable core and Home flow.

This phase does not include real Flame rendering, Hive persistence, Firebase, Google Mobile Ads, or a production Card Sort Puzzle. Those are later phases after the rules/controller boundaries are stable.

## Architecture

The core is plain Dart where possible so rules, controllers, and services can be tested without Flutter widgets. Flutter is used for app shell and feature screens. Game-specific code depends on core interfaces, while core code does not import game modules.

The main dependency direction is:

```txt
features/home -> games/demo -> core/gameplay
features/home -> core/analytics
features/home -> core/audio
features/home -> core/storage
```

## Core Modules

`core/gameplay` owns the reusable business contracts:

- `GameRules<TState, TMove>` defines initial state, move validation, move application, win/lose checks, and score calculation.
- `LevelConfig` stores common level metadata and JSON-like level data.
- `MoveResult<TState>` describes accepted/rejected moves plus resulting state and terminal status.
- `GameController<TState, TMove>` applies rules and exposes `start`, `handleMove`, and `restart`.

`core/engine` owns app-level game scene/lifecycle types:

- `GamePlayState` describes idle, playing, paused, win, and lose.
- `GameCommand` describes shared commands such as undo, hint, shuffle, and restart.
- `GameLifecycle` defines start/pause/resume/exit hooks.

`core/storage`, `core/audio`, and `core/analytics` expose interfaces plus memory/mock implementations so the app can run before Hive/Firebase/audio packages are added.

## Demo Game

The demo game is intentionally simple. A level defines a `targetScore`. The demo state has `score`, `moves`, and `targetScore`. A move adds a positive amount to the score. The game wins when score reaches the target. Negative or zero moves are rejected.

This demo is not a product game. It exists to prove that new games can plug rules into the core without changing core code.

## UI Flow

The app opens to Home. Home shows a compact title, a Play Demo button, a visible score/status area after play starts, and buttons for adding points and restarting. UI events call the demo controller. The screen logs analytics events and plays mock audio through interfaces.

## Testing Strategy

Tests are written before implementation:

- Unit test `LevelConfig.fromJson` and `toJson`.
- Unit test `GameController` start, accepted move, rejected move, win, and restart behavior using demo rules.
- Unit test memory storage read/write/remove behavior.
- Widget test Home renders and can start the demo game.

Passing `flutter test` is the completion gate for this phase. `flutter analyze` is also run before final reporting.

