import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  late Box<TransactionModel> _transactionBox;
  Future<void> _ensureBoxIsOpen() async {
    if (Hive.isBoxOpen(HiveBoxes.transactionBox)) {
      _transactionBox = Hive.box<TransactionModel>(HiveBoxes.transactionBox);
    } else {
      _transactionBox = await Hive.openBox<TransactionModel>(HiveBoxes.transactionBox);
    }
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    await _ensureBoxIsOpen();
    List<TransactionModel> allTransactions = _transactionBox.values.toList();
    return allTransactions;
  }

  Future<void> addOrUpdateTransaction(TransactionModel cost) async {
    await _ensureBoxIsOpen();
    await _transactionBox.put(cost.id, cost);
  }

  Future<void> deleteTransaction(String id) async {
    await _ensureBoxIsOpen();
    await _transactionBox.delete(id);
  }
}
