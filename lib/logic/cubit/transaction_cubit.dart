import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/transaction_model.dart';
import '../../data/repository/transaction_repository.dart';
import '../../data/repository/wallet_repository.dart';

abstract class TransactionState {}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class TransactionLoaded extends TransactionState {
  final List<TransactionModel> transactions;
  final double totalIn;
  final double totalOut;
  TransactionLoaded(this.transactions, this.totalIn, this.totalOut);
}

class TransactionError extends TransactionState {
  final String message;
  TransactionError(this.message);
}

class TransactionCubit extends Cubit<TransactionState> {
  final TransactionRepository repository;
  final WalletRepository walletRepository;

  TransactionCubit(this.repository, this.walletRepository)
    : super(TransactionInitial());

  void loadTransactions({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    emit(TransactionLoading());
    try {
      final txs = repository
          .getAllTransactions()
          .where(
            (tx) =>
                tx.dateTime.isAfter(
                  startDate.subtract(const Duration(seconds: 1)),
                ) &&
                tx.dateTime.isBefore(endDate.add(const Duration(seconds: 1))),
          )
          .toList();

      // ترتيب الحركات تنازلياً حسب التاريخ المختار ليكون الأحدث في الأعلى دائماً
      txs.sort((a, b) => b.dateTime.compareTo(a.dateTime));

      double totalIn = 0.0;
      double totalOut = 0.0;

      for (var tx in txs) {
        if (tx.isExpense) {
          totalOut += tx.amount;
        } else {
          totalIn += tx.amount;
        }
      }

      emit(TransactionLoaded(txs, totalIn, totalOut));
    } catch (e) {
      emit(TransactionError("حدث خطأ أثناء تحميل القيود المالية"));
    }
  }

  Future<void> txAddTransaction({
    required String walletId,
    required String categoryId,
    required double amount,
    required bool isExpense,
    required String note,
    required DateTime selectedDateTime, // دعم التاريخ والوقت المخصص
  }) async {
    try {
      final newTx = TransactionModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        walletId: walletId,
        categoryId: categoryId,
        amount: amount,
        isExpense: isExpense,
        dateTime: selectedDateTime,
        note: note,
      );

      final wallets = walletRepository.getWallets();
      final wallet = wallets.firstWhere((w) => w.id == walletId);

      if (isExpense) {
        wallet.balance -= amount;
      } else {
        wallet.balance += amount;
      }

      await repository.addTransaction(newTx);
      await walletRepository.updateWallet(wallet);
    } catch (e) {
      emit(TransactionError("فشل تسجيل القيد المالي"));
    }
  }

  // دالة تعديل القيد المالي وعكس الفروقات المالية بأمان على الأوعية
  Future<void> updateTransaction({
    required String transactionId,
    required String walletId,
    required String categoryId,
    required double amount,
    required bool isExpense,
    required String note,
    required DateTime selectedDateTime,
  }) async {
    try {
      final txs = repository.getAllTransactions();
      TransactionModel oldTx = txs.firstWhere((t) => t.id == transactionId);
      final wallets = walletRepository.getWallets();

      // 1. أولاً: إلغاء التأثير المالي القديم تماماً من الوعاء القديم المرتبط بالحركة
      final oldWallet = wallets.firstWhere((w) => w.id == oldTx.walletId);
      if (oldTx.isExpense) {
        oldWallet.balance += oldTx.amount; // إرجاع مبلغ المصروف الملغي للمحفظة
      } else {
        oldWallet.balance -= oldTx.amount; // سحب مبلغ الإيراد الملغي من المحفظة
      }
      await walletRepository.updateWallet(oldWallet);

      // 2. ثانياً: تطبيق التأثير المالي الجديد على الوعاء الجديد المختار حالياً
      final targetWallet = wallets.firstWhere((w) => w.id == walletId);
      if (isExpense) {
        targetWallet.balance -= amount; // خصم المصروف الجديد
      } else {
        targetWallet.balance += amount; // إضافة الإيراد الجديد
      }
      await walletRepository.updateWallet(targetWallet);

      // 3. تحديث بيانات موديل القيد وحفظ التعديلات في الـ Hive
      oldTx = oldTx.copyWith(
        walletId: walletId,
        categoryId: categoryId,
        amount: amount,
        isExpense: isExpense,
        note: note,
        dateTime: selectedDateTime,
      );

      await repository.addTransaction(oldTx);
    } catch (e) {
      emit(TransactionError("فشل تعديل وتحديث القيد المالي الحالي"));
    }
  }

  Future<void> removeTransaction(
    String id, {
    required DateTime refreshStart,
    required DateTime refreshEnd,
  }) async {
    try {
      final txs = repository.getAllTransactions();
      final targetTx = txs.firstWhere((t) => t.id == id);
      final wallets = walletRepository.getWallets();
      final wallet = wallets.firstWhere((w) => w.id == targetTx.walletId);

      // إرجاع القيمة تلقائياً للوعاء الصادر منه الحركة
      if (targetTx.isExpense) {
        wallet.balance += targetTx.amount;
      } else {
        wallet.balance -= targetTx.amount;
      }

      await walletRepository.updateWallet(wallet);
      await repository.deleteTransaction(id);

      loadTransactions(startDate: refreshStart, endDate: refreshEnd);
    } catch (e) {
      emit(TransactionError("فشل مسح القيد المالي"));
    }
  }
}
