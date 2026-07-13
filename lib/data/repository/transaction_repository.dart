import 'package:hive/hive.dart';
import 'package:pocket/core/constants/app_constants.dart';

import '../models/transaction_model.dart';

class TransactionRepository {
  final Box<TransactionModel> _box = Hive.box<TransactionModel>(
    HiveBoxes.transactionBox,
  );

  List<TransactionModel> getAllTransactions() {
    return _box.values.toList();
  }

  // الفلترة الحرة بين تاريخين محددين من قِبل المستخدم
  List<TransactionModel> getTransactionsByPeriod(DateTime start, DateTime end) {
    return _box.values.where((tx) {
      return (tx.dateTime.isAfter(start) ||
              tx.dateTime.isAtSameMomentAs(start)) &&
          (tx.dateTime.isBefore(end) || tx.dateTime.isAtSameMomentAs(end));
    }).toList();
  }

  double getCostPercent({required String categoryId}) {
    double totalCost = 0;
    double categoryCost = 0;
    for (int i = 0; i < getAllTransactions().length; i++) {
      totalCost += getAllTransactions()[i].amount;
      if (getAllTransactions()[i].categoryId == categoryId) {
        categoryCost += getAllTransactions()[i].amount;
      }
    }
    if (totalCost == 0) return 0.0;
    return categoryCost / totalCost;
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await _box.put(transaction.id, transaction);
  }

  Future<void> deleteTransaction(String id) async {
    await _box.delete(id);
  }
}
