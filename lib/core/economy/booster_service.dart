import 'dart:convert';

import '../storage/local_storage.dart';
import 'booster_inventory.dart';
import 'booster_type.dart';

class BoosterService {
  static const _inventoryKey = 'economy.boosters';

  final LocalStorage _storage;

  const BoosterService(this._storage);

  Future<BoosterInventory> readInventory() async {
    final json = await _storage.readString(_inventoryKey);
    if (json == null || json.isEmpty) {
      return BoosterInventory();
    }

    return BoosterInventory.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  Future<void> saveInventory(BoosterInventory inventory) {
    return _storage.writeString(_inventoryKey, jsonEncode(inventory.toJson()));
  }

  Future<BoosterInventory> addBooster(BoosterType type, int amount) async {
    final inventory = (await readInventory()).add(type, amount);
    await saveInventory(inventory);
    return inventory;
  }

  Future<bool> useBooster(BoosterType type) async {
    final inventory = await readInventory();
    if (!inventory.canUse(type)) {
      return false;
    }

    await saveInventory(inventory.use(type));
    return true;
  }
}
