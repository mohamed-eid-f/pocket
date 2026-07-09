import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/saving_pot_model.dart';
import '../../data/models/wallet_model.dart';
import '../../logic/cubit/saving_pot_cubit.dart';
import '../../logic/cubit/wallet_cubit.dart';

class WalletsMirrorView extends StatelessWidget {
  const WalletsMirrorView({super.key});

  // المعادلة الحسابية اللحظية لخصم مبالغ الصناديق النشطة من رصيد الوعاء بالثانية
  // المعادلة الحسابية اللحظية لخصم مبالغ الصناديق النشطة من رصيد الوعاء بالثانية
  double _calculateLiveWalletBalance(
    WalletModel wallet,
    List<SavingPotModel> pots,
    DateTime now,
  ) {
    double totalDeducted = 0.0;

    // فلترة الصناديق المرتبطة بهذا الوعاء والتي لم تكتمل ولم تنتهِ مدتها بعد
    final activePots = pots.where((p) {
      return p.sourceWalletId == wallet.id &&
          !p.isCompleted &&
          p.endDate.isAfter(now);
    });

    for (var pot in activePots) {
      final totalSeconds = pot.endDate.difference(pot.startDate).inSeconds;
      final elapsedSeconds = now.difference(pot.startDate).inSeconds;

      if (elapsedSeconds > 0 && totalSeconds > 0) {
        final remainingTarget = pot.targetAmount - pot.currentAmount;
        // حساب ما تم سحبه برمجياً حتى هذه الثانية
        totalDeducted += (elapsedSeconds * (remainingTarget / totalSeconds));
      }
    }
    return wallet.balance - totalDeducted;
  }

  void _showAddWalletDialog(BuildContext context) {
    final nameController = TextEditingController();
    final balanceController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إضافة وعاء مالي جديد', textAlign: TextAlign.right),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الوعاء (مثل: خزينة الكاش، حساب البنك)',
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: balanceController,
              decoration: const InputDecoration(
                labelText: 'الرصيد الافتتاحي الحالي',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textDirection: TextDirection.ltr,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim();
              final balance = double.tryParse(balanceController.text) ?? 0.0;
              if (name.isNotEmpty) {
                context.read<WalletCubit>().createWallet(
                  name: name,
                  balance: balance,
                );
                // تحديث كيوبرت الصناديق ليتعرف على الوعاء الجديد فوراً
                context.read<SavingPotCubit>().loadSavingPots();
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('حفظ الوعاء'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مرآة الأرصدة الحية ⏱️'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddWalletDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('وعاء جديد'),
      ),
      body: BlocBuilder<SavingPotCubit, SavingPotState>(
        builder: (context, state) {
          if (state is SavingPotLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is SavingPotLoaded) {
            // 1. حساب إجمالي الأرصدة الحية لكافة الأوعية مجتمعة بالثواني
            double totalLiveBalance = 0.0;
            for (var wallet in state.wallets) {
              totalLiveBalance += _calculateLiveWalletBalance(
                wallet,
                state.pots,
                state.tickerTime,
              );
            }

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // بطاقة الإجمالي العام اللحظي
                  Card(
                    color: Colors.indigo.shade900,
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          const Text(
                            'السيولة الإجمالية الحالية (تتحرك لحظياً)',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${totalLiveBalance.toStringAsFixed(4)} ج.م',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'تفاصيل الأوعية المالية النشطة',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 10),
                  // قائمة الأوعية المنفصلة
                  Expanded(
                    child: state.wallets.isEmpty
                        ? const Center(
                            child: Text(
                              'لم تقم بإضافة أي أوعية مالية حتى الآن.',
                            ),
                          )
                        : ListView.builder(
                            itemCount: state.wallets.length,
                            itemBuilder: (context, index) {
                              final wallet = state.wallets[index];
                              final liveBalance = _calculateLiveWalletBalance(
                                wallet,
                                state.pots,
                                state.tickerTime,
                              );

                              return Card(
                                child: ListTile(
                                  leading: Icon(
                                    Icons.account_balance_wallet,
                                    color: Colors.indigo.shade700,
                                  ),
                                  title: Text(
                                    wallet.name,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: Text(
                                    '${liveBalance.toStringAsFixed(4)} ج.م',
                                    style: TextStyle(
                                      color: Colors.red.shade700,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          }
          return const Center(
            child: Text('الرجاء الانتظار جاري تحميل البيانات...'),
          );
        },
      ),
    );
  }
}
