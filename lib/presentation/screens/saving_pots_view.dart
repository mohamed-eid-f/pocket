import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../../logic/cubit/saving_pot_cubit.dart';
import '../../logic/cubit/wallet_cubit.dart';

class SavingPotsView extends StatelessWidget {
  const SavingPotsView({super.key});

  void _showAddPotDialog(BuildContext context) {
    final nameController = TextEditingController();
    final targetController = TextEditingController();
    final durationController = TextEditingController(); // إدخال المدة بالأيام
    String? selectedWalletId;
    bool isPeriodic = false;

    final walletState = context.read<WalletCubit>().state;
    List<dynamic> wallets = [];
    if (walletState is WalletLoaded) {
      wallets = walletState.wallets;
    }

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
                    labelText: 'اسم الصندوق (مثل: قسط التأمين، تجديد رخصة)',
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
                  textDirection: TextDirection.ltr,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: durationController,
                  decoration: const InputDecoration(
                    labelText: 'مدة الصندوق (بالأيام)',
                  ),
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'الوعاء المالي المستهدف للخصم',
                  ),
                  initialValue: selectedWalletId,
                  items: wallets.map((w) {
                    return DropdownMenuItem<String>(
                      value: w.id,
                      child: Text(w.name),
                    );
                  }).toList(),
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
                final days = int.tryParse(durationController.text) ?? 0;

                if (name.isNotEmpty &&
                    target > 0 &&
                    days > 0 &&
                    selectedWalletId != null) {
                  final calculatedEndDate = DateTime.now().add(
                    Duration(days: days),
                  );

                  context.read<SavingPotCubit>().createSavingPot(
                    name: name,
                    targetAmount: target,
                    sourceWalletId: selectedWalletId!,
                    endDate: calculatedEndDate,
                    isPeriodic: isPeriodic,
                  );
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('بدء الصندوق العد اللحظي'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة صناديق التوفير والالتزامات'),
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
            if (state.pots.isEmpty) {
              return const Center(
                child: Text('لا توجد صناديق توفير نشطة حالياً.'),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: state.pots.length,
              itemBuilder: (context, index) {
                final pot = state.pots[index];

                // حسابات التوقيت اللحظي بالثانية
                final totalSeconds = pot.endDate
                    .difference(pot.startDate)
                    .inSeconds;
                final elapsedSeconds = state.tickerTime
                    .difference(pot.startDate)
                    .inSeconds;

                double liveAmount = pot.currentAmount;
                double progress = 0.0;
                bool isExpired =
                    elapsedSeconds >= totalSeconds || pot.isCompleted;

                if (isExpired) {
                  liveAmount = pot.targetAmount;
                  progress = 1.0;
                } else if (elapsedSeconds > 0 && totalSeconds > 0) {
                  final remainingTarget = pot.targetAmount - pot.currentAmount;
                  // دفق الزيادة بالكسور الحية
                  liveAmount =
                      pot.currentAmount +
                      (elapsedSeconds * (remainingTarget / totalSeconds));
                  progress = liveAmount / pot.targetAmount;
                }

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
                            Text(
                              isExpired
                                  ? '🎯 مكتمل / انتهى الوقت'
                                  : '⏳ جاري التجميع الحركي',
                              style: TextStyle(
                                color: isExpired
                                    ? AppColors.emerald.withValues(alpha: 0.8)
                                    : Colors.orange.shade800,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'الموفر حتى الآن: ${liveAmount.toStringAsFixed(4)} ج.م',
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

                        // لوحة التحكم التفاعلية بناءً على حالة الصندوق الزمنية
                        if (isExpired) ...[
                          const Text(
                            'وصل الصندوق لنهايته الزمنية المقدرة، يرجى اختيار قيد التسوية الجديد:',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                            textAlign: TextAlign.right,
                          ),
                          const SizedBox(height: 8),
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
                                child: const Text(
                                  'تجديد الدورة (التزام متكرر)',
                                ),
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
                                child: const Text('إغلاق نهائي وتثبيت الخصم'),
                              ),
                            ],
                          ),
                        ] else ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TextButton.icon(
                                onPressed: () {
                                  context
                                      .read<SavingPotCubit>()
                                      .injectMoneyDirectly(pot.id, 100.0);
                                  context.read<WalletCubit>().loadWallets();
                                },
                                icon: const Icon(
                                  Icons.bolt,
                                  color: Colors.amber,
                                ),
                                label: const Text(
                                  'ضخ شحن سريع يدوي (+100 ج.م)',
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
