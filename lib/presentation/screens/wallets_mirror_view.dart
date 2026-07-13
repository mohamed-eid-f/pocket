import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/saving_pot_model.dart';
import '../../data/models/wallet_model.dart';
import '../../data/repository/saving_pot_repository.dart';
import '../../logic/cubit/saving_pot_cubit.dart';
import '../../logic/cubit/wallet_cubit.dart';

class WalletsMirrorView extends StatelessWidget {
  const WalletsMirrorView({super.key});

  double _calculateWalletDeductions(
    WalletModel wallet,
    List<SavingPotModel> pots,
    DateTime now,
  ) {
    double totalDeducted = 0.0;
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
        totalDeducted += (elapsedSeconds * (remainingTarget / totalSeconds));
      }
    }
    return totalDeducted;
  }

  // شاشة حوارية ذكية لمعالجة الحذف الفوري أو المشروط للالتزامات
  void _handleDeleteWalletClick(
    BuildContext context,
    WalletModel walletToDelete,
    List<WalletModel> allWallets,
    List<SavingPotModel> allPots,
  ) {
    final now = DateTime.now();
    // التحقق هل توجد التزامات نشطة مرتبطة بهذا الوعاء أم لا
    final hasActivePots = allPots.any(
      (p) =>
          p.sourceWalletId == walletToDelete.id &&
          !p.isCompleted &&
          p.endDate.isAfter(now),
    );

    if (!hasActivePots) {
      // حذف مباشر في حال عدم وجود التزامات
      _showConfirmDeleteDirect(context, walletToDelete);
    } else {
      // الوعاء عليه التزامات؛ نطلب منه تحديد الإجراء المفضل
      _showActionRequiredDialog(context, walletToDelete, allWallets);
    }
  }

  void _showConfirmDeleteDirect(BuildContext context, WalletModel wallet) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تأكيد الحذف', textAlign: TextAlign.right),
        content: Text(
          'هل أنت متأكد من حذف الوعاء "${wallet.name}"؟ لا توجد التزامات مرتبطة به.',
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              context.read<WalletCubit>().deleteWallet(wallet.id);
              context.read<SavingPotCubit>().loadSavingPots();
              Navigator.pop(dialogContext);
            },
            child: const Text(
              'حذف نهائي',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showActionRequiredDialog(
    BuildContext context,
    WalletModel walletToDelete,
    List<WalletModel> allWallets,
  ) {
    String? selectedTargetWalletId;
    // تصفية الأوعية الأخرى المتاحة لنقل الالتزامات إليها
    final alternativeWallets = allWallets
        .where((w) => w.id != walletToDelete.id)
        .toList();

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setStateBuilder) => AlertDialog(
          title: const Text(
            'تنبيـه: الوعاء مرتبط بالتزامات نشطة',
            textAlign: TextAlign.right,
            style: TextStyle(color: Colors.red),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'هذا الوعاء يحتوي على صناديق توفير جارية حالياً ومربوطة بالعداد اللحظي. اختر إجراء المعالجة لحماية حساباتك:',
                textAlign: TextAlign.right,
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const Text(
                'الخيار الأول: نقل كافة الالتزامات إلى وعاء بديل',
                textAlign: TextAlign.right,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              const SizedBox(height: 8),
              alternativeWallets.isEmpty
                  ? const Text(
                      'لا توجد أوعية مالية أخرى متاحة حالياً للنقل إليها. أضف وعاء جديد أولاً.',
                      textAlign: TextAlign.right,
                      style: TextStyle(color: Colors.orange, fontSize: 12),
                    )
                  : DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'اختر الوعاء البديل',
                      ),
                      initialValue: selectedTargetWalletId,
                      items: alternativeWallets.map((w) {
                        return DropdownMenuItem<String>(
                          value: w.id,
                          child: Text(w.name),
                        );
                      }).toList(),
                      onChanged: (val) =>
                          setStateBuilder(() => selectedTargetWalletId = val),
                    ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.swap_horiz, color: Colors.white),
                label: const Text(
                  'تأكيد نقل الالتزامات وحذف الوعاء',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  disabledBackgroundColor: Colors.grey.shade300,
                ),
                onPressed: selectedTargetWalletId == null
                    ? null
                    : () async {
                        final potRepo = context.read<SavingPotRepository>();
                        // 1. نقل الصناديق إلى الوعاء الجديد
                        await context
                            .read<WalletCubit>()
                            .transferPotsToNewWallet(
                              oldWalletId: walletToDelete.id,
                              newWalletId: selectedTargetWalletId!,
                              potRepository: potRepo,
                            );
                        // 2. حذف الوعاء المالي القديم
                        if (context.mounted) {
                          await context.read<WalletCubit>().deleteWallet(
                            walletToDelete.id,
                          );
                          context.read<SavingPotCubit>().loadSavingPots();
                          Navigator.pop(dialogContext);
                        }
                      },
              ),
              const SizedBox(height: 12),
              const Divider(),
              const Text(
                'الخيار الثاني: إيقاف الصناديق مؤقتاً وحذف الوعاء فوراً',
                textAlign: TextAlign.right,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.pause_circle_outline, color: Colors.red),
                label: const Text(
                  'إيقاف الالتزامات مؤقتاً وحذف الوعاء الآن',
                  style: TextStyle(color: Colors.red),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                ),
                onPressed: () async {
                  final potRepo = context.read<SavingPotRepository>();
                  // 1. فصل الالتزامات وإيقافها
                  await context.read<WalletCubit>().pausePots(
                    oldWalletId: walletToDelete.id,
                    potRepository: potRepo,
                  );
                  // 2. حذف الوعاء
                  if (context.mounted) {
                    await context.read<WalletCubit>().deleteWallet(
                      walletToDelete.id,
                    );
                    context.read<SavingPotCubit>().loadSavingPots();
                    Navigator.pop(dialogContext);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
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
            double totalRealBalance = 0.0;
            double totalDeductions = 0.0;

            for (var wallet in state.wallets) {
              totalRealBalance += wallet.balance;
              totalDeductions += _calculateWalletDeductions(
                wallet,
                state.activePots,
                state.tickerTime,
              );
            }
            double totalFreeBalance = totalRealBalance - totalDeductions;

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                                state.activePots,
                                state.tickerTime,
                              );
                              final freeBalance = wallet.balance - deductions;

                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(14.0),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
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
                                            ],
                                          ),
                                          // زر مسح الوعاء المالي الجديد مدمج به الحماية الذكية لقيد الصناديق
                                          // IconButton(
                                          //   icon: const Icon(
                                          //     Icons.delete_outline,
                                          //     color: Colors.red,
                                          //   ),
                                          //   onPressed: () =>
                                          //       _handleDeleteWalletClick(
                                          //         context,
                                          //         wallet,
                                          //         state.wallets,
                                          //         state.activePots,
                                          //       ),
                                          // ),
                                        ],
                                      ),
                                      const Divider(height: 10),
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
