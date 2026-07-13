import 'package:hive_flutter/hive_flutter.dart';
import 'package:pocket/core/constants/app_constants.dart';

import 'data/models/category_model.dart';
import 'data/models/saving_pot_model.dart';
import 'data/models/transaction_model.dart';
import 'data/models/wallet_model.dart';

class HiveInitializer {
  static Future<void> init() async {
    await Hive.initFlutter();

    // تسجيل الـ Adapters اليدوية
    Hive.registerAdapter(WalletModelAdapter());
    Hive.registerAdapter(CategoryModelAdapter());
    Hive.registerAdapter(TransactionModelAdapter());
    Hive.registerAdapter(SavingPotModelAdapter());

    // فتح الـ Boxes وتسميتها برمجياً
    await Hive.openBox<WalletModel>(HiveBoxes.walletBox);
    await Hive.openBox<CategoryModel>(
      HiveBoxes.categoryBox,
      compactionStrategy: (entries, deletedEntries) {
        // 🎯 إذا تجاوزت العمليات المحذوفة أو المعدلة 20 عملية، قم بضغط الملف وتأمينه فوراً
        return deletedEntries > 20;
      },
    );
    await Hive.openBox<TransactionModel>(HiveBoxes.transactionBox);
    await Hive.openBox<SavingPotModel>(HiveBoxes.savingBox);
  }
}
