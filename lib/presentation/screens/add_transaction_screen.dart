import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../data/models/category_model.dart';
import '../../data/models/transaction_model.dart';
import '../../logic/cubit/category_cubit.dart';
import '../../logic/cubit/transaction_cubit.dart';
import '../../logic/cubit/wallet_cubit.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_form_field.dart';
import '../widgets/horizontal_chips_widget.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionModel? existingTransaction; // معامل اختياري في حال كان تعديل

  const AddTransactionScreen({super.key, this.existingTransaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  TextEditingController categoryController = TextEditingController();
  String? _selectedWalletId;
  String? _selectedCategoryId;
  bool _isExpense = true;
  DateTime _selectedDateTime = DateTime.now(); // التاريخ والوقت المخزن للحركة
  bool get _isEditMode => widget.existingTransaction != null;
  List<CategoryModel> categoriesList = [];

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
    categoryController.dispose();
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

  // دالة التعامل مع إضافة تصنيف جديد غير موجود بقاعدة البيانات

  @override
  Widget build(BuildContext context) {
    final walletState = context.watch<WalletCubit>().state;
    final categoryState = context.watch<CategoryCubit>().state;
    if (categoryState is CategoryLoaded) {
      List<CategoryModel> categoriesList = categoryState.categories;
    }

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

              ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text("أضف تصنيف جديد"),
                      content: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomTextFormField(
                              title: 'اسم التصنيف',
                              controller: categoryController,
                              icon: const Icon(Icons.category),
                            ),
                            // SizedBox(height: ),
                          ],
                        ),
                      ),
                      actions: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8.0,
                            vertical: 4.0,
                          ),
                          child: Column(
                            children: [
                              // أزرار الحفظ والإلغاء
                              Row(
                                children: [
                                  Expanded(
                                    child: CustomButton(
                                      title: 'إلغاء',
                                      height:
                                          32, // ارتفاع أقل ليكون مناسباً للديالوج
                                      fill: false,
                                      primaryColor: Colors.grey.shade600,
                                      onPressed: () => Navigator.pop(context),
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Expanded(
                                    child: CustomButton(
                                      title: 'حفظ',
                                      height: 32, // ارتفاع أقل
                                      primaryColor: const Color(0xFF0D47A1),
                                      onPressed: () {
                                        if (categoryController
                                            .text
                                            .isNotEmpty) {
                                          context
                                              .read<CategoryCubit>()
                                              .addCategory(
                                                categoryController.text,
                                              );
                                          Navigator.pop(context);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
                child: Text("اضف تصنيف جديد"),
              ),
              if (categoryState is CategoryLoaded)
                HorizontalChipsWidget(
                  items: categoryState.categories,
                  onSelected: (selectedCategory) {
                    _selectedCategoryId = selectedCategory;
                    print("العنصر المحدد هو: $selectedCategory");
                    // هنا يمكنك تصفية البيانات الأخرى بناءً على القسم المختار
                  },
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

                  // فحص أسباب عدم تفعيل الزر في الكونسول لتسهيل التتبع
                  if (amount <= 0 ||
                      _selectedWalletId == null ||
                      _selectedCategoryId == null) {
                    print(
                      '--- لم يتم الحفظ بسبب عدم اكتمال البيانات التالية ---',
                    );
                    print('المبلغ: $amount (يجب أن يكون أكبر من 0)');
                    print('الوعاء المالي (Wallet ID): $_selectedWalletId');

                    print('التصنيف (Category ID): $_selectedCategoryId');

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'الرجاء التأكد من إدخال المبلغ واختيار الوعاء والتصنيف المالي',
                        ),
                      ),
                    );
                    return;
                  }

                  if (_isEditMode) {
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
