import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/transaction_model.dart';
import '../../data/repository/transaction_repository.dart';
import '../../data/repository/wallet_repository.dart';

// --- الحالات (States) ---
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

// --- الكيوبرت (Cubit) ---
class TransactionCubit extends Cubit<TransactionState> {
  final TransactionRepository txRepository;
  final WalletRepository walletRepository;

  TransactionCubit(this.txRepository, this.walletRepository)
    : super(TransactionInitial());

  // جلب المعاملات ملقحة بفترة زمنية محددة بحرية وحساب الإيرادات والمصروفات لها
  void loadTransactions({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    emit(TransactionLoading());
    try {
      final txs = txRepository.getTransactionsByPeriod(startDate, endDate);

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
      emit(TransactionError("حدث خطأ أثناء تحميل سجل المعاملات المالية"));
    }
  }

  // تسجيل معاملة مالية جديدة وتعديل رصيد الوعاء المالي المرتبط بها فوراً في Hive
  Future<void> txAddTransaction({
    required String walletId,
    required String categoryId,
    required double amount,
    required bool isExpense,
    String? note,
  }) async {
    try {
      // 1. جلب الوعاء المالي المرتبط من Hive وتحديث رصيده ثابت برمجياً
      final wallets = walletRepository.getWallets();
      final wallet = wallets.firstWhere((w) => w.id == walletId);

      if (isExpense) {
        wallet.balance -= amount;
      } else {
        wallet.balance += amount;
      }
      await walletRepository.updateWallet(
        wallet,
      ); // حفظ التعديل الثابت في الوعاء

      // 2. إنشاء المعاملة وحفظها في الـ Box المخصص لها
      final newTx = TransactionModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        walletId: walletId,
        categoryId: categoryId,
        amount: amount,
        isExpense: isExpense,
        dateTime: DateTime.now(),
        note: note,
      );
      await txRepository.addTransaction(newTx);

      // 3. إعادة تحميل السجل بناءً على اليوم الحالي كإجراء افتراضي بعد الحفظ
      final now = DateTime.now();
      final startOfToday = DateTime(now.year, now.month, now.day, 0, 0, 0);
      final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);
      loadTransactions(startDate: startOfToday, endDate: endOfToday);
    } catch (e) {
      emit(TransactionError("فشل تسجيل المعاملة المالية وتعديل الأرصدة"));
    }
  }

  // حذف معاملة مالية وإعادة الرصيد المقصوص للوعاء المالي
  Future<void> removeTransaction(
    String id, {
    required DateTime refreshStart,
    required DateTime refreshEnd,
  }) async {
    try {
      final allTxs = txRepository.getAllTransactions();
      final tx = allTxs.firstWhere((t) => t.id == id);

      final wallets = walletRepository.getWallets();
      final wallet = wallets.firstWhere((w) => w.id == tx.walletId);

      // عكس العملية لإرجاع الحسابات كما كانت قبل القيد
      if (tx.isExpense) {
        wallet.balance += tx.amount;
      } else {
        wallet.balance -= tx.amount;
      }
      await walletRepository.updateWallet(wallet);
      await txRepository.deleteTransaction(id);

      // إعادة تحميل الفترة التي كان يتصفحها المستخدم
      loadTransactions(startDate: refreshStart, endDate: refreshEnd);
    } catch (e) {
      emit(TransactionError("فشل حذف المعاملة وإعادة تسوية الرصيد"));
    }
  }
}
