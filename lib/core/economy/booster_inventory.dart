import 'booster_type.dart';

class BoosterInventory {
  final Map<BoosterType, int> counts;

  BoosterInventory([Map<BoosterType, int>? counts])
    : counts = Map<BoosterType, int>.unmodifiable({
        for (final type in BoosterType.values) type: counts?[type] ?? 0,
      });

  factory BoosterInventory.fromJson(Map<String, dynamic> json) {
    return BoosterInventory({
      for (final type in BoosterType.values) type: json[type.key] as int? ?? 0,
    });
  }

  int countOf(BoosterType type) => counts[type] ?? 0;

  bool canUse(BoosterType type) => countOf(type) > 0;

  BoosterInventory add(BoosterType type, int amount) {
    _validateAmount(amount);
    return _copyWith(type, countOf(type) + amount);
  }

  BoosterInventory use(BoosterType type) {
    if (!canUse(type)) {
      throw ArgumentError.value(type, 'type', 'No booster available');
    }
    return _copyWith(type, countOf(type) - 1);
  }

  Map<String, dynamic> toJson() {
    return {for (final type in BoosterType.values) type.key: countOf(type)};
  }

  BoosterInventory _copyWith(BoosterType type, int value) {
    return BoosterInventory({...counts, type: value});
  }

  void _validateAmount(int amount) {
    if (amount < 0) {
      throw ArgumentError.value(amount, 'amount', 'Must not be negative');
    }
  }
}
