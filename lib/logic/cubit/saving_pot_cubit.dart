import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/saving_pot_model.dart';
import '../../data/models/wallet_model.dart';
import '../../data/repository/saving_pot_repository.dart';
import '../../data/repository/wallet_repository.dart';

abstract class SavingPotState {}

class SavingPotInitial extends SavingPotState {}

class SavingPotLoading extends SavingPotState {}

class SavingPotLoaded extends SavingPotState {
  final List<SavingPotModel> activePots; // الصناديق النشطة المستمرة في التجميع
  final List<SavingPotModel> completedPots; // الصناديق المكتملة الجاهزة للشراء
  final List<WalletModel> wallets;
  final DateTime tickerTime;
  SavingPotLoaded(
    this.activePots,
    this.completedPots,
    this.wallets,
    this.tickerTime,
  );
}

class SavingPotCubit extends Cubit<SavingPotState> {
  final SavingPotRepository repository;
  final WalletRepository walletRepository;
  Timer? _tickerTimer;

  SavingPotCubit(this.repository, this.walletRepository)
    : super(SavingPotInitial()) {
    _startLiveTicker();
  }

  void _startLiveTicker() {
    _tickerTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state is SavingPotLoaded) {
        final currentState = state as SavingPotLoaded;
        emit(
          SavingPotLoaded(
            currentState.activePots,
            currentState.completedPots,
            currentState.wallets,
            DateTime.now(),
          ),
        );
      }
    });
  }

  double calculateLiveAmount(SavingPotModel pot, DateTime now) {
    final totalSeconds = pot.endDate.difference(pot.startDate).inSeconds;
    final elapsedSeconds = now.difference(pot.startDate).inSeconds;

    if (pot.isCompleted || elapsedSeconds >= totalSeconds) {
      return pot.targetAmount;
    } else if (elapsedSeconds > 0 && totalSeconds > 0) {
      final remainingTarget = pot.targetAmount - pot.currentAmount;
      return pot.currentAmount +
          (elapsedSeconds * (remainingTarget / totalSeconds));
    }
    return pot.currentAmount;
  }

  // فرز وتوزيع الصناديق تلقائياً بناءً على اكتمال المبلغ
  void loadSavingPots() {
    try {
      final allPots = repository.getSavingPots();
      final wallets = walletRepository.getWallets();
      final now = DateTime.now();

      List<SavingPotModel> active = [];
      List<SavingPotModel> completed = [];

      for (var pot in allPots) {
        final totalSeconds = pot.endDate.difference(pot.startDate).inSeconds;
        final elapsedSeconds = now.difference(pot.startDate).inSeconds;

        // إذا انتهت المدة أو تم تعليمها كمكتملة أو وصل حسابها اللحظي للمستهدف
        if (pot.isCompleted ||
            elapsedSeconds >= totalSeconds ||
            calculateLiveAmount(pot, now) >= pot.targetAmount) {
          if (!pot.isCompleted) {
            pot.isCompleted = true;
            pot.currentAmount = pot.targetAmount;
            repository.updateSavingPot(
              pot,
            ); // تحديث حالتها في الـ Hive لتصبح مكتملة دائماً
          }
          completed.add(pot);
        } else {
          active.add(pot);
        }
      }

      emit(SavingPotLoaded(active, completed, wallets, now));
    } catch (e) {
      // معالجة الخطأ
    }
  }

  Future<void> createSavingPot({
    required String name,
    required double targetAmount,
    required String sourceWalletId,
    required DateTime endDate,
    required bool isPeriodic,
    double initialAmount = 0.0,
  }) async {
    try {
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final newPot = SavingPotModel(
        id: id,
        name: name,
        targetAmount: targetAmount,
        currentAmount: initialAmount,
        sourceWalletId: sourceWalletId,
        startDate: DateTime.now(),
        endDate: endDate,
        isPeriodic: isPeriodic,
      );

      if (initialAmount > 0) {
        final wallets = walletRepository.getWallets();
        final wallet = wallets.firstWhere((w) => w.id == sourceWalletId);
        wallet.balance -= initialAmount;
        await walletRepository.updateWallet(wallet);
      }

      await repository.addSavingPot(newPot);
      loadSavingPots();
    } catch (e) {
      // معالجة الخطأ
    }
  }

  Future<void> injectCustomMoney({
    required String potId,
    required double amount,
    required String walletId,
  }) async {
    try {
      final allPots = repository.getSavingPots();
      final pot = allPots.firstWhere((p) => p.id == potId);
      final wallets = walletRepository.getWallets();
      final wallet = wallets.firstWhere((w) => w.id == walletId);

      if (wallet.balance >= amount) {
        wallet.balance -= amount;
        pot.currentAmount += amount;

        if (pot.currentAmount >= pot.targetAmount) {
          pot.isCompleted = true;
          pot.currentAmount = pot.targetAmount;
        }

        await walletRepository.updateWallet(wallet);
        await repository.updateSavingPot(pot);
        loadSavingPots();
      }
    } catch (e) {
      // معالجة الخطأ
    }
  }

  Future<void> breakOrWithdrawFromPot({
    required String potId,
    required double withdrawAmount,
    required String targetWalletId,
  }) async {
    try {
      final allPots = repository.getSavingPots();
      final pot = allPots.firstWhere((p) => p.id == potId);
      double currentLiveAmount = calculateLiveAmount(pot, DateTime.now());

      if (currentLiveAmount >= withdrawAmount) {
        pot.currentAmount = currentLiveAmount - withdrawAmount;
        pot.startDate = DateTime.now();
        pot.isCompleted = false;

        final wallets = walletRepository.getWallets();
        final wallet = wallets.firstWhere((w) => w.id == targetWalletId);
        wallet.balance += withdrawAmount;

        await walletRepository.updateWallet(wallet);
        await repository.updateSavingPot(pot);
        loadSavingPots();
      }
    } catch (e) {
      // معالجة الخطأ
    }
  }

  Future<void> deleteSavingPot(String potId) async {
    try {
      await repository.deleteSavingPot(potId);
      loadSavingPots();
    } catch (e) {
      // معالجة الخطأ
    }
  }

  Future<void> handlePotExpiration(String potId, {required bool repeat}) async {
    try {
      final allPots = repository.getSavingPots();
      final pot = allPots.firstWhere((p) => p.id == potId);
      final wallets = walletRepository.getWallets();

      if (pot.sourceWalletId.isNotEmpty) {
        final wallet = wallets.firstWhere((w) => w.id == pot.sourceWalletId);
        final remainingToDeduct = pot.targetAmount - pot.currentAmount;
        if (remainingToDeduct > 0) {
          wallet.balance -= remainingToDeduct;
          await walletRepository.updateWallet(wallet);
        }
      }

      if (repeat && pot.isPeriodic) {
        final duration = pot.endDate.difference(pot.startDate);
        pot.startDate = DateTime.now();
        pot.endDate = DateTime.now().add(duration);
        pot.currentAmount = 0.0;
        pot.isCompleted = false;
        await repository.updateSavingPot(pot);
      } else {
        pot.isCompleted = true;
        await repository.updateSavingPot(pot);
      }
      loadSavingPots();
    } catch (e) {
      // معالجة الخطأ
    }
  }

  @override
  Future<void> close() {
    _tickerTimer?.cancel();
    return super.close();
  }
}
