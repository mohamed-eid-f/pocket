import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/transaction_model.dart';
import '../../logic/cubit/category_cubit.dart';
import '../../logic/cubit/transaction_cubit.dart';
import '../../logic/cubit/wallet_cubit.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionModel? existingTransaction; // معامل اختياري في حال كان تعديل

  const AddTransactionScreen({super.key, this.existingTransaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String? _selectedWalletId;
  String? _selectedCategoryId;
  bool _isExpense = true;
  DateTime _selectedDateTime = DateTime.now(); // التاريخ والوقت المخزن للحركة

  bool get _isEditMode => widget.existingTransaction != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      final tx = widget.existingTransaction!;
      _amountController.text = tx.amount.toString();
      _noteController.text = tx.note ?? '';
      _selectedWalletId = tx.walletId;
      _selectedCategoryId = tx.categoryId;
      _isExpense = tx.isExpense;
      _selectedDateTime = tx.dateTime;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // ميكانيكية استدعاء منتقي التاريخ المخصص للتعديل أو الإدخال الجديد
  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (pickedDate != null) {
      setState(() {
        _selectedDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          _selectedDateTime.hour,
          _selectedDateTime.minute,
        );
      });
    }
  }

  // ميكانيكية استدعاء منتقي الوقت الفعلي بالدقيقة والساعة
  Future<void> _pickTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (pickedTime != null) {
      setState(() {
        _selectedDateTime = DateTime(
          _selectedDateTime.year,
          _selectedDateTime.month,
          _selectedDateTime.day,
          pickedTime.hour,
          pickedTime.minute,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final walletState = context.watch<WalletCubit>().state;
    final categoryState = context.watch<CategoryCubit>().state;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditMode ? 'تعديل وتحديث القيد المالي' : 'تسجيل قيد مالي جديد',
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                          _selectedCategoryId = null;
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

              // لوحة اختيار وتغيير التاريخ والوقت التفصيلية
              Card(
                color: Colors.grey.shade100,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'تاريخ ووقت المعاملة المسجلة',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.right,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _pickTime,
                            icon: const Icon(Icons.access_time),
                            label: Text(
                              '${_selectedDateTime.hour.toString().padLeft(2, '0')}:${_selectedDateTime.minute.toString().padLeft(2, '0')}',
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: _pickDate,
                            icon: const Icon(Icons.calendar_month),
                            label: Text(
                              '${_selectedDateTime.year}-${_selectedDateTime.month.toString().padLeft(2, '0')}-${_selectedDateTime.day.toString().padLeft(2, '0')}',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات أو بيان الحركة المالي (اختياري)',
                  border: OutlineInputBorder(),
                ),
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  final amount = double.tryParse(_amountController.text) ?? 0.0;
                  if (amount > 0 &&
                      _selectedWalletId != null &&
                      _selectedCategoryId != null) {
                    if (_isEditMode) {
                      // في وضع التعديل يتم ترحيل الفروقات وحفظ التعديلات
                      await context.read<TransactionCubit>().updateTransaction(
                        transactionId: widget.existingTransaction!.id,
                        walletId: _selectedWalletId!,
                        categoryId: _selectedCategoryId!,
                        amount: amount,
                        isExpense: _isExpense,
                        note: _noteController.text.trim(),
                        selectedDateTime: _selectedDateTime,
                      );
                    } else {
                      // قيد مالي جديد تماماً
                      await context.read<TransactionCubit>().txAddTransaction(
                        walletId: _selectedWalletId!,
                        categoryId: _selectedCategoryId!,
                        amount: amount,
                        isExpense: _isExpense,
                        note: _noteController.text.trim(),
                        selectedDateTime: _selectedDateTime,
                      );
                    }

                    if (context.mounted) {
                      context.read<WalletCubit>().loadWallets();
                      Navigator.pop(context);
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isEditMode
                      ? Colors.blue.shade800
                      : Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  _isEditMode
                      ? 'حفظ تعديلات الحركة المالية'
                      : 'ترحيل القيد المالي وتحديث الحسابات',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
