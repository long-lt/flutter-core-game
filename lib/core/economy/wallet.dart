import 'currency_type.dart';

class Wallet {
  final int coin;
  final int gem;
  final int energy;

  const Wallet({this.coin = 0, this.gem = 0, this.energy = 0});

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      coin: json['coin'] as int? ?? 0,
      gem: json['gem'] as int? ?? 0,
      energy: json['energy'] as int? ?? 0,
    );
  }

  int balanceOf(CurrencyType type) {
    return switch (type) {
      CurrencyType.coin => coin,
      CurrencyType.gem => gem,
      CurrencyType.energy => energy,
    };
  }

  bool canSpend(CurrencyType type, int amount) {
    _validateAmount(amount);
    return balanceOf(type) >= amount;
  }

  Wallet add(CurrencyType type, int amount) {
    _validateAmount(amount);
    return _copyWith(type, balanceOf(type) + amount);
  }

  Wallet spend(CurrencyType type, int amount) {
    if (!canSpend(type, amount)) {
      throw ArgumentError.value(amount, 'amount', 'Insufficient balance');
    }
    return _copyWith(type, balanceOf(type) - amount);
  }

  Map<String, dynamic> toJson() {
    return {'coin': coin, 'gem': gem, 'energy': energy};
  }

  Wallet _copyWith(CurrencyType type, int value) {
    return switch (type) {
      CurrencyType.coin => Wallet(coin: value, gem: gem, energy: energy),
      CurrencyType.gem => Wallet(coin: coin, gem: value, energy: energy),
      CurrencyType.energy => Wallet(coin: coin, gem: gem, energy: value),
    };
  }

  void _validateAmount(int amount) {
    if (amount < 0) {
      throw ArgumentError.value(amount, 'amount', 'Must not be negative');
    }
  }
}
