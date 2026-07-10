import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../../logic/cubit/saving_pot_cubit.dart';
import '../../logic/cubit/wallet_cubit.dart';

class AvailablePurchasesView extends StatelessWidget {
  const AvailablePurchasesView({super.key});

  void _showConfirmPurchaseDialog(
    BuildContext context,
    String potId,
    String name,
    double amount,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'تأكيد إتمام الشراء والتنفيذ 🛍️',
          textAlign: TextAlign.right,
        ),
        content: Text(
          'هل قمت بالفعل بشراء "$name" بمبلغ ${amount.toStringAsFixed(2)} ج.م؟\nسيتم حذف هذا الهدف من القائمة باعتباره عملية مشتريات ناجحة.',
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald),
            onPressed: () {
              // مسح الصندوق من قاعدة البيانات بعد نجاح عملية الشراء الحقيقية
              context.read<SavingPotCubit>().deleteSavingPot(potId);
              context.read<WalletCubit>().loadWallets();
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('مبروك! تم تنفيذ شراء $name بنجاح 🎉'),
                  backgroundColor: AppColors.emerald,
                ),
              );
            },
            child: const Text(
              'تأكيد الشراء',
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
        title: const Text('أشياء متاحة للشراء 🛒'),
        centerTitle: true,
        backgroundColor: AppColors.emerald.withValues(alpha: 0.7),
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<SavingPotCubit, SavingPotState>(
        builder: (context, state) {
          if (state is SavingPotLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is SavingPotLoaded) {
            final completedPots = state.completedPots;

            if (completedPots.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'لا توجد مشتريات جاهزة حالياً.',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                    Text(
                      'اكتمل من تجميع الصناديق لتظهر الأهداف هنا.',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: completedPots.length,
              itemBuilder: (context, index) {
                final pot = completedPots[index];

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        right: BorderSide(
                          color: AppColors.emerald.withValues(alpha: 0.6),
                          width: 6,
                        ),
                      ),
                      color: AppColors.emerald
                          .withValues(alpha: 0.05)
                          .withValues(alpha: 0.3),
                    ),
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
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const Icon(
                                Icons.check_circle,
                                color: AppColors.emerald,
                                size: 28,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'المبلغ المتوفر والمكتمل: ${pot.targetAmount.toStringAsFixed(2)} ج.م',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.emerald,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          ElevatedButton.icon(
                            onPressed: () => _showConfirmPurchaseDialog(
                              context,
                              pot.id,
                              pot.name,
                              pot.targetAmount,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.emerald.withValues(
                                alpha: 0.6,
                              ),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.shopping_cart_checkout),
                            label: const Text(
                              'إتمام عملية الشراء والخصم النهائي',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }
          return const Center(child: Text('جاري تحميل المشتريات المتاحة...'));
        },
      ),
    );
  }
}
