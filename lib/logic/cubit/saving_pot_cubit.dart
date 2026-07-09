import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/saving_pot_model.dart';
import '../../data/models/wallet_model.dart';
import '../../data/repository/saving_pot_repository.dart';
import '../../data/repository/wallet_repository.dart';

// --- الحالات (States) ---
abstract class SavingPotState {}

class SavingPotInitial extends SavingPotState {}

class SavingPotLoading extends SavingPotState {}

class SavingPotLoaded extends SavingPotState {
  final List<SavingPotModel> pots;
  final List<WalletModel> wallets; // ممررة لتحديث شاشة مرآة الأرصدة بشكل متزامن
  final DateTime tickerTime; // النبضة الزمنية التي تحدث كل ثانية
  SavingPotLoaded(this.pots, this.wallets, this.tickerTime);
}

class SavingPotError extends SavingPotState {
  final String message;
  SavingPotError(this.message);
}

// --- الكيوبرت (Cubit) ---
class SavingPotCubit extends Cubit<SavingPotState> {
  final SavingPotRepository potRepository;
  final WalletRepository walletRepository;
  StreamSubscription? _tickerSubscription;

  SavingPotCubit(this.potRepository, this.walletRepository)
    : super(SavingPotInitial());

  // تحميل الصناديق وبدء العداد اللحظي
  void loadSavingPots() {
    emit(SavingPotLoading());
    try {
      final pots = potRepository.getSavingPots();
      final wallets = walletRepository.getWallets();
      emit(SavingPotLoaded(pots, wallets, DateTime.now()));
      _startTicker();
    } catch (e) {
      emit(SavingPotError("حدث خطأ أثناء تحميل صناديق التوفير"));
    }
  }

  // الـ Stream الدوري للبث اللحظي بالثانية دون إجهاد قاعدة البيانات
  void _startTicker() {
    _tickerSubscription?.cancel();
    _tickerSubscription = Stream.periodic(const Duration(seconds: 1)).listen((
      _,
    ) {
      if (state is SavingPotLoaded) {
        final currentState = state as SavingPotLoaded;
        // نبث الوقت الجديد لإجبار الواجهات المستمعة على إعادة الحساب اللحظي
        emit(
          SavingPotLoaded(
            currentState.pots,
            walletRepository.getWallets(),
            DateTime.now(),
          ),
        );
      }
    });
  }

  // إنشاء صندوق توفير جديد وحفظه في Hive
  Future<void> createSavingPot({
    required String name,
    required double targetAmount,
    required String sourceWalletId,
    required DateTime endDate,
    required bool isPeriodic,
  }) async {
    try {
      final newPot = SavingPotModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        targetAmount: targetAmount,
        currentAmount: 0.0,
        sourceWalletId: sourceWalletId,
        startDate: DateTime.now(),
        endDate: endDate,
        isPeriodic: isPeriodic,
      );
      await potRepository.addSavingPot(newPot);
      loadSavingPots();
    } catch (e) {
      emit(SavingPotError("فشل إنشاء صندوق التوفير الجديد"));
    }
  }

  // ميزة الشحن والضخ اليدوي الفوري لتسريع عملية التوفير
  Future<void> injectMoneyDirectly(String potId, double amount) async {
    try {
      final pots = potRepository.getSavingPots();
      final pot = pots.firstWhere((p) => p.id == potId);

      final wallets = walletRepository.getWallets();

      // الأمان البرمجي هنا باستخدام orElse منعاً للـ Null Safety
      final wallet = wallets.firstWhere(
        (w) => w.id == pot.sourceWalletId,
        orElse: () => WalletModel(id: '', name: 'غير معروف', balance: 0.0),
      );

      if (wallet.id.isNotEmpty) {
        pot.currentAmount += amount;
        wallet.balance -= amount;

        await potRepository.updateSavingPot(pot);
        await walletRepository.updateWallet(wallet);
        loadSavingPots();
      }
    } catch (e) {
      emit(SavingPotError("فشل عملية الضخ المالي اليدوي"));
    }
  }

  // ميكانيكية معالجة انتهاء الصندوق (إغلاق وتثبيت أو تجديد التزام دوري)
  Future<void> handlePotExpiration(String potId, {required bool repeat}) async {
    try {
      final pots = potRepository.getSavingPots();
      final pot = pots.firstWhere((p) => p.id == potId);

      final wallets = walletRepository.getWallets();
      final wallet = wallets.firstWhere(
        (w) => w.id == pot.sourceWalletId,
        orElse: () => WalletModel(id: '', name: 'غير معروف', balance: 0.0),
      );

      if (wallet.id.isNotEmpty) {
        final remainingToDeduct = pot.targetAmount - pot.currentAmount;
        wallet.balance -= remainingToDeduct;

        if (repeat) {
          final originalDuration = pot.endDate.difference(pot.startDate);
          pot.startDate = DateTime.now();
          pot.endDate = DateTime.now().add(originalDuration);
          pot.currentAmount = 0.0;
          pot.isCompleted = false;
        } else {
          pot.isCompleted = true;
        }

        await potRepository.updateSavingPot(pot);
        await walletRepository.updateWallet(wallet);
        loadSavingPots();
      }
    } catch (e) {
      emit(SavingPotError("فشل معالجة خيارات انتهاء الصندوق"));
    }
  }

  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    return super.close();
  }
}
