import 'package:hive/hive.dart';
import 'package:pocket/core/constants/app_constants.dart';

import '../models/wallet_model.dart';

class WalletRepository {
  final Box<WalletModel> _box = Hive.box<WalletModel>(HiveBoxes.walletBox);

  List<WalletModel> getWallets() {
    return _box.values.toList();
  }

  Future<void> addWallet(WalletModel wallet) async {
    await _box.put(wallet.id, wallet);
  }

  Future<void> updateWallet(WalletModel wallet) async {
    await wallet.save();
  }

  Future<void> deleteWallet(String id) async {
    await _box.delete(id);
  }
}
