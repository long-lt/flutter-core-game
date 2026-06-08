import '../storage/progress_storage.dart';
import 'level_config.dart';

class LevelManager {
  final ProgressStorage progressStorage;
  final List<LevelConfig> levels;

  int _currentIndex = 0;
  bool _loaded = false;

  LevelManager({
    required List<LevelConfig> levels,
    required this.progressStorage,
  }) : levels = List<LevelConfig>.unmodifiable(
         [...levels]..sort((a, b) => a.levelNumber.compareTo(b.levelNumber)),
       ) {
    if (levels.isEmpty) {
      throw ArgumentError.value(levels, 'levels', 'Must not be empty');
    }
  }

  LevelConfig get currentLevel => levels[_currentIndex];

  int get currentLevelNumber => currentLevel.levelNumber;

  bool get hasNextLevel => _currentIndex < levels.length - 1;

  bool get isLoaded => _loaded;

  Future<void> load() async {
    final snapshot = await progressStorage.readProgress(
      defaultLevelNumber: levels.first.levelNumber,
    );
    final savedIndex = levels.indexWhere(
      (level) => level.levelNumber == snapshot.currentLevelNumber,
    );
    _currentIndex = savedIndex == -1 ? 0 : savedIndex;
    _loaded = true;
  }

  Future<void> completeCurrentLevel() async {
    await progressStorage.markLevelCompleted(currentLevel.id);

    if (hasNextLevel) {
      _currentIndex += 1;
    }

    await progressStorage.saveCurrentLevel(currentLevel.levelNumber);
  }
}
