import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/saving_pot_model.dart';
import '../../data/models/wallet_model.dart';
import '../../logic/cubit/saving_pot_cubit.dart';
import '../../logic/cubit/wallet_cubit.dart';

class WalletsMirrorView extends StatelessWidget {
  const WalletsMirrorView({super.key});

  // المعادلة الحسابية اللحظية لحساب قيمة المبالغ المستقطعة لصناديق وعاء معين بالثانية
  double _calculateWalletDeductions(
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
        // حساب ما تم استقطاعه برمجياً حتى هذه الثانية
        totalDeducted += (elapsedSeconds * (remainingTarget / totalSeconds));
      }
    }
    return totalDeducted;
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
        title: const Text('مرآة الأرصدة والسيولة الحرة ⏱️'),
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
            // حسابات كارت السيولة المجمع
            double totalRealBalance = 0.0;
            double totalDeductions = 0.0;

            for (var wallet in state.wallets) {
              totalRealBalance += wallet.balance;
              totalDeductions += _calculateWalletDeductions(
                wallet,
                state.pots,
                state.tickerTime,
              );
            }
            double totalFreeBalance = totalRealBalance - totalDeductions;

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // كارت السيولة المجمع المحدث
                  Card(
                    color: Colors.indigo.shade900,
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          const Text(
                            'إجمالي السيولة المجمعة لتطبيق ميزان',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  const Text(
                                    'السيولة الحرة الافتراضية',
                                    style: TextStyle(
                                      color: Colors.tealAccent,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${totalFreeBalance.toStringAsFixed(4)} ج.م',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                width: 1,
                                height: 40,
                                color: Colors.white24,
                              ),
                              Column(
                                children: [
                                  const Text(
                                    'السيولة الحقيقية الفعلية',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${totalRealBalance.toStringAsFixed(2)} ج.م',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'تفاصيل الأوعية المالية والالتزامات عليها',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 10),

                  // قائمة تفاصيل كروت الأوعية المالية المنفصلة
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
                              final deductions = _calculateWalletDeductions(
                                wallet,
                                state.pots,
                                state.tickerTime,
                              );
                              final freeBalance = wallet.balance - deductions;

                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(14.0),
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.account_balance_wallet,
                                            color: Colors.indigo.shade700,
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            wallet.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                          const Spacer(),
                                        ],
                                      ),
                                      const Divider(height: 20),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'الرصيد الحر المتاح',
                                                style: TextStyle(
                                                  color: Colors.green,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${freeBalance.toStringAsFixed(4)} ج.م',
                                                style: const TextStyle(
                                                  fontFamily: 'monospace',
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              const Text(
                                                'الرصيد الحقيقي الفعلي',
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 12,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${wallet.balance.toStringAsFixed(2)} ج.م',
                                                style: const TextStyle(
                                                  fontFamily: 'monospace',
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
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
