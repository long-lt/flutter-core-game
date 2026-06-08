import 'dart:convert';

import 'local_storage.dart';

class ProgressSnapshot {
  final int currentLevelNumber;
  final Set<String> completedLevelIds;

  const ProgressSnapshot({
    required this.currentLevelNumber,
    required this.completedLevelIds,
  });

  bool isCompleted(String levelId) => completedLevelIds.contains(levelId);
}

class ProgressStorage {
  static const _currentLevelKey = 'progress.current_level';
  static const _completedLevelsKey = 'progress.completed_levels';

  final LocalStorage _storage;

  const ProgressStorage(this._storage);

  Future<ProgressSnapshot> readProgress({int defaultLevelNumber = 1}) async {
    final currentLevelNumber =
        await _storage.readInt(_currentLevelKey) ?? defaultLevelNumber;
    final completedJson = await _storage.readString(_completedLevelsKey);

    return ProgressSnapshot(
      currentLevelNumber: currentLevelNumber,
      completedLevelIds: _decodeCompletedLevels(completedJson),
    );
  }

  Future<void> saveCurrentLevel(int levelNumber) {
    return _storage.writeInt(_currentLevelKey, levelNumber);
  }

  Future<void> markLevelCompleted(String levelId) async {
    final snapshot = await readProgress();
    final completed = {...snapshot.completedLevelIds, levelId}.toList()..sort();
    await _storage.writeString(_completedLevelsKey, jsonEncode(completed));
  }

  Future<void> clear() async {
    await _storage.remove(_currentLevelKey);
    await _storage.remove(_completedLevelsKey);
  }

  Set<String> _decodeCompletedLevels(String? completedJson) {
    if (completedJson == null || completedJson.isEmpty) {
      return <String>{};
    }

    final decoded = jsonDecode(completedJson) as List<dynamic>;
    return decoded.cast<String>().toSet();
  }
}
