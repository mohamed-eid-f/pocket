import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../models/account_model.dart';

class AccountRepository {
  late Box<AccountModel> _accountBox;
  Future<void> _ensureBoxIsOpen() async {
    if (Hive.isBoxOpen(HiveBoxes.accountBox)) {
      _accountBox = Hive.box<AccountModel>(HiveBoxes.accountBox);
    } else {
      _accountBox = await Hive.openBox<AccountModel>(HiveBoxes.accountBox);
    }
  }

  Future<List<AccountModel>> getAllAccounts() async {
    await _ensureBoxIsOpen();
    List<AccountModel> allAccounts = _accountBox.values.toList();
    return allAccounts;
  }

  Future<void> addOrUpdateAccount(AccountModel cost) async {
    await _ensureBoxIsOpen();
    await _accountBox.put(cost.id, cost);
  }

  Future<void> deleteAccount(String id) async {
    await _ensureBoxIsOpen();
    await _accountBox.delete(id);
  }
}
