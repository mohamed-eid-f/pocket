import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/wallet_model.dart';
import '../../data/repository/saving_pot_repository.dart';
import '../../data/repository/wallet_repository.dart';

// --- الحالات (States) ---
abstract class WalletState {}

class WalletInitial extends WalletState {}

class WalletLoading extends WalletState {}

class WalletLoaded extends WalletState {
  final List<WalletModel> wallets;
  WalletLoaded(this.wallets);
}

class WalletError extends WalletState {
  final String message;
  WalletError(this.message);
}

// --- الكيوبرت (Cubit) ---
class WalletCubit extends Cubit<WalletState> {
  final WalletRepository repository;

  WalletCubit(this.repository) : super(WalletInitial());

  // جلب كافة الأوعية المالية المخزنة في Hive
  void loadWallets() {
    emit(WalletLoading());
    try {
      final wallets = repository.getWallets();
      emit(WalletLoaded(wallets));
    } catch (e) {
      emit(WalletError("حدث خطأ أثناء تحميل الأوعية المالية"));
    }
  }

  // إنشاء وعاء مالي جديد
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
      loadWallets();
    } catch (e) {
      emit(WalletError("فشل إنشاء الوعاء المالي الجديد"));
    }
  }

  // مسح وعاء مالي نهائياً من قاعدة البيانات
  Future<void> deleteWallet(String walletId) async {
    try {
      await repository.deleteWallet(walletId);
      loadWallets();
    } catch (e) {
      emit(WalletError("حدث خطأ أثناء حذف الوعاء المالي"));
    }
  }

  // خيار (1): نقل الالتزامات والصناديق المرتبطة بوعاء ممسوح إلى وعاء جديد
  Future<void> transferPotsToNewWallet({
    required String oldWalletId,
    required String newWalletId,
    required SavingPotRepository potRepository,
  }) async {
    try {
      final allPots = potRepository.getSavingPots();
      final targetPots = allPots.where((p) => p.sourceWalletId == oldWalletId);

      for (var pot in targetPots) {
        pot.sourceWalletId = newWalletId;
        await potRepository.updateSavingPot(pot);
      }
    } catch (e) {
      // معالجة الخطأ بصمت أو تمريره لـ UI
    }
  }

  // خيار (2): إيقاف الالتزامات مؤقتاً عبر فصلها عن أي وعاء نشط (وضع قيمة فارغة)
  Future<void> pausePots({
    required String oldWalletId,
    required SavingPotRepository potRepository,
  }) async {
    try {
      final allPots = potRepository.getSavingPots();
      final targetPots = allPots.where((p) => p.sourceWalletId == oldWalletId);

      for (var pot in targetPots) {
        pot.sourceWalletId =
            ''; // وسم فارغ يعني أنه موقوف مؤقتاً عن السحب من مرآة الحسابات
        await potRepository.updateSavingPot(pot);
      }
    } catch (e) {
      // معالجة الخطأ
    }
  }
}
