import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/cubit/category_cubit.dart';
import '../../logic/cubit/transaction_cubit.dart';
import '../../logic/cubit/wallet_cubit.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String? _selectedWalletId;
  String? _selectedCategoryId;
  bool _isExpense = true; // القيمة الافتراضية هي مصروف (خرج منه)

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final walletState = context.watch<WalletCubit>().state;
    final categoryState = context.watch<CategoryCubit>().state;

    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل قيد مالي'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // اختيار طبيعة المعاملة: إيراد أم مصروف
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('إيراد (دخل ليه)')),
                      selected: !_isExpense,
                      selectedColor: Colors.green.shade200,
                      onSelected: (val) {
                        setState(() {
                          _isExpense = false;
                          _selectedCategoryId =
                              null; // تصفير الاختيار لتجنب تداخل التصنيفات
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('مصروف (خرج منه)')),
                      selected: _isExpense,
                      selectedColor: Colors.red.shade200,
                      onSelected: (val) {
                        setState(() {
                          _isExpense = true;
                          _selectedCategoryId = null;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // حقل إدخال المبلغ المالي الخاص بالحركة
              TextField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'المبلغ المالي المخصص',
                  border: OutlineInputBorder(),
                  prefixText: 'ج.م ',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textDirection: TextDirection.ltr,
              ),
              const SizedBox(height: 20),

              // قائمة اختيار الوعاء المالي المتأثر بالقيد (بنك، كاش، إلخ)
              if (walletState is WalletLoaded)
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'اختر الوعاء المالي المرتبط بالعملية',
                    border: OutlineInputBorder(),
                  ),
                  initialValue: _selectedWalletId,
                  items: walletState.wallets.map((w) {
                    return DropdownMenuItem(
                      value: w.id,
                      child: Text(w.name, textAlign: TextAlign.right),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedWalletId = val),
                ),
              const SizedBox(height: 20),

              // قائمة اختيار التصنيف المالي المفلترة بناءً على نوع المعاملة
              if (categoryState is CategoryLoaded)
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'اختر تصنيف المعاملة',
                    border: OutlineInputBorder(),
                  ),
                  initialValue: _selectedCategoryId,
                  items: categoryState.categories
                      .where((c) => c.isExpense == _isExpense)
                      .map((c) {
                        return DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name, textAlign: TextAlign.right),
                        );
                      })
                      .toList(),
                  onChanged: (val) => setState(() => _selectedCategoryId = val),
                ),
              const SizedBox(height: 20),

              // حقل الملاحظات النصية الاختيارية
              TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات أو بيان الحركة المالي (اختياري)',
                  border: OutlineInputBorder(),
                ),
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 30),

              // زر الحفظ النهائي وترحيل القيد وتعديل الحسابات فوراً
              ElevatedButton(
                onPressed: () {
                  final amount = double.tryParse(_amountController.text) ?? 0.0;
                  if (amount > 0 &&
                      _selectedWalletId != null &&
                      _selectedCategoryId != null) {
                    context.read<TransactionCubit>().txAddTransaction(
                      walletId: _selectedWalletId!,
                      categoryId: _selectedCategoryId!,
                      amount: amount,
                      isExpense: _isExpense,
                      note: _noteController.text.trim(),
                    );

                    // إجبار مرآة الأوعية على إعادة تحميل البيانات لمزامنة الحسابات الثابتة فوراً
                    context.read<WalletCubit>().loadWallets();
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('ترحيل القيد المالي وتحديث الحسابات'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
