import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/wallet_model.dart';
import '../../data/repository/wallet_repository.dart';

// --- الحالات (States) ---
abstract class WalletState {}

class WalletInitial extends WalletState {}

class WalletLoading extends WalletState {}

class WalletLoaded extends WalletState {
  final List<WalletModel> wallets;
  final double totalBalance;
  WalletLoaded(this.wallets, this.totalBalance);
}

class WalletError extends WalletState {
  final String message;
  WalletError(this.message);
}

// --- الكيوبرت (Cubit) ---
class WalletCubit extends Cubit<WalletState> {
  final WalletRepository repository;

  WalletCubit(this.repository) : super(WalletInitial());

  // جلب كل الأوعية المالية وحساب إجمالي الأرصدة
  void loadWallets() {
    emit(WalletLoading());
    try {
      final wallets = repository.getWallets();
      double total = 0.0;
      for (var wallet in wallets) {
        total += wallet.balance;
      }
      emit(WalletLoaded(wallets, total));
    } catch (e) {
      emit(
        WalletError("حدث خطأ أثناء تحميل الأوعية المالية من قاعدة البيانات"),
      );
    }
  }

  // إنشاء وعاء مالي جديد وحفظه في Hive واكتشاف التغيير فوراً
  Future<void> createWallet({
    required String name,
    required double balance,
  }) async {
    try {
      final newWallet = WalletModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        balance: balance,
      );
      await repository.addWallet(newWallet);
      loadWallets(); // إعادة تحميل الحالة لتحديث المرآة
    } catch (e) {
      emit(WalletError("فشل إنشاء الوعاء المالي الجديد"));
    }
  }

  // حذف وعاء مالي وتحديث الأرصدة الإجمالية
  Future<void> removeWallet(String id) async {
    try {
      await repository.deleteWallet(id);
      loadWallets();
    } catch (e) {
      emit(WalletError("فشل حذف الوعاء المالي"));
    }
  }
}
