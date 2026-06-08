import 'dart:convert';

import '../storage/local_storage.dart';
import 'currency_type.dart';
import 'wallet.dart';

class WalletService {
  static const _walletKey = 'economy.wallet';

  final LocalStorage _storage;

  const WalletService(this._storage);

  Future<Wallet> readWallet() async {
    final json = await _storage.readString(_walletKey);
    if (json == null || json.isEmpty) {
      return const Wallet();
    }

    return Wallet.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  Future<void> saveWallet(Wallet wallet) {
    return _storage.writeString(_walletKey, jsonEncode(wallet.toJson()));
  }

  Future<Wallet> addCurrency(CurrencyType type, int amount) async {
    final wallet = (await readWallet()).add(type, amount);
    await saveWallet(wallet);
    return wallet;
  }

  Future<bool> spendCurrency(CurrencyType type, int amount) async {
    final wallet = await readWallet();
    if (!wallet.canSpend(type, amount)) {
      return false;
    }

    await saveWallet(wallet.spend(type, amount));
    return true;
  }
}
