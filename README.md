# Core Game

Reusable Flutter game-core foundation for casual, hyper-casual, puzzle, and card-style games.

## Phase 1

This first phase provides:

- A Flutter app shell with a Home screen.
- Pure Dart gameplay contracts in `lib/core/gameplay`.
- Engine command/state types in `lib/core/engine`.
- Memory-backed storage, audio, and analytics services.
- A minimal demo game under `lib/games/demo` that proves games can plug rules into the core.
- Unit and widget tests for the reusable core and demo flow.

## Verification

```bash
flutter test
flutter analyze
```
