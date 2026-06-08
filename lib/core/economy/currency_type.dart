enum CurrencyType { coin, gem, energy }

extension CurrencyTypeKey on CurrencyType {
  String get key => name;
}
