import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repository/transaction_repository.dart';
import '../../data/models/transaction_model.dart';

abstract class TransactionState {}

class TransactionsInitial extends TransactionState {}

class TransactionsLoading extends TransactionState {}

class TransactionsLoaded extends TransactionState {
  final List<TransactionModel> transactions;
  TransactionsLoaded(this.transactions);
}

class TransactionsError extends TransactionState {
  final String error;
  TransactionsError(this.error);
}

class TransactionCubit extends Cubit<TransactionState> {
  final TransactionRepository repository;
  TransactionCubit(this.repository) : super(TransactionsInitial());

  // فتح صندوق المعاملات وجلب البيانات
  Future<void> loadTransactions() async {
    emit(TransactionsLoading());
    try {
      List<TransactionModel> allTransactions = await repository
          .getAllTransactions();
      emit(TransactionsLoaded(allTransactions));
    } catch (e) {
      emit(TransactionsError("خطأ في جلب بيانات المعاملات: $e"));
    }
  }

  // إضافة معاملة جديدة
  Future<void> addTransaction(TransactionModel transaction) async {
    try {
      repository.addOrUpdateTransaction(transaction);
      loadTransactions(); // إعادة تحميل القائمة لتحديث الواجهة فوراً
    } catch (e) {
      emit(TransactionsError("فشل حفظ بيانات المعاملة: $e"));
    }
  }

  // تحديث معاملة
  Future<void> updateTransaction(TransactionModel transaction) async {
    try {
      repository.addOrUpdateTransaction(transaction);
      loadTransactions(); // إعادة تحميل القائمة لتحديث الواجهة فوراً
    } catch (e) {
      emit(TransactionsError("فشل تحديث بيانات المعاملة: $e"));
    }
  }

  // حذف معاملة
  Future<void> deleteTransaction(String id) async {
    try {
      repository.deleteTransaction(id);
      loadTransactions(); // إعادة تحميل القائمة لتحديث الواجهة فوراً
    } catch (e) {
      emit(TransactionsError("فشل حذف بيانات المعاملة: $e"));
    }
  }
}
