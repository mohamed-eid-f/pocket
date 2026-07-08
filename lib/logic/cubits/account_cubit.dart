import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/account_model.dart';
import '../../data/repository/account_repository.dart';

abstract class AccountState {}

class AccountsInitial extends AccountState {}

class AccountsLoading extends AccountState {}

class AccountsLoaded extends AccountState {
  final List<AccountModel> accounts;
  AccountsLoaded(this.accounts);
}

class AccountsError extends AccountState {
  final String error;
  AccountsError(this.error);
}

class AccountCubit extends Cubit<AccountState> {
  final AccountRepository repository;
  AccountCubit(this.repository) : super(AccountsInitial());

  // فتح صندوق الحسابات وجلب البيانات
  Future<void> loadAccounts() async {
    emit(AccountsLoading());
    try {
      List<AccountModel> allAccounts = await repository.getAllAccounts();
      emit(AccountsLoaded(allAccounts));
    } catch (e) {
      emit(AccountsError("خطأ في جلب بيانات الأحداث: $e"));
    }
  }

  // إضافة حساب جديد
  Future<void> addAccount(AccountModel account) async {
    try {
      repository.addOrUpdateAccount(account);
      loadAccounts(); // إعادة تحميل القائمة لتحديث الواجهة فوراً
    } catch (e) {
      emit(AccountsError("فشل حفظ بيانات الحساب: $e"));
    }
  }

  // تحديث حساب
  Future<void> updateAccount(AccountModel account) async {
    try {
      repository.addOrUpdateAccount(account);
      loadAccounts(); // إعادة تحميل القائمة لتحديث الواجهة فوراً
    } catch (e) {
      emit(AccountsError("فشل تحديث بيانات الحساب: $e"));
    }
  }

  // حذف حساب
  Future<void> deleteAccount(String id) async {
    try {
      repository.deleteAccount(id);
      loadAccounts(); // إعادة تحميل القائمة لتحديث الواجهة فوراً
    } catch (e) {
      emit(AccountsError("فشل حذف بيانات الحساب: $e"));
    }
  }
}
