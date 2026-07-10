import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/saving_pot_model.dart';
import '../../logic/cubit/saving_pot_cubit.dart';
import '../../logic/cubit/wallet_cubit.dart';

class SavingPotsView extends StatelessWidget {
  const SavingPotsView({super.key});

  void _showAddPotDialog(BuildContext context) {
    final nameController = TextEditingController();
    final targetController = TextEditingController();
    final initialAmountController = TextEditingController();
    final durationController = TextEditingController();
    String? selectedWalletId;
    bool isPeriodic = false;

    final walletState = context.read<WalletCubit>().state;
    List<dynamic> wallets = [];
    if (walletState is WalletLoaded) wallets = walletState.wallets;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setStateBuilder) => AlertDialog(
          title: const Text(
            'إنشاء صندوق توفير جديد',
            textAlign: TextAlign.right,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'اسم الصندوق والالتزام المالي',
                  ),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: targetController,
                  decoration: const InputDecoration(
                    labelText: 'المبلغ المستهدف الإجمالي',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: initialAmountController,
                  decoration: const InputDecoration(
                    labelText: 'ابدأ بمبلغ مالي محدد (اختياري)',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: durationController,
                  decoration: const InputDecoration(
                    labelText: 'مدة الصندوق (بالأيام)',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'الوعاء المستهدف للربط',
                  ),
                  initialValue: selectedWalletId,
                  items: wallets
                      .map(
                        (w) => DropdownMenuItem<String>(
                          value: w.id,
                          child: Text(w.name),
                        ),
                      )
                      .toList(),
                  onChanged: (val) =>
                      setStateBuilder(() => selectedWalletId = val),
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  title: const Text('اعتباره التزام دوري متكرر؟'),
                  value: isPeriodic,
                  onChanged: (val) =>
                      setStateBuilder(() => isPeriodic = val ?? false),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                final target = double.tryParse(targetController.text) ?? 0.0;
                final initial =
                    double.tryParse(initialAmountController.text) ?? 0.0;
                final days = int.tryParse(durationController.text) ?? 0;

                if (name.isNotEmpty &&
                    target > 0 &&
                    days > 0 &&
                    selectedWalletId != null) {
                  context.read<SavingPotCubit>().createSavingPot(
                    name: name,
                    targetAmount: target,
                    sourceWalletId: selectedWalletId!,
                    endDate: DateTime.now().add(Duration(days: days)),
                    isPeriodic: isPeriodic,
                    initialAmount: initial,
                  );
                  context.read<WalletCubit>().loadWallets();
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('بدء التجميع الحركي'),
            ),
          ],
        ),
      ),
    );
  }

  void _showInjectDialog(
    BuildContext context,
    SavingPotModel pot,
    List<dynamic> wallets,
  ) {
    final amountController = TextEditingController();
    String? selectedWalletId = pot.sourceWalletId.isEmpty
        ? null
        : pot.sourceWalletId;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setStateBuilder) => AlertDialog(
          title: const Text('ضخ شحن سريع مخصص', textAlign: TextAlign.right),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                decoration: const InputDecoration(
                  labelText: 'اكتب المبلغ المراد ضخه',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'اختر المحفظة المراد الشحن منها',
                ),
                initialValue: selectedWalletId,
                items: wallets
                    .map(
                      (w) => DropdownMenuItem<String>(
                        value: w.id,
                        child: Text(w.name),
                      ),
                    )
                    .toList(),
                onChanged: (val) =>
                    setStateBuilder(() => selectedWalletId = val),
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
                final amount = double.tryParse(amountController.text) ?? 0.0;
                if (amount > 0 && selectedWalletId != null) {
                  context.read<SavingPotCubit>().injectCustomMoney(
                    potId: pot.id,
                    amount: amount,
                    walletId: selectedWalletId!,
                  );
                  context.read<WalletCubit>().loadWallets();
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('تأكيد الضخ المالي'),
            ),
          ],
        ),
      ),
    );
  }

  void _showWithdrawDialog(
    BuildContext context,
    SavingPotModel pot,
    List<dynamic> wallets,
    double currentLiveAmount,
  ) {
    final amountController = TextEditingController();
    String? selectedWalletId = pot.sourceWalletId.isEmpty
        ? null
        : pot.sourceWalletId;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setStateBuilder) => AlertDialog(
          title: const Text(
            '🎯 كسر جزئي / سحب من الصندوق',
            textAlign: TextAlign.right,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'إجمالي الرصيد اللحظي المتاح للكسر: ${currentLiveAmount.toStringAsFixed(4)} ج.م',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                decoration: const InputDecoration(
                  labelText: 'المبلغ المراد سحبه بالكامل',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'إيداع المبلغ المسحوب في محفظة:',
                ),
                initialValue: selectedWalletId,
                items: wallets
                    .map(
                      (w) => DropdownMenuItem<String>(
                        value: w.id,
                        child: Text(w.name),
                      ),
                    )
                    .toList(),
                onChanged: (val) =>
                    setStateBuilder(() => selectedWalletId = val),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade800,
              ),
              onPressed: () {
                final amount = double.tryParse(amountController.text) ?? 0.0;
                if (amount > 0 &&
                    amount <= currentLiveAmount &&
                    selectedWalletId != null) {
                  context.read<SavingPotCubit>().breakOrWithdrawFromPot(
                    potId: pot.id,
                    withdrawAmount: amount,
                    targetWalletId: selectedWalletId!,
                  );
                  context.read<WalletCubit>().loadWallets();
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text(
                'تأكيد السحب والكسر',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmDialog(BuildContext context, String potId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الصندوق نهائياً', textAlign: TextAlign.right),
        content: const Text(
          'هل أنت متأكد من حذف هذا الصندوق؟ لن يتم استرجاع البيانات أو المبالغ المخصومة تلقائياً.',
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
              context.read<SavingPotCubit>().deleteSavingPot(potId);
              context.read<WalletCubit>().loadWallets();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة وصناديق الالتزامات الحية'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddPotDialog(context),
        icon: const Icon(Icons.playlist_add_circle),
        label: const Text('صندوق جديد'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<SavingPotCubit, SavingPotState>(
        builder: (context, state) {
          if (state is SavingPotLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is SavingPotLoaded) {
            if (state.activePots.isEmpty) {
              return const Center(
                child: Text('لا توجد صناديق توفير نشطة حالياً.'),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: state.activePots.length,
              itemBuilder: (context, index) {
                final pot = state.activePots[index];

                final totalSeconds = pot.endDate
                    .difference(pot.startDate)
                    .inSeconds;
                final elapsedSeconds = state.tickerTime
                    .difference(pot.startDate)
                    .inSeconds;

                double liveAmount = context
                    .read<SavingPotCubit>()
                    .calculateLiveAmount(pot, state.tickerTime);
                double progress = liveAmount / pot.targetAmount;
                bool isExpired =
                    elapsedSeconds >= totalSeconds || pot.isCompleted;

                return Card(
                  color: isExpired
                      ? AppColors.emerald.withValues(alpha: 0.05)
                      : Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              pot.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert),
                              onSelected: (action) {
                                if (action == 'inject') {
                                  _showInjectDialog(
                                    context,
                                    pot,
                                    state.wallets,
                                  );
                                }
                                if (action == 'withdraw') {
                                  _showWithdrawDialog(
                                    context,
                                    pot,
                                    state.wallets,
                                    liveAmount,
                                  );
                                }
                                if (action == 'delete') {
                                  _showDeleteConfirmDialog(context, pot.id);
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'inject',
                                  child: Text('ضخ شحن سريع مخصص ⚡'),
                                ),
                                const PopupMenuItem(
                                  value: 'withdraw',
                                  child: Text('كسر جزئي / سحب رصيد 🎯'),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text(
                                    'حذف الصندوق نهائياً ❌',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'الموفر حالياً: ${liveAmount.toStringAsFixed(4)} ج.م',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w600,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: progress.clamp(0.0, 1.0),
                          color: isExpired ? AppColors.emerald : Colors.orange,
                          backgroundColor: Colors.grey.shade200,
                        ),
                        const SizedBox(height: 12),
                        if (isExpired) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  context
                                      .read<SavingPotCubit>()
                                      .handlePotExpiration(
                                        pot.id,
                                        repeat: true,
                                      );
                                  context.read<WalletCubit>().loadWallets();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('تجديد الدورة التكرارية'),
                              ),
                              OutlinedButton(
                                onPressed: () {
                                  context
                                      .read<SavingPotCubit>()
                                      .handlePotExpiration(
                                        pot.id,
                                        repeat: false,
                                      );
                                  context.read<WalletCubit>().loadWallets();
                                },
                                child: const Text('إغلاق وتثبيت الخصم'),
                              ),
                            ],
                          ),
                        ] else ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'الرصيد الأساسي بالخزينة: ${pot.currentAmount.toStringAsFixed(1)} ج.م',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.blueGrey,
                                ),
                              ),
                              Text(
                                'المستهدف: ${pot.targetAmount.toStringAsFixed(0)} ج.م',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            );
          }
          return const Center(
            child: Text('جاري تهيئة لوحة العدادات اللحظية...'),
          );
        },
      ),
    );
  }
}
