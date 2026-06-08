enum BoosterType { hint, undo, shuffle, extraSlot }

extension BoosterTypeKey on BoosterType {
  String get key => name;
}
